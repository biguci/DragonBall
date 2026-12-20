// C#, RecoveredProjectAudit.cs, Unity 6000.6.7f1 Editor; inspect the actual restored scene and Resources without substituting gameplay.
using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

public static class RecoveredProjectAudit
{
    [Serializable]
    private sealed class Result
    {
        public string editorVersion;
        public bool scriptCompilationSucceeded;
        public int requestedResources;
        public int loadedResources;
        public string[] missingResources;
        public string[] spritesWithoutTextures;
        public string[] missingSceneScripts;
        public string[] errors;
        public bool gameplayExecuted;
        public bool offlineResourceProviderVerified;
        public bool buildProfileVerified;
    }

    public static void Run()
    {
        var root = Directory.GetParent(Application.dataPath).FullName;
        var errors = new List<string>();
        var missing = new List<string>();
        var invalidSprites = new List<string>();
        var missingScripts = new List<string>();
        Application.logMessageReceived += (message, stack, type) => {
            if ((type == LogType.Error || type == LogType.Exception || type == LogType.Assert) && errors.Count < 100)
                errors.Add(message);
        };
        var result = new Result { editorVersion = Application.unityVersion, scriptCompilationSucceeded = true, gameplayExecuted = false };
        try
        {
            int callbacks = 0;
            TTRTRes.Ready = false;
            var initialization = TTRTRes.Run(null, () => callbacks++);
            if (initialization.MoveNext() || !TTRTRes.Ready || callbacks != 1 || TTRTRes.NeedPatch)
                throw new InvalidOperationException("Offline resource initialization contract failed");
            if (TTRTRes.Load<TextAsset>("OriginalData/heroes") != Resources.Load<TextAsset>("OriginalData/heroes"))
                throw new InvalidOperationException("Offline resource provider returned a different asset");
            result.offlineResourceProviderVerified = true;
            var defaults = new OriginalBuildProfile14.Settings();
            if (!defaults.testAccount || !defaults.unlockElite || defaults.testVip != 16
                || defaults.startGold != 20000 || defaults.startDiamond != 0 || defaults.startHero != 10002)
                throw new InvalidOperationException("Build profile constructor does not match native defaults");
            var expected = JsonUtility.FromJson<OriginalBuildProfile14.Settings>(Resources.Load<TextAsset>("OriginalData/build_profile").text);
            var profile = OriginalBuildProfile14.Current;
            if (profile != OriginalBuildProfile14.Current || profile.testAccount != expected.testAccount
                || profile.unlockElite != (expected.testAccount && expected.unlockElite) || profile.testVip != expected.testVip
                || profile.startGold != expected.startGold || profile.startDiamond != expected.startDiamond || profile.startHero != expected.startHero)
                throw new InvalidOperationException("Cached build profile differs from installed JSON");
            result.buildProfileVerified = true;
            var scene = EditorSceneManager.OpenScene("Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity", OpenSceneMode.Single);
            foreach (var item in scene.GetRootGameObjects())
                foreach (var child in item.GetComponentsInChildren<Transform>(true))
                    if (GameObjectUtility.GetMonoBehavioursWithMissingScriptCount(child.gameObject) != 0)
                        missingScripts.Add(child.name);
            var paths = File.ReadAllLines(Path.Combine(root, "resource-paths.txt"));
            result.requestedResources = paths.Length;
            foreach (var path in paths)
            {
                var resource = TTRTRes.Load<UnityEngine.Object>(path);
                if (resource == null) missing.Add(path);
                else
                {
                    result.loadedResources++;
                    var sprite = resource as Sprite;
                    if (sprite != null && sprite.texture == null) invalidSprites.Add(path);
                }
                if ((result.loadedResources + missing.Count) % 64 == 0)
                    EditorUtility.UnloadUnusedAssetsImmediate();
            }
        }
        catch (Exception ex) { errors.Add(ex.ToString()); }
        result.errors = errors.ToArray();
        result.missingResources = missing.ToArray();
        result.spritesWithoutTextures = invalidSprites.ToArray();
        result.missingSceneScripts = missingScripts.ToArray();
        File.WriteAllText(Path.Combine(root, "project-audit.json"), JsonUtility.ToJson(result, true));
        EditorApplication.Exit(errors.Count == 0 && missing.Count == 0 && invalidSprites.Count == 0 && missingScripts.Count == 0 ? 0 : 2);
    }
}
