// C#, InventoryRulesAudit.cs, Unity 6000.6 Editor; actual candy/piece/grade/rune/crystal data and loss-free rejection boundaries.
using System;
using System.IO;
using UnityEditor;
using UnityEngine;
public static class InventoryRulesAudit
{
    [Serializable] public sealed class Result {public bool success;public int checks,items;public string error;}
    private static void Check(Result r,bool value,string name){if(!value)throw new Exception(name);r.checks++;}
    public static void Run()
    {
        var r=new Result();string old=TTRTSession.SaveKey,key="item_rules_"+Guid.NewGuid().ToString("N");
        try
        {
            TTRTSession.SaveKey=key;OriginalState.Forget();var data=OriginalGameData.LoadAll();var state=OriginalState.Current;state.EnsureSeed(data);var bag=new OfflineInventory(data,state);r.items=bag.Items.Count;Check(r,r.items==889,"Index-only records retained");string message;
            state.Add(8013,49);int owned=state.owned.Count;Check(r,!bag.Use(8013,10953,out message) && state.Has(8013)==49 && state.owned.Count==owned,"Incomplete recipe retains all shards");
            state.Add(8013,1);Check(r,bag.Use(8013,10953,out message) && state.Has(8013)==0 && state.owned.Contains(10030),"50 real Android18 shards create exact hero");
            state.Add(8015,1);owned=state.owned.Count;Check(r,bag.Use(8015,10953,out message) && state.owned.Count==owned+1 && state.owned[state.owned.Count-1]==10030,"Extracted candy ID mapping and duplicate copy");
            state.Add(8291,1);int xp=state.vipExp;Check(r,bag.Use(8291,10953,out message) && state.vipExp==xp+10,"VIP EXP consumable");
            state.Add(8046,1);int n=state.Has(8041)+state.Has(8042)+state.Has(8043);Check(r,bag.Use(8046,10953,out message) && state.Has(8041)+state.Has(8042)+state.Has(8043)==n+1,"Native three-item capsule pool");
            state.Add(8004,2);long gold=state.gold;xp=state.StarExp(10953);Check(r,bag.Use(8004,10953,out message) && state.gold==gold-10000 && state.StarExp(10953)==xp+20,"Native card EXP and gold price");
            state.gold=0;n=state.Has(8004);xp=state.StarExp(10953);Check(r,!bag.Use(8004,10953,out message) && state.Has(8004)==n && state.StarExp(10953)==xp,"Card cannot mutate progression without gold");state.gold=gold;
            var rune=Array.Find(data.runes,i=>i.cat2==203 && i.part==1);state.Add(rune.id,1);
            Check(r,!bag.EquipSocket(rune.id,10953,4,out message),"Rune cannot enter incompatible group");Check(r,bag.EquipSocket(rune.id,10953,0,out message) && state.Worn(rune.id)==1,"Native first rune group");
            var essence=Array.Find(data.runes,i=>i.id==9049);state.Add(essence.id,2);Check(r,bag.EquipSocket(essence.id,10953,12,out message),"Essence in slot13");Check(r,!bag.EquipSocket(essence.id,10953,13,out message),"Duplicate essence type rejected");
            state.Add(9043,1);Check(r,bag.FeedRune(9043,10953,12,out message) && state.runeLv15.Exists(v=>v.key==1095312 && v.exp>0),"Feed uses real table and native save key");
            state.runeLv15.Find(v=>v.key==1095312).lv=3;Check(r,Math.Abs(OfflineInventory.RuneMultiplier(state,10953,12)-1.1f)<.0001f,"Native five-percent essence growth");
            var crystal=data.crystals[0];state.Add(crystal.id,2);Check(r,bag.EquipSocket(crystal.id,10953,0,out message) && !bag.EquipSocket(crystal.id,10953,1,out message),"Crystal socket and duplicate protection");
            state.Save();OriginalState.Forget();var loaded=OriginalState.Current;Check(r,loaded.Hero(10953,data).runes[12]==9049 && loaded.runeLv15.Exists(v=>v.key==1095312 && v.lv==3),"Socket and growth survive reload");r.success=true;
        }
        catch(Exception e){r.error=e.ToString();}
        finally{PlayerPrefs.DeleteKey(key);OriginalState.Forget();TTRTSession.SaveKey=old;}
        File.WriteAllText(Path.Combine(Directory.GetParent(Application.dataPath).FullName,"inventory-rules-audit.json"),JsonUtility.ToJson(r,true));EditorApplication.Exit(r.success?0:2);
    }
}
