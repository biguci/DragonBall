// C#, OriginalSkillMesh15.cs, .NET/Unity; native E6E320/E6E370 mesh validation and six-float vertex transform.
using System;
public static class OriginalSkillMesh15
{
	[Serializable]
	public sealed class Mesh
	{
		public int a;

		public int b;

		public float[] vertices;
	}

	[Serializable]
	public sealed class Part
	{
		public int mesh;

		public string texture;

		public float[] uv;

		public float x;

		public float y;

		public float scale;

		public float angle;

		public float speedU;

		public float speedV;
	}

	[Serializable]
	public sealed class Frame
	{
		public Part[] parts;
	}


    public static bool Valid(Mesh m)
    {
        if(m==null || m.a<2 || m.b<2) return false;
        int count=unchecked(m.a*m.b);
        return count<65536 && m.vertices!=null && m.vertices.Length==unchecked(count*6);
    }
    public static void Vertex(Mesh m,Part p,int i,out float x,out float y,out float r,out float g,out float b,out float a)
    {
        double angle=(double)p.angle*Math.PI/180.0,cos=Math.Cos(angle),sin=Math.Sin(angle);
        int offset=unchecked(i*6);float[] v=m.vertices;
        x=(float)((double)p.scale*(cos*v[offset]-sin*v[offset+1])+p.x);
        y=(float)((double)p.scale*(sin*v[offset]+cos*v[offset+1])+p.y);
        r=v[offset+2];g=v[offset+3];b=v[offset+4];a=v[offset+5];
    }
}
