// C#, OriginalState.Persistence.cs, Unity 6000.6/iOS; native save/cache members and original Exception recovery path.
using System;
using UnityEngine;

public sealed partial class OriginalState
{
    public OriginalLimitedPartner15 limitedPartner15;
    private static OriginalState cur;
    private static string curKey;

    private static string Key
    {
        get
        {
            if (string.IsNullOrEmpty(TTRTSession.SaveKey))
                return OriginalBuildProfile14.Current.testAccount ? "llnt_offline_state_v5" : "llnt_release_state_v16";
            return TTRTSession.SaveKey;
        }
    }

    public static OriginalState Current
    {
        get
        {
            string key = Key;
            if (cur == null || curKey != key)
            {
                cur = Load();
                curKey = key;
            }
            return cur;
        }
    }

    public static void Forget()
    {
        cur = null;
        curKey = null;
    }

    private static OriginalState Load()
    {
        try
        {
            string json = PlayerPrefs.GetString(Key, "");
            if (!string.IsNullOrEmpty(json))
            {
                OriginalState loaded = JsonUtility.FromJson<OriginalState>(json);
                if (loaded != null && loaded.inv != null) return loaded;
            }
        }
        catch (Exception exception)
        {
            Debug.LogWarning("Offline state reset: " + exception.Message);
        }
        return new OriginalState();
    }

    public void Save()
    {
        if (cur != this) return;
        Watch12();
        spend113 = Day12(32);
        spendDay113 = DateTime.Now.ToString("yyyy-MM-dd");
        string json = JsonUtility.ToJson(this);
        PlayerPrefs.SetString(Key, json);
        PlayerPrefs.Save();
        TTRTSession.OnSaved(json);
    }

    public static void Reset()
    {
        cur = new OriginalState();
        curKey = Key;
        cur.Save();
    }
}
