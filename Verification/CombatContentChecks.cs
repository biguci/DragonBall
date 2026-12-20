// C#, CombatContentChecks.cs, .NET Framework 4.x; native-derived progression boundaries, command parsing and six-component mesh vertices.
using System;
using System.Collections.Generic;
public static class CombatContentChecks
{
    private static int count;
    private static void Check(bool value,string name){if(!value)throw new Exception(name);count++;}
    private static bool Near(float a,float b){return Math.Abs(a-b)<.001f;}
    public static int Main()
    {
        Check(OriginalProgression13.GradeLimit(-1)==20 && OriginalProgression13.GradeLimit(50)==41,"Grade clamps");
        Check(OriginalProgression13.BreakMaterial(20,10001,3,10001,7,1),"First break same hero");
        Check(!OriginalProgression13.BreakMaterial(20,10001,3,10002,3,1),"First break rejects other hero");
        Check(OriginalProgression13.BreakMaterial(21,10001,3,10002,3,1),"Later break same quality");
        Check(!OriginalProgression13.BreakMaterial(41,1,3,1,3,1) && !OriginalProgression13.BreakMaterial(19,1,3,1,3,1),"Break extent");
        Check(!OriginalProgression13.BreakMaterial(21,1,3,1,3,0),"No spare copy");
        Check(Near(OriginalProgression13.Growth(3,1,0,0),1),"Base growth");
        Check(Near(OriginalProgression13.Growth(7,1,0,0),16),"Seven-star base");
        Check(Near(OriginalProgression13.Growth(7,1,21,0),1968),"Native post-break coefficient 130");
        Check(Near(OriginalProgression13.Growth(3,10,0,0),1.9f),"Level coefficient .1");
        Check(Near(OriginalProgression13.Growth(3,1,0,1),1.06f),"Rebirth coefficient");
        Check(OriginalProgression13.GradeBonus(21)==0 && OriginalProgression13.GradeBonus(22)==15 && OriginalProgression13.GradeBonus(29)==41 && OriginalProgression13.GradeBonus(30)==42,"Measured bonus table");
        Check(OriginalProgression13.PreviousCleared(0,0) && OriginalProgression13.PreviousCleared(2,1) && !OriginalProgression13.PreviousCleared(2,0),"Previous clear");
        int grade=18,exp=250;Check(OriginalProgression13.Advance(ref grade,20,ref exp,g=>100)==2 && grade==20 && exp==50,"Grade cap and remainder");
        grade=0;exp=10;Check(OriginalProgression13.Advance(ref grade,20,ref exp,g=>11)==0 && exp==10,"Unaffordable grade");
        long spent;Check(OriginalProgression13.AffordableLevel(1,9,50,l=>l*10,out spent)==3 && spent==50,"Level budget exact");
        Check(OriginalProgression13.AffordableLevel(1,9,1,l=>0,out spent)==1 && spent==0,"Invalid price terminates");
        var commands=new List<string[]>(OriginalNativeCommands141.Read(" ; buff, -1, 42,100,0 ;hpadd, 10%;;"));
        Check(commands.Count==2 && commands[0][1]=="-1" && OriginalNativeCommands141.TargetIsCaster(commands[0]),"Trimmed command/caster flag");
        Check(!OriginalNativeCommands141.TargetIsCaster(new[]{"buff","-1","42","100","1"}),"Victim target");
        Check(Near(OriginalNativeCommands141.Number("10%",250),25) && OriginalNativeCommands141.Number("NaN")==0 && OriginalNativeCommands141.Number("Infinity")==0,"Numeric boundary");
        Check(OriginalNativeCommands141.Int(new[]{"x","bad"},1,7)==7,"Integer fallback");
        var mesh=new OriginalSkillMesh15.Mesh{a=2,b=2,vertices=new float[24]};var part=new OriginalSkillMesh15.Part{scale=2,angle=90,x=10,y=20};
        mesh.vertices[6]=1;mesh.vertices[7]=2;mesh.vertices[8]=.1f;mesh.vertices[9]=.2f;mesh.vertices[10]=.3f;mesh.vertices[11]=.4f;
        Check(OriginalSkillMesh15.Valid(mesh),"Six-float mesh");float x,y,r,g2,b,a;OriginalSkillMesh15.Vertex(mesh,part,1,out x,out y,out r,out g2,out b,out a);
        Check(Near(x,6) && Near(y,22) && Near(r,.1f) && Near(a,.4f),"Transform/stride/RGBA");
        mesh.vertices=new float[16];Check(!OriginalSkillMesh15.Valid(mesh),"Four-float stride rejected");
        Check(!OriginalSkillMesh15.Valid(null),"Null mesh");Console.WriteLine("Combat content checks: "+count+" passed");return 0;
    }
}
