// C#, IosExportCapabilityProbe.cs, Unity 6000.6.7f1 Editor; isolated platform capability check, not the recovered game.
using System;
using System.Collections.Generic;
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
        public string[] recoveredShaderNames;
        public string[] recoveredShaderErrors = new string[0];
        public string[] graphicsApis;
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
            var shaders = Resources.LoadAll<Shader>("originalshaders");
            var names = new List<string>();
            foreach (var shader in shaders)
            {
                names.Add(shader.name);
                for (int variant = 0; variant < (shader.name == "LLNT/UIAdditive" ? 2 : 4); variant++)
                {
                    var material = new Material(shader);
                    if ((variant & 1) != 0) material.EnableKeyword("UNITY_UI_CLIP_RECT");
                    if ((variant & 2) != 0) material.EnableKeyword("UNITY_UI_ALPHACLIP");
                    AssetDatabase.CreateAsset(material, "Assets/Resources/Probe-" + names.Count + "-" + variant + ".mat");
                }
            }
            result.recoveredShaderNames = names.ToArray();
            result.graphicsApis = Array.ConvertAll(PlayerSettings.GetGraphicsAPIs(BuildTarget.iOS), api => api.ToString());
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
            var shaderErrors = new List<string>();
            foreach (var shader in shaders)
                foreach (var message in ShaderUtil.GetShaderMessages(shader))
                    if (message.severity.ToString() == "Error") shaderErrors.Add(shader.name + ": " + message.message);
            result.recoveredShaderErrors = shaderErrors.ToArray();
        }
        catch (Exception ex)
        {
            result.exception = ex.ToString();
        }
        File.WriteAllText(reportPath, JsonUtility.ToJson(result, true));
        EditorApplication.Exit(result.buildResult == BuildResult.Succeeded.ToString() && result.xcodeProjectExists
            && String.IsNullOrEmpty(result.exception) && result.recoveredShaderErrors.Length == 0 ? 0 : 1);
    }
}
