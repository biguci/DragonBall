// C#, OriginalBattleSettlement.cs, Unity 6000.6/iOS; native RVAs 0xE555C8-0xE55740, thresholds at 0x4EF4A0.
public sealed class OriginalBattleSettlement
{
    public const float WinDelay = 3.8f;
    public const float LoseDelay = 2.2f;

    public bool Armed { get; private set; }
    public bool Resolving { get; private set; }
    public bool Completed { get; private set; }
    public bool Won { get; private set; }
    public int DamageEvents { get; private set; }
    public float Elapsed { get; private set; }

    public bool Arm(int players, int enemies)
    {
        Cancel();
        Armed = players > 0 && enemies > 0;
        return Armed;
    }

    public void RegisterDamage()
    {
        if (Armed && !Resolving && !Completed) DamageEvents = unchecked(DamageEvents + 1);
    }

    public bool TryResolve(bool win)
    {
        if (!Armed || Resolving || Completed || (win && DamageEvents == 0)) return false;
        Won = win;
        Elapsed = 0;
        Resolving = true;
        return true;
    }

    public bool Advance(float seconds)
    {
        if (!Resolving || seconds <= 0 || Completed || float.IsNaN(seconds) || float.IsInfinity(seconds)) return false;
        Elapsed += seconds;
        if (Elapsed < (Won ? WinDelay : LoseDelay)) return false;
        Resolving = false;
        Completed = true;
        return true;
    }

    public void Cancel()
    {
        Armed = false;
        Resolving = false;
        Completed = false;
        Won = false;
        DamageEvents = 0;
        Elapsed = 0;
    }
}
