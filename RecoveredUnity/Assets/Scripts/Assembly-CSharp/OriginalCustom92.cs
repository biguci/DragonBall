// C#, OriginalCustom92.cs, Unity 6000.6/iOS; ARM64 E8DFE8..E8E8E0 custom hero merges and defaults.
using System;
using System.Collections.Generic;
using UnityEngine;
public static class OriginalCustom92
{
	[Serializable]
	public class Ult
	{
        public Ult() { animSpeed = 1f; charge = 1.2f; fire = 1.5f; impactEnd = 2.4f; end = 3f; zoom = 1.18f; lineShare = .5f; chargeTakenMul = 1.2f; }
		public int hero;

		public string anim;

		public string sndCharge;

		public string sndFire;

		public string sndHit;

		public float animSpeed;

		public float charge;

		public float fire;

		public float impactEnd;

		public float end;

		public float zoom;

		public float lineShare;

		public float chargeTakenMul;

		public float[] hits;

		public float[] hitShare;

		public float[] auraTint;

		public float[] beamColor;

		public float[] boltColor;

		public int castEff;

		public int flashEff;

		public int hitEff;

	}

	[Serializable]
	public class Passive
	{
        public Passive() { hpBelow = .4f; heal = .2f; atkMul = 1.35f; time = 12f; }
		public int hero;

		public float hpBelow;

		public float heal;

		public float atkMul;

		public float time;

	}

	[Serializable]
	public class Grant
	{
        public Grant() { lv = 1; star = 7; }
		public int hero;

		public int lv;

		public int star;

	}

	[Serializable]
	private class Doc
	{
		public OriginalGameData.Hero[] items;

		public OriginalFxLib.Skill[] fxSkills;

		public Ult ultimate;

		public Passive passive;

		public Grant grant;
	}


    private static Doc doc;
    private static bool loaded;
    private static Doc D()
    {
        if (!loaded)
        {
            loaded = true;
            try
            {
                var asset = TTRTRes.Load<TextAsset>("OriginalData/custom_heroes");
                if (asset) doc = JsonUtility.FromJson<Doc>(asset.text);
            }
            catch (Exception e) { Debug.LogWarning("custom_heroes: " + e.Message); }
        }
        return doc;
    }
    public static OriginalGameData.Hero[] Heroes(OriginalGameData.Hero[] table)
    {
        var d = D();
        if (d == null || d.items == null || d.items.Length == 0) return table;
        var list = new List<OriginalGameData.Hero>(table);
        foreach (var h in d.items)
        {
            if (h == null || list.Exists(x => x.id == h.id)) continue;
            if (h.partners != null)
            {
                foreach (var p in h.partners)
                {
                    if (p.hero != 0) continue;
                    string key = "llnt_partner_" + h.id;
                    int pick = PlayerPrefs.GetInt(key, 0);
                    if (pick == 0)
                    {
                        var eligible = table.Length > 0 ? Array.FindAll(table, x => x.star == 5 && x.id < 90000) : new OriginalGameData.Hero[0];
                        if (eligible.Length > 0)
                        {
                            pick = eligible[UnityEngine.Random.Range(0, eligible.Length)].id;
                            PlayerPrefs.SetInt(key, pick);
                        }
                    }
                    var match = Array.Find(table, x => x.id == pick);
                    if (match != null) { p.hero = match.id; p.head = match.head; p.name = "Chiến hữu hoàng kim: " + match.name; }
                }
            }
            list.Add(h);
        }
        if (d.fxSkills != null) foreach (var skill in d.fxSkills) OriginalFxLib.AddHeroSkill(skill);
        return list.ToArray();
    }
    public static Ult Ultimate(int hero) { var d = D(); return d != null && d.ultimate != null && d.ultimate.hero == hero ? d.ultimate : null; }
    public static Passive PassiveOf(int hero) { var d = D(); return d != null && d.passive != null && d.passive.hero == hero ? d.passive : null; }
    public static Grant GrantInfo() { var d = D(); return d == null ? null : d.grant; }
    public static Color C(float[] a, Color def) { return a == null || a.Length < 3 ? def : new Color(a[0], a[1], a[2], 1f); }
}
