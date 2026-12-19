// C# 5+, CombatBridgeChecks.cs, .NET Framework 4.x; isolated MoonSharp and value-array checks.
using System;
using System.IO;

public static class CombatBridgeChecks
{
    private static int passed;

    private static void Check(string name, bool valid)
    {
        if (!valid)
            throw new Exception("FAILED: " + name);
        ++passed;
        Console.WriteLine("PASS " + name);
    }

    private static bool Near(float a, float b)
    {
        return Math.Abs(a - b) < 0.0001f;
    }

    public static int Main(string[] args)
    {
        if (args.Length != 1)
        {
            Console.Error.WriteLine("Usage: CombatBridgeChecks.exe <runtime-battle_skill.txt>");
            return 2;
        }
        try
        {
            OriginalBattleLua15 bridge = new OriginalBattleLua15(File.ReadAllText(args[0]));
            Check("native API critical multiplier", Near(bridge.CritMultiplier, 2));
            Check("native API attack and kill MP", Near(bridge.AttackMp, 20) && Near(bridge.KillMp, 40));
            Check("runtime minimum hit is 60 percent", Near(bridge.Formula(1, 100, 0, 0, 0, 10000, 0, 0), 60));
            Check("hit equals dodge guarantees hit", Near(bridge.Formula(1, 100, 0, 0, 100, 100, 0, 0), 101));
            Check("crit curve", Near(bridge.Formula(2, 100, 0, 0, 0, 0, 100, 0), 50));
            Check("tenacity suppresses crit", Near(bridge.Formula(2, 100, 0, 0, 0, 0, 100, 100), 0));
            Check("armor curve", Near(bridge.Formula(3, 100, 100, 0, 0, 0, 0, 0), 50));
            Check("penetration above armor", Near(bridge.Formula(3, 100, 50, 100, 0, 0, 0, 0), 150));
            Check("healing scale", Near(bridge.Formula(5, 100, 0, 0, 0, 0, 0, 0), 90));

            OriginalBattleLua15.Flags active = bridge.Begin(1001, 2, 1, 1, 1, true);
            Check("begin spends MP for system 2", active.spend);
            Check("begin immunity and movement lock", active.immune && active.locked);
            Check("begin hides effect without restarting CD", active.hidden && !active.restart);
            bridge.End(active, true);
            Check("interrupted skill clears effects", active.clearEffects);
            Check("end restarts cooldown", active.restart);
            Check("end clears immunity lock and hidden flag", !active.immune && !active.locked && !active.hidden);
            Check("self target is cleared when required", active.clearTarget);
            OriginalBattleLua15.Flags ordinary = bridge.Begin(1002, 1, 0, 0, 0);
            Check("ordinary action does not spend MP or lock", !ordinary.spend && !ordinary.immune && !ordinary.locked);
            bridge.End(ordinary, false);
            Check("ordinary end leaves target and effects alone", !ordinary.clearEffects && !ordinary.clearTarget);
            bridge.End(null, false);
            Check("null end is accepted", true);

            Check("pet constructor restores star one", new PetOwn15().star == 1);
            Check("rune constructor restores level one", new RuneLv15().lv == 1);
            Console.WriteLine(passed + "/" + passed + " checks passed; no Unity or iOS execution");
            return 0;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine(error);
            return 1;
        }
    }
}
