// C#, SettlementChecks.cs, .NET Framework 4.x; original combat-result lifecycle, invalid deltas and callback-once behavior.
using System;
using System.Reflection;

public static class SettlementChecks
{
    private static int checks;
    private static void Check(bool value, string name)
    {
        if (!value) throw new Exception(name);
        checks++;
    }

    public static void Main()
    {
        var result = new OriginalBattleSettlement();
        Check(!result.Armed && !result.Resolving && !result.Completed && !result.Won && result.Elapsed == 0 && result.DamageEvents == 0, "initial result cannot be accepted");
        result.RegisterDamage();
        Check(result.DamageEvents == 0 && !result.TryResolve(false) && !result.Advance(10), "unarmed callbacks do not produce a result");
        Check(!result.Arm(0, 5) && !result.Arm(5, 0) && !result.Arm(-1, 3), "empty or invalid rosters do not arm settlement");
        Check(result.Arm(1, 1) && result.Armed && !result.Completed, "valid rosters arm settlement");
        Check(!result.TryResolve(true) && !result.Resolving, "winning without a damage event is rejected");
        result.RegisterDamage(); result.RegisterDamage();
        Check(result.DamageEvents == 2, "each fighting damage event is counted");
        Check(result.TryResolve(true) && result.Won && result.Resolving && result.Elapsed == 0, "win starts resolving");
        result.RegisterDamage();
        Check(result.DamageEvents == 2 && !result.TryResolve(false), "resolving freezes result and damage count");
        foreach (float invalid in new[] { 0f, -1f, float.NaN, float.PositiveInfinity, float.NegativeInfinity })
            Check(!result.Advance(invalid) && result.Elapsed == 0 && result.Resolving, "invalid visual delta does not advance settlement");
        Check(!result.Advance(3.799f) && !result.Completed, "win delay has not elapsed");
        Check(result.Advance(0.0011f) && result.Completed && !result.Resolving && result.Won && result.Armed, "win emits completion after 3.8 seconds, preserves armed state");
        float elapsed = result.Elapsed;
        Check(!result.Advance(100) && result.Elapsed == elapsed && !result.TryResolve(true), "completed settlement emits no second completion");
        result.RegisterDamage();
        Check(result.DamageEvents == 2, "late damage callback is ignored");
        Check(result.Arm(1, 3) && !result.Won && result.DamageEvents == 0 && result.Elapsed == 0 && !result.Completed, "rearm clears previous battle state");
        Check(result.TryResolve(false) && !result.Won && result.DamageEvents == 0, "loss may resolve without damage");
        Check(!result.Advance(2.199f) && result.Advance(0.0011f) && result.Completed, "loss uses independent 2.2 second delay");
        result.Cancel();
        Check(!result.Armed && !result.Resolving && !result.Completed && !result.Won && result.DamageEvents == 0 && result.Elapsed == 0, "cancel clears all six values");
        result.Arm(int.MaxValue, int.MaxValue);
        Check(result.TryResolve(false) && result.Advance(float.MaxValue), "large finite frame delta can finish settlement");
        result.Arm(1, 1);
        typeof(OriginalBattleSettlement).GetField("<DamageEvents>k__BackingField", BindingFlags.Instance | BindingFlags.NonPublic).SetValue(result, int.MaxValue);
        result.RegisterDamage();
        Check(result.DamageEvents == int.MinValue && result.TryResolve(true), "native event count wraps and win checks nonzero");
        result.Cancel();
        Check(!result.Advance(4) && !result.TryResolve(false), "cancelled settlement remains inactive");
        Console.WriteLine(checks + " native-derived battle settlement checks passed; no game/iOS execution");
    }
}
