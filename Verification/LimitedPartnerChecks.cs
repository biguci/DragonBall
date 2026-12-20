// C#, LimitedPartnerChecks.cs, .NET Framework/Unity Editor; reward rollback, weighted boundaries, cooldown, overflow and claim lifecycle.
using System;
public static class LimitedPartnerChecks
{
    public static int Count;
    private static void Check(bool ok, string name) { if (!ok) throw new Exception(name); Count++; }
    public static void Main()
    {
        Count = 0;
        var a = new OriginalLimitedPartnerConfig15.Reward {id = 8005, count = 2, weight = 3};
        var b = new OriginalLimitedPartnerConfig15.Reward {id = 10002, hero = true, weight = 1};
        var c = new OriginalLimitedPartnerConfig15 {pool = new[] {a,b}, chests = new[] {new OriginalLimitedPartnerConfig15.Chest {calls = 10}}};
        var s = new OriginalLimitedPartner15();
        long gems = 2000;
        OriginalLimitedPartnerConfig15.Reward[] rewards;
        string error;
        Check(!s.TryDraw(c,1,10,100,ref gems,n=>0,out rewards,out error) && gems==2000 && rewards==null,"closed event rollback");
        s.Open(100,c); long end = s.endsAt;
        s.Open(200,c); Check(s.openedAt==100 && s.endsAt==end && s.freeAt==100,"open idempotency");
        Check(s.Active(100) && s.Active(end-1) && !s.Active(end),"expiry boundary");
        Check(!s.TryDraw(c,1,9,100,ref gems,n=>0,out rewards,out error) && s.calls==0 && gems==2000,"level gate");
        Check(!s.TryDraw(c,2,10,100,ref gems,n=>0,out rewards,out error),"count gate");
        Check(s.TryDraw(c,1,10,100,ref gems,n=>2,out rewards,out error) && ReferenceEquals(rewards[0],a) && gems==2000 && s.points==0 && s.calls==1,"free draw weighted upper edge");
        Check(s.freeAt==86500,"free cooldown");
        Check(s.TryDraw(c,1,10,101,ref gems,n=>3,out rewards,out error) && ReferenceEquals(rewards[0],b) && gems==1820 && s.points==10,"paid draw next bucket");
        Check(s.freeAt==86500,"paid draw keeps cooldown");
        int randomCalls=0;
        Check(s.TryDraw(c,10,10,102,ref gems,n=>{randomCalls++;return 0;},out rewards,out error) && rewards.Length==10 && gems==20 && s.calls==12 && s.points==120 && randomCalls==10,"ten draw complete transaction");
        Check(!s.TryDraw(c,1,10,103,ref gems,n=>0,out rewards,out error) && gems==20 && s.calls==12,"insufficient funds unchanged");
        gems=2000; int calls=s.calls, points=s.points; long cooldown=s.freeAt;
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>-1,out rewards,out error) && rewards==null && gems==2000 && s.calls==calls && s.points==points && s.freeAt==cooldown,"invalid RNG rollback");
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>n,out rewards,out error) && gems==2000,"RNG upper bound rejected");
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>{throw new Exception("rng");},out rewards,out error) && gems==2000,"throwing RNG rollback");
        c.pool = new[] {a,null};
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>0,out rewards,out error) && gems==2000,"malformed pool rejected");
        c.pool = new[] {new OriginalLimitedPartnerConfig15.Reward {id=1,weight=int.MaxValue},b};
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>0,out rewards,out error) && gems==2000,"weight overflow rejected");
        c.pool = new[] {a,b}; s.calls=int.MaxValue; randomCalls=0;
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>{randomCalls++;return 0;},out rewards,out error) && randomCalls==1 && gems==2000 && s.calls==int.MaxValue,"counter overflow after RNG without charge");
        s.calls=0; s.points=int.MaxValue;
        Check(!s.TryDraw(c,1,10,104,ref gems,n=>0,out rewards,out error) && gems==2000,"point overflow rollback");
        s.points=0;
        Check(s.TryDraw(c,1,10,86500,ref gems,n=>0,out rewards,out error) && gems==2000 && s.points==0 && s.freeAt==172900,"cooldown equality is free");
        s.calls=9;
        Check(!s.Claim(c,0,()=>true),"chest threshold");
        s.calls=10;
        Check(!s.Claim(c,-1,()=>true) && !s.Claim(c,1,()=>true),"chest index boundaries");
        Check(!s.Claim(c,0,()=>false) && s.claimed.Count==0,"failed grant remains claimable");
        int grants=0;
        Check(s.Claim(c,0,()=>{grants++;return true;}) && s.claimed.Count==1,"claim success");
        Check(!s.Claim(c,0,()=>{grants++;return true;}) && grants==1,"claim duplicate rejected");
        s.points=1;
        Check(!s.ClaimRank(end-1,()=>true),"rank before end rejected");
        Check(!s.ClaimRank(end,()=>false) && !s.rankClaimed,"failed rank grant remains claimable");
        Check(s.ClaimRank(end,()=>true) && s.rankClaimed && !s.ClaimRank(end,()=>true),"rank success once");
        Console.WriteLine("LimitedPartner lifecycle checks passed: " + Count);
    }
}
