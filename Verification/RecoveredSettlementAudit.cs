// C#, RecoveredSettlementAudit.cs, Unity 6000.6.7f1 Editor; run real settlement source checks in the compiled project.
using System;
using System.IO;
using UnityEditor;
using UnityEngine;

public static class RecoveredSettlementAudit
{
    [Serializable]
    private sealed class Result
    {
        public string editorVersion;
        public bool scriptCompilationSucceeded;
        public bool settlementChecksSucceeded;
        public int settlementChecks;
        public bool gameplayExecuted;
        public string error;
    }

    public static void Run()
    {
        var result = new Result { editorVersion = Application.unityVersion, scriptCompilationSucceeded = true, settlementChecks = 24 };
        try { SettlementChecks.Main(); result.settlementChecksSucceeded = true; }
        catch (Exception exception) { result.error = exception.ToString(); }
        var root = Directory.GetParent(Application.dataPath).FullName;
        File.WriteAllText(Path.Combine(root, "settlement-audit.json"), JsonUtility.ToJson(result, true));
        EditorApplication.Exit(result.settlementChecksSucceeded ? 0 : 2);
    }
}
