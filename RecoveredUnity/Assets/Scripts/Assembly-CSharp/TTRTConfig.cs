// C#, TTRTConfig.cs, Unity 6000.6/iOS; original resource configuration/cache and profile zone selection.
using System;
using UnityEngine;

[Serializable]
public sealed class TTRTConfig
{
    [Serializable]
    public sealed class Zone
    {
        public string id = "S1";
        public string name = "";
        public string url = "";
    }

    public string serverUrl = "";
    public string gameName = "DragonBall";
    public string version = "1.2.6";
    public string patchUrl = "";
    public bool originalLogo;
    public string serverName = "Rồng Thần";
    public Zone[] zones;
    [NonSerialized] public string zoneId = "S1";
    [NonSerialized] public int zoneIndex;
    private static TTRTConfig cur;

    public string ZoneLabel { get { return serverName; } }
    public bool Online { get { return !string.IsNullOrEmpty(serverUrl); } }
    public static TTRTConfig Current
    {
        get
        {
            if (cur == null)
            {
                TextAsset resource = TTRTRes.Load<TextAsset>("TTRT/ttrt_server");
                cur = resource != null ? JsonUtility.FromJson<TTRTConfig>(resource.text) : new TTRTConfig();
                if (cur == null) cur = new TTRTConfig();
                cur.ApplyZone(PlayerPrefs.GetInt("ttrt_zone", 0));
            }
            return cur;
        }
    }

    public void ApplyZone(int i)
    {
        if (zones == null || zones.Length == 0) return;
        i = Math.Max(0, Math.Min(zones.Length - 1, i));
        Zone zone = zones[i];
        if (zone == null) return;
        serverUrl = zone.url;
        serverName = zone.name;
        zoneId = string.IsNullOrEmpty(zone.id) ? "S" + unchecked(i + 1) : zone.id;
        zoneIndex = i;
    }
}
