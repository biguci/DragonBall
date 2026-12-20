// C#, OriginalBuildProfile14.cs, Unity 6000.6/iOS; ARM64 getter 0xE56A40 and Settings constructor 0xE56C4C.
using System;
using UnityEngine;

public static class OriginalBuildProfile14
{
    [Serializable]
    public class Settings
    {
        // Native STRH 0x0101 initializes both adjacent boolean fields.
        public bool testAccount = true;
        public bool unlockElite = true;
        public int testVip = 16;
        public long startGold = 20000;
        public long startDiamond;
        public int startHero = 10002;
    }

    private static Settings settings;

    public static Settings Current
    {
        get
        {
            if (settings == null)
            {
                TextAsset asset = TTRTRes.Load<TextAsset>("OriginalData/build_profile");
                settings = asset != null ? JsonUtility.FromJson<Settings>(asset.text) : new Settings();
                if (settings == null) settings = new Settings();
                if (!settings.testAccount) settings.unlockElite = false;
            }
            return settings;
        }
    }
}
