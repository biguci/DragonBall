// C#, OriginalBattle.OfflineProjectiles.cs, Unity 6000.6/iOS; real Ski bullet records, bone origins, moving targets and cast-bound effect lifetimes.
using System;
using System.Collections.Generic;
using UnityEngine;
public sealed partial class OriginalBattle
{
    private sealed class Flight
    {
        public Unit caster,target;public int cast;public OriginalFxLib.Bullet bullet;public OriginalFxLib.Ref reference;
        public float delay,age;public Vector2 position;public OfflineEffectPlayer effect;
    }
    private readonly List<Flight> flights=new List<Flight>();
    public int ProjectileSpawns {get;private set;}
    public int ProjectileArrivals {get;private set;}
    private void ScheduleProjectiles(Actor actor,OriginalFxLib.Ski ski)
    {
        var u=actor.unit;if(ski==null || ski.bullets==null || u.target==null)return;float arrival=0;
        foreach(var bullet in ski.bullets)
        {
            if(bullet.effects==null)continue;float travel=Vector2.Distance(BonePosition(u,bullet.fromBone),BonePosition(u.target,bullet.toBone))/Mathf.Max(1,bullet.speed);
            arrival=Mathf.Max(arrival,Mathf.Max(0,bullet.delay)+travel);
            foreach(var reference in bullet.effects)if(reference.eff>0)flights.Add(new Flight {caster=u,target=u.target,cast=u.castId,bullet=bullet,reference=reference,delay=Mathf.Max(0,Mathf.Max(bullet.delay,reference.delay))});
        }
        if(u.ranged && arrival>0)
        {for(int i=0;i<actor.hits.Count;i++)actor.hits[i]=Mathf.Max(actor.hits[i],arrival);u.actDur=Mathf.Max(u.actDur,arrival+.12f);}
    }
    private void AdvanceProjectiles(float dt)
    {
        for(int i=flights.Count-1;i>=0;i--)
        {
            var flight=flights[i];if(spot!=null && !ReferenceEquals(flight.caster,spot))continue;
            if(flight.caster.dead || flight.target.dead || flight.caster.castId!=flight.cast || over)
            {if(flight.effect)Release(flight.effect.gameObject);flights.RemoveAt(i);continue;}
            if(flight.delay>0){flight.delay-=dt;if(flight.delay>0)continue;}
            if(!flight.effect)
            {
                flight.position=BonePosition(flight.caster,flight.bullet.fromBone)+new Vector2((flight.caster.side==0?1:-1)*flight.reference.x,flight.reference.y);
                flight.effect=OfflineEffectPlayer.Play(effectLayer,flight.reference.eff,flight.position,1,flight.caster.side!=0);
                if(!flight.effect){flights.RemoveAt(i);continue;}flight.effect.simulationDriven=true;flight.effect.destroyWhenComplete=false;ProjectileSpawns++;EffectSpawns++;
            }
            Vector2 destination=BonePosition(flight.target,flight.bullet.toBone);Vector2 delta=destination-flight.position;
            flight.position=Vector2.MoveTowards(flight.position,destination,Mathf.Max(1,flight.bullet.speed)*dt);
            var rect=(RectTransform)flight.effect.transform;rect.anchoredPosition=flight.position;
            float angle=Mathf.Atan2(delta.y,delta.x)*Mathf.Rad2Deg;rect.localRotation=Quaternion.Euler(0,0,flight.caster.side==0?angle:angle-180);
            flight.age+=dt;flight.effect.Apply(Mathf.Repeat(flight.age,flight.effect.Duration));
            if((flight.position-destination).sqrMagnitude<1){Release(flight.effect.gameObject);flights.RemoveAt(i);ProjectileArrivals++;}
        }
    }
}
