// C#, OriginalFxLib.Schema.cs, Unity 6000.6/iOS; original effect catalog/node/particle/mesh DTOs from metadata.
using System;
public static partial class OriginalFxLib
{
	[Serializable]
	public class Node
	{
		public float t0;

		public float t1;

		public float x;

		public float y;

		public string[] tex;

		public int[] grid;

		public int[] size;

		public int[] tint;

		public float[] scale;

		public float[] rot;

		public float[] alpha;

		public float[] rects;

		public OriginalSkillMesh15.Mesh[] meshes15;

		public OriginalSkillMesh15.Frame[] frames15;

		public int kind;

		public int blendSrc;

		public int blendDst;

		public int parent;

		public int trailCount;

		public int loopMode;

		public float loopStart;

		public float loopEnd;

		public float[] baseScale;

		public float[] baseRot;

		public float[] scaleX;

		public float[] scaleY;

		public float[] rotX;

		public float[] rotY;

		public float[] rotZ;

		public float[] posX;

		public float[] posY;

		public float[] rgba;

		public float[] frameUVs;

		public float[] trail;

		public string[] frameTextures;

		public string spine;

		public string action;

		public Particle141[] particles;
	}

	[Serializable]
	public class Particle141
	{
		public float rate;

		public float life;

		public float lifeRandom;

		public float emitterLife;

		public float vx;

		public float vy;

		public float angle;

		public float spread;

		public float velocity;

		public float velocityRandom;

		public float areaX;

		public float areaY;

		public float startDelay;

		public float gravity;

		public float drag;

		public float spin;

		public float spinRandom;

		public int capacity;

		public float[] sx;

		public float[] sy;

		public float[] opacity;

		public string raw;

		public float[] cfg;

		public float[] spinCurve;

		public float[] radiusCurve;

		public float[] ringCurve;
	}

	[Serializable]
	public class Eff
	{
		public int id;

		public float life;

		public bool exact;

		public Node[] nodes;
	}

	[Serializable]
	public class Ref
	{
		public int eff;

		public int mode;

		public int z;

		public float x;

		public float y;

		public float delay;

		public string bone;
	}

	[Serializable]
	public class Bullet
	{
		public float speed;

		public float delay;

		public string fromBone;

		public string toBone;

		public Ref[] effects;
	}

	[Serializable]
	public class Ski
	{
		public int id;

		public string anim;

		public Ref[] cast;

		public Ref[] hit;

		public Ref[] screen;

		public Bullet[] bullets;
	}

	[Serializable]
	public class Mon
	{
		public int id;

		public int[] ski;
	}

	[Serializable]
	public class Data
	{
		public Skill[] skills;

		public Ski[] ski;

		public Eff[] eff;

		public Mon[] monsters;

		public string[] normalTex;
	}

}
