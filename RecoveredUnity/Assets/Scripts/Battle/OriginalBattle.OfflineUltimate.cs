// C#, OriginalBattle.OfflineUltimate.cs, Unity 6000.6/iOS; native spotlight timing and data-driven Custom92 choreography using the shipped effects/hit shares.
using System;
using UnityEngine;
public sealed partial class OriginalBattle
{
    private Unit spot;
    private float spotRemaining,spotZoom=1;
    public int CustomUltimateHits {get;private set;}
    private void BeginSpotOffline(Unit owner,float duration,float zoom)
    {spot=owner;spotRemaining=duration;spotZoom=Mathf.Max(1,zoom);ResizeArena();}
    private void EndSpotOffline()
    {if(spot!=null)spot.charging=false;spot=null;spotRemaining=0;spotZoom=1;ResizeArena();}
    private bool PrepareCustomUltimateOffline(Actor actor)
    {
        var u=actor.unit;var config=u.hero!=null && actor.system==2?OriginalCustom92.Ultimate(u.hero.id):null;
        actor.customUltimate=config;if(config==null)return false;
        if(config.hits==null || config.hits.Length==0 || config.end<=0)throw new FormatException("Custom ultimate timing missing");
        string animation=u.g.Has(config.anim)?config.anim:u.act;u.act=animation;u.g.PlayOnce(animation);u.g.speed=Mathf.Max(.01f,config.animSpeed);u.actDur=config.end;
        actor.hits.Clear();actor.hits.AddRange(config.hits);actor.nextHit=0;
        u.charging=true;u.chargeMul=config.chargeTakenMul;BeginSpotOffline(u,config.end,config.zoom);
        ScheduleFx(new[]{new OriginalFxLib.Ref{eff=config.castEff,bone="chest"}},u,false);
        ScheduleFx(new[]{new OriginalFxLib.Ref{eff=config.flashEff,delay=config.fire,bone="chest"}},u,false);PlaySound(config.sndCharge);
        if(!string.IsNullOrEmpty(config.sndFire))timedSounds.Add(new TimedSound{remaining=config.fire,name=config.sndFire});return true;
    }
    private sealed class TimedSound {public float remaining;public string name;}
    private readonly System.Collections.Generic.List<TimedSound> timedSounds=new System.Collections.Generic.List<TimedSound>();
    private void AdvanceUltimateSounds(float dt)
    {
        for(int i=timedSounds.Count-1;i>=0;i--){var sound=timedSounds[i];sound.remaining-=dt;if(sound.remaining<=0){PlaySound(sound.name);timedSounds.RemoveAt(i);}}
    }
    private void CustomUltimateHitOffline(Actor actor)
    {
        var u=actor.unit;var config=actor.customUltimate;int index=actor.nextHit-1;
        float share=config.hitShare!=null && index<config.hitShare.Length?config.hitShare[index]:1f/config.hits.Length;
        foreach(var target in units.ToArray())
        {
            if(target.dead || target.side==u.side)continue;
            bool main=ReferenceEquals(target,u.target);
            if(!main && ((target.pos.x-u.pos.x)*(u.side==0?1:-1)<0 || Mathf.Abs(target.pos.y-u.target.pos.y)>95))continue;
            StrikeOffline(u,target,u.mult*share*(main?1:config.lineShare));
            ScheduleFx(new[]{new OriginalFxLib.Ref{eff=config.hitEff,bone="chest"}},target,false,u.side!=0);CustomUltimateHits++;
        }
        PlaySound(config.sndHit);
    }
}
