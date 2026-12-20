// C#, OriginalCombatData.cs, Unity 6000.6/iOS; native E56DBC..E57994 canonical skill/buff/monster lookup semantics.
using System;
using System.Collections.Generic;
using UnityEngine;
public static class OriginalCombatData
{
	[Serializable]
	public sealed class Skill
	{
		public int id;

		public int hero;

		public int sys;

		public int lv;

		public int learn;

		public int logicType;

		public int ski;

		public int range;

		public int isStop;

		public int isHideEffect;

		public int isAim;

		public int limit;

		public int side;

		public string name;

		public string filter;

		public string geometry;

		public string sound;

		public string before;

		public string casting;

		public string impact;

		public string after;

		public string passiveBuffs;

		public float mult;

		public float extent;

		public float angleOrHeight;

		public float flatAttack;

		public bool teleport;

		public bool passive;
	}

	[Serializable]
	public sealed class Buff
	{
		public int id;

		public int typeId;

		public int stateType;

		public int canAdd;

		public int addCount;

		public int buffCount;

		public float duration;

		public float interval;

		public string name;

		public string attributes;

		public string before;

		public string after;

		public string finish;

		public string effects;

		public string music;

		public string conflicts;
	}

	[Serializable]
	public sealed class Monster
	{
		public int id;

		public int[] skills;
	}

	[Serializable]
	public sealed class Doc
	{
		public Skill[] skills;

		public Buff[] buffs;

		public Monster[] monsters;
	}

	private static Doc doc;

	private static readonly Dictionary<long, Skill> byHero = new Dictionary<long, Skill>();

	private static readonly Dictionary<int, Skill> byId = new Dictionary<int, Skill>();

	private static readonly Dictionary<int, Buff> buffs = new Dictionary<int, Buff>();

	private static readonly Dictionary<int, Monster> monsters = new Dictionary<int, Monster>();


    private static void Load()
    {
        if(doc!=null) return;
        var asset=TTRTRes.Load<TextAsset>("OriginalData/canonical_combat");
        doc=asset ? JsonUtility.FromJson<Doc>(asset.text) : new Doc();
        if(doc==null) doc=new Doc();
        if(doc.skills!=null) foreach(var s in doc.skills)
        {
            byId[s.id]=s;
            if(s.hero>=1 && s.lv==1)
            {
                long key=(long)s.hero*100+s.sys;
                if(!byHero.ContainsKey(key)) byHero[key]=s;
            }
        }
        if(doc.buffs!=null) foreach(var b in doc.buffs) buffs[b.id]=b;
        if(doc.monsters!=null) foreach(var m in doc.monsters) monsters[m.id]=m;
    }
    public static Skill SkillOf(int hero,int sys)
    {
        Load(); Skill s;
        if(byHero.TryGetValue((long)hero*100+sys,out s)) return s;
        return hero>=100000 ? SkillOf(hero%100000,sys) : null;
    }
    public static Skill SkillById(int id) {Load();Skill s;return byId.TryGetValue(id,out s)?s:null;}
    public static Buff BuffById(int id) {Load();Buff b;return buffs.TryGetValue(id,out b)?b:null;}
    public static Skill MonsterSkill(int id,int index)
    {
        Load();Monster m;
        if(!monsters.TryGetValue(id,out m) || m.skills==null || m.skills.Length==0) return null;
        return SkillById(m.skills[Mathf.Clamp(index,0,m.skills.Length-1)]);
    }
    public static bool InArea(Skill skill,Vector2 source,Vector2 target,Vector2 candidate,float facing)
    {
        return OriginalCombatGeometry.Contains(skill==null?null:skill.geometry,skill==null?0:skill.extent,
            skill==null?0:skill.angleOrHeight,source.x,source.y,target.x,target.y,candidate.x,candidate.y,facing);
    }
}
