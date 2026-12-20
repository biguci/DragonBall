// C#, OriginalBattle.OfflineTriggers.cs, Unity 6000.6/iOS; ARM64-derived attack/damage counters and Clone141 (E421F0, 70% inheritance, 40-unit cap).
using System;
using System.Collections.Generic;
using UnityEngine;
public sealed partial class OriginalBattle
{
    public int CloneSpawns {get;private set;}
    public int CounterTriggers {get;private set;}
    private readonly Dictionary<int,OriginalGameData.Hero> cloneDefinitions=new Dictionary<int,OriginalGameData.Hero>();
    private bool clonesLoaded;
    private void CloneOffline(Unit owner,string[] fields)
    {
        if(owner==null || units.Count>=40)return;int id=OriginalNativeCommands141.Int(fields,2);var monster=data.MonsterById(id);OriginalGameData.Hero helper=null;
        if(monster==null)
        {
            // The APK's actorclone records reference hidden Hero rows absent from its Monster table. Preserve those real definitions in this port instead of silently dropping the summon.
            if(!clonesLoaded){clonesLoaded=true;foreach(var hero in JsonUtility.FromJson<OriginalGameData.HeroList>(Resources.Load<TextAsset>("originaldata/heroes").text).items)cloneDefinitions[hero.id]=hero;}
            if(!cloneDefinitions.TryGetValue(id,out helper))throw new InvalidOperationException("Clone definition missing from both catalogs: "+id);
            monster=new OriginalGameData.Monster{id=helper.id,name=helper.name,hp=helper.hp,atk=helper.atk,def=helper.def,move=helper.move,photo=helper.photo,anim=helper.anim,lv=1};
        }
        float life=fields.Length>=10?OriginalNativeCommands141.Number(fields[9]):6;
        float x=fields.Length>=5?OriginalNativeCommands141.Number(fields[4]):-1,y=fields.Length>=6?OriginalNativeCommands141.Number(fields[5]):-1;
        if(x<0 || y<0){x=owner.pos.x+(owner.side==0?-45:45);y=owner.pos.y+35;}
        var clone=new Unit {side=owner.side,index=units.Count,mon=monster,name=monster.name,star=owner.star,maxHp=Mathf.Max(1,monster.hp),hp=Mathf.Max(1,monster.hp),atk=monster.atk,def=monster.def,move=Mathf.Max(90,monster.move),range=95,seq=new[]{0},pos=new Vector2(x,y),photo=monster.photo};
        MonStats row;if(monsterStats.TryGetValue(monster.id,out row)){ApplyStats(clone,row.v);clone.aspd=row.aspd>0?row.aspd:100;clone.maxMp=row.mp>0?row.mp:450;if(row.seq!=null)clone.seq=row.seq;}
        if(owner.hero!=null){clone.maxHp=clone.hp=Mathf.Max(1,owner.maxHp*.7f);clone.atk=owner.atk*.7f;clone.def=owner.def;clone.mdef=owner.mdef;clone.magic=owner.magic;}
        SpawnActor(clone,monster.anim,monster.lv);var actor=actors[clone];actor.expiresAt=elapsed+Mathf.Max(.1f,life);
        var skills=new List<OriginalCombatData.Skill>();
        if(fields.Length>7)foreach(string token in fields[7].Split('#')){int skillId;if(int.TryParse(token,out skillId)){var skill=OriginalCombatData.SkillById(skillId);if(skill!=null)skills.Add(skill);}}
        if(skills.Count==0 && helper!=null && helper.skills!=null)foreach(int skillId in helper.skills){var skill=OriginalCombatData.SkillById(skillId);if(skill!=null)skills.Add(skill);}
        if(skills.Count>0)actor.cloneSkills=skills.ToArray();
        if(fields.Length>8){int buffId;if(int.TryParse(fields[8],out buffId) && buffId>0)AddBuffOffline(owner,clone,buffId);}CloneSpawns++;
    }
    private void OnAttackOffline(Unit unit,int system)
    {
        var actor=actors[unit];var remove=new List<BuffState>();var grants=new List<KeyValuePair<Unit,int>>();
        foreach(var buff in actor.buffs.ToArray())
        {
            foreach(var command in OriginalNativeCommands141.Read(buff.definition.after))
            {
                if(command[0]=="atkcount" && command.Length>=5)
                {
                    if((OriginalNativeCommands141.Int(command,1,1)==1)!=(system==1))continue;
                    if(++buff.attacks<Mathf.Max(1,OriginalNativeCommands141.Int(command,2,1)))continue;buff.attacks=0;
                    var target=OriginalNativeCommands141.Int(command,3,1)==2?unit.target:unit;
                    if(target!=null && !target.dead)grants.Add(new KeyValuePair<Unit,int>(target,OriginalNativeCommands141.Int(command,4)));
                }
                else if(command[0]=="buffbreak" && ++buff.attacks>=Mathf.Max(1,OriginalNativeCommands141.Int(command,1,1)))remove.Add(buff);
            }
            foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
                if(command[0]=="buffbreak" && ++buff.attacks>=Mathf.Max(1,OriginalNativeCommands141.Int(command,1,1)))remove.Add(buff);
        }
        foreach(var buff in remove)actor.buffs.Remove(buff);
        foreach(var grant in grants){AddBuffOffline(unit,grant.Key,grant.Value);CounterTriggers++;}RebuildStats(actor);
    }
    private void OnDamageCountOffline(Unit victim)
    {
        var grants=new List<int>();
        foreach(var buff in actors[victim].buffs.ToArray())foreach(var command in OriginalNativeCommands141.Read(buff.definition.after))
            if(command[0]=="dmgcount" && command.Length>=4 && ++buff.damage>=Mathf.Max(1,OriginalNativeCommands141.Int(command,1,1)))
            {buff.damage=0;grants.Add(OriginalNativeCommands141.Int(command,3));}
        foreach(int id in grants){AddBuffOffline(victim,victim,id);CounterTriggers++;}
    }
    private void AfterHitOffline(Unit attacker,Unit victim,float damage)
    {
        float reflect=0,heal=0;
        foreach(var buff in actors[victim].buffs.ToArray())foreach(var command in OriginalNativeCommands141.Read(buff.definition.after))
        {
            if(command[0]=="dmgrebound" && command.Length>=3 && OriginalNativeCommands141.Int(command,2)==-1)
                reflect+=OriginalNativeCommands141.Number(command[1].Replace("%",""))*.01f;
            if(command[0]=="dmgcountaddhp" && command.Length>=3 && ++buff.hits>=Mathf.Max(1,OriginalNativeCommands141.Int(command,1,1)))
            {buff.hits=0;heal+=OriginalNativeCommands141.Number(command[2],victim.maxHp);CounterTriggers++;}
        }
        if(heal>0)HealOffline(victim,heal);
        if(reflect>0 && attacker!=null && !ReferenceEquals(attacker,victim) && !attacker.dead)DamageOffline(null,attacker,damage*reflect,false,false);
    }
    private void PeriodicBuffOffline(Actor actor,BuffState buff)
    {
        var unit=actor.unit;
        foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
        {
            if(command.Length<2)continue;
            switch(command[0])
            {
                case "hpadd":ChangeHealth(buff.caster,unit,OriginalNativeCommands141.Number(command[1],unit.maxHp));break;
                case "mpadd":unit.mp=Mathf.Clamp(unit.mp+OriginalNativeCommands141.Number(command[1],unit.maxMp),0,unit.maxMp);break;
                case "hpcheck":if(!buff.fired && command.Length>=3 && unit.hp<=OriginalNativeCommands141.Number(command[1],unit.maxHp)){buff.fired=true;AddBuffOffline(buff.caster,unit,OriginalNativeCommands141.Int(command,2));CounterTriggers++;}break;
                case "buffaddrect":if(command.Length>=4)foreach(var target in AreaOffline(unit,unit,command[2]))AddBuffOffline(buff.caster,target,OriginalNativeCommands141.Int(command,3));break;
                case "buffactor":BuffActorsOffline(buff.caster??unit,unit,command);break;
                case "hurtduration":
                    var caster=buff.caster!=null && !buff.caster.dead?buff.caster:unit;
                    string shape=command[1].Contains("_")?command[1]:string.Join("_",command,1,command.Length-1);
                    foreach(var target in AreaOffline(caster,unit,shape))
                        if(target.side!=caster.side && !IsBlocked(actors[target],caster.magic?"magdmgimmunity":"phydmgimmunity"))
                        {float amount=lua.Formula(3,caster.atk,caster.magic?target.mdef:target.def,caster.magic?caster.mign:caster.ign,caster.hit,target.dodge,caster.crit,target.ten)*.5f;DamageOffline(caster,target,Mathf.Max(1,amount));}
                    break;
                case "clearbuff":actor.buffs.RemoveAll(b=>!ReferenceEquals(b,buff));break;
            }
        }
    }
    private void BuffActorsOffline(Unit source,Unit anchor,string[] command)
    {
        if(command.Length<5)return;
        foreach(var target in AreaOffline(source,anchor,command[2]))AddBuffOffline(source,target,OriginalNativeCommands141.Int(command,target.side==source.side?3:4));
    }
    private List<Unit> AreaOffline(Unit source,Unit anchor,string encoded)
    {
        var fields=(encoded??"").Split('_',',');string geometry=fields.Length>0?fields[0]:"lock";int side=OriginalNativeCommands141.Int(fields,1,-1),limit=OriginalNativeCommands141.Int(fields,2,-1);
        float extent=fields.Length>3?OriginalNativeCommands141.Number(fields[3]):0,height=fields.Length>4?OriginalNativeCommands141.Number(fields[4]):0;
        Vector2 center=anchor==null?source.pos:anchor.pos;var list=new List<Unit>();
        foreach(var target in units)
        {
            if(target.dead || target.reserve || (side==1?target.side!=source.side:side==-1 && target.side==source.side))continue;
            if(OriginalCombatGeometry.Contains(geometry,extent,height,source.pos.x,source.pos.y,center.x,center.y,target.pos.x,target.pos.y,source.side==0?1:-1))list.Add(target);
        }
        list.Sort((a,b)=>(a.pos-center).sqrMagnitude.CompareTo((b.pos-center).sqrMagnitude));if(limit>0 && list.Count>limit)list.RemoveRange(limit,list.Count-limit);return list;
    }
    private bool RebornOffline(Unit unit)
    {
        foreach(var buff in actors[unit].buffs.ToArray())foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
        {
            if(command[0]!="reborn" || command.Length<3 || buff.rebirths>=Mathf.Max(1,OriginalNativeCommands141.Int(command,2,1)))continue;
            buff.rebirths++;unit.hp=Mathf.Max(1,OriginalNativeCommands141.Number(command[1],unit.maxHp));
            if(command.Length>3)ScheduleFx(new[]{new OriginalFxLib.Ref{eff=OriginalNativeCommands141.Int(command,3),bone="chest"}},unit,false);
            Floating(unit,"PHỤC SINH",Color.green);CounterTriggers++;UpdateBars(unit);return true;
        }
        return false;
    }
    private void DeathSkillsOffline(Unit unit)
    {
        foreach(var buff in actors[unit].buffs.ToArray())foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes+";"+buff.definition.after))
        {
            if(command[0]!="deathskill" || command.Length<3)continue;
            foreach(var target in AreaOffline(unit,unit,command[1]))
            {ExecuteCommands(unit,target,command[2].Replace('_',','));if(command.Length>3)ScheduleFx(new[]{new OriginalFxLib.Ref{eff=OriginalNativeCommands141.Int(command,3),bone="chest"}},target,false);}
        }
    }
    private void ExpireBuffOffline(Actor actor,BuffState buff)
    {
        if(!actor.buffs.Remove(buff))return;ExecuteCommands(buff.caster,actor.unit,buff.definition.finish);
        foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
            if(command[0]=="buffover" && command.Length>=4)foreach(var target in AreaOffline(actor.unit,actor.unit,command[2]))ExecuteCommands(actor.unit,target,command[3].Replace('_',','));
        RebuildStats(actor);
    }
}
