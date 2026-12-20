// C#, IosExportCapabilityProbe.cs, Unity 6000.6.7f1 Editor; isolated platform capability check, not the recovered game.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;

public static class IosExportCapabilityProbe
{
    [Serializable]
    private sealed class Result
    {
        public string editorVersion;
        public string host;
        public bool iosModuleSupported;
        public string buildResult;
        public string exception;
        public bool xcodeProjectExists;
        public int errors;
        public double buildSeconds;
    }

    public static void Run()
    {
        var project = Directory.GetParent(Application.dataPath).FullName;
        var reportPath = Path.Combine(project, "capability-result.json");
        var output = Path.Combine(project, "XcodeCapabilityOnly");
        var result = new Result {
            editorVersion = Application.unityVersion,
            host = Application.platform.ToString(),
            iosModuleSupported = BuildPipeline.IsBuildTargetSupported(BuildTargetGroup.iOS, BuildTarget.iOS)
        };
        try
        {
            if (!result.iosModuleSupported)
                throw new InvalidOperationException("Installed Editor does not expose iOS build support");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            new GameObject("CapabilityProbeCamera", typeof(Camera));
            if (!EditorSceneManager.SaveScene(scene, "Assets/CapabilityOnly.unity"))
                throw new IOException("Could not save the isolated capability scene");
            PlayerSettings.companyName = "LocalCapabilityCheck";
            PlayerSettings.productName = "IosExportCapabilityOnly";
            PlayerSettings.SetApplicationIdentifier(UnityEditor.Build.NamedBuildTarget.iOS, "local.capability.unityios");
            PlayerSettings.iOS.sdkVersion = iOSSdkVersion.DeviceSDK;
            PlayerSettings.iOS.appleEnableAutomaticSigning = false;
            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
                scenes = new [] { "Assets/CapabilityOnly.unity" },
                locationPathName = output,
                target = BuildTarget.iOS,
                options = BuildOptions.None
            });
            result.buildResult = report.summary.result.ToString();
            result.errors = (int)report.summary.totalErrors;
            result.buildSeconds = report.summary.totalTime.TotalSeconds;
            result.xcodeProjectExists = Directory.Exists(Path.Combine(output, "Unity-iPhone.xcodeproj"));
        }
        catch (Exception ex)
        {
            result.exception = ex.ToString();
        }
        File.WriteAllText(reportPath, JsonUtility.ToJson(result, true));
        EditorApplication.Exit(result.buildResult == BuildResult.Succeeded.ToString() && result.xcodeProjectExists ? 0 : 1);
    }
}
