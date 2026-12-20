// C#, OriginalState.Migrations.cs, Unity 6000.6/iOS; native save-schema repairs, staged outside runtime Assets.
using System.Collections.Generic;

public sealed partial class OriginalState
{

    public void EnsureTrain5()
    {
        if (trainAtkLv5 == null || trainAtkLv5.Length < 5) trainAtkLv5 = new int[5];
        if (trainAtkExp5 == null || trainAtkExp5.Length < 5) trainAtkExp5 = new int[5];
        if (trainHpLv5 == null || trainHpLv5.Length < 5) trainHpLv5 = new int[5];
        if (trainHpExp5 == null || trainHpExp5.Length < 5) trainHpExp5 = new int[5];
    }

    public void EnsureUnion15()
    {
        if (unionKicked15 == null) unionKicked15 = new List<string>();
        if (unionJoined15 == null) unionJoined15 = new List<string>();
        if (unionHandled15 == null) unionHandled15 = new List<string>();
        if (unionLog15 == null) unionLog15 = new List<string>();
        if (unionDeputy15 == null) unionDeputy15 = new List<string> { "KameHouse" };
        if (ubDead15 == null || ubDead15.Length < 4) ubDead15 = new int[4];
        if (ubTaken15 == null || ubTaken15.Length < 4) ubTaken15 = new int[4];
        if (ubHit15 == null || ubHit15.Length < 40) ubHit15 = new long[40];
        if (ubDraw15 == null || ubDraw15.Length < 40) ubDraw15 = new int[40];
        if (unchecked((uint)(unionIcon15 - 7548)) >= 11u) unionIcon15 = 7553;
        if (unionNotice15 == null) unionNotice15 = "";
    }

    public void EnsureV11()
    {
        EnsureV10();
        if (karinBuffN == null || karinBuffN.Length < 9) karinBuffN = new int[9];
        if (ribbonLog == null) ribbonLog = new List<string>();
        if (ribbonAtt == null || ribbonAtt.Length < 22) ribbonAtt = new int[22];
        if (ribbonChange == null || ribbonChange.Length < 22) ribbonChange = new int[22];
    }

    public void EnsureV10()
    {
        if (ribbonHold == null || ribbonHold.Length < 22) ribbonHold = new long[22];
        if (ribbonCollect == null || ribbonCollect.Length < 22) ribbonCollect = new long[22];
        if (ribbonLostAt == null || ribbonLostAt.Length < 22) ribbonLostAt = new long[22];
        if (unchecked((uint)trainMaster) >= 5u) trainMaster = 0;
    }

    public void EnsureV9()
    {
        if (wdhLog == null) wdhLog = new List<string>();
        if (wdhRank <= 0) wdhRank = 2000;
        if (signAddup == null) signAddup = new List<int>();
        if (forge == null) forge = new List<Count>();
        if (chat == null) chat = new List<string>();
        if (refine == null) refine = new List<Count>();
        if (starExp == null) starExp = new List<Count>();
        if (nature == null) nature = new List<Count>();
    }

    public void EnsureV7()
    {
        if (patrolHeroes == null) patrolHeroes = new List<int>();
        if (chat == null) chat = new List<string>();
        if (saleBought == null) saleBought = new List<int>();
        if (allianceBought == null) allianceBought = new List<int>();
        if (allianceLv <= 0) allianceLv = 1;
        if (karinFloor <= 0) karinFloor = 1;
        if (ribbonStage <= 0) ribbonStage = 1;
    }

    public void EnsureV6()
    {
        if (pokeOpen == null) pokeOpen = new List<int>();
        if (pokeBox == null || pokeBox.Length < 3) pokeBox = new int[3];
        if (fanPrizes == null) fanPrizes = new List<string>();
        if (fanOpen == null) fanOpen = new List<int>();
        if (heroExp == null) heroExp = new List<Count>();
        if (claimed == null) claimed = new List<int>();
        if (owned == null) owned = new List<int>();
    }
}
