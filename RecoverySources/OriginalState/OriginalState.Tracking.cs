// C#, OriginalState.Tracking.cs, Unity 6000.6/iOS; native currency observation and reward-expression semantics, staged outside Assets.
using System;
using System.Collections.Generic;

public sealed partial class OriginalState
{

    private void Watch12()
    {
        if (watch12)
        {
            if (seenDiamond12 > diamond)
            {
                long spent = unchecked(seenDiamond12 - diamond);
                diamondSpent12 = unchecked(diamondSpent12 + spent);
                Inc12(32, unchecked((int)Math.Min(int.MaxValue, spent)));
            }
            if (gold > seenGold12) goldGot12 = unchecked(goldGot12 + gold - seenGold12);
            if (diamond != seenDiamond12)
            {
                if (dlog113 == null) dlog113 = new List<string>();
                dlog113.Add(string.Concat(new[] {
                    DateTime.Now.ToString("dd/MM HH:mm:ss"), "|", unchecked(diamond - seenDiamond12).ToString(),
                    "|", diamond.ToString(), "|", Ctx113
                }));
                if (dlog113.Count > 300) dlog113.RemoveRange(0, dlog113.Count - 300);
            }
        }
        else watch12 = true;
        seenDiamond12 = diamond;
        seenGold12 = gold;
    }

    public void Grant(string expr)
    {
        if (string.IsNullOrEmpty(expr)) return;
        foreach (string term in expr.Split(';'))
        {
            string[] values = term.Split(',');
            if (values.Length < 2) continue;
            int amount, quantity = 0;
            int.TryParse(values[1], out amount);
            if (values.Length >= 3) int.TryParse(values[2], out quantity);
            switch (values[0].Trim())
            {
                case "money": gold = unchecked(gold + amount); break;
                case "rmb": diamond = unchecked(diamond + amount); break;
                case "item": Add(amount, Math.Max(1, quantity)); break;
                case "vip": if (amount > vip) vip = Math.Min(amount, 16); break;
                case "hp":
                case "power": stamina = unchecked(stamina + amount); break;
                case "exp":
                case "teamExp": teamExp = unchecked(teamExp + amount); break;
            }
        }
    }
}
