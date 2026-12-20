// C#, OriginalGameData.cs, Unity 6000.6/iOS; metadata DTOs and ARM64 E61D38..E64014 catalog behavior.
using System;
using System.Collections.Generic;
using UnityEngine;

public sealed class OriginalGameData
{
	[Serializable]
	public class Item
	{
		public int id;

		public int photo;

		public int star;

		public int useType;

		public int cat2;

		public int price;

		public int sort;

		public int part;

		public int suit;

		public string name;

		public string desc;

		public string remark;

		public string attrs;
	}

	[Serializable]
	public class ItemList
	{
		public Item[] items;
	}

	[Serializable]
	public class Hero
	{
		public int gs;

		public int id;

		public int photo;

		public int head;

		public int star;

		public int job;

		public int intel;

		public int type;

		public int hp;

		public int atk;

		public int def;

		public int atkType;

		public int energy;

		public int spx;

		public int spy;

		public int sps;

		public int move;

		public int aspd;

		public int mp;

		public int srcHero;

		public string name;

		public string desc;

		public string card;

		public string anim;

		public string die;

		public int[] skills;

		public int[] seq;

		public Partner[] partners;

		public SkillInfo[] skillInfo;
	}

	[Serializable]
	public class SkillInfo
	{
		public int sys;

		public int icon;

		public int range;

		public int mult;

		public int passive;

		public int learn;

		public string name;

		public string desc;

		public string snd;
	}

	[Serializable]
	public class Monster
	{
		public int id;

		public int photo;

		public int hp;

		public int atk;

		public int def;

		public int move;

		public int boss;

		public int lv;

		public string name;

		public string anim;
	}

	[Serializable]
	public class MonsterList
	{
		public Monster[] items;
	}

	[Serializable]
	public class Suit
	{
		public int id;

		public string name;

		public string desc;
	}

	[Serializable]
	public class SuitList
	{
		public Suit[] items;
	}

	[Serializable]
	public class ServantLevel
	{
		public int lv;

		public int money;

		public string stuffs;
	}

	[Serializable]
	public class Servant
	{
		public string name;

		public string attrs;

		public int maxLv;

		public int icon;

		public int img;

		public int icon2;

		public int cd;

		public ServantLevel[] levels;
	}

	[Serializable]
	public class Vip
	{
		public int lv;

		public int exp;

		public int price;

		public string content;

		public string gift;
	}

	[Serializable]
	public class VipList
	{
		public Vip[] items;
	}

	[Serializable]
	public class CrystalLevel
	{
		public int id;

		public int lv;

		public int exp;

		public string attrs;
	}

	[Serializable]
	public class CrystalLevelList
	{
		public CrystalLevel[] items;
	}

	[Serializable]
	public class Rebirth
	{
		public int lv;

		public int hp;

		public int atk;

		public int money;

		public int luckLimit;

		public int buffState;

		public string stuffs;
	}

	[Serializable]
	public class RebirthList
	{
		public Rebirth[] items;
	}

	[Serializable]
	public class OpenLevel
	{
		public string k;

		public string v;

		public string desc;

		public int lv;
	}

	[Serializable]
	public class OpenLevelList
	{
		public OpenLevel[] items;
	}

	[Serializable]
	public class Partner
	{
		public int hero;

		public int head;

		public string name;

		public string desc;
	}

	[Serializable]
	public class HeroList
	{
		public Hero[] items;
	}

	[Serializable]
	public class Chapter
	{
		public int id;

		public int resId;

		public int iconId;

		public int elite;

		public string name;

		public string remark;

		public string num;
	}

	[Serializable]
	public class ChapterList
	{
		public Chapter[] items;
	}

	[Serializable]
	public class Stage
	{
		public int id;

		public int chapterId;

		public int power;

		public int teamExp;

		public int money;

		public int reward;

		public int rewardPhoto;

		public int icon;

		public int type;

		public int level;

		public string name;

		public string remark;

		public string map;

		public string music;

		public string waves;

		public string boss;

		public string[] monsters;
	}

	[Serializable]
	public class StageList
	{
		public Stage[] items;
	}

	[Serializable]
	public class IdList
	{
		public int[] ids;
	}

	[Serializable]
	public class IndexItem
	{
		public int id;

		public int photo;

		public int star;

		public string name;
	}

	[Serializable]
	public class IndexList
	{
		public IndexItem[] items;
	}

	[Serializable]
	public class Task
	{
		public int id;

		public int icon;

		public int order;

		public string name;

		public string desc;

		public string reward;
	}

	[Serializable]
	public class TaskList
	{
		public Task[] items;
	}

	[Serializable]
	public class HallLevel
	{
		public int difficulty;

		public int guanId;

		public int lv;

		public int power;

		public string awards;
	}

	[Serializable]
	public class Hall
	{
		public int hero;

		public HallLevel[] levels;
	}

	[Serializable]
	public class HallList
	{
		public Hall[] items;
	}

	[Serializable]
	public class Card
	{
		public string card;

		public float w;

		public float h;

