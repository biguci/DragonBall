// C#, TTRTRes.cs, Unity 6000.6/iOS offline; installed Resources provider replaces the Android/network patch transport.
using System;
using System.Collections;
using UnityEngine;

public static class TTRTRes
{
    [Serializable]
    public sealed class PBundle
    {
        public string name;
        public string hash;
        public long size;
    }

    [Serializable]
    public sealed class PManifest
    {
        public string built;
        public string apk;
        public string apkUrl;
        public string note;
        public PBundle[] bundles;
    }

    public static bool Ready;
    public static string Built = "";

    public static bool NeedPatch { get { return false; } }

    public static T Load<T>(string path) where T : UnityEngine.Object
    {
        // Matches the original Load fallback when no patch bundles are mounted.
        return Resources.Load<T>(path);
    }

    public static IEnumerator Run(MonoBehaviour host, Action done)
    {
        Ready = false;
        if (Load<TextAsset>("OriginalData/heroes") == null)
            throw new InvalidOperationException("The installed offline hero data is missing");
        Ready = true;
        if (done != null) done();
        yield break;
    }
}
