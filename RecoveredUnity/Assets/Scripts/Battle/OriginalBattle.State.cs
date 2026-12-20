// C#, OriginalBattle.State.cs, Unity 6000.6/iOS; reviewed result accessors, unit predicates and range checks, staged outside Assets.
using UnityEngine;

public sealed partial class OriginalBattle : MonoBehaviour
{
    public enum Phase { Loading, Preparing, Fighting, Resolving, Finished, Invalid }

    public Phase phase { get; private set; }
    public string failure { get; private set; }
    private readonly OriginalBattleSettlement settlement = new OriginalBattleSettlement();
    public int[] foeHeroes;
    public bool paused;
    public bool over;
    private float timeLeft;

    public bool Won { get { return settlement.Won; } }
    public bool AcceptsResult { get { return phase == Phase.Finished && settlement.Completed; } }
    public int DamageEvents { get { return settlement.DamageEvents; } }
    private bool IsPvp { get { return foeHeroes != null && foeHeroes.Length != 0; } }

    private bool InputAllowed14(Unit u)
    {
        return u != null && u.side == 0 && !u.dead && !u.reserve && !paused && !over
            && (phase == Phase.Preparing || phase == Phase.Fighting);
    }

    private static bool Magic93(OriginalGameData.Hero h)
    {
        return h != null && (h.job == 5300 || h.atkType == 1);
    }

    private static bool Castable19(OriginalCombatData.Skill s)
    {
        return s != null && (!s.passive || (s.ski >= 1 && string.IsNullOrEmpty(s.passiveBuffs)));
    }

    public void AddTime16(float seconds)
    {
        timeLeft += seconds;
    }

    private bool Alive113(Unit o)
    {
        return o != null && !o.dead && !o.reserve;
    }

    private bool InRange113(Unit u, Unit t)
    {
        if (!(Mathf.Abs(t.pos.x - u.pos.x) <= u.range + u.halfW + t.halfW)) return false;
        return Mathf.Abs(t.pos.y - u.pos.y) <= Mathf.Max(60f, u.range * 0.6f);
    }
}
