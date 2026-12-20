// C#, OriginalBattle.OfflineShields.cs, Unity 6000.6/iOS; measured ARM64 PkMul113 E3464C and Shield113 E34D84.
using System;
using UnityEngine;
public sealed partial class OriginalBattle
{
    private bool HasNegativeStatusOffline(Unit unit)
    {
        var actor=actors[unit];if(IsBlocked(actor,"noControl") || IsBlocked(actor,"noMove"))return true;
        foreach(var buff in actor.buffs)if((buff.definition.attributes??"").Contains("movespeed,-"))return true;return false;
    }
    private float DamageMultiplierOffline(Unit attacker,Unit victim)
    {
        float percent=0;
        foreach(var unit in new[]{attacker,victim})foreach(var buff in actors[unit].buffs)
        foreach(var command in OriginalNativeCommands141.Read(buff.definition.after))
        {
            if(command.Length<3)continue;string op=command[0];
            if(op!="damage" && op!="phydmg" && op!="mgdmg" && op!="magdmg" && op!="damagebystatus" && op!="dmgoverlimit" && op!="dmgoverlap")continue;
            int side=OriginalNativeCommands141.Int(command,2);
            bool outgoing=ReferenceEquals(unit,attacker) && side==1,incoming=ReferenceEquals(unit,victim) && side==-1;
            if(!outgoing && !incoming || op=="phydmg" && attacker.magic || (op=="mgdmg" || op=="magdmg") && !attacker.magic)continue;
            if(op=="damagebystatus" && (!outgoing || !HasNegativeStatusOffline(victim)))continue;
            percent+=OriginalNativeCommands141.Number(command[1].EndsWith("%")?command[1]:command[1]+"%",100);
        }
        float multiplier=1+percent*.01f;return multiplier<0?1:multiplier;
    }
    private float ShieldOffline(Unit victim,float damage)
    {
        var actor=actors[victim];
        foreach(var buff in actor.buffs.ToArray())
        {
            if(damage<=0)break;
            foreach(var command in OriginalNativeCommands141.Read(buff.definition.after))
            {
                if(command.Length<2 || command[0]!="dmgsuckmax" && command[0]!="dmghpmax")continue;
                if(float.IsNaN(buff.shield))buff.shield=command[1]=="-1"?-1:OriginalNativeCommands141.Number(command[1],command[1].EndsWith("%")?victim.maxHp:1);
                float absorbed=buff.shield<0?damage:Mathf.Min(damage,Mathf.Max(0,buff.shield));
                damage-=absorbed;buff.shield=buff.shield<0?0:buff.shield-absorbed;
                if(absorbed>0)Floating(victim,"HẤP THỤ",new Color(.5f,.9f,1));
                if(buff.shield<=0)ExpireBuffOffline(actor,buff);break;
            }
        }
        return damage;
    }
}
