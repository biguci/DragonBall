// C#, OriginalFxLib.Catalog.cs, Unity 6000.6/iOS; partial offline skill catalog, effect rendering is not restored.
using System;
using System.Collections.Generic;
using UnityEngine;
public static partial class OriginalFxLib
{
    [Serializable]
    public class Skill { public int id; public int hero; public int sys; public int ski; public string snd; }
    [Serializable]
    private class SkillCatalog { public Skill[] skills; }
    private static Dictionary<long, Skill> heroSkills;
    private static void EnsureHeroSkills()
    {
        if (heroSkills != null) return;
        heroSkills = new Dictionary<long, Skill>();
        var asset = TTRTRes.Load<TextAsset>("OriginalData/battle_fx");
        if (!asset) return;
        var catalog = JsonUtility.FromJson<SkillCatalog>(asset.text);
        if (catalog != null && catalog.skills != null)
            foreach (var skill in catalog.skills)
                if (skill.hero >= 1) heroSkills[(long)skill.hero * 100 + skill.sys] = skill;
    }
    public static void AddHeroSkill(Skill s)
    {
        EnsureHeroSkills();
        if (s != null && s.hero >= 1) heroSkills[(long)s.hero * 100 + s.sys] = s;
    }
    public static Skill HeroSkill(int hero, int sys)
    {
        EnsureHeroSkills();
        Skill s;
        if (heroSkills.TryGetValue((long)hero * 100 + sys, out s)) return s;
        return hero >= 100000 ? HeroSkill(hero % 100000, sys) : null;
    }
}
