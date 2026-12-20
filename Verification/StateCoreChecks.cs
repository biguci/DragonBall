// C#, StateCoreChecks.cs, .NET Framework 4.x; run reconstructed State members directly, without collaborator stubs or Unity.
using System;
using System.Collections.Generic;
using System.Reflection;

public static class StateCoreChecks
{
    private static int checks;
    private static void Check(bool value, string name)
    {
        if (!value) throw new Exception(name);
        checks++;
    }
    private static bool ThrowsNull(Action action)
    {
        try { action(); return false; } catch (NullReferenceException) { return true; }
    }
    private static OriginalState.Count Entry(int id, int n) { return new OriginalState.Count { id = id, n = n }; }

    private static void Counter(string fieldName, string getterName, string setterName, bool monotone)
    {
        var state = EmptyState();
        FieldInfo field = typeof(OriginalState).GetField(fieldName);
        var get = (Func<int, int>)Delegate.CreateDelegate(typeof(Func<int, int>), state, getterName);
        var set = (Action<int, int>)Delegate.CreateDelegate(typeof(Action<int, int>), state, setterName);
        Check(get(42) == 0 && field.GetValue(state) != null, fieldName + " lazy initialization");
        set(42, -7);
        Check(get(42) == -7, fieldName + " native signed value");
        set(42, -9);
        Check(get(42) == (monotone ? -7 : -9), fieldName + " update policy");
        var values = (List<OriginalState.Count>)field.GetValue(state);
        values.Add(Entry(42, 500));
        var iterator = values.GetEnumerator();
        iterator.MoveNext();
        set(42, 20);
        Check(iterator.MoveNext() && iterator.Current.n == 500, fieldName + " updates object without changing list version");
        Check(get(42) == 20 && values[1].n == 500 && values.Count == 2, fieldName + " only first duplicate changes");
        set(-1, 0);
        Check(get(-1) == 0 && values.Count == 3, fieldName + " zero entry retained");
        field.SetValue(state, new List<OriginalState.Count> { null, Entry(42, 1) });
        Check(ThrowsNull(() => get(42)), fieldName + " malformed null entry is not silently skipped");
        Check(ThrowsNull(() => set(42, 2)), fieldName + " setter preserves null-entry failure");
    }

    private static OriginalState EmptyState()
    {
        return (OriginalState)System.Runtime.Serialization.FormatterServices.GetUninitializedObject(typeof(OriginalState));
    }

