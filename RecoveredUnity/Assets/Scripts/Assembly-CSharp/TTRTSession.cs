// C#, TTRTSession.cs, Unity 6000.6/iOS offline port; original local profile keys, local save notification replaces TTRTNet.Queue.
using System;
using UnityEngine;

public static class TTRTSession
{
    public static string Account;
    public static string Token;
    public static string SaveKey;
    public static int Rev;
    public static bool Online;
    public static event Action<string> Saved;

    public static bool LoggedIn { get { return !string.IsNullOrEmpty(SaveKey); } }
    public static string ZoneKey
    {
        get
        {
            TTRTConfig config = TTRTConfig.Current;
            return config.zoneIndex > 0 ? config.zoneId.ToLower() + "_" : "";
        }
    }

    public static void OnSaved(string json)
    {
        Action<string> saved = Saved;
        if (saved != null) saved(json);
    }

    public static void SaveName(string name)
    {
        if (string.IsNullOrEmpty(Account)) return;
        PlayerPrefs.SetString("ttrt_name_" + ZoneKey + Account, name ?? "");
        PlayerPrefs.Save();
    }

    public static void SaveLook(int icon, int frame)
    {
        if (string.IsNullOrEmpty(Account)) return;
        PlayerPrefs.SetInt("ttrt_icon_" + ZoneKey + Account, icon);
        PlayerPrefs.SetInt("ttrt_frame_" + ZoneKey + Account, frame);
        PlayerPrefs.Save();
    }

    public static string PlayerId()
    {
        if (string.IsNullOrEmpty(Account)) return "";
        string key = "ttrt_id_" + Account;
        string id = PlayerPrefs.GetString(key, "");
        if (id.Length == 0)
        {
            id = UnityEngine.Random.Range(10000000, 99999999).ToString();
            PlayerPrefs.SetString(key, id);
            PlayerPrefs.Save();
        }
        return id;
    }

    public static void Logout()
    {
        Account = null;
        Token = null;
        SaveKey = null;
        Rev = 0;
        Online = false;
    }
}
