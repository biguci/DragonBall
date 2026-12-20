// C#, OriginalState.Counters.cs, Unity 6000.6/iOS; reviewed native members staged until the entire OriginalState dependency graph is restored.
using System;
using System.Collections.Generic;

public sealed partial class OriginalState
{
    [Serializable]
    public class Count
    {
        public int id;
        public int n;
    }

    private static int ReadInitializedCounter(ref List<Count> values, int id)
    {
        if (values == null) values = new List<Count>();
        return ReadCounter(values, id);
    }

    private static int ReadCounter(List<Count> values, int id)
    {
        foreach (Count value in values)
            if (value.id == id) return value.n;
        return 0;
    }

    private static void WriteCounter(ref List<Count> values, int id, int n, bool onlyIncrease)
    {
        if (values == null) values = new List<Count>();
        foreach (Count value in values)
            if (value.id == id)
            {
                if (!onlyIncrease || value.n < n) value.n = n;
                return;
            }
        values.Add(new Count { id = id, n = n });
    }

    public int HeroExp(int hero) { return ReadInitializedCounter(ref heroExp, hero); }
    public void SetHeroExp(int hero, int n) { WriteCounter(ref heroExp, hero, n, false); }
    public int Refine(int item) { return ReadInitializedCounter(ref refine, item); }
    public void SetRefine(int item, int n) { WriteCounter(ref refine, item, n, false); }
    public int StarExp(int hero) { return ReadInitializedCounter(ref starExp, hero); }
    public void SetStarExp(int hero, int n) { WriteCounter(ref starExp, hero, n, false); }
    public int Nature(int hero) { return ReadInitializedCounter(ref nature, hero); }
    public void SetNature(int hero, int n) { WriteCounter(ref nature, hero, n, false); }
    public int Forge(int item) { return ReadInitializedCounter(ref forge, item); }
    public void SetForge(int item, int n) { WriteCounter(ref forge, item, n, false); }
    public int StarOf(int stage) { return ReadInitializedCounter(ref stars, stage); }
    public void SetStar(int stage, int n) { WriteCounter(ref stars, stage, n, true); }
    public int ItemLv(int id) { return ReadInitializedCounter(ref itemLv, id); }
    public void SetItemLv(int id, int lv) { WriteCounter(ref itemLv, id, lv, false); }

    public void Roll12()
    {
        int today = (int)(DateTime.Now.Date - new DateTime(2020, 1, 1)).TotalDays;
        if (day12 == null) day12 = new List<Count>();
        if (day12Stamp != today)
        {
            day12Stamp = today;
            day12.Clear();
        }
    }

    private static int Get12(List<Count> values, int id)
    {
        return values == null ? 0 : ReadCounter(values, id);
    }

    private static void Add12(List<Count> values, int id, int n)
    {
        foreach (Count value in values)
            if (value.id == id)
            {
                // The original uses a 64-bit sum and only an upper saturation.
                value.n = unchecked((int)Math.Min(int.MaxValue, (long)value.n + n));
                return;
            }
        values.Add(new Count { id = id, n = n });
    }

    public int Life12(int k) { return Get12(life12, k); }
    public int Day12(int k) { Roll12(); return Get12(day12, k); }

    public void Inc12(int k, int n = 1)
    {
        if (n < 1) return;
        Roll12();
        if (life12 == null) life12 = new List<Count>();
        Add12(life12, k, n);
        Add12(day12, k, n);
    }

    public bool Claimed(int id) { return claimed != null && claimed.Contains(id); }

    public void Claim(int id)
    {
        if (claimed == null) claimed = new List<int>();
        if (!claimed.Contains(id)) claimed.Add(id);
    }

    public int Has(int id) { return ReadCounter(inv, id); }

    public void Add(int id, int n)
    {
        if (id < 1 || n == 0) return;
        if (n > 0 && id == 8938) id = 8007;
        AddNonnegativeCounter(inv, id, n);
    }

    private static void AddNonnegativeCounter(List<Count> values, int id, int n)
    {
        foreach (Count value in values)
            if (value.id == id)
            {
                // Preserve the measured 32-bit ADD then signed MAX, including wraparound.
                value.n = Math.Max(0, unchecked(value.n + n));
                return;
            }
        if (n > 0) values.Add(new Count { id = id, n = n });
    }

    public bool Take(int id, int n)
    {
        int available = Has(id);
        if (available >= n) Add(id, unchecked(-n));
        return available >= n;
    }

    public int RebSpent113(int hid) { return Get12(rebSpent113, hid); }

    public void RebSpend113(int hid, int n)
    {
        if (rebSpent113 == null) rebSpent113 = new List<Count>();
        AddNonnegativeCounter(rebSpent113, hid, n);
    }

    public void MergeCards112()
    {
        int oldCards = Has(8938);
        if (oldCards < 1) return;
        Add(8938, unchecked(-oldCards));
        Add(8007, oldCards);
    }
}
