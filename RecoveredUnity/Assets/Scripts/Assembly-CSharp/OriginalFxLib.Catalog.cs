// C#, OriginalFxLib.Catalog.cs, Unity 6000.6/iOS; full data catalog for the offline effect renderer, original method coverage remains tracked separately.
using System;
using System.Collections.Generic;
using UnityEngine;
public static partial class OriginalFxLib
{
    [Serializable] public class Skill {public int id;public int hero;public int sys;public int ski;public string snd;}
    private static Dictionary<long,Skill> heroSkills;
    private static readonly Dictionary<int,Eff> effects=new Dictionary<int,Eff>();
    private static readonly Dictionary<int,Ski> skills=new Dictionary<int,Ski>();
    private static readonly Dictionary<int,Mon> monsters=new Dictionary<int,Mon>();
    private static readonly HashSet<int> missingEffects=new HashSet<int>();
    private static void EnsureHeroSkills()
    {
        if(heroSkills!=null) return;
        heroSkills=new Dictionary<long,Skill>();
        var asset=TTRTRes.Load<TextAsset>("OriginalData/battle_fx");
        if(!asset) throw new InvalidOperationException("Battle FX catalog missing");
        var data=JsonUtility.FromJson<Data>(asset.text);
        if(data==null) throw new FormatException("Battle FX catalog is invalid");
        if(data.skills!=null) foreach(var s in data.skills) if(s.hero>=1) heroSkills[(long)s.hero*100+s.sys]=s;
        if(data.ski!=null) foreach(var s in data.ski) skills[s.id]=s;
        if(data.eff!=null) foreach(var e in data.eff) effects[e.id]=e;
        if(data.monsters!=null) foreach(var m in data.monsters) monsters[m.id]=m;
    }
    public static void AddHeroSkill(Skill s) {EnsureHeroSkills();if(s!=null && s.hero>=1) heroSkills[(long)s.hero*100+s.sys]=s;}
    public static Skill HeroSkill(int hero,int sys)
    {
        EnsureHeroSkills();Skill s;
        if(heroSkills.TryGetValue((long)hero*100+sys,out s)) return s;
        return hero>=100000?HeroSkill(hero%100000,sys):null;
    }
    public static Ski SkiById(int id) {EnsureHeroSkills();Ski s;return skills.TryGetValue(id,out s)?s:null;}
    public static Ski MonsterSki(int monster,int index)
    {
        EnsureHeroSkills();Mon m;
        if(!monsters.TryGetValue(monster,out m) || m.ski==null || m.ski.Length==0) return null;
        return SkiById(m.ski[Mathf.Clamp(index,0,m.ski.Length-1)]);
    }
    public static Eff EffById(int id)
    {
        EnsureHeroSkills();Eff e;
        if(effects.TryGetValue(id,out e)) return e;
        if(missingEffects.Contains(id)) return null;
        var asset=TTRTRes.Load<TextAsset>("OriginalEffectData/"+id);
        if(!asset) {missingEffects.Add(id);return null;}
        e=JsonUtility.FromJson<Eff>(asset.text);if(e!=null) effects[id]=e;return e;
    }
    public static float Eval(float[] keys,float u,float fallback)
    {
        if(keys==null || keys.Length<2) return fallback;
        if(u<=keys[0]) return keys[1];
        for(int i=2;i+1<keys.Length;i+=2)
        {
            if(u>keys[i]) continue;
            float span=keys[i]-keys[i-2];
            return span<=0?keys[i+1]:Mathf.LerpUnclamped(keys[i-1],keys[i+1],(u-keys[i-2])/span);
        }
        return keys[(keys.Length/2)*2-1];
    }
}
