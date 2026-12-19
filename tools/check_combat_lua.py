# Python 3.11+, check_combat_lua.py, Windows/macOS; isolated recovered Lua behavior checks.
"""Run isolated formula checks on the actual runtime TextAsset; no game process is executed."""
import json
import math
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))
from lupa import LuaRuntime


def main():
    lua = LuaRuntime(unpack_returned_tuples=True)
    source = ROOT / "RecoveredUnity/Assets/Resources/originalcombatlua/battle_skill.txt"
    lua.execute(source.read_text(encoding="utf-8"))
    tests = []

    def check(name, actual, expected):
        passed = math.isclose(actual, expected, rel_tol=1e-6, abs_tol=1e-6)
        tests.append({"name": name, "actual": actual, "expected": expected, "passed": passed})

    globals_ = lua.globals()
    check("critical multiplier", globals_.battle_getAttackCritRatio_C2L(), 2)
    attack_mp, kill_mp = globals_.battle_getAttackMpValue_C2L()
    check("attack MP", attack_mp, 20)
    check("kill MP", kill_mp, 40)
    make_message = lua.eval("""function(hit, dodge, armor, ignore, attack)
        return {
            getAttackFightData = function() return {hit=hit, dodgeRate=0, critRate=100, tenacity=0} end,
            getAimFightData = function() return {hit=0, dodgeRate=dodge, critRate=0, tenacity=0} end,
            getAimArmorBySkillType = function() return armor end,
            getAttackIgnoreBySkillType = function() return ignore end,
            getAttackBySkillType = function() return attack end
        }
    end""")
    formula = globals_.battle_formula_pk_C2L
    check("runtime hit floor differs from old source", formula(make_message(0, 10000, 0, 0, 100), 1), 60)
    check("hit >= dodge is guaranteed hit", formula(make_message(100, 100, 0, 0, 100), 1), 101)
    check("critical chance", formula(make_message(0, 0, 0, 0, 100), 2), 50)
    check("armor absorption", formula(make_message(0, 0, 100, 0, 100), 3), 50)
    check("penetration above armor", formula(make_message(0, 0, 50, 100, 100), 3), 150)
    check("healing scales with attack", formula(make_message(0, 0, 0, 0, 100), 5), 90)
    report = {"runtime": lua.lua_implementation, "scope": "Lua-only fixtures; not MoonSharp, Unity, iOS or gameplay validation", "checks": tests}
    (ROOT / "reports/combat-lua-checks.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    failed = sum(not t["passed"] for t in tests)
    print(f"{len(tests) - failed}/{len(tests)} isolated Lua checks passed")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
