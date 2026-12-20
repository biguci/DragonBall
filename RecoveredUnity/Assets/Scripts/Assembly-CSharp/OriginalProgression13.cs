// C#, OriginalProgression13.cs, .NET/Unity iOS; ARM64 E6C164..E6C6D0, measured constants and grade table from the supplied APK.
using System;
public static class OriginalProgression13
{
    public const int BreakAt=20,MaxGrade=41;
    public static int GradeLimit(int saved){return Math.Max(20,Math.Min(41,saved));}
    public static bool BreakMaterial(int grade,int hero,int quality,int material,int materialQuality,int freeCopies)
    {return grade>=20 && grade<41 && freeCopies>=1 && (grade==20?hero==material:quality==materialQuality);}
    public static float Growth(int quality,int level,int grade,int rebirth)
    {
        int g=Math.Max(0,Math.Min(41,grade)),after=g-20;
        double boost=Math.Max(1,Math.Pow(2,Math.Max(0,quality-5))*Math.Min(1,after));
        int adjustment=unchecked(130*Math.Min(1,Math.Max(0,after))*Math.Min(0,6-quality));
        return (float)(Math.Pow(2,quality-3)*(1+.1*(Math.Max(1,level)-1)+(.1*g*g+.9*g)*boost+adjustment)*(1+.06*Math.Max(0,rebirth)+GradeBonus(g)/100.0));
    }
    public static int GradeBonus(int grade){return grade<22?0:grade<=29?new[]{15,25,30,33,35,37,39,41}[grade-22]:42;}
    public static int EquipmentCap(int accountLevel){return Math.Max(1,accountLevel);}
    public static bool PreviousCleared(int index,int previousStars){return index==0 || previousStars>0;}
    public static int Advance(ref int grade,int limit,ref int exp,Func<int,int> need)
    {
        int before=grade,cap=GradeLimit(limit);
        while(grade<cap){int cost=need(grade+1);if(cost<1 || exp<cost)break;exp=unchecked(exp-cost);grade=unchecked(grade+1);}return grade-before;
    }
    public static int AffordableLevel(int current,int cap,long budget,Func<int,long> price,out long spent)
    {
        spent=0;int level=current;
        while(level<cap){int next=unchecked(level+1);long cost=price(next);if(cost<=0 || cost>unchecked(budget-spent))break;spent=unchecked(spent+cost);level=next;}return level;
    }
}
