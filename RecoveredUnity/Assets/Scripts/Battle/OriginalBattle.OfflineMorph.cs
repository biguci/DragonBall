// C#, OriginalBattle.OfflineMorph.cs, Unity 6000.6/iOS; real changerender/transfiguration skeleton IDs and taunt source targeting.
using System;
using UnityEngine;
public sealed partial class OriginalBattle
{
    private Unit TauntTargetOffline(Actor actor)
    {
        foreach(var buff in actor.buffs)foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
            if(command[0]=="taunt" && buff.caster!=null && !buff.caster.dead && buff.caster.side!=actor.unit.side)return buff.caster;return null;
    }
    private void RebuildAppearanceOffline(Actor actor)
    {
        string skeleton=actor.skeleton;
        foreach(var buff in actor.buffs)foreach(var command in OriginalNativeCommands141.Read(buff.definition.attributes))
            if(command[0]=="changerender" && command.Length>1)skeleton=command[1];
        var u=actor.unit;if(!u.g || u.g.skeleton==skeleton)return;
        // Validate the shipped skeleton before releasing the current live mesh.
        OriginalSpineGraphic.LoadData(skeleton);var old=u.g;
        u.g=OriginalSpineGraphic.Create(actorLayer,skeleton,"stand",1);u.g.simulationDriven=true;u.r=u.g.rectTransform;u.r.localScale=actor.scale;
        if(u.acting && u.g.Has(u.act)){u.g.PlayOnce(u.act);u.g.Sample(u.actT);u.g.speed=Mathf.Max(.01f,u.aspd/100f);}
        u.top=u.g.Top()*Mathf.Abs(u.r.localScale.y);u.halfW=Mathf.Clamp(u.g.Bounds().width*Mathf.Abs(u.r.localScale.x)*.25f,20,65);
        Release(old.gameObject);PlaceOffline(u);
    }
    private void TransformOffline(Unit unit,string skeleton)
    {OriginalSpineGraphic.LoadData(skeleton);var actor=actors[unit];actor.skeleton=skeleton;RebuildAppearanceOffline(actor);}
}
