// C# 5+, OriginalBattleLua15.cs, Unity 6000.6.7f1 / MoonSharp 2.0.0; restored Lua combat adapter.
using System;
using MoonSharp.Interpreter;

public sealed class OriginalBattleLua15
{
    public sealed class Flags
    {
        public bool immune;
        public bool locked;
        public bool hidden;
        public bool spend;
        public bool restart;
        public bool clearEffects;
        public bool clearTarget;
        internal Table actor;
        internal Table task;
        internal bool stopped;
    }

    private readonly Script vm;

    private static DynValue Callback(Func<CallbackArguments, DynValue> callback)
    {
        return DynValue.NewCallback((context, args) => callback(args));
    }

    public OriginalBattleLua15(string source)
    {
        if (source == null)
            throw new ArgumentNullException("source");
        vm = new Script(CoreModules.Preset_HardSandbox);
        Table tolua = new Table(vm);
        tolua.Set("cast", Callback(args => args[0]));
        vm.Globals.Set("tolua", DynValue.NewTable(tolua));
        Table hero = new Table(vm);
        hero.Set("HERO_FLAG_SKILL_NO_DAMAGE", DynValue.NewNumber(1));
        hero.Set("HERO_FLAG_SKILL_NO_MOVE", DynValue.NewNumber(2));
        vm.Globals.Set("CHero", DynValue.NewTable(hero));
        vm.DoString(source);
    }

    public float CritMultiplier
    {
        get { return (float)vm.Call(vm.Globals.Get("battle_getAttackCritRatio_C2L")).Number; }
    }

    public float AttackMp
    {
        get { return (float)vm.Call(vm.Globals.Get("battle_getAttackMpValue_C2L")).Tuple[0].Number; }
    }

    public float KillMp
    {
        get { return (float)vm.Call(vm.Globals.Get("battle_getAttackMpValue_C2L")).Tuple[1].Number; }
    }

    public float Formula(int type, float attack, float armor, float ignore,
                         float hit, float dodge, float crit, float tenacity)
    {
        Table attacker = new Table(vm);
        attacker.Set("hit", DynValue.NewNumber(hit));
        attacker.Set("dodgeRate", DynValue.NewNumber(0));
        attacker.Set("critRate", DynValue.NewNumber(crit));
        attacker.Set("tenacity", DynValue.NewNumber(0));
        Table defender = new Table(vm);
        defender.Set("hit", DynValue.NewNumber(0));
        defender.Set("dodgeRate", DynValue.NewNumber(dodge));
        defender.Set("critRate", DynValue.NewNumber(0));
        defender.Set("tenacity", DynValue.NewNumber(tenacity));
        Table message = new Table(vm);
        message.Set("getAttackFightData", Callback(args => DynValue.NewTable(attacker)));
        message.Set("getAimFightData", Callback(args => DynValue.NewTable(defender)));
        message.Set("getAimArmorBySkillType", Callback(args => DynValue.NewNumber(armor)));
        message.Set("getAttackIgnoreBySkillType", Callback(args => DynValue.NewNumber(ignore)));
        message.Set("getAttackBySkillType", Callback(args => DynValue.NewNumber(attack)));
        return (float)vm.Call(vm.Globals.Get("battle_formula_pk_C2L"),
                             DynValue.NewTable(message), DynValue.NewNumber(type)).Number;
    }

    public Flags Begin(int id, int sys, int isStop, int isHideEffect, int isAim,
                       bool selfTarget = false)
    {
        Flags flags = new Flags();
        Table skill = new Table(vm);
        skill.Set("id", DynValue.NewNumber(id));
        skill.Set("isStop", DynValue.NewNumber(isStop));
        skill.Set("isHideEffect", DynValue.NewNumber(isHideEffect));
        skill.Set("isAim", DynValue.NewNumber(isAim));
        Table hero = new Table(vm);
        hero.Set("isGroupA", Callback(args => DynValue.True));
        hero.Set("isGroupB", Callback(args => DynValue.False));
        hero.Set("useMp", Callback(args => {
            flags.spend = sys == 2;
            return DynValue.Nil;
        }));
        hero.Set("setHeroFlag", Callback(args => {
            if (args[1].Number == 1)
                flags.immune = args[2].Boolean;
            else if (args[1].Number == 2)
                flags.locked = args[2].Boolean;
            return DynValue.Nil;
        }));
        hero.Set("setEffectVisible", Callback(args => {
            flags.hidden = !args[1].Boolean;
            return DynValue.Nil;
        }));
        hero.Set("removeEffectByGroupId", Callback(args => {
            flags.clearEffects = true;
            return DynValue.Nil;
        }));
        hero.Set("restartCD", Callback(args => {
            flags.restart = true;
            return DynValue.Nil;
        }));
        hero.Set("getAimTarget", Callback(args => selfTarget ? DynValue.NewTable(hero) : DynValue.Nil));
        hero.Set("setAimActor", Callback(args => {
            flags.clearTarget = true;
            return DynValue.Nil;
        }));
        hero.Set("getServantPerson", Callback(args => DynValue.False));
        Table task = new Table(vm);
        task.Set("getSkillTemplate", Callback(args => DynValue.NewTable(skill)));
        task.Set("isStopped", Callback(args => DynValue.NewBoolean(flags.stopped)));
        task.Set("isShooting", Callback(args => DynValue.True));
        task.Set("getEffectGroupId", Callback(args => DynValue.NewNumber(id)));
        flags.actor = hero;
        flags.task = task;
        vm.Call(vm.Globals.Get("battle_useSkillBegin_C2L"), DynValue.NewTable(hero), DynValue.NewTable(task));
        vm.Call(vm.Globals.Get("battle_useSkillShooting_C2L"), DynValue.NewTable(hero), DynValue.NewTable(task));
        return flags;
    }

    public void End(Flags flags, bool stopped)
    {
        if (flags == null)
            return;
        flags.stopped = stopped;
        vm.Call(vm.Globals.Get("battle_useSkillEnd_C2L"),
                DynValue.NewTable(flags.actor), DynValue.NewTable(flags.task));
        flags.hidden = false;
        flags.immune = false;
    }
}
