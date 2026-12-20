// C#, OriginalBattle.OfflineBuffs.cs, Unity 6000.6/iOS; command dispatch and timed combat attributes over the original canonical buff records.
using System;
using System.Collections.Generic;
using UnityEngine;
public sealed partial class OriginalBattle
{
    private int commandDepth;
    private void CaptureStats(Actor a)
    {
        var u=a.unit;a.baseHp=u.maxHp;a.baseAtk=u.atk;a.baseDef=u.def;a.baseMove=u.move;a.baseAspd=u.aspd;
        a.baseExtras=new[]{u.ign,u.mign,u.mdef,u.crit,u.dodge,u.ten,u.hit,u.suck,u.rebound};
    }
    private void RebuildStats(Actor a)
    {
        var u=a.unit;u.maxHp=a.baseHp;u.atk=a.baseAtk;u.def=a.baseDef;u.move=a.baseMove;u.aspd=a.baseAspd;
        var v=a.baseExtras;u.ign=v[0];u.mign=v[1];u.mdef=v[2];u.crit=v[3];u.dodge=v[4];u.ten=v[5];u.hit=v[6];u.suck=v[7];u.rebound=v[8];
        foreach(var b in a.buffs) foreach(var c in OriginalNativeCommands141.Read(b.definition.attributes)) if(c.Length>1) ApplyAttribute(u,c[0],c[1],false);
        if(u.furyT>0)u.atk*=u.furyMul;u.hp=Mathf.Min(u.hp,u.maxHp);
    }
    private bool IsBlocked(Actor actor,string property)
    {
        foreach(var buff in actor.buffs) foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
            if(command[0]=="property" && Array.IndexOf(command,property)>=0)return true;
        return false;
    }
    private void ApplyAttribute(Unit u,string name,string text,bool track)
    {
        float value;
        switch(name)
        {
            case "hp":case "health":case "hpmaxadd":value=OriginalNativeCommands141.Number(text,u.maxHp);u.maxHp=Mathf.Max(1,u.maxHp+value);break;
            case "atk":case "attack":case "phyattack":case "mgattack":u.atk=Mathf.Max(0,u.atk+OriginalNativeCommands141.Number(text,u.atk));break;
            case "def":case "phyarmor":u.def+=OriginalNativeCommands141.Number(text,u.def);break;
            case "magarmor":u.mdef+=OriginalNativeCommands141.Number(text,u.mdef);break;
            case "phyignore":u.ign+=OriginalNativeCommands141.Number(text);break;
            case "magignore":u.mign+=OriginalNativeCommands141.Number(text);break;
            case "critrate":u.crit+=OriginalNativeCommands141.Number(text);break;
            case "dodrate":u.dodge+=OriginalNativeCommands141.Number(text);break;
            case "hit":u.hit+=OriginalNativeCommands141.Number(text);break;
            case "tenacity":u.ten+=OriginalNativeCommands141.Number(text);break;
            case "suckhp":u.suck+=OriginalNativeCommands141.Number(text);break;
            case "rebound":u.rebound+=OriginalNativeCommands141.Number(text);break;
            case "movespeed":u.move=Mathf.Max(0,u.move+OriginalNativeCommands141.Number(text,u.move));break;
            case "atspeed":u.aspd=Mathf.Max(1,u.aspd+OriginalNativeCommands141.Number(text,u.aspd));break;
            default:if(track)unsupportedCommands.Add("attribute:"+name);break;
        }
    }
    private void AddBuffOffline(Unit caster,Unit target,int id)
    {
        if(target==null || target.dead)return;var definition=OriginalCombatData.BuffById(id);if(definition==null)return;
        var actor=actors[target];var old=actor.buffs.Find(b=>b.definition.id==id);
        if(old!=null && definition.canAdd!=2){old.remaining=definition.duration>0?definition.duration:float.PositiveInfinity;return;}
        actor.buffs.Add(new BuffState {definition=definition,caster=caster,remaining=definition.duration>0?definition.duration:float.PositiveInfinity,nextTick=definition.interval});
        ExecuteCommands(caster,target,definition.before);
        foreach(string token in (definition.effects??"").Split(';'))
        {int effect;if(int.TryParse(token,out effect) && effect>0)ScheduleFx(new[]{new OriginalFxLib.Ref {eff=effect,bone="chest"}},target,false);}
        PlaySound(definition.music);
    }
    private void TickBuffs(Actor actor,float dt)
    {
        var u=actor.unit;
        if(u.furyT>0)u.furyT=Mathf.Max(0,u.furyT-dt);
        foreach(var b in actor.buffs.ToArray())
        {
            if(!actor.buffs.Contains(b))continue;b.remaining-=dt;
            if(b.remaining<=0){actor.buffs.Remove(b);ExecuteCommands(b.caster,u,b.definition.finish);continue;}
            if(b.definition.interval>0)
            {
                b.nextTick-=dt;
                if(b.nextTick<=0){b.nextTick+=b.definition.interval;ExecuteCommands(b.caster,u,b.definition.after);foreach(var c in OriginalNativeCommands141.Read(b.definition.attributes))if(c[0]=="hpadd" && c.Length>1)ChangeHealth(b.caster,u,OriginalNativeCommands141.Number(c[1],u.maxHp));}
            }
        }
        RebuildStats(actor);
    }
    private void ExecuteCommands(Unit caster,Unit target,string expression,int depth=0)
    {
        if(string.IsNullOrEmpty(expression) || caster==null)return;
        if(commandDepth>=12){unsupportedCommands.Add("recursive-buff-chain");return;}
        commandDepth++;
        try
        {
        foreach(var command in OriginalNativeCommands141.Read(expression))
        {
            string op=command[0];if(op=="0" || op=="-1")continue;
            int buffId;if(int.TryParse(op,out buffId)){AddBuffOffline(caster,caster,buffId);continue;}
            Unit victim=OriginalNativeCommands141.TargetIsCaster(command)?caster:target;if(victim==null)continue;
            switch(op)
            {
                case "buff":
                    int id=OriginalNativeCommands141.Int(command,2);float chance=OriginalNativeCommands141.Int(command,3,100);
                    if(UnityEngine.Random.value*100<chance)AddBuffOffline(caster,victim,id);break;
                case "hpadd":
                    if(command.Length>1)ChangeHealth(caster,victim,OriginalNativeCommands141.Number(command[1],victim.maxHp));break;
                case "mpadd":
                    if(command.Length>1)victim.mp=Mathf.Clamp(victim.mp+OriginalNativeCommands141.Number(command[1],victim.maxMp),0,victim.maxMp);break;
                case "teleport":
                    caster.pos=new Vector2(victim.pos.x+(caster.side==0?-1:1)*(caster.halfW+victim.halfW+15),victim.pos.y);PlaceOffline(caster);break;
                case "attackmove":case "attackmoveedg":case "floatingmove":
                    if(!victim.dead){victim.pos.x=Mathf.Clamp(victim.pos.x+(caster.side==0?1:-1)*caster.halfW,80,1200);PlaceOffline(victim);}break;
                case "clearbuff":actors[victim].buffs.Clear();break;
                case "phydmg":case "mgdmg":case "damage":case "damagebychop":
                    // The primary canonical multiplier is applied by the timed hit; these commands carry its target/effect semantics.
                    break;
                default:unsupportedCommands.Add(op);break;
            }
        }
        }
        finally{commandDepth--;}
    }
    private void ChangeHealth(Unit caster,Unit target,float value)
    {if(value>=0)HealOffline(target,value);else DamageOffline(caster,target,-value);}
}
