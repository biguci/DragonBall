// C#, OfflineContentAudit.cs, Unity 6000.6 Editor; transaction boundaries, all hero campaign/ultimate fixtures and six effect families.
using System;
using System.IO;
using System.Collections.Generic;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
public static class OfflineContentAudit
{
    [Serializable] public sealed class Result {public bool success;public int checks,heroes,battles,effectKinds,items;public string[] missingTextures,unsupportedCommands;public string error;}
    private static void Check(Result result,bool value,string message){if(!value)throw new Exception(message);result.checks++;}
    public static void Run()
    {
        var result=new Result();string root=Directory.GetParent(Application.dataPath).FullName;string old=TTRTSession.SaveKey,key="db_content_audit_"+Guid.NewGuid().ToString("N");
        try
        {
            EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);TTRTSession.SaveKey=key;OriginalState.Forget();UnityEngine.Random.InitState(19124);
            var data=OriginalGameData.LoadAll();var state=OriginalState.Current;state.EnsureSeed(data);var inventory=new OfflineInventory(data,state);var shop=new OfflineGoldShop(data,state);result.items=inventory.Items.Count;
            Check(result,result.items==889,"All four item tables plus index-only records");string error;var now=new DateTime(2026,12,20,8,59,59);long gold=state.gold;int count=state.Has(8712);
            Check(result,shop.Buy(8712,1,now,out error),"Buy stamina item: "+error);Check(result,state.gold==gold-20000 && state.Has(8712)==count+1,"Real price and inventory");
            gold=state.gold;Check(result,!shop.Buy(8712,1,now,out error) && state.gold==gold,"Limit rejects duplicate debit");
            Check(result,!shop.Buy(8700,-1,now,out error) && state.gold==gold,"Negative quantity rejected");Check(result,!shop.Buy(8702,1,now,out error),"Level gate");
            Check(result,shop.Buy(8712,1,now.AddSeconds(1),out error),"9h original refresh period");
            gold=state.gold;state.gold=0;Check(result,!shop.Buy(8700,1,now,out error) && state.gold==0,"Insufficient currency");state.gold=gold;
            int stamina=state.stamina;Check(result,inventory.Use(8712,10953,out error) && state.stamina==stamina+10,"Consume stamina potion");
            state.Add(8793,1);int energy=state.adventureEnergy;Check(result,inventory.Use(8793,10953,out error) && state.adventureEnergy==energy+5,"Consume adventure energy potion");
            state.Add(8004,1);count=state.Has(8004);Check(result,inventory.Use(8004,10953,out error) && state.Has(8004)==count-1 && state.StarExp(10953)==20,"Grade material applies its real EXP");
            state.Add(7700,1);Check(result,inventory.Equip(7700,10953,out error) && state.Worn(7700)==1,"Equip real slot");Check(result,inventory.Equip(7700,10953,out error) && state.Free(7700)==1,"Unequip returns availability");
            state.teamLevel=10;state.Hero(10953,data).lv=1;state.Add(8700,1);Check(result,inventory.Use(8700,10953,out error) && state.Hero(10953,data).lv>1,"Potion uses real level EXP table");
            var canvas=new GameObject("Canvas",typeof(Canvas),typeof(CanvasScaler)).GetComponent<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceOverlay;
            var go=MakeBattle(canvas.transform);var battle=go.GetComponent<OriginalBattle>();var campaign=new OfflineCampaign(data,state);var stage=data.StageById(2000);
            stamina=state.stamina;gold=state.gold;int xp=state.teamExp;Check(result,campaign.Enter(stage,battle,out error),"Campaign entry: "+error);Check(result,state.stamina==stamina-6,"Stamina debit");
            while(!battle.AcceptsResult && battle.Elapsed<150)battle.AdvanceOffline(1f/30f);
            Check(result,battle.AcceptsResult && battle.Won,"Campaign seed clear");Check(result,campaign.Settle(battle) && state.gold==gold+600 && state.StarOf(2000)>=1,"Actual clear rewards");
            gold=state.gold;Check(result,!campaign.Settle(battle) && state.gold==gold,"No duplicate settlement reward");UnityEngine.Object.DestroyImmediate(go);result.battles++;
            var kinds=new HashSet<int>();
            foreach(int id in new[]{100,1000,1005,10051,40214})
            {
                var definition=OfflineEffectPlayer.Definition(id);Check(result,definition!=null,"Effect definition "+id);foreach(var node in definition.nodes)kinds.Add(node.kind);
                var effect=OfflineEffectPlayer.Play(canvas.transform,id,Vector2.zero);effect.simulationDriven=true;effect.destroyWhenComplete=false;
                for(int i=0;i<30;i++)effect.Advance(.016f);UnityEngine.Object.DestroyImmediate(effect.gameObject);
            }
            result.effectKinds=kinds.Count;Check(result,kinds.Count==6,"All six effect node kinds executed");
            var unsupported=new HashSet<string>();state.teamLevel=60;
            foreach(var hero in data.heroes)
            {
                if(!state.owned.Contains(hero.id))state.owned.Add(hero.id);state.Hero(hero.id,data).lv=60;
                go=MakeBattle(canvas.transform);battle=go.GetComponent<OriginalBattle>();battle.data=data;battle.stage=stage;battle.Begin(new[]{hero.id});
                Check(result,battle.phase==OriginalBattle.Phase.Fighting,"Hero begin "+hero.id+": "+battle.failure);
                foreach(var unit in battle.Units)if(unit.side==0)unit.mp=unit.maxMp;
                for(int i=0;i<4500 && !battle.AcceptsResult && battle.phase!=OriginalBattle.Phase.Invalid;i++)battle.AdvanceOffline(1f/30f);
                Check(result,battle.AcceptsResult && battle.DamageEvents>0,"Hero settlement "+hero.id+": "+battle.phase+" / "+battle.failure);
                foreach(var command in battle.UnsupportedCommands)unsupported.Add(command);result.heroes++;result.battles++;UnityEngine.Object.DestroyImmediate(go);
            }
            result.unsupportedCommands=new List<string>(unsupported).ToArray();result.missingTextures=new List<string>(OfflineEffectPlayer.MissingTextures).ToArray();
            state.Save();OriginalState.Forget();Check(result,OriginalState.Current.gold==state.gold && OriginalState.Current.StarOf(2000)==state.StarOf(2000),"Save reload retains rewards");result.success=true;
        }
        catch(Exception e){result.error=e.ToString();}
        finally{PlayerPrefs.DeleteKey(key);OriginalState.Forget();TTRTSession.SaveKey=old;}
        File.WriteAllText(Path.Combine(root,"offline-content-audit.json"),JsonUtility.ToJson(result,true));EditorApplication.Exit(result.success?0:2);
    }
    private static GameObject MakeBattle(Transform parent)
    {
        var go=new GameObject("Battle",typeof(RectTransform),typeof(OriginalBattle));go.transform.SetParent(parent,false);var r=(RectTransform)go.transform;r.anchorMin=Vector2.zero;r.anchorMax=Vector2.one;r.offsetMin=r.offsetMax=Vector2.zero;return go;
    }
}
