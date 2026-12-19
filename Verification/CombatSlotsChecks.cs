// C# 5+, CombatSlotsChecks.cs, .NET Framework 4.x; native-derived slot-array checks.
using System;

// This fixture models only Vector2 value storage and is excluded from Unity Assets.
namespace UnityEngine
{
    public struct Vector2
    {
        public float x;
        public float y;
        public Vector2(float x, float y) { this.x = x; this.y = y; }
    }
}

public static class CombatSlotsChecks
{
    public static int Main()
    {
        UnityEngine.Vector2[][] slots = { OriginalCombatRules.StageSlots(),
            OriginalCombatRules.PvpPlayerSlots(), OriginalCombatRules.PvpEnemySlots() };
        float[][] expected = { new float[] {350,350,350,220,150,440,150,150,150,150},
            new float[] {320,410,320,310,160,460,160,260,0,360},
            new float[] {960,310,1120,410,1120,310,1120,210,1120,310} };
        for (int group = 0; group < 3; ++group)
        {
            if (slots[group].Length != 5)
                return 1;
            for (int i = 0; i < 5; ++i)
                if (slots[group][i].x != expected[group][i * 2] || slots[group][i].y != expected[group][i * 2 + 1])
                    return 1;
        }
        slots[0][0].x = 999;
        if (OriginalCombatRules.StageSlots()[0].x != 350)
            return 1;
        Console.WriteLine("15 native-derived Vector2 slots and fresh-array behavior passed; no Unity execution");
        return 0;
    }
}