    public static void Main()
    {
        Counter("heroExp", "HeroExp", "SetHeroExp", false);
        Counter("refine", "Refine", "SetRefine", false);
        Counter("starExp", "StarExp", "SetStarExp", false);
        Counter("nature", "Nature", "SetNature", false);
        Counter("forge", "Forge", "SetForge", false);
        Counter("stars", "StarOf", "SetStar", true);
        Counter("itemLv", "ItemLv", "SetItemLv", false);

        var state = EmptyState();
        state.trainAtkLv5 = new[] { 9, 8, 7, 6 };
        state.trainHpLv5 = new[] { 1, 2, 3, 4, 5, 6 };
        var longArray = state.trainHpLv5;
        state.EnsureTrain5();
        Check(state.trainAtkLv5.Length == 5 && state.trainAtkLv5[0] == 0, "short train array is replaced, not resized");
        Check(Object.ReferenceEquals(longArray, state.trainHpLv5) && longArray[5] == 6, "long train array retained");
        Check(state.trainAtkExp5.Length == 5 && state.trainHpExp5.Length == 5, "all train arrays initialized");

        state.EnsureUnion15();
        Check(state.unionDeputy15.Count == 1 && state.unionDeputy15[0] == "KameHouse", "legacy union deputy default");
        Check(state.ubDead15.Length == 4 && state.ubTaken15.Length == 4 && state.ubHit15.Length == 40 && state.ubDraw15.Length == 40, "union battle array sizes");
        Check(state.unionIcon15 == 7553 && state.unionNotice15 == "", "union scalar repair");
        state.unionDeputy15.Clear(); state.unionIcon15 = 7548; state.unionNotice15 = "keep";
        state.EnsureUnion15();
        Check(state.unionDeputy15.Count == 0 && state.unionIcon15 == 7548 && state.unionNotice15 == "keep", "existing union values preserved");
        state.unionIcon15 = 7558; state.EnsureUnion15();
        Check(state.unionIcon15 == 7558, "union icon upper bound");
        state.unionIcon15 = 7559; state.EnsureUnion15();
        Check(state.unionIcon15 == 7553, "union icon outside bound");
        state.unionIcon15 = int.MinValue; state.EnsureUnion15();
        Check(state.unionIcon15 == 7553, "union icon unsigned range comparison");

        state.trainMaster = -1; state.ribbonHold = new long[21]; state.ribbonHold[0] = 8;
        state.EnsureV11();
        Check(state.trainMaster == 0 && state.ribbonHold.Length == 22 && state.ribbonHold[0] == 0, "v11 includes v10 repairs");
        Check(state.karinBuffN.Length == 9 && state.ribbonAtt.Length == 22 && state.ribbonChange.Length == 22, "v11 sizes");
        state.trainMaster = 4; state.EnsureV10(); Check(state.trainMaster == 4, "train master upper valid value");
        state.trainMaster = 5; state.EnsureV10(); Check(state.trainMaster == 0, "train master invalid value reset");
        state.EnsureV9();
        Check(state.wdhRank == 2000 && state.signAddup != null && state.refine != null && state.starExp != null && state.nature != null, "v9 repairs");
        Check(state.allianceLv == 0, "v9 does not silently apply unrelated migration");
        state.EnsureV7();
        Check(state.allianceLv == 1 && state.karinFloor == 1 && state.ribbonStage == 1 && state.saleBought != null, "v7 scalar and collection repairs");
        state.allianceLv = 20; state.karinFloor = 12; state.ribbonStage = 5; state.EnsureV7();
        Check(state.allianceLv == 20 && state.karinFloor == 12 && state.ribbonStage == 5, "v7 preserves progress");
        state.pokeBox = new[] { 1, 2 }; state.EnsureV6();
        Check(state.pokeBox.Length == 3 && state.pokeBox[0] == 0 && state.owned != null && state.heroExp != null, "v6 migration");

        state = EmptyState();
        Check(state.Life12(8) == 0 && state.life12 == null, "life read tolerates missing old schema without mutation");
        state.Inc12(8, 0);
        Check(state.day12 == null && state.life12 == null, "nonpositive increment does not roll date");
        state.Inc12(8, 3);
        Check(state.Life12(8) == 3 && state.Day12(8) == 3, "lifetime and daily increment");
        state.life12[0].n = int.MaxValue - 1; state.Inc12(8, 8);
        Check(state.Life12(8) == int.MaxValue && state.Day12(8) == 11, "64-bit upper saturation differs from daily counter");
        var oldDayList = state.day12; state.day12Stamp = -123; state.Roll12();
        Check(Object.ReferenceEquals(oldDayList, state.day12) && state.Day12(8) == 0 && state.Life12(8) == int.MaxValue, "day rollover clears in place and preserves lifetime");
        int today = (int)(DateTime.Now.Date - new DateTime(2020, 1, 1)).TotalDays;
        Check(state.day12Stamp == today, "native date epoch");

        state = EmptyState();
        Check(!state.Claimed(-2) && state.claimed == null, "claimed null read");
        state.Claim(-2); state.Claim(-2);
        Check(state.Claimed(-2) && state.claimed.Count == 1, "claim is idempotent without ID filtering");
        Check(ThrowsNull(() => state.Has(1)), "inventory null is not silently repaired");
        state.Add(0, 3); state.Add(1, 0);
        Check(state.inv == null, "inventory early guards run before access");
        state.inv = new List<OriginalState.Count>();
        state.Add(8938, 4);
        Check(state.Has(8938) == 0 && state.Has(8007) == 4, "positive old-card awards redirected");
        state.inv.Add(Entry(8938, 6)); state.MergeCards112();
        Check(state.Has(8938) == 0 && state.Has(8007) == 10 && state.inv.Count == 2, "legacy cards merged without removing zero entry");
        state.Add(8007, -50); Check(state.Has(8007) == 0, "negative inventory update clamps at zero");
        state.Add(8007, int.MaxValue); state.Add(8007, 1);
        Check(state.Has(8007) == 0, "inventory uses wrapping 32-bit addition, not saturation");
        state.Add(12, -3); Check(state.inv.Count == 2, "missing negative award creates no entry");
        state.Add(12, 5); Check(!state.Take(12, 6) && state.Has(12) == 5, "insufficient take does not modify inventory");
        Check(state.Take(12, 5) && state.Has(12) == 0, "exact take");
        Check(state.Take(12, -3) && state.Has(12) == 3, "negative take preserves original unchecked contract");
        state = EmptyState();
        Check(state.RebSpent113(4) == 0 && state.rebSpent113 == null, "missing rebirth counter read");
        state.RebSpend113(4, -1);
        Check(state.rebSpent113 != null && state.rebSpent113.Count == 0, "rebirth negative new entry initializes list only");
        state.RebSpend113(4, 8); state.RebSpend113(4, -10);
        Check(state.RebSpent113(4) == 0 && state.rebSpent113.Count == 1, "rebirth subtract clamps in existing entry");
        state.RebSpend113(4, int.MaxValue); state.RebSpend113(4, 1);
        Check(state.RebSpent113(4) == 0, "rebirth wrapping addition");

        state = EmptyState();
        var hero = new OriginalState.HeroState();
        Check(hero.lv == 1 && hero.strengthenLimit == 20 && hero.equips.Length == 6 && hero.runes.Length == 15 && hero.crystals.Length == 3, "native hero-state defaults");
        state.heroes = new List<OriginalState.HeroState> { hero };
        Check(state.Worn(0) == 24, "worn does not silently filter empty item ID");
        hero.equips = new[] { 4, 4 }; hero.runes = new[] { 4 }; hero.crystals = null;
        state.inv = new List<OriginalState.Count> { Entry(4, 2) };
        Check(state.Worn(4) == 3 && state.Free(4) == -1, "worn includes all equipment types and free is not clamped");
        state.heroes.Add(new OriginalState.HeroState { equips = null, runes = null, crystals = new[] { 4 } });
        Check(state.Worn(4) == 4, "worn skips null equipment arrays");
        state.heroes.Add(null);
        Check(ThrowsNull(() => state.Worn(4)), "worn rejects null hero entry");
        state.heroes = null;
        Check(ThrowsNull(() => state.Worn(4)), "worn does not repair missing hero list");

        state = EmptyState(); state.inv = new List<OriginalState.Count>();
        state.Grant(null); state.Grant(""); state.Grant("unknown,40;Money,100;badterm");
        Check(state.gold == 0 && state.inv.Count == 0, "reward parser null, unknown and case sensitivity");
        state.Grant(" money ,100;money,-10;rmb,9;power,2;hp,3;exp,4;teamExp,5");
        Check(state.gold == 90 && state.diamond == 9 && state.stamina == 5 && state.teamExp == 9, "reward kinds and signed amounts");
        state.Grant("item,12;item,12,-5;item,no,3;item,8938,2");
        Check(state.Has(12) == 2 && state.Has(8007) == 2 && state.inv.Count == 2, "reward item minimum quantity and card alias");
        state.Grant("vip,99"); Check(state.vip == 16, "reward VIP cap");
        state.Grant("vip,3"); Check(state.vip == 16, "reward VIP never lowers current value");
        state.vip = -10; state.Grant("vip,-3"); Check(state.vip == -3, "reward VIP preserves native negative-state edge");
        state.Grant("item,12,8;item,12"); Check(state.Has(12) == 11, "optional reward quantity does not leak previous term");
        Check(!state.watch12 && state.dlog113 == null, "grant does not implicitly save or watch currency");

        state = EmptyState(); state.gold = 1000; state.diamond = 100;
        var watch = (Action)Delegate.CreateDelegate(typeof(Action), state,
            typeof(OriginalState).GetMethod("Watch12", BindingFlags.Instance | BindingFlags.NonPublic));
        watch();
        Check(state.watch12 && state.seenDiamond12 == 100 && state.seenGold12 == 1000 && state.diamondSpent12 == 0 && state.goldGot12 == 0, "watch baseline uses current values without recording a gain");
        Check(state.dlog113 == null && state.life12 == null && state.day12 == null, "initial watch does not allocate logs or counters");
        OriginalState.Ctx113 = "shop"; state.gold = 1500; state.diamond = 80; watch();
        Check(state.diamondSpent12 == 20 && state.Life12(32) == 20 && state.Day12(32) == 20 && state.goldGot12 == 500, "watch spending and gained gold");
        Check(state.dlog113.Count == 1 && state.dlog113[0].EndsWith("|-20|80|shop"), "diamond log records signed difference, current balance and context");
        state.gold = 1400; state.diamond = 100; watch();
        Check(state.diamondSpent12 == 20 && state.goldGot12 == 500 && state.dlog113[1].EndsWith("|20|100|shop"), "refunds and gold losses do not undo lifetime counters");
        watch(); Check(state.dlog113.Count == 2, "unchanged diamond does not duplicate log");
        state.dlog113.Clear();
        for (int i = 0; i < 300; i++) state.dlog113.Add("old-" + i);
        OriginalState.Ctx113 = null; state.diamond++; watch();
        Check(state.dlog113.Count == 300 && state.dlog113[0] == "old-1" && state.dlog113[299].EndsWith("|1|101|"), "diamond history trims oldest entries and accepts null context");
        state = EmptyState(); state.diamond = (long)int.MaxValue + 50;
        watch = (Action)Delegate.CreateDelegate(typeof(Action), state,
            typeof(OriginalState).GetMethod("Watch12", BindingFlags.Instance | BindingFlags.NonPublic));
        watch(); state.diamond = 0; watch();
        Check(state.diamondSpent12 == (long)int.MaxValue + 50 && state.Life12(32) == int.MaxValue, "watch preserves 64-bit spent total and caps counter increment");

        state = EmptyState(); state.team = new[] { 2, 1 }; state.partnerSlots = new List<OriginalState.Count> {
            Entry(10, 80), Entry(20, 90), Entry(21, 91), Entry(29, 99), Entry(27, 0), Entry(21, 92)
        };
        var oldSlots = state.partnerSlots; var oldEntry = state.partnerSlots[1];
        Check(state.Partner(999, 0) == 90 && state.Partner(111, 1) == 91, "partner migration prioritizes first main-team hero, public hero argument is unused");
        Check(Object.ReferenceEquals(oldSlots, state.partnerSlots) && !Object.ReferenceEquals(oldEntry, state.partnerSlots[0]) && oldEntry.id == 20, "partner migration clears list in place and clones entries");
        Check(state.partnerShared19 && state.partnerSlots.Count == 3 && state.partnerSlots[2].n == 92, "partner migration filters slot range/nonpositive values but preserves duplicates");
        state.SetPartner(999, 1, 44);
        Check(state.Partner(2, 1) == 44 && state.partnerSlots[2].n == 92, "partner setter changes first shared duplicate");
        state.SetPartner(1, -2, -3);
        Check(state.Partner(8, -2) == -3, "partner setter does not invent slot/value restrictions");
        state.SetPartner(1, 3, 2);
        Check(state.Partner(1, 3) == 0 && state.partnerSlots[state.partnerSlots.Count - 1].n == 0, "partner currently in main team is cleared on read");
        state = EmptyState(); state.partnerSlots = new List<OriginalState.Count> { Entry(30, 66), Entry(20, 55) };
        Check(state.Partner(1, 0) == 66, "partner migration falls back to first positive legacy group without a main team");
        state = EmptyState(); state.team = new[] { 2, 3 }; state.partnerSlots = new List<OriginalState.Count> { Entry(28, 66), Entry(30, 55) };
        Check(state.Partner(1, 0) == 0 && state.partnerSlots.Count == 0, "native selection considers invalid legacy slot before the copy-range filter");
        state = EmptyState(); state.partnerSlots = new List<OriginalState.Count> { Entry(0, 66) };
        Check(state.Partner(1, 0) == 0 && state.partnerSlots.Count == 0, "unmarked shared-looking data is treated as old schema");
        state = EmptyState(); state.partnerShared19 = true;
        Check(state.Partner(1, 0) == 0 && state.partnerSlots != null, "already-migrated null list is repaired");
        state.partnerSlots.Add(null);
        Check(ThrowsNull(() => state.Partner(1, 0)), "partner null entry failure preserved");

        state = new OriginalState();
        var second = new OriginalState();
        Check(state.gold == 2000000000L && state.diamond == 10000 && state.stamina == 240 && state.energy == 80, "native constructor currency and packed stamina/energy stores");
        Check(state.servantLv == 1 && state.servantHpQ == 60 && state.servantAtkQ == 60 && state.teamLevel == 60, "native packed servant defaults");
        Check(state.team.Length == 5 && string.Join(",", state.team) == "10001,10002,10003,10004,10005", "metadata FieldRva default team");
        Check(state.pv113 == 1 && state.spendDay113 == "" && !state.luckPts113, "constructor save version flags");
        Check(state.adventureLv == 60 && state.adventureEnergy == 80 && state.trainPoints == 500, "constructor progression differs from release seed");
        Check(state.allianceLv == 1 && state.karinFloor == 1 && state.ribbonStage == 1 && state.hatchOpen == 1, "constructor unlocked floor defaults");
        Check(state.universeRank13 == 128 && state.wmRank == 5000 && state.wdhRank == 2000, "three independent native rank defaults");
        Check(state.wbHp15 == 500000000L && state.patrolTask == -1 && state.babidiLeft == 5, "native patrol and boss defaults");
        Check(state.unionIcon15 == 7553 && state.unionJoinWay15 == 1 && state.unionJoinLv15 == 30 && state.unionNotice15 == "", "packed union defaults");
        Check(state.unionDeputy15.Count == 1 && state.unionDeputy15[0] == "KameHouse" && state.servantGrowQ15 == 60, "constructor deputy and servant growth");
        Check(state.lhBase113 == -1 && state.lhBase2_113 == -1 && state.rankName13 == "" && state.unionName17 == "", "native sentinel and empty strings");
        Check(state.teamPow19.Length == 0 && state.teamGrade19.Length == 0, "empty constructor arrays remain allocated");
        string[] arrayNames = { "planetHero", "planetStart", "pokeBox", "trainAtkLv5", "trainAtkExp5", "trainHpLv5", "trainHpExp5", "jssgwUsed15", "jssgwBought15", "patrolAtt15", "ubDead15", "ubTaken15", "ubHit15", "ubDraw15", "ribbonHold", "ribbonCollect", "ribbonLostAt", "karinBuffN", "ribbonAtt", "ribbonChange" };
        int[] lengths = { 4, 4, 3, 5, 5, 5, 5, 5, 5, 30, 4, 4, 40, 40, 22, 22, 22, 9, 22, 22 };
        for (int i = 0; i < arrayNames.Length; i++)
        {
            var field = typeof(OriginalState).GetField(arrayNames[i]);
            var value = (Array)field.GetValue(state);
            Check(value.Length == lengths[i] && !Object.ReferenceEquals(value, field.GetValue(second)), arrayNames[i] + " native allocation length and per-save ownership");
        }
        foreach (FieldInfo field in typeof(OriginalState).GetFields(BindingFlags.Public | BindingFlags.Instance))
            if (field.FieldType.IsGenericType && field.FieldType.GetGenericTypeDefinition() == typeof(List<>))
                Check(field.GetValue(state) != null && !Object.ReferenceEquals(field.GetValue(state), field.GetValue(second)), field.Name + " constructor list is initialized and private to each save");

        Console.WriteLine(checks + " reconstructed OriginalState core checks passed; persistence/seed dependencies staged, no game/iOS execution");
    }
}
