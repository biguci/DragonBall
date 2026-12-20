// C#, PureNativeChecks.cs, .NET Framework 4.x; isolated native-derived geometry and data checks.
using System;

public static class PureNativeChecks
{
    private static int count;
    private static void Check(bool condition, string name)
    {
        if (!condition) throw new Exception(name);
        count++;
    }
    private static bool Shape(string g, float e, float h, float x, float y, float facing = 1f)
    { return OriginalCombatGeometry.Contains(g, e, h, 0f, 0f, 10f, 10f, x, y, facing); }

    public static void Main()
    {
        var first = new PatrolTask15(); var second = new PatrolTask15();
        Check(first.lv == 1 && first.state == -1 && first.seconds == 60 && first.power == 1000L, "patrol native defaults");
        first.heroes.Add(42);
        Check(second.heroes.Count == 0, "patrol lists are per-instance");
        var mail = new OriginalMail14(); var otherMail = new OriginalMail14();
        mail.attachments.Add(new OriginalMailAttachment14());
        Check(otherMail.attachments.Count == 0, "mail attachment lists are per-instance");
        Check(!mail.read && !mail.claimed && mail.id == null, "mail native zero defaults");
        Check(Shape("team", 0, 0, float.NaN, 0), "team returns before coordinate checks");
        Check(Shape("circle", 5, 0, 13, 14), "target circle includes boundary");
        Check(!Shape("circle", 4, 0, 13, 14), "target circle outside");
        Check(Shape("circlemine", 5, 0, 3, 4), "source circle center differs from target");
        Check(Shape("rect", 5, 4, 5, 2), "rectangle inclusive edges");
        Check(!Shape("rect", 5, 4, -1, 0), "rectangle behind facing");
        Check(Shape("rect", 5, 4, -5, 2, -1), "rectangle mirrors facing");
        Check(!Shape("rect", 5, 4, 3, 2.01f), "rectangle height bound");
        Check(Shape("sector", 5, 90, 1, 1), "sector inclusive angle");
        Check(!Shape("sector", 5, 60, 1, 1), "sector angular rejection");
        Check(Shape("sector", 5, 60, -2, 0, -1), "sector negative facing");
        Check(!Shape("sector", 1, 180, 2, 0), "sector radial rejection");
        Check(Shape("lock", 0, 0, 10.05f, 10), "lock point tolerance");
        Check(!Shape(null, 0, 0, 10.2f, 10), "empty geometry falls back to point");
        Check(Shape("unknown", 0, 0, 10, 10), "unknown geometry falls back to point");
        Check(!Shape("circle", 5, 0, float.NaN, 0), "NaN fails native floating comparison");
        float angle, sign;
        Check(OriginalCocosTransform.TryOrthogonal(45, 45, out angle, out sign) && Math.Abs(angle + 45) < 0.0001f && sign == 1, "orthogonal rotation");
        Check(OriginalCocosTransform.TryOrthogonal(225, 45, out angle, out sign) && sign == -1, "orthogonal reflection");
        Check(!OriginalCocosTransform.TryOrthogonal(1, 0, out angle, out sign) && angle == 0 && sign == 1, "skew rejects with default outputs");
        Check(!OriginalCocosTransform.TryOrthogonal(float.NaN, 0, out angle, out sign) && sign == 1, "unordered comparison returns false");
        string reason;
        Check(!OriginalFusionRules14.Validate(null, null, null, out reason) && reason == "Cần đúng 5 ô nguyên liệu.", "fusion validates slot count first");
        Check(!OriginalFusionRules14.Validate(new int[4], null, null, out reason), "fusion requires exactly five slots");
        Check(!OriginalFusionRules14.Validate(new[] { 1, 0, -1, 2, 3 }, id => 2, null, out reason)
            && reason == "Cần đủ 5 nguyên liệu (đang có 3/5).", "fusion skips empty slots before checking stock");
        var slots = new[] { 1, 1, 1, 2, 2 };
        int stockCalls = 0;
        Check(OriginalFusionRules14.Validate(slots, id => 2, id => { stockCalls++; return id == 1 ? 3 : 2; }, out reason)
            && reason == null && stockCalls == 2 && slots[0] == 1, "fusion counts duplicates and preserves slots");
        Check(!OriginalFusionRules14.Validate(slots, id => 2, id => 2, out reason)
            && reason == "Không đủ nguyên liệu rảnh. Hãy chọn lại.", "fusion stock must cover duplicate quantity");
        Check(!OriginalFusionRules14.Validate(slots, id => id, id => 100, out reason)
            && reason == "Cần 5 nguyên liệu cùng phẩm chất.", "fusion requires matching qualities");
        Check(!OriginalFusionRules14.Validate(slots, id => 0, id => 100, out reason)
            && reason == "Nguyên liệu không hợp lệ.", "fusion rejects invalid quality");
        bool propagated = false;
        try { OriginalFusionRules14.Validate(slots, null, null, out reason); }
        catch (NullReferenceException) { propagated = true; }
        Check(propagated, "fusion preserves delegate exception behavior");
        Check(!OriginalCombatRoles13.Ranged(0, 199f, null), "null description is empty, below ranged threshold");
        Check(OriginalCombatRoles13.Ranged(1, 0f, null), "explicit ranged attack type");
        Check(OriginalCombatRoles13.Ranged(0, 200f, ""), "ranged distance includes boundary");
        Check(OriginalCombatRoles13.Ranged(0, 0f, "TẦM XA") && OriginalCombatRoles13.Ranged(0, 0f, "đánh xa")
            && OriginalCombatRoles13.Ranged(0, 0f, "từ xa"), "Vietnamese ranged descriptions use invariant case conversion");
        Check(!OriginalCombatRoles13.Ranged(0, float.NaN, "cận chiến"), "NaN alone does not imply ranged");
        Check(OriginalCombatRoles13.Reach(true, 100f) == 280f && OriginalCombatRoles13.Reach(true, 400f) == 400f, "ranged minimum reach");
        Check(OriginalCombatRoles13.Reach(false, 0f) == 18f && OriginalCombatRoles13.Reach(false, 500f) == 95f, "melee reach bounds");
        Check(float.IsNaN(OriginalCombatRoles13.Reach(false, float.NaN)), "reach preserves unordered input");
        Check(OriginalCombatRoles13.SpawnX(500f, true, 0) == 395f && OriginalCombatRoles13.SpawnX(500f, true, 1) == 605f, "ranged spawn faces opposing sides");
        Check(OriginalCombatRoles13.SpawnX(500f, false, 0) == 530f && OriginalCombatRoles13.SpawnX(500f, false, -1) == 470f, "all nonzero sides mirror melee spawn");
        Check(OriginalCombatRoles13.SpawnX(-1000f, false, 0) == 140f && OriginalCombatRoles13.SpawnX(2000f, false, 0) == 1140f, "spawn clamps to native arena bounds");
        Check(!OriginalCombatRoles13.Retreat(true, 0f, 0f) && !OriginalCombatRoles13.Retreat(false, float.NaN, float.NaN), "supplied native build never retreats");
        Check(OriginalUiLayout142.RelativePivot(100f, 80f, 0.5f, 20f, 2f) == 40f, "pivot includes frame scale");
        Check(OriginalUiLayout142.RelativePivot(100f, 80f, 0.5f, 20f, -2f) == 0f, "negative frame scale preserves signed pivot");
        Check(OriginalUiLayout142.VisualRatio(100f, -2f, 50f, 2f) == 2f, "visual ratio ignores reflection sign");
        Check(OriginalUiLayout142.VisualRatio(100f, 1f, 0.0001f, 1f) == 1f, "authored scale threshold is inclusive");
        Check(OriginalUiLayout142.VisualRatio(100f, 1f, float.NaN, 1f) == 1f, "unordered denominator uses native fallback");
        Check(float.IsNaN(OriginalUiLayout142.VisualRatio(float.NaN, 1f, 50f, 1f)), "unordered numerator is retained");
        Check(OriginalUiLayout142.HistoryContentHeight(-1) == 385f && OriginalUiLayout142.HistoryContentHeight(9) == 385f
            && OriginalUiLayout142.HistoryContentHeight(10) == 410f, "history minimum height and first expanding row");
        Check(OriginalUiLayout142.HistoryContentHeight(int.MaxValue) == 385f, "history preserves native 32-bit wraparound");
        Check(OriginalUiLayout142.HistoryRowY(-1) == -60f && OriginalUiLayout142.HistoryRowY(1) == -95f, "history row origin and pitch");
        Check(OriginalUiLayout142.HistoryRowY(int.MaxValue) == (float)2147483623, "row position preserves native 32-bit wraparound");
        Console.WriteLine(count + " native-derived checks passed; no Unity/iOS execution");
    }
}
