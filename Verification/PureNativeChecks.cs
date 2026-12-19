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
        Console.WriteLine(count + " native-derived checks passed; no Unity/iOS execution");
    }
}
