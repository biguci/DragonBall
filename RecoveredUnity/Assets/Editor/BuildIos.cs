// C# 5+, BuildIos.cs, Unity 6000.6.7f1 Editor on macOS; iOS IL2CPP project export.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;

public static class BuildIos
{
    public static void Perform()
    {
        const string scene_path = "Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity";
        if (Application.platform != RuntimePlatform.OSXEditor)
            throw new BuildFailedException("iOS export requires the macOS Unity Editor");
        if (!BuildPipeline.IsBuildTargetSupported(BuildTargetGroup.iOS, BuildTarget.iOS))
            throw new BuildFailedException("The iOS build module is missing");
        var scene = EditorSceneManager.OpenScene(scene_path, OpenSceneMode.Single);
        foreach (GameObject root in scene.GetRootGameObjects())
            foreach (Transform child in root.GetComponentsInChildren<Transform>(true))
                if (GameObjectUtility.GetMonoBehavioursWithMissingScriptCount(child.gameObject) != 0)
                    throw new BuildFailedException("Unrestored scene script: " + child.name);
        if (Type.GetType("OriginalOnlyNavigation, Assembly-CSharp") == null)
            throw new BuildFailedException("The original startup implementation is missing");
        PlayerSettings.SetScriptingBackend(NamedBuildTarget.iOS, ScriptingImplementation.IL2CPP);
        PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.iOS, "com.biguci.dragonball.offline");
        PlayerSettings.iOS.sdkVersion = iOSSdkVersion.DeviceSDK;
        string output = Environment.GetEnvironmentVariable("IOS_XCODE_OUTPUT");
        if (String.IsNullOrEmpty(output))
            output = Path.GetFullPath("../build/ios");
        BuildReport report = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
            scenes = new[] { scene_path }, locationPathName = output,
            target = BuildTarget.iOS, options = BuildOptions.StrictMode
        });
        if (report.summary.result != BuildResult.Succeeded)
            throw new BuildFailedException("iOS export failed: " + report.summary.result);
    }
}
