// C#, AdvancedBattleAudit.cs, Unity 6000.6 Editor; real-data trigger/counter refresh and clone lifetime fixtures, isolated from playable profiles.
using System;
using System.IO;
using System.Reflection;
using System.Collections;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
public static class AdvancedBattleAudit
{
    [Serializable] public sealed class Result {public bool success;public int checks,clones,counters;public string error;}
    private static void Check(Result r,bool value,string name){if(!value)throw new Exception(name);r.checks++;}
    private static object Call(OriginalBattle b,string name,params object[] args){return typeof(OriginalBattle).GetMethod(name,BindingFlags.NonPublic|BindingFlags.Instance).Invoke(b,args);}
    private static object Actor(OriginalBattle b,OriginalBattle.Unit unit){return ((IDictionary)typeof(OriginalBattle).GetField("actors",BindingFlags.NonPublic|BindingFlags.Instance).GetValue(b))[unit];}
    private static IList Buffs(OriginalBattle b,OriginalBattle.Unit unit)
    {var actors=(IDictionary)typeof(OriginalBattle).GetField("actors",BindingFlags.NonPublic|BindingFlags.Instance).GetValue(b);var actor=actors[unit];return (IList)actor.GetType().GetField("buffs").GetValue(actor);}
    private static bool Has(OriginalBattle b,OriginalBattle.Unit u,int id)
    {foreach(var buff in Buffs(b,u)){var d=(OriginalCombatData.Buff)buff.GetType().GetField("definition").GetValue(buff);if(d.id==id)return true;}return false;}
    public static void Run()
    {
        var r=new Result();string old=TTRTSession.SaveKey,key="advanced_battle_"+Guid.NewGuid().ToString("N");
        try
        {
            EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);TTRTSession.SaveKey=key;OriginalState.Forget();var data=OriginalGameData.LoadAll();var state=OriginalState.Current;state.EnsureSeed(data);
            var canvas=new GameObject("Canvas",typeof(Canvas));var go=new GameObject("Battle",typeof(RectTransform),typeof(OriginalBattle));go.transform.SetParent(canvas.transform,false);
            var b=go.GetComponent<OriginalBattle>();b.data=data;b.stage=data.StageById(2000);b.Begin(state.team);Check(r,b.phase==OriginalBattle.Phase.Fighting,"Begin");var player=b.Units[0];var foe=b.Units[1];
            Call(b,"AddBuffOffline",player,player,104201);Call(b,"AddBuffOffline",player,player,104201);Check(r,Buffs(b,player).Count==1,"Native canAdd=2 refreshes; does not stack");
            Call(b,"OnAttackOffline",player,2);Check(r,!Has(b,player,104301),"Normal-only counter excludes skills");Call(b,"OnAttackOffline",player,1);Check(r,Has(b,player,104301),"Normal attack threshold applies native buff");
            Buffs(b,player).Clear();Call(b,"AddBuffOffline",player,player,103101);Call(b,"OnDamageCountOffline",player);Check(r,Has(b,player,103201),"Damage counter before HP loss");
            Buffs(b,player).Clear();Call(b,"AddBuffOffline",player,player,114501);player.hp=player.maxHp*.5f;float hp=player.hp;
            for(int i=0;i<4;i++)Call(b,"AfterHitOffline",foe,player,1f);Check(r,player.hp==hp,"Heal waits for five received hits");Call(b,"AfterHitOffline",foe,player,1f);Check(r,Mathf.Abs(player.hp-hp-player.maxHp*.1f)<.1f,"Five-hit heal uses max HP percentage");
            Buffs(b,player).Clear();Call(b,"AddBuffOffline",player,player,121401);player.hp=player.maxHp*.5f;hp=player.hp;Call(b,"TickBuffs",Actor(b,player),1f);
            Check(r,Mathf.Abs(player.hp-hp-player.maxHp*.2f)<.1f && !Has(b,player,121401),"Final periodic heal executes at exact expiry");
            Call(b,"AddBuffOffline",player,player,127201);hp=player.hp;float pool=player.maxHp*.1f;
            Check(r,b.DamageOffline(foe,player,pool*.4f)==0 && player.hp==hp,"Shield absorbs first partial hit");
            float passed=b.DamageOffline(foe,player,pool*.8f);Check(r,Mathf.Abs(passed-pool*.2f)<.1f && !Has(b,player,127201),"Shield pool persists across hits and expires at zero");
            Call(b,"AddBuffOffline",player,player,102301);Check(r,Math.Abs((float)Call(b,"DamageMultiplierOffline",foe,player)-.8f)<.0001f,"Native incoming twenty-percent damage reduction");
            Buffs(b,player).Clear();Call(b,"AddBuffOffline",player,player,101801);b.DamageOffline(foe,player,player.maxHp*2);
            Check(r,!player.dead && Math.Abs(player.hp-player.maxHp*.5f)<.1f,"Native one-use fifty-percent resurrection");Check(r,!(bool)Call(b,"RebornOffline",player),"Resurrection cap is preserved");Buffs(b,player).Clear();
            foe.maxHp=foe.hp=1000000000;Actor(b,foe).GetType().GetField("baseHp").SetValue(Actor(b,foe),foe.maxHp);player.target=foe;player.mp=player.maxMp;
            Call(b,"CastOffline",Actor(b,player),2);Check(r,player.charging && player.actDur==2,"Actual Custom92 charge and duration");
            float clock=b.RemainingTime;hp=foe.hp;b.AdvanceOffline(.5f);Check(r,b.RemainingTime==clock && foe.hp==hp && b.CustomUltimateHits==0,"Spotlight pauses clock and does not hit before native timing");
            b.AdvanceOffline(1.1f);Check(r,b.CustomUltimateHits==3 && !player.charging,"All three timed Custom92 hits and charge release");
            b.AdvanceOffline(.5f);Check(r,!player.acting,"Custom ultimate exits at configured end");
            string original=player.g.skeleton;Call(b,"AddBuffOffline",foe,player,129401);Check(r,player.g.skeleton=="1032" && player.g.VertexCount>0,"Native Buu changerender uses actual transformed skeleton");
            Call(b,"TickBuffs",Actor(b,player),2f);Check(r,player.g.skeleton==original,"Expired morph restores original skeleton");
            player.target=foe;player.ranged=true;var actor=Actor(b,player);var hits=(IList)actor.GetType().GetField("hits").GetValue(actor);hits.Clear();hits.Add(.01f);
            Call(b,"ScheduleProjectiles",actor,OriginalFxLib.SkiById(10006));Check(r,(float)hits[0]>.3f,"Ranged hit waits for original bullet delay plus travel");
            Call(b,"AdvanceProjectiles",.2f);Check(r,b.ProjectileSpawns==0,"Bullet cannot spawn before delay");
            for(int i=0;i<120;i++)Call(b,"AdvanceProjectiles",1f/30);Check(r,b.ProjectileSpawns==1 && b.ProjectileArrivals==1,"Original projectile effect launches and reaches target bone");
            Buffs(b,player).Clear();Buffs(b,foe).Clear();Call(b,"AddBuffOffline",player,player,166501);hp=foe.hp;Call(b,"DeathSkillsOffline",player);
            Check(r,Math.Abs(foe.hp-(hp-foe.maxHp*.15f))<100,"Deathskill reads attributes and damages enemy team by fifteen percent maxHP");
            Buffs(b,player).Clear();Call(b,"AddBuffOffline",player,player,109201);Call(b,"TickBuffs",Actor(b,player),1f);
            OriginalBattle.Unit closest=null;foreach(var enemy in b.Units)if(enemy.side!=player.side && !enemy.dead && (closest==null || (enemy.pos-player.pos).sqrMagnitude<(closest.pos-player.pos).sqrMagnitude))closest=enemy;
            Check(r,closest!=null && Has(b,closest,109401) && !Has(b,player,109401),"Buffactor applies actual enemy/friendly IDs to the nearest eligible area target");Buffs(b,player).Clear();foreach(var unit in b.Units)Buffs(b,unit).Clear();
            int before=b.Units.Count;Call(b,"CloneOffline",player,new[]{"actorclone","-1","90023","1","-1","-1","-1","129001","129501","0.2"});
            Check(r,b.Units.Count==before+1,"Real clone created");var clone=b.Units[b.Units.Count-1];Check(r,clone.mon.id==90023 && clone.side==player.side && clone.g.VertexCount>0,"Clone definition/side/rig");
            Check(r,((OriginalCombatData.Skill)Call(b,"SkillOffline",clone,1)).id==129001,"Clone resolves its actual canonical attack skill");
            Check(r,Mathf.Abs(clone.maxHp-player.maxHp*.7f)<.1f && Mathf.Abs(clone.atk-player.atk*.7f)<.1f,"Native seventy-percent inheritance");
            Check(r,clone.pos==player.pos+new Vector2(-45,35),"Native fallback spawn offset");b.AdvanceOffline(.25f);Check(r,clone.dead,"Clone expires on its actual lifetime");
            int n=b.CloneSpawns;for(int i=0;i<60;i++)Call(b,"CloneOffline",player,new[]{"actorclone","-1","90023"});Check(r,b.Units.Count==40 && b.CloneSpawns>n,"Native total-unit cap40");
            r.clones=b.CloneSpawns;r.counters=b.CounterTriggers;r.success=true;
        }
        catch(Exception e){r.error=e.ToString();}
        finally{PlayerPrefs.DeleteKey(key);OriginalState.Forget();TTRTSession.SaveKey=old;}
        File.WriteAllText(Path.Combine(Directory.GetParent(Application.dataPath).FullName,"advanced-battle-audit.json"),JsonUtility.ToJson(r,true));EditorApplication.Exit(r.success?0:2);
    }
}
