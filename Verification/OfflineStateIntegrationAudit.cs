// C#, OfflineStateIntegrationAudit.cs, Unity 6000.6 Editor; executes real Resources, restored State, save isolation and offline session.
using System;
using System.IO;
using UnityEditor;
using UnityEngine;
public static class OfflineStateIntegrationAudit
{
    [Serializable] public sealed class Result
    {
        public string editorVersion;
        public bool success;
        public int checks;
        public int heroes;
        public int stages;
        public int inventoryEntries;
        public string error;
        public bool battleExecuted;
    }
    private static Result result;
    private static void Check(bool ok, string label) { if (!ok) throw new Exception(label); result.checks++; }
    public static Result Verify()
    {
        result = new Result {editorVersion=Application.unityVersion};
        string oldAccount=TTRTSession.Account, oldKey=TTRTSession.SaveKey, oldToken=TTRTSession.Token;
        int oldRev=TTRTSession.Rev; bool oldOnline=TTRTSession.Online;
        const string key="codex_offline_integration_audit_v1";
        bool had=PlayerPrefs.HasKey(key); string backup=PlayerPrefs.GetString(key, "");
        try
        {
            LimitedPartnerChecks.Main(); result.checks += LimitedPartnerChecks.Count;
            var d=OriginalGameData.LoadAll(); result.heroes=d.heroes.Length; result.stages=d.stages.Length;
            Check(d.heroes.Length==86 && d.stages.Length==4069,"actual hero and stage catalogs loaded");
            var raw=JsonUtility.FromJson<OriginalGameData.HeroList>(Resources.Load<TextAsset>("OriginalData/heroes").text);
            foreach(var h in d.heroes) Check(h!=null && h.id!=10952 && !OriginalGameData.Removed10(h.id) && ReferenceEquals(d.HeroById(h.id),h),"hero selection/index contract " + h.id);
            foreach(int id in new[]{10952,90018,90019,90020,90021,90022})
                if(Array.Exists(raw.items,h=>h!=null && h.id==id)) Check(d.HeroById(id)!=null,"hidden direct lookup " + id);
            Check(d.HeroById(-100)==null && d.CardOf(null)==null,"missing lookup semantics");
            Check(d.ChaptersOf(false).Count>0 && d.StagesOf(d.chapters[0].id).Count>0,"chapter and stage links");
            var monster=JsonUtility.FromJson<OriginalGameData.MonsterList>(Resources.Load<TextAsset>("OriginalData/monsters").text).items[0];
            Check(d.MonsterById(monster.id).name==monster.name && d.MonsterById(-123)==null,"lazy monsters");
            Check(OriginalGameData.RoundFrame(-1)==5016 && OriginalGameData.RoundFrame(99)==5129 && OriginalGameData.FrameIcon(5)==5260 && OriginalGameData.BackIcon(5)==5253,"native frame tables/clamping");
            Check(new OriginalCustom92.Ult().chargeTakenMul==1.2f && new OriginalCustom92.Passive().time==12f && new OriginalCustom92.Grant().star==7,"native custom defaults");
            Check(OriginalCustom92.C(new[]{.1f,.2f,.3f,.4f},Color.black).a==1f,"custom RGB alpha");
            TTRTSession.Account="codex-audit"; TTRTSession.SaveKey=key; TTRTSession.Online=false;
            PlayerPrefs.DeleteKey(key); OriginalState.Forget();
            var state=OriginalState.Current; state.EnsureSeed(d); var p=OriginalBuildProfile14.Current;
            Check(!p.testAccount && state.teamLevel==1 && state.team[0]==p.startHero && state.owned.Contains(p.startHero),"release seed actual profile");
            Check(state.gold==p.startGold && state.diamond==p.startDiamond && state.Has(8700)==10,"release currency and items");
            var hero=state.Hero(p.startHero,d); Check(hero.star==d.HeroById(p.startHero).star && hero.runes.Length==15 && hero.crystals.Length==3,"restored hero state");
            result.inventoryEntries=state.inv.Count;
            state.Add(8005,7); state.team[1]=10001; hero.lv=8;
            state.limitedPartner15=new OriginalLimitedPartner15(); state.limitedPartner15.Open(100,new OriginalLimitedPartnerConfig15());
            int notifications=0; Action<string> listener=json=>{Check(json.Contains("limitedPartner15"),"save includes event"); notifications++;};
            TTRTSession.Saved+=listener;
            try {state.Save();} finally {TTRTSession.Saved-=listener;}
            Check(notifications==1 && PlayerPrefs.HasKey(key),"save locally then notification");
            OriginalState.Forget(); var loaded=OriginalState.Current;
            Check(!ReferenceEquals(state,loaded) && loaded.Has(8005)==7 && loaded.team[1]==10001 && loaded.Hero(p.startHero,d).lv==8,"JSON save roundtrip");
            Check(loaded.limitedPartner15.openedAt==100 && loaded.limitedPartner15.endsAt==259300,"nested event roundtrip");
            string saved=PlayerPrefs.GetString(key); state.Add(8005,1); state.Save(); Check(PlayerPrefs.GetString(key)==saved,"detached state cannot overwrite current save");
            string nameKey="ttrt_name_"+TTRTSession.ZoneKey+TTRTSession.Account;
            string iconKey="ttrt_icon_"+TTRTSession.ZoneKey+TTRTSession.Account;
            string frameKey="ttrt_frame_"+TTRTSession.ZoneKey+TTRTSession.Account;
            string idKey="ttrt_id_"+TTRTSession.Account;
            // These names are reserved to this audit and never use the installed game account.
            TTRTSession.SaveName("Audit"); TTRTSession.SaveLook(12,34);
            Check(PlayerPrefs.GetString(nameKey)=="Audit" && PlayerPrefs.GetInt(iconKey)==12 && PlayerPrefs.GetInt(frameKey)==34,"offline appearance keys");
            string playerId=TTRTSession.PlayerId(); Check(playerId.Length==8 && TTRTSession.PlayerId()==playerId,"stable local player ID");
            foreach(string k in new[]{nameKey,iconKey,frameKey,idKey}) PlayerPrefs.DeleteKey(k);
            TTRTSession.Logout(); Check(!TTRTSession.LoggedIn && TTRTSession.Account==null && TTRTSession.Token==null && !TTRTSession.Online,"logout clears session");
            result.success=true;
        }
        catch(Exception e) {result.error=e.ToString();}
        finally
        {
            if(had) PlayerPrefs.SetString(key,backup); else PlayerPrefs.DeleteKey(key);
            PlayerPrefs.Save(); TTRTSession.Account=oldAccount; TTRTSession.SaveKey=oldKey; TTRTSession.Token=oldToken; TTRTSession.Rev=oldRev; TTRTSession.Online=oldOnline; OriginalState.Forget();
        }
        return result;
    }
    public static void Run()
    {
        var r=Verify(); File.WriteAllText(Path.Combine(Directory.GetParent(Application.dataPath).FullName,"offline-state-audit.json"),JsonUtility.ToJson(r,true));
        EditorApplication.Exit(r.success?0:2);
    }
}


