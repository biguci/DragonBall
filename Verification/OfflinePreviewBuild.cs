// C#, OfflinePreviewBuild.cs, Unity 6000.6 Editor/Windows; independent honest preview export, retains full-game gates.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
[InitializeOnLoad]
public static class OfflinePreviewBuild
{
    private const string ScenePath="Assets/Scenes/OfflinePreview.unity";
    private const string Pending="DragonBall.PreviewSmoke.Pending";
    private static int frames;
    private static double started;
    private static bool exiting;
    [Serializable] public sealed class SmokeResult { public bool success; public int checks; public string error; public bool actualPlayMode; }
    [Serializable] public sealed class ExportResult
    {
        public string kind="offline-preview";
        public string version=OfflinePreview.Version;
        public string unity_version;
        public string buildResult;
        public string error;
        public string target="iOS";
        public string orientation="landscape-left-and-right";
        public string scene=ScenePath;
        public bool all_gameplay_bodies_reviewed=false;
        public int integrationChecks;
        public int playModeChecks;
        public int heroes;
        public int stages;
        public int contentChecks;
        public int heroBattleFixtures;
        public int effectKinds;
        public int advancedBattleChecks;
        public int inventoryChecks;
        public int items;
        public int errors;
        public double seconds;
        public string[] features={"local-save-load","original-hero-cards","formation","inventory-889-records","weighted-summon-offline-fixture","playable-offline-campaign","rigged-spine-animation","six-effect-node-families","original-price-gold-shop-32","equipment-and-consumables","appearance-viewer","buff-counters-shields-rebirth","native-clone-skills-lifetime","timed-custom92-ultimate-spotlight","bone-tracking-projectiles","candy-piece-grade-card-rewards","rune-crystal-sockets-and-rune-exp","temporary-buu-morph"};
        public string[] incomplete={"OriginalOnlyNavigation full UI","remaining specialized skill/buff commands and full native battle parity","native particle cfg152 parity","missing APK effect textures/definitions","remaining material crafting, progression operations and shop tabs","15 index-only item records lack full definitions","additional native victory-star grading","physical iPhone gameplay validation"};
    }
    static OfflinePreviewBuild()
    {
        if(SessionState.GetBool(Pending,false))
        {
            started=EditorApplication.timeSinceStartup;
            EditorApplication.update+=Tick;
        }
    }
    private static string Root {get {return Directory.GetParent(Application.dataPath).FullName;}}
    private static void MakeScene()
    {
        var s=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var camera=new GameObject("Preview Camera",typeof(Camera)).GetComponent<Camera>();
        camera.clearFlags=CameraClearFlags.SolidColor;camera.backgroundColor=new Color(.075f,.10f,.16f);
        new GameObject("Offline Preview",typeof(OfflinePreview));
        Directory.CreateDirectory(Path.Combine(Application.dataPath,"Scenes"));
        if(!EditorSceneManager.SaveScene(s,ScenePath)) throw new IOException("Cannot save preview scene");
    }
    public static void Smoke()
    {
        MakeScene();SessionState.SetBool(Pending,true);SessionState.SetString(Pending+"Error","");
        started=EditorApplication.timeSinceStartup; EditorApplication.update-=Tick;EditorApplication.update+=Tick;
        EditorApplication.isPlaying=true;
    }
    private static void Require(bool v,string m) {if(!v) throw new Exception(m);}
    private static Button FindButton(string name)
    {
        foreach(var b in UnityEngine.Object.FindObjectsByType<Button>(FindObjectsSortMode.None)) if(b.name==name) return b;
        throw new Exception("UI button absent: "+name);
    }
    private static void Tick()
    {
        if(!SessionState.GetBool(Pending,false)) {EditorApplication.update-=Tick;return;}
        if(exiting)
        {
            if(!EditorApplication.isPlaying && !EditorApplication.isPlayingOrWillChangePlaymode)
            {
                SessionState.SetBool(Pending,false);EditorApplication.update-=Tick;
                var r=JsonUtility.FromJson<SmokeResult>(SessionState.GetString(Pending+"Result","{}"));
                File.WriteAllText(Path.Combine(Root,"offline-preview-smoke.json"),JsonUtility.ToJson(r,true));
                EditorApplication.Exit(r.success?0:3);
            }
            return;
        }
        var result=new SmokeResult {actualPlayMode=EditorApplication.isPlaying};
        try
        {
            if(EditorApplication.timeSinceStartup-started>90) throw new TimeoutException("Preview play-mode startup timed out");
            if(!EditorApplication.isPlaying || EditorApplication.isCompiling || EditorApplication.isUpdating) return;
            var preview=UnityEngine.Object.FindFirstObjectByType<OfflinePreview>();
            if(!preview || !preview.Ready) {if(preview && !string.IsNullOrEmpty(preview.Failure)) throw new Exception(preview.Failure);return;}
            if(++frames<45) return;
            Require(preview.HeroCount==86 && preview.StageCount==4069,"actual catalogs in runtime preview");result.checks++;
            Canvas.ForceUpdateCanvases();
            float tabHeight=((RectTransform)FindButton("Đội hình").transform.parent).rect.height;
            Require(tabHeight>=48 && tabHeight<=56,"tab rows retain their intended height");result.checks++;
            Require(UnityEngine.Object.FindObjectsByType<Button>(FindObjectsSortMode.None).Length>=30,"hero grid buttons created");result.checks++;
            Require(UnityEngine.Object.FindObjectsByType<RawImage>(FindObjectsSortMode.None).Length>10,"original cards loaded into grid");result.checks++;
            FindButton("Kho").onClick.Invoke();Canvas.ForceUpdateCanvases();result.checks++;
            FindButton("Đổi hồ sơ: gốc ↔ mẫu thử sự kiện Lv10").onClick.Invoke();
            Require(OriginalState.Current.teamLevel>=10,"isolated event fixture selectable");result.checks++;
            FindButton("Triệu hồi").onClick.Invoke();
            int oldCalls=OriginalState.Current.limitedPartner15.calls;
            Require(preview.Draw(1) && OriginalState.Current.limitedPartner15.calls==oldCalls+1,"summon callback commits actual State");result.checks++;
            FindButton("Lưu / đọc lại").onClick.Invoke();
            Require(OriginalState.Current.limitedPartner15.calls==oldCalls+1,"UI reload retains event progress");result.checks++;
            FindButton("Màn chơi").onClick.Invoke();FindButton("Trang sau").onClick.Invoke();result.checks++;
            Require(UnityEngine.Object.FindFirstObjectByType<ScrollRect>()!=null && UnityEngine.Object.FindFirstObjectByType<UnityEngine.EventSystems.EventSystem>()!=null,"touch scroll and event system");result.checks++;
            FindButton("Shop").onClick.Invoke();Require(UnityEngine.Object.FindObjectsByType<RawImage>(FindObjectsSortMode.None).Length>0,"shop item icons");result.checks++;
            FindButton("Màn chơi").onClick.Invoke();Require(preview.EnterStage(2000),"UI campaign entry");result.checks++;
            var battle=preview.ActiveBattle;Require(battle && battle.phase==OriginalBattle.Phase.Fighting,"real battle component");result.checks++;
            for(int i=0;i<9000 && !battle.AcceptsResult && battle.phase!=OriginalBattle.Phase.Invalid;i++)battle.AdvanceOffline(1f/30f);
            Require(battle.AcceptsResult && battle.Won && battle.DamageEvents>0,"Play Mode fight and win");result.checks++;
            Require(OriginalState.Current.StarOf(2000)>0,"win saved to State");result.checks++;
            preview.CloseOverlay();Require(preview.ActiveBattle==null && UnityEngine.Object.FindObjectsByType<ScrollRect>(FindObjectsSortMode.None).Length>0,"return to menu");result.checks++;
            result.success=true;
        }
        catch(Exception e) {result.error=e.ToString();}
        SessionState.SetString(Pending+"Result",JsonUtility.ToJson(result)); exiting=true;EditorApplication.isPlaying=false;
    }
    public static void Export()
    {
        var r=new ExportResult {unity_version=Application.unityVersion};
        try
        {
            var smoke=JsonUtility.FromJson<SmokeResult>(File.ReadAllText(Path.Combine(Root,"offline-preview-smoke.json")));
            if(!smoke.success || !smoke.actualPlayMode || smoke.checks<16) throw new BuildFailedException("Actual preview Play Mode battle checks have not passed");
            var content=JsonUtility.FromJson<OfflineContentAudit.Result>(File.ReadAllText(Path.Combine(Root,"offline-content-audit.json")));
            if(!content.success || content.checks<198 || content.heroes!=86 || content.battles<87 || content.effectKinds!=6 || content.items!=889)throw new BuildFailedException("Real Resources combat/content audit has not passed");
            var advanced=JsonUtility.FromJson<AdvancedBattleAudit.Result>(File.ReadAllText(Path.Combine(Root,"advanced-battle-audit.json")));
            var inventory=JsonUtility.FromJson<InventoryRulesAudit.Result>(File.ReadAllText(Path.Combine(Root,"inventory-rules-audit.json")));
            if(!advanced.success || advanced.checks<31 || !inventory.success || inventory.checks<16 || inventory.items!=889)throw new BuildFailedException("Advanced combat/inventory audit has not passed");
            r.advancedBattleChecks=advanced.checks;r.inventoryChecks=inventory.checks;r.items=inventory.items;
            r.contentChecks=content.checks;r.heroBattleFixtures=content.heroes;r.effectKinds=content.effectKinds;
            var verified=OfflineStateIntegrationAudit.Verify();
            r.integrationChecks=verified.checks;r.playModeChecks=smoke.checks;r.heroes=verified.heroes;r.stages=verified.stages;
            if(!verified.success) throw new BuildFailedException(verified.error);
            if(!BuildPipeline.IsBuildTargetSupported(BuildTargetGroup.iOS,BuildTarget.iOS)) throw new BuildFailedException("iOS build module missing");
            MakeScene();
            PlayerSettings.companyName="biguci";PlayerSettings.productName="DragonBall Offline Preview";
            PlayerSettings.bundleVersion="0.3";PlayerSettings.iOS.buildNumber="3";
            PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.iOS,"com.biguci.dragonball.preview");
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.iOS,ScriptingImplementation.IL2CPP);
            PlayerSettings.SetManagedStrippingLevel(NamedBuildTarget.iOS,ManagedStrippingLevel.Low);
            PlayerSettings.iOS.sdkVersion=iOSSdkVersion.DeviceSDK;PlayerSettings.iOS.targetOSVersionString="15.0";
            PlayerSettings.iOS.appleEnableAutomaticSigning=false;
            PlayerSettings.defaultInterfaceOrientation=UIOrientation.AutoRotation;
            PlayerSettings.allowedAutorotateToLandscapeLeft=true;PlayerSettings.allowedAutorotateToLandscapeRight=true;
            PlayerSettings.allowedAutorotateToPortraitUpsideDown=false;PlayerSettings.allowedAutorotateToPortrait=false;
            var report=BuildPipeline.BuildPlayer(new BuildPlayerOptions {scenes=new[]{ScenePath},locationPathName=Path.Combine(Root,"OfflinePreviewXcode"),target=BuildTarget.iOS,options=BuildOptions.CompressWithLz4HC});
            r.buildResult=report.summary.result.ToString();r.errors=(int)report.summary.totalErrors;r.seconds=report.summary.totalTime.TotalSeconds;
        }
        catch(Exception e) {r.error=e.ToString();}
        File.WriteAllText(Path.Combine(Root,"offline-preview-export.json"),JsonUtility.ToJson(r,true));
        EditorApplication.Exit(r.buildResult=="Succeeded" && string.IsNullOrEmpty(r.error)?0:4);
    }
}
