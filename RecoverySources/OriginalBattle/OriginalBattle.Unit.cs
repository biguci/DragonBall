// C#, OriginalBattle.Unit.cs, Unity 6000.6/iOS; original Unit schema and native constructor RVA 0xE502B4, staged outside Assets.
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public sealed partial class OriginalBattle
{
    public sealed class Unit
    {
        public int side;

        public int index;

        public int star = 3;

        public int castId;

        public bool reserve;

        public float protectedT;

        public string name;

        public float hp;

        public float maxHp;

        public float atk;

        public float def;

        public float crit;

        public float move;

        public float range;

        public float mp;

        public float maxMp = 450f;

        public OriginalSpineGraphic g;

        public RectTransform r;

        public RectTransform bar;

        public Image barFill;

        public Vector2 pos;

        public bool boss;

        public bool dead;

        public int rebirth;

        public bool ranged;

        public float aspd = 100f;

        public bool manualMove14;

        public Vector2 manualTarget14;

        public int[] seq;

        public int seqI;

        public OriginalGameData.Hero hero;

        public OriginalGameData.Monster mon;

        public Unit target;

        public float cd;

        public float actT;

        public float actDur;

        public float hitAt;

        public bool acting;

        public bool hitDone;

        public bool ultimate;

        public bool wantUlt;

        public float mult = 1f;

        public string act;

        public float deadT;

        public int photo;

        public RectTransform ring;

        public OriginalCombatData.Skill combatSkill;

        public List<float> attackTimes;

        public OriginalFxLib.Ski ski;

        public string snd;

        public float flashT;

        public float dealt;

        public Vector2 basePos;

        public float top = 150f;

        public float dmgT;

        public int dmgN;

        public float animMul = 1f;

        public float furyT;

        public float furyMul = 1f;

        public bool furyUsed;

        public bool charging;

        public float chargeMul = 1f;

        public float ign;

        public float mign;

        public float mdef;

        public float ten;

        public float dodge;

        public float hit;

        public float suck;

        public float rebound;

        public bool magic;

        public Image barTrail;

        public float trail = 1f;

        public float kb;

        public float kbDir;

        public float halfW = 35f;
    }

}
