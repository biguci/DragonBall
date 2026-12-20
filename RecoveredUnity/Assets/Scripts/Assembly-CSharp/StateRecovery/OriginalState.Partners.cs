// C#, OriginalState.Partners.cs, Unity 6000.6/iOS; v19 legacy hero-specific slots to shared slots, native RVA 0xE7C0DC.
using System.Collections.Generic;

public sealed partial class OriginalState
{

    private void PartnerShared19()
    {
        if (partnerSlots == null) partnerSlots = new List<Count>();
        if (partnerShared19) return;
        partnerShared19 = true;
        int selected = 0;
        if (team != null)
            foreach (int hero in team)
            {
                if (hero < 1) continue;
                foreach (Count value in partnerSlots)
                    if (value.id >= 10 && value.id / 10 == hero && value.n > 0)
                    {
                        selected = hero;
                        break;
                    }
                if (selected > 0) break;
            }
        if (selected == 0)
            foreach (Count value in partnerSlots)
                if (value.id >= 10 && value.n > 0)
                {
                    selected = value.id / 10;
                    break;
                }
        var migrated = new List<Count>();
        if (selected > 0)
            foreach (Count value in partnerSlots)
                if (value.id >= 10 && value.id / 10 == selected && value.id % 10 <= 7 && value.n > 0)
                    migrated.Add(new Count { id = value.id % 10, n = value.n });
        partnerSlots.Clear();
        partnerSlots.AddRange(migrated);
    }

    public int Partner(int hero, int slot)
    {
        PartnerShared19();
        foreach (Count value in partnerSlots)
            if (value.id == slot)
            {
                if (value.n > 0 && team != null && System.Array.IndexOf(team, value.n) >= 0) value.n = 0;
                return value.n;
            }
        return 0;
    }

    public void SetPartner(int hero, int slot, int other)
    {
        PartnerShared19();
        WriteCounter(ref partnerSlots, slot, other, false);
    }
}
