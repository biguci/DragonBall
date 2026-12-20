// C#, OriginalBattle.cs, Unity 6000.6/iOS; functional offline campaign port using recovered actor schema, Lua formulas, original stage/skill/animation/effect data.
using System;
using System.Collections.Generic;
using System.Globalization;
using UnityEngine;
using UnityEngine.UI;
public sealed partial class OriginalBattle
{
    [Serializable] private sealed class MonsterStats {public MonStats[] monStats;}
    [Serializable] private sealed class MonStats {public int id,t,aspd,mp,move,range;public int[] v,seq;public string bc,buffs,effects;}
    [Serializable] private sealed class HeroStatsTable {public HeroStatsRow[] heroStats;}
    [Serializable] private sealed class HeroStatsRow {public int id;public int[] v;}
    [Serializable] private sealed class CustomFx {public OriginalFxLib.Skill[] fxSkills;}
    private sealed class BuffState {public OriginalCombatData.Buff definition;public Unit caster;public float remaining,nextTick,shield=float.NaN;public int attacks,damage,hits,rebirths;public bool fired;}
    private sealed class Actor
    {
        public Unit unit;public int level;public string skeleton;public Vector3 scale;public float baseHp,baseAtk,baseDef,baseMove,baseAspd;public readonly float[] cooldowns=new float[7];
        public readonly List<BuffState> buffs=new List<BuffState>();public readonly List<float> hits=new List<float>();public int nextHit;
        public OriginalBattleLua15.Flags flags;public int system;public bool revived;public float[] baseExtras;public float expiresAt=float.PositiveInfinity;public OriginalCustom92.Ult customUltimate;public OriginalCombatData.Skill[] cloneSkills;
    }
    private sealed class TimedFx {public float remaining;public OriginalFxLib.Ref data;public Unit owner;public bool screen;public bool flip;}
    private sealed class LiveFx {public OfflineEffectPlayer effect;public Unit owner;public string bone;public Vector2 offset;public bool follow;}
    private readonly List<Unit> units=new List<Unit>();
    private readonly Dictionary<Unit,Actor> actors=new Dictionary<Unit,Actor>();
    private readonly List<string> waves=new List<string>();
    private readonly List<TimedFx> pendingFx=new List<TimedFx>();
    private readonly List<LiveFx> liveFx=new List<LiveFx>();
    private readonly Dictionary<int,MonStats> monsterStats=new Dictionary<int,MonStats>();
    private readonly Dictionary<int,int[]> heroStats=new Dictionary<int,int[]>();
    private readonly HashSet<string> unsupportedCommands=new HashSet<string>();
    private OriginalBattleLua15 lua;
    private Font uiFont;
    private RectTransform arena,actorLayer,effectLayer,hud;
    private Text heading,message;
    private bool resultSent,begun;
    private int wave,resultStars;
    private float elapsed;
    public OriginalGameData data;
    public OriginalGameData.Stage stage;
    public Action<int> onWin;
    public Action onLose;
    public Action<string> onError;
    public Action onClose;
    public bool autoUltimate=true;
    public float simulationSpeed=1;
    public IReadOnlyList<Unit> Units {get {return units;}}
    public int WaveNumber {get {return wave;}}
    public float RemainingTime {get {return timeLeft;}}
    public float Elapsed {get {return elapsed;}}
    public int EffectSpawns {get;private set;}
    public int ResultStars {get {return resultStars;}}
    public IEnumerable<string> UnsupportedCommands {get {return unsupportedCommands;}}
    public void Begin(int[] team)
    {
        if(begun) throw new InvalidOperationException("Create a fresh battle instance for each entry");begun=true;
        phase=Phase.Loading;failure=null;
        try
        {
            if(data==null || stage==null) throw new InvalidOperationException("Campaign data/stage was not assigned");
            var source=Resources.Load<TextAsset>("originalcombatlua/battle_skill");if(!source) throw new InvalidOperationException("Original combat Lua missing");lua=new OriginalBattleLua15(source.text);
            var monsters=JsonUtility.FromJson<MonsterStats>(Resources.Load<TextAsset>("originaldata/v12").text);
            if(monsters.monStats!=null) foreach(var row in monsters.monStats) monsterStats[row.id]=row;
            var heroes=JsonUtility.FromJson<HeroStatsTable>(Resources.Load<TextAsset>("originaldata/v11").text);
            if(heroes.heroStats!=null) foreach(var row in heroes.heroStats) heroStats[row.id]=row.v;
            var custom=JsonUtility.FromJson<CustomFx>(Resources.Load<TextAsset>("originaldata/custom_heroes").text);
            if(custom!=null && custom.fxSkills!=null) foreach(var skill in custom.fxSkills) OriginalFxLib.AddHeroSkill(skill);
            BuildView();
            var slots=OriginalCombatRules.StageSlots();
            for(int i=0;i<Math.Min(team.Length,slots.Length);i++)
            {
                if(team[i]==0) continue;var hero=data.HeroById(team[i]);if(hero==null) throw new InvalidOperationException("Unknown player hero "+team[i]);
                var saved=OriginalState.Current.Hero(hero.id,data);
                float growth=OriginalProgression13.Growth(saved.star,saved.lv,saved.strengthenLv,saved.rebirth);
                var u=new Unit {side=0,index=i,name=hero.name,hero=hero,star=saved.star,rebirth=saved.rebirth,maxHp=hero.hp*growth,hp=hero.hp*growth,atk=hero.atk*growth*OriginalGameData.AtkK(hero),def=hero.def,photo=hero.head,move=hero.move>0?hero.move:128};
                var normal=data.SkillOf(hero,1);u.ranged=OriginalCombatRoles13.Ranged(hero.atkType,normal==null?18:normal.range,hero.desc);
                u.range=OriginalCombatRoles13.Reach(u.ranged,normal==null?18:normal.range);u.pos=new Vector2(OriginalCombatRoles13.SpawnX(slots[i].x,u.ranged,0),slots[i].y);
                u.aspd=hero.aspd>0?hero.aspd:100;u.mp=0;u.maxMp=hero.mp>0?hero.mp:450;u.magic=Magic93(hero);
                u.seq=hero.seq;SpawnActor(u,hero.anim,saved.lv);
                int[] stats;if(heroStats.TryGetValue(hero.id,out stats)) ApplyStats(u,stats);
                ApplyEquipment(u,saved);CreateHeadButton(u,i);
            }
            foreach(string item in (stage.waves??"").Split(';')) if(!string.IsNullOrWhiteSpace(item)) waves.Add(item.Trim());
            if(waves.Count==0) throw new InvalidOperationException("Stage contains no wave records");
            timeLeft=0;
            foreach(string item in waves) {var f=item.Split(':');float seconds;if(f.Length>=3 && float.TryParse(f[0],NumberStyles.Float,CultureInfo.InvariantCulture,out seconds) && seconds>0) timeLeft+=seconds;}
            if(timeLeft<=0) timeLeft=90;
            SpawnWaveOffline();int players=AliveCount(0),enemies=AliveCount(1);
            if(!settlement.Arm(players,enemies)) throw new InvalidOperationException("Battle requires live players and actual enemies");
            phase=Phase.Fighting;
            foreach(var unit in units.ToArray()) if(unit.hero!=null) for(int system=1;system<=7;system++) {var skill=SkillOffline(unit,system);if(skill!=null && skill.passive && skill.learn<=actors[unit].level) ExecuteCommands(unit,unit,skill.passiveBuffs);}
            UpdateHud();
        }
        catch(Exception e) {InvalidOffline(e.Message);Debug.LogException(e);}
    }
    private void SpawnActor(Unit u,string skeletonId,int level)
    {
        if(u.maxHp<=0 || u.atk<0 || !IsFinite(u.maxHp) || !IsFinite(u.atk)) throw new FormatException("Invalid actor stats");
        u.g=OriginalSpineGraphic.Create(actorLayer,skeletonId,"stand",u.hero!=null && u.hero.sps>0?u.hero.sps/100f:1);
        u.g.simulationDriven=true;u.r=u.g.rectTransform;u.r.localScale=new Vector3(u.side==0?Mathf.Abs(u.r.localScale.x):-Mathf.Abs(u.r.localScale.x),u.r.localScale.y,u.r.localScale.z);
        u.top=u.g.Top()*Mathf.Abs(u.r.localScale.y);u.halfW=Mathf.Clamp(u.g.Bounds().width*Mathf.Abs(u.r.localScale.x)*.25f,20,65);
        units.Add(u);actors.Add(u,new Actor {unit=u,level=level,skeleton=skeletonId,scale=u.r.localScale,baseHp=u.maxHp,baseAtk=u.atk,baseDef=u.def,baseMove=u.move,baseAspd=u.aspd});
        CaptureStats(actors[u]);CreateBars(u);PlaceOffline(u);
    }
    private static bool IsFinite(float value) {return !float.IsNaN(value) && !float.IsInfinity(value);}
    private static void ApplyStats(Unit u,int[] v)
    {if(v==null || v.Length<9)return;u.ign=v[0];u.mign=v[1];u.mdef=v[2];u.crit=v[3];u.dodge=v[4];u.ten=v[5];u.hit=v[6];u.suck=v[7];u.rebound=v[8];}
    private void ApplyEquipment(Unit u,OriginalState.HeroState saved)
    {
        int category=0;
        foreach(int[] slots in new[]{saved.equips,saved.runes,saved.crystals})
        {
            if(slots!=null)for(int index=0;index<slots.Length;index++)
            {
                int id=slots[index];
                if(id==0)continue;var item=data.AnyItemById(id);if(item==null)continue;
                string attributes=item.attrs;float multiplier=category==1?OfflineInventory.RuneMultiplier(OriginalState.Current,saved.id,index):1;
                if(category==2){int level=Math.Max(1,OriginalState.Current.ItemLv(id));var crystal=Array.Find(data.crystalLevels,c=>c.id==id && c.lv==level);attributes=crystal==null?"":crystal.attrs;}
                foreach(var command in OriginalNativeCommands141.Read(attributes))if(command.Length>=2)
                {string value=command[1];if(multiplier!=1 && !value.EndsWith("%",StringComparison.Ordinal))value=(OriginalNativeCommands141.Number(value)*multiplier).ToString(CultureInfo.InvariantCulture);ApplyAttribute(u,command[0],value,false);}
            }
            category++;
        }
        CaptureStats(actors[u]);u.hp=u.maxHp;
    }
    private void SpawnWaveOffline()
    {
        if(wave>=waves.Count) return;
        string raw=waves[wave++];var fields=raw.Split(':');if(fields.Length<3) throw new FormatException("Malformed stage wave");
        int before=units.Count;
        foreach(string record in fields[2].Split('|'))
        {
            if(string.IsNullOrWhiteSpace(record)) continue;var f=record.Split(',');int id;float x,y;
            if(f.Length<3 || !int.TryParse(f[0],out id) || !float.TryParse(f[1],NumberStyles.Float,CultureInfo.InvariantCulture,out x) || !float.TryParse(f[2],NumberStyles.Float,CultureInfo.InvariantCulture,out y)) throw new FormatException("Malformed monster spawn "+record);
            var monster=data.MonsterById(id);if(monster==null) throw new InvalidOperationException("Monster definition missing: "+id);
            var u=new Unit {side=1,index=units.Count,name=monster.name,mon=monster,maxHp=monster.hp,hp=monster.hp,atk=monster.atk,def=monster.def,move=monster.move>0?monster.move:128,boss=monster.boss!=0,photo=monster.photo,pos=new Vector2(x,y)};
            var normal=OriginalCombatData.MonsterSkill(id,0);u.ranged=OriginalCombatRoles13.Ranged(0,normal==null?18:normal.range,monster.name);u.range=OriginalCombatRoles13.Reach(u.ranged,normal==null?18:normal.range);
            MonStats row;if(monsterStats.TryGetValue(id,out row)){ApplyStats(u,row.v);u.aspd=row.aspd>0?row.aspd:100;u.maxMp=row.mp>0?row.mp:450;u.mp=0;if(row.move>0)u.move=row.move;if(row.range>0)u.range=OriginalCombatRoles13.Reach(u.ranged,row.range);u.seq=row.seq;}
            u.pos.x=OriginalCombatRoles13.SpawnX(u.pos.x,u.ranged,1);SpawnActor(u,monster.anim,monster.lv);
        }
        if(units.Count==before) throw new InvalidOperationException("Wave contains no actual monsters");
    }
    private void Update() {try{AdvanceOffline(Time.deltaTime*simulationSpeed);}catch(Exception e){InvalidOffline(e.Message);Debug.LogException(e);}}
    public void AdvanceOffline(float seconds)
    {
        if(seconds<0 || !IsFinite(seconds) || paused || phase==Phase.Invalid || phase==Phase.Finished || phase==Phase.Loading) return;
        // Fixed-size simulation steps keep hits/wave progression independent of render frame rate.
        while(seconds>0) {float dt=Mathf.Min(seconds,1f/30f);TickOffline(dt);seconds-=dt;if(phase==Phase.Finished || phase==Phase.Invalid)break;}
    }
    private void TickOffline(float dt)
    {
        foreach(var u in units)
        {
            if(u.g && (spot==null || ReferenceEquals(u,spot) || phase!=Phase.Fighting)) u.g.Advance(dt);
            if(u.dead){u.deadT+=dt;if(u.deadT>u.g.Duration(u.act)+.5f)u.r.gameObject.SetActive(false);}
        }
        AdvanceEffects(dt);
        if(phase==Phase.Resolving)
        {
            if(settlement.Advance(dt)) CompleteOffline();UpdateHud();return;
        }
        if(phase!=Phase.Fighting) return;
        elapsed+=dt;if(spot==null)timeLeft=Mathf.Max(0,timeLeft-dt);else spotRemaining-=dt;
        foreach(var actor in new List<Actor>(actors.Values))if(!actor.unit.dead && elapsed>=actor.expiresAt)KillOffline(actor.unit,null,false);
        for(int i=0;i<units.Count;i++)
        {
            var u=units[i];if(u.dead || u.reserve)continue;
            if(spot!=null && !ReferenceEquals(u,spot))continue;
            var actor=actors[u];TickBuffs(actor,dt);
            for(int s=0;s<actor.cooldowns.Length;s++) actor.cooldowns[s]=Mathf.Max(0,actor.cooldowns[s]-dt);
            if(u.acting)
            {
                u.actT+=dt;
                if(actor.customUltimate!=null && u.actT>=actor.customUltimate.charge)u.charging=false;
                while(actor.nextHit<actor.hits.Count && u.actT>=actor.hits[actor.nextHit]) {actor.nextHit++;HitOffline(u,actor.hits.Count);}
                if(u.actT>=u.actDur) EndCast(actor);
            }
            else StepOffline(actor,dt);
            PlaceOffline(u);UpdateBars(u);
        }
        SeparateOffline();
        if(spot!=null && (spotRemaining<=0 || spot.dead || !spot.acting))EndSpotOffline();
        int players=AliveCount(0),enemies=AliveCount(1);
        if(players==0 || timeLeft<=0) FinishOffline(false);
        else if(enemies==0 && spot==null) {if(wave<waves.Count)SpawnWaveOffline();else FinishOffline(true);}
        UpdateHud();
    }
    private Unit NearestOffline(Unit source,bool ally=false)
    {
        Unit best=null;float distance=float.PositiveInfinity;
        foreach(var u in units)
        {
            if(u.dead || u.reserve || (ally ? u.side!=source.side : u.side==source.side))continue;
            float d=(u.pos-source.pos).sqrMagnitude;if(d<distance){distance=d;best=u;}
        }
        return best;
    }
    private void StepOffline(Actor actor,float dt)
    {
        var u=actor.unit;u.target=TauntTargetOffline(actor)??NearestOffline(u);if(u.target==null)return;
        if(IsBlocked(actor,"stop") || IsBlocked(actor,"dizzy") || IsBlocked(actor,"freeze")) {u.g.Loop("stand");return;}
        if(InRange113(u,u.target))
        {
            int system=1;
            if(IsBlocked(actor,"noAttack"))return;
            if((u.wantUlt || autoUltimate) && u.mp>=u.maxMp && SkillAvailableOffline(actor,2))system=2;
            else if(u.seq!=null && u.seq.Length>0)
            {int next=u.seq[u.seqI++%u.seq.Length]+1;if(next>=1 && next<=6 && SkillAvailableOffline(actor,next))system=next;}
            if(IsBlocked(actor,"nextSkillNormal"))system=1;
            CastOffline(actor,system);
        }
        else
        {
            if(IsBlocked(actor,"noMove"))return;
            u.g.Loop(u.g.Has("move")?"move":u.g.Has("run")?"run":u.g.Has("walk")?"walk":"idle");
            Vector2 delta=u.target.pos-u.pos;float stop=Mathf.Max(10,u.range+u.halfW+u.target.halfW-5);
            float horizontal=Mathf.Max(0,Mathf.Abs(delta.x)-stop);Vector2 destination=new Vector2(u.pos.x+Mathf.Sign(delta.x)*horizontal,u.target.pos.y);
            u.pos=Vector2.MoveTowards(u.pos,destination,u.move*dt);
        }
    }
    private bool SkillAvailableOffline(Actor a,int system)
    {
        if(a.cooldowns[system]>0) return false;
        var d=SkillOffline(a.unit,system);if(d==null || !Castable19(d) || (a.unit.hero!=null && d.learn>a.level) || (system!=1 && IsBlocked(a,"noSkill"))) return false;
        return system!=2 || a.unit.mp>=a.unit.maxMp;
    }
    private OriginalCombatData.Skill SkillOffline(Unit u,int system)
    {
        var overrides=actors[u].cloneSkills;if(overrides!=null && overrides.Length>0)return overrides[Mathf.Clamp(system-1,0,overrides.Length-1)];
        if(u.mon!=null) return OriginalCombatData.MonsterSkill(u.mon.id,Mathf.Max(0,system-1));
        var skill=OriginalCombatData.SkillOf(u.hero.srcHero>0?u.hero.srcHero:u.hero.id,system);if(skill!=null)return skill;
        var info=data.SkillOf(u.hero,system);if(info==null)return null;
        // Custom heroes ship SkillInfo but no canonical row; use the provided values without inventing skill IDs.
        return new OriginalCombatData.Skill {hero=u.hero.id,sys=system,range=info.range,learn=info.learn,name=info.name,mult=info.mult/100f,passive=info.passive!=0,sound=info.snd};
    }
    private void CastOffline(Actor actor,int system)
    {
        var u=actor.unit;var skill=SkillOffline(u,system);if(skill==null)return;
        var map=u.hero!=null?OriginalFxLib.HeroSkill(u.hero.id,system):null;
        var ski=map!=null?OriginalFxLib.SkiById(map.ski):(u.mon!=null?OriginalFxLib.MonsterSki(u.mon.id,system-1):OriginalFxLib.SkiById(skill.ski));
        if(ski==null)ski=OriginalFxLib.SkiById(skill.ski);
        string animation=ski!=null?ski.anim:"skill"+Mathf.Max(0,system-1);
        if(!u.g.Has(animation)) animation=u.g.Has("skill0")?"skill0":u.g.Animation;
        u.acting=true;u.ultimate=system==2;u.actT=0;u.castId++;u.combatSkill=skill;u.ski=ski;u.act=animation;u.mult=Mathf.Max(0,skill.mult);actor.system=system;
        u.g.Loop(u.g.Has("stand")?"stand":"idle");u.g.speed=Mathf.Max(.01f,u.aspd/100f);u.g.PlayOnce(animation);
        u.actDur=Mathf.Max(.05f,u.g.Duration(animation)/u.g.speed);
        actor.hits.Clear();foreach(float t in u.g.Events(animation)) actor.hits.Add(t/u.g.speed);
        if(actor.hits.Count==0 && ski!=null && ski.hit!=null) foreach(var fx in ski.hit) if(fx.delay>=0 && fx.delay<=u.actDur) actor.hits.Add(fx.delay/u.g.speed);
        if(actor.hits.Count==0) actor.hits.Add(u.actDur*.5f);actor.hits.Sort();actor.nextHit=0;
        actor.flags=lua.Begin(skill.id,system,skill.isStop,skill.isHideEffect,skill.isAim,ReferenceEquals(u,u.target));
        if(actor.flags.spend) u.mp=Mathf.Max(0,u.mp-u.maxMp);u.wantUlt=false;
        if(!PrepareCustomUltimateOffline(actor))
        {ScheduleProjectiles(actor,ski);ScheduleFx(ski==null?null:ski.cast,u,false);ScheduleFx(ski==null?null:ski.hit,u.target,false,u.side!=0);ScheduleFx(ski==null?null:ski.screen,u,true);}
        PlaySound(!string.IsNullOrEmpty(skill.sound)?skill.sound:map==null?null:map.snd);
        ExecuteCommands(u,u.target,skill.before);ExecuteCommands(u,u.target,skill.casting);
        OnAttackOffline(u,system);
    }
    private void EndCast(Actor a)
    {
        var u=a.unit;lua.End(a.flags,false);a.flags=null;u.acting=false;u.g.speed=1;u.charging=false;if(ReferenceEquals(spot,u))EndSpotOffline();
        ExecuteCommands(u,u.target,u.combatSkill==null?null:u.combatSkill.after);
        // Non-ultimate skill readiness follows its original animation cycle in this offline port.
        a.cooldowns[a.system]=u.actDur;a.customUltimate=null;u.g.Loop(u.g.Has("stand")?"stand":"idle");
    }
    private void HitOffline(Unit a,int hits)
    {
        if(a.dead || a.target==null)return;
        if(actors[a].customUltimate!=null){CustomUltimateHitOffline(actors[a]);return;}
        var definition=a.combatSkill;bool area=definition!=null && !string.IsNullOrEmpty(definition.geometry) && definition.geometry!="lock";
        var targets=new List<Unit>();
        foreach(var b in units)
            if(!b.dead && (definition!=null && definition.side==1?b.side==a.side:b.side!=a.side) && ((!area && ReferenceEquals(b,a.target)) || (area && OriginalCombatData.InArea(definition,a.pos,a.target.pos,b.pos,a.side==0?1:-1)))) targets.Add(b);
        foreach(var b in targets)
        {
            if(a.mult>0 && (definition==null || definition.logicType<3 || definition.logicType>5))StrikeOffline(a,b,a.mult/Mathf.Max(1,hits));
            ExecuteCommands(a,b,definition==null?null:definition.impact);
        }
    }
    private void StrikeOffline(Unit a,Unit b,float mult)
    {
        var defender=actors[b];if(IsBlocked(defender,"immune") || (defender.flags!=null && defender.flags.immune)) return;
        if(IsBlocked(defender,a.magic?"magdmgimmunity":"phydmgimmunity"))return;
        float chance=lua.Formula(1,a.atk,b.def,a.ign,a.hit,b.dodge,a.crit,b.ten);
        if(!IsBlocked(actors[a],"percentilehit") && UnityEngine.Random.value*100>=chance) {Floating(b,"NÉ",Color.white);return;}
        float flat=a.combatSkill==null?0:a.combatSkill.flatAttack;
        float amount=lua.Formula(3,a.atk+flat,a.magic?b.mdef:b.def,a.magic?a.mign:a.ign,a.hit,b.dodge,a.crit,b.ten)*mult;
        bool crit=UnityEngine.Random.value<lua.Formula(2,a.atk,b.def,a.ign,a.hit,b.dodge,a.crit,b.ten)*.01f;if(crit)amount*=lua.CritMultiplier;
        amount=DamageOffline(a,b,Mathf.Max(1,amount)*DamageMultiplierOffline(a,b),crit);
        if(amount<=0)return;
        AfterHitOffline(a,b,amount);
        a.mp=Mathf.Min(a.maxMp,a.mp+lua.AttackMp);if(a.suck>0) HealOffline(a,amount*a.suck*.01f);
        if(b.rebound>0 && !a.dead) DamageOffline(null,a,amount*b.rebound*.01f,false,false);
    }
    public float DamageOffline(Unit attacker,Unit target,float amount,bool critical=false,bool reflected=true)
    {
        if(target==null || target.dead || amount<=0 || !IsFinite(amount) || IsBlocked(actors[target],"noDamage"))return 0;
        if(target.charging)amount*=target.chargeMul;amount=ShieldOffline(target,amount);if(amount<=0)return 0;OnDamageCountOffline(target);
        target.hp=Mathf.Max(0,target.hp-amount);if(attacker!=null)attacker.dealt+=amount;settlement.RegisterDamage();Floating(target,"-"+Mathf.CeilToInt(amount),critical?new Color(1,.75f,.1f):Color.white);
        var passive=target.hero==null?null:OriginalCustom92.PassiveOf(target.hero.id);
        if(passive!=null && !target.furyUsed && target.hp>0 && target.hp/target.maxHp<=passive.hpBelow)
        {target.furyUsed=true;target.furyT=passive.time;target.furyMul=passive.atkMul;HealOffline(target,target.maxHp*passive.heal);}
        if(target.hp<=0)KillOffline(target,attacker);
        UpdateBars(target);return amount;
    }
    private void HealOffline(Unit unit,float value)
    {if(unit.dead || value<=0 || !IsFinite(value))return;unit.hp=Mathf.Min(unit.maxHp,unit.hp+value);Floating(unit,"+"+Mathf.CeilToInt(value),Color.green);}
    private void KillOffline(Unit target,Unit attacker,bool allowRebirth=true)
    {
        if(target.dead)return;if(allowRebirth && RebornOffline(target))return;target.hp=0;target.dead=true;target.acting=false;target.deadT=0;var state=actors[target];if(state.flags!=null)lua.End(state.flags,true);
        target.act=target.g.Has("die")?"die":target.g.Has("dead")?"dead":null;
        if(target.act!=null){target.g.StopLoop();target.g.PlayOnce(target.act);}else target.r.gameObject.SetActive(false);
        if(attacker!=null)attacker.mp=Mathf.Min(attacker.maxMp,attacker.mp+lua.KillMp);UpdateBars(target);
        DeathSkillsOffline(target);
    }
    private int AliveCount(int side) {int n=0;foreach(var u in units)if(u.side==side && !u.dead && !u.reserve)n++;return n;}
    private void FinishOffline(bool win)
    {
        if(phase!=Phase.Fighting || over)return;
        if(!settlement.TryResolve(win)){InvalidOffline("Không có giao chiến hợp lệ để tính kết quả.");return;}
        over=true;phase=Phase.Resolving;resultStars=win?1:0;
        EndSpotOffline();foreach(var unit in units)if(!unit.dead){unit.acting=false;unit.g.speed=1;unit.g.Loop(win && unit.side==0 && unit.g.Has("victory")?"victory":"idle");}
        // A clear earns its guaranteed completion star; additional native grading is kept separate from combat validity.
        if(message)message.text=win?"Chiến thắng — đang xác nhận kết quả":"Thất bại";
    }
    private void CompleteOffline()
    {
        if(resultSent || !settlement.Completed)return;resultSent=true;phase=Phase.Finished;
        if(settlement.Won){if(onWin!=null)onWin(resultStars);}else if(onLose!=null)onLose();
        if(message)message.text=settlement.Won?"Chiến thắng! Phần thưởng đã được xử lý.":"Thất bại. Chỉnh đội hình rồi thử lại.";
    }
    private void InvalidOffline(string reason)
    {failure=reason;phase=Phase.Invalid;over=true;if(message)message.text=reason;if(onError!=null)onError(reason);}
    private void SeparateOffline()
    {
        for(int i=0;i<units.Count;i++)for(int j=i+1;j<units.Count;j++)
        {
            var a=units[i];var b=units[j];if(a.dead || b.dead || a.side!=b.side)continue;
            Vector2 delta=b.pos-a.pos;float distance=delta.magnitude;if(distance>=35)continue;
            Vector2 axis=distance>.001f?delta/distance:new Vector2(0,(j&1)==0?1:-1);Vector2 push=axis*((35-distance)*.5f);a.pos-=push;b.pos+=push;
        }
    }
}
