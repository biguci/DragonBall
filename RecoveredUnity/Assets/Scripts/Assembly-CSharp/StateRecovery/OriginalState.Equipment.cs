// C#, OriginalState.Equipment.cs, Unity 6000.6/iOS; native HeroState data and equipment usage, staged outside Assets.
using System;
using System.Collections.Generic;

public sealed partial class OriginalState
{
    [Serializable]
    public class HeroState
    {
        public int id;
        public int lv = 1;
        public int star;
        public int rebirth;
        public int luck;
        public int strengthenLv;
        public int strengthenLimit = 20;
        public int[] equips = new int[6];
        public int[] runes = new int[15];
        public int[] crystals = new int[3];
    }

    public int Worn(int itemId)
    {
        int n = 0;
        foreach (HeroState hero in heroes)
        {
            if (hero.equips != null)
                foreach (int item in hero.equips) if (item == itemId) n = unchecked(n + 1);
            if (hero.runes != null)
                foreach (int item in hero.runes) if (item == itemId) n = unchecked(n + 1);
            if (hero.crystals != null)
                foreach (int item in hero.crystals) if (item == itemId) n = unchecked(n + 1);
        }
        return n;
    }

    public int Free(int itemId) { return unchecked(Has(itemId) - Worn(itemId)); }
}