		public float ox;

		public float oy;
	}

	[Serializable]
	public class CardList
	{
		public Card[] items;
	}

	[Serializable]
	public class Pair
	{
		public string k;

		public string v;
	}

	[Serializable]
	public class PairList
	{
		public Pair[] items;
	}

	public Item[] bagItems;

	public Item[] equips;

	public Item[] runes;

	public Item[] crystals;

	public Hero[] heroes;

	public Chapter[] chapters;

	public Stage[] stages;

	public int[] monsterHeads;

	private readonly Dictionary<string, string> texts;

	private readonly Dictionary<int, Hero> heroById;

	public Task[] dailyTasks;

	public Task[] achievements;

	public Task[] achievementChain12;

	public Task[] carnival12;

	public Hall[] heroHall;

	private readonly Dictionary<int, IndexItem> itemIndex;

	private readonly Dictionary<string, Card> cards;

	public Suit[] suits;

	public Vip[] vips;

	public CrystalLevel[] crystalLevels;

	public Rebirth[] rebirths;

	public Servant servant;

	public OpenLevel[] openLevels;

	private Dictionary<int, Monster> monsterById;

	private static readonly HashSet<int> removed10;


    public IndexItem ItemById(int id) { IndexItem v; return itemIndex.TryGetValue(id, out v) ? v : null; }
    public Hero HeroById(int id) { Hero v; return heroById.TryGetValue(id, out v) ? v : null; }
    public Card CardOf(string id) { Card v; return id != null && cards.TryGetValue(id, out v) ? v : null; }
    public string Text(string key, string fallback) { string v; return texts.TryGetValue(key, out v) && !string.IsNullOrEmpty(v) ? v : fallback; }
    public Stage StageById(int id) { foreach (var v in stages) if (v.id == id) return v; return null; }
    public Suit SuitById(int id) { foreach (var v in suits) if (v.id == id) return v; return null; }
    public Item EquipById(int id) { foreach (var v in equips) if (v.id == id) return v; return null; }
    public Item AnyItemById(int id)
    {
        foreach (var v in equips) if (v.id == id) return v;
        foreach (var v in runes) if (v.id == id) return v;
        foreach (var v in crystals) if (v.id == id) return v;
        foreach (var v in bagItems) if (v.id == id) return v;
        return null;
    }
    public SkillInfo SkillOf(Hero h, int sys)
    {
        if (h != null && h.skillInfo != null) foreach (var v in h.skillInfo) if (v.sys == sys) return v;
        return null;
    }
    public SkillInfo SkillByIcon(Hero h, int icon)
    {
        if (h != null && h.skillInfo != null) foreach (var v in h.skillInfo) if (v.icon == icon) return v;
        return null;
    }
    public Monster MonsterById(int id)
    {
        if (monsterById == null)
        {
            monsterById = new Dictionary<int, Monster>();
            var list = Load<MonsterList>("monsters");
            if (list != null && list.items != null)
                foreach (var v in list.items) if (!monsterById.ContainsKey(v.id)) monsterById.Add(v.id, v);
        }
        Monster value;
        return monsterById.TryGetValue(id, out value) ? value : null;
    }
    public List<Chapter> ChaptersOf(bool elite)
    {
        var result = new List<Chapter>();
        foreach (var v in chapters) if ((v.elite != 0) == elite) result.Add(v);
        return result;
    }
    public List<Stage> StagesOf(int chapter)
    {
        var result = new List<Stage>();
        foreach (var v in stages) if (v.chapterId == chapter) result.Add(v);
        return result;
    }
    private static T Load<T>(string name) where T : class
    {
        try
        {
            var asset = TTRTRes.Load<TextAsset>("OriginalData/" + name);
            if (!asset) { Debug.LogWarning("Missing data " + name); return null; }
            return JsonUtility.FromJson<T>(asset.text);
        }
        catch (Exception e) { Debug.LogError("Bad data " + name + ": " + e.Message); return null; }
    }
    public static OriginalGameData LoadAll()
    {
        var d = new OriginalGameData();
        var bagItems = Load<ItemList>("bag_items");
        if (bagItems != null && bagItems.items != null) d.bagItems = bagItems.items;
        var equips = Load<ItemList>("bag_equips");
        if (equips != null && equips.items != null) d.equips = equips.items;
        var runes = Load<ItemList>("bag_runes");
        if (runes != null && runes.items != null) d.runes = runes.items;
        var crystals = Load<ItemList>("bag_crystals");
        if (crystals != null && crystals.items != null) d.crystals = crystals.items;

        var original = Load<HeroList>("heroes");
        if (original != null && original.items != null) d.heroes = original.items;
        d.heroes = OriginalCustom92.Heroes(d.heroes);
        d.heroes = Array.FindAll(d.heroes, h => h != null && !Removed10(h.id) && h.id != 10952);
        if (original != null && original.items != null)
            foreach (var h in original.items)
                if (h != null && h.id == 10952 && !d.heroById.ContainsKey(h.id)) d.heroById.Add(h.id, h);
        foreach (var h in d.heroes) if (!d.heroById.ContainsKey(h.id)) d.heroById.Add(h.id, h);
        // E628A8..E62918 preserves five hidden partners for direct ID lookup.
        if (original != null && original.items != null)
            foreach (var h in original.items)
                if (h != null && h.id >= 90018 && h.id <= 90022 && !d.heroById.ContainsKey(h.id)) d.heroById.Add(h.id, h);
        var mutants = Load<HeroList>("hero_mutants113");
        if (mutants != null && mutants.items != null)
            foreach (var h in mutants.items) if (h != null && !d.heroById.ContainsKey(h.id)) d.heroById.Add(h.id, h);
        var chapters = Load<ChapterList>("chapters");
        if (chapters != null && chapters.items != null) d.chapters = chapters.items;
        var stages = Load<StageList>("stages");
        if (stages != null && stages.items != null) d.stages = stages.items;
        var monsterHeads = Load<IdList>("monster_heads");
        if (monsterHeads != null && monsterHeads.ids != null) d.monsterHeads = monsterHeads.ids;

        var cards = Load<CardList>("hero_cards");
        if (cards != null && cards.items != null)
            foreach (var c in cards.items) if (c.card != null && !d.cards.ContainsKey(c.card)) d.cards.Add(c.card, c);
        var index = Load<IndexList>("item_index");
        if (index != null && index.items != null)
            foreach (var v in index.items) if (!d.itemIndex.ContainsKey(v.id)) d.itemIndex.Add(v.id, v);
        var dailyTasks = Load<TaskList>("daily_tasks");
        if (dailyTasks != null && dailyTasks.items != null) d.dailyTasks = dailyTasks.items;
        var achievements = Load<TaskList>("achievements");
        if (achievements != null && achievements.items != null) d.achievements = achievements.items;
        var achievementChain12 = Load<TaskList>("achievements12");
        if (achievementChain12 != null && achievementChain12.items != null) d.achievementChain12 = achievementChain12.items;
        var carnival12 = Load<TaskList>("carnival12");
        if (carnival12 != null && carnival12.items != null) d.carnival12 = carnival12.items;
        var heroHall = Load<HallList>("hero_hall");
        if (heroHall != null && heroHall.items != null) d.heroHall = heroHall.items;
        var suits = Load<SuitList>("suits");
        if (suits != null && suits.items != null) d.suits = suits.items;
        var vips = Load<VipList>("vip");
        if (vips != null && vips.items != null) d.vips = vips.items;
        var crystalLevels = Load<CrystalLevelList>("crystal_levels");
        if (crystalLevels != null && crystalLevels.items != null) d.crystalLevels = crystalLevels.items;
        var rebirths = Load<RebirthList>("rebirth");
        if (rebirths != null && rebirths.items != null) d.rebirths = rebirths.items;

        d.servant = Load<Servant>("servant");
        var levels = Load<OpenLevelList>("open_levels");
        if (levels != null && levels.items != null) d.openLevels = levels.items;
        var strings = Load<PairList>("texts");
        if (strings != null && strings.items != null)
            foreach (var v in strings.items) if (v.k != null && !d.texts.ContainsKey(v.k)) d.texts.Add(v.k, v.v);
        return d;
    }
    public static bool Removed10(int id) { return removed10.Contains(id); }
    public static float AtkK(Hero h) { return 1f; }
    public static int RoundFrame(int star) { return new[] {5016,5016,5017,5018,5019,5029,5108,5129,5129,5129}[Mathf.Clamp(star, 0, 9)]; }
    public static int FrameIcon(int star) { return new[] {5256,5256,5257,5258,5259,5260,5261,5262,5262,5262}[Mathf.Clamp(star, 0, 9)]; }
    public static int BackIcon(int star) { return new[] {5249,5249,5250,5251,5252,5253,5254,5255,5255,5255}[Mathf.Clamp(star, 0, 9)]; }
    public OriginalGameData()
    {
        bagItems = new Item[0]; equips = new Item[0]; runes = new Item[0]; crystals = new Item[0];
        heroes = new Hero[0]; chapters = new Chapter[0]; stages = new Stage[0]; monsterHeads = new int[0];
        texts = new Dictionary<string, string>(); heroById = new Dictionary<int, Hero>();
        dailyTasks = new Task[0]; achievements = new Task[0]; achievementChain12 = new Task[0]; carnival12 = new Task[0];
        heroHall = new Hall[0]; itemIndex = new Dictionary<int, IndexItem>(); cards = new Dictionary<string, Card>();
        suits = new Suit[0]; vips = new Vip[0]; crystalLevels = new CrystalLevel[0]; rebirths = new Rebirth[0]; openLevels = new OpenLevel[0];
    }
    static OriginalGameData()
    {
        removed10 = new HashSet<int> {10045,90023,90030,90031,90032,90033,90034,90035,90036,90029,90028,
            90018,90019,90020,90021,90022,10945,90024,90025,90026,90027,90010,90037,10037,10038};
    }
}
