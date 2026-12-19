// C# 5+, OriginalCombatRules.cs, Unity 6000.6.7f1; restored from this APK's ARM64 methods.
using UnityEngine;

public static class OriginalCombatRules
{
    // Native method RVAs and rodata values are recorded in reports/restored-csharp.json.
    public static Vector2[] StageSlots()
    {
        return new[] {
            new Vector2(350f, 350f), new Vector2(350f, 220f),
            new Vector2(150f, 440f), new Vector2(150f, 150f),
            new Vector2(150f, 150f)
        };
    }

    public static Vector2[] PvpPlayerSlots()
    {
        return new[] {
            new Vector2(320f, 410f), new Vector2(320f, 310f),
            new Vector2(160f, 460f), new Vector2(160f, 260f),
            new Vector2(0f, 360f)
        };
    }

    public static Vector2[] PvpEnemySlots()
    {
        return new[] {
            new Vector2(960f, 310f), new Vector2(1120f, 410f),
            new Vector2(1120f, 310f), new Vector2(1120f, 210f),
            new Vector2(1120f, 310f)
        };
    }
}
