// C#, OfflineEffectPlayer.cs, Unity 6000.6/iOS; data-driven original effect groups/quads/particles/deforming meshes/Spine/trails.
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
public sealed class OfflineEffectPlayer : MonoBehaviour
{
    private sealed class Node
    {
        public OriginalFxLib.Node data;public RectTransform rect;public OriginalSpineGraphic spine;
        public readonly List<SpineMeshBatch> meshes=new List<SpineMeshBatch>();
        public readonly List<Vector3> trailA=new List<Vector3>(),trailB=new List<Vector3>();
        public float lastTrail=-1;public Color color;public int used;public int parent;
    }
    private static readonly Dictionary<int,OriginalFxLib.Eff> exact=new Dictionary<int,OriginalFxLib.Eff>();
    private static readonly Dictionary<string,Texture2D> textures=new Dictionary<string,Texture2D>();
    private static readonly HashSet<string> missing=new HashSet<string>();
    private static readonly HashSet<int> missingDefinitions=new HashSet<int>();
    private readonly List<Node> nodes=new List<Node>();
    private OriginalFxLib.Eff definition;
    private float time;
    public bool simulationDriven;
    public bool destroyWhenComplete=true;
    public Color tint=Color.white;
    public float Duration {get {return definition==null?0:Mathf.Max(.01f,definition.life);}}
    public bool Completed {get {return time>=Duration;}}
    public int GeometryVertices {get;private set;}
    public static int MissingTextureCount {get {return missing.Count;}}
    public static IEnumerable<string> MissingTextures {get {return missing;}}
    public static IEnumerable<int> MissingDefinitions {get {return missingDefinitions;}}
    public static OriginalFxLib.Eff Definition(int id)
    {
        OriginalFxLib.Eff result;if(exact.TryGetValue(id,out result)) return result;
        var asset=Resources.Load<TextAsset>("originaleffectexact141/"+id);
        if(!asset)asset=Resources.Load<TextAsset>("originaleffectdata/"+id);
        result=asset?JsonUtility.FromJson<OriginalFxLib.Eff>(asset.text):OriginalFxLib.EffById(id);
        if(result!=null) exact[id]=result;return result;
    }
    public static Texture2D Texture(string name)
    {
        if(string.IsNullOrWhiteSpace(name)) return null;
        name=name.Trim();if(name.EndsWith(".png",StringComparison.OrdinalIgnoreCase)) name=name.Substring(0,name.Length-4);
        Texture2D result;if(textures.TryGetValue(name,out result)) return result;
        result=Resources.Load<Texture2D>("originalfx/eff/"+name);
        if(!result) result=Resources.Load<Texture2D>("originalfx/"+name);
        if(!result) result=Resources.Load<Texture2D>("originalfx/v6/"+name);
        textures[name]=result;
        if(!result && missing.Add(name)) Debug.LogWarning("Effect texture absent from installed APK Resources: "+name);
        return result;
    }
    public static OfflineEffectPlayer Play(Transform parent,int id,Vector2 position,float scale=1,bool flip=false)
    {
        var d=Definition(id);if(d==null) {if(missingDefinitions.Add(id))Debug.LogWarning("Effect definition missing: "+id);return null;}
        var go=new GameObject("Effect "+id,typeof(RectTransform),typeof(OfflineEffectPlayer));go.transform.SetParent(parent,false);
        var rect=(RectTransform)go.transform;rect.anchorMin=rect.anchorMax=new Vector2(.5f,.5f);rect.anchoredPosition=position;rect.localScale=new Vector3(flip?-scale:scale,scale,scale);
        var player=go.GetComponent<OfflineEffectPlayer>();player.Initialize(d);return player;
    }
    public void Initialize(OriginalFxLib.Eff effect)
    {
        if(definition!=null) throw new InvalidOperationException("Effect player is already initialized");
        definition=effect ?? throw new ArgumentNullException("effect");
        if(effect.nodes==null) return;
        foreach(var d in effect.nodes)
        {
            var go=new GameObject("Effect node "+nodes.Count+" kind "+d.kind,typeof(RectTransform));go.transform.SetParent(transform,false);
            var r=(RectTransform)go.transform;r.anchorMin=r.anchorMax=new Vector2(.5f,.5f);r.anchoredPosition=Vector2.zero;
            nodes.Add(new Node {data=d,rect=r,parent=effect.exact?d.parent:-1});
        }
        for(int i=0;i<nodes.Count;i++)
        {
            int parent=nodes[i].parent;
            if(parent>=0)
            {
                if(parent>=nodes.Count || parent==i) throw new FormatException("Invalid effect node parent");
                int cursor=parent;for(int depth=0;cursor>=0;depth++) {if(depth>=nodes.Count || cursor==i) throw new FormatException("Cyclic effect hierarchy");cursor=nodes[cursor].parent;}
                nodes[i].rect.SetParent(nodes[parent].rect,false);
            }
            var n=nodes[i];
            if(n.data.kind==4 && !string.IsNullOrEmpty(n.data.spine))
            {n.spine=OriginalSpineGraphic.Create(n.rect,n.data.spine,n.data.action,1);n.spine.simulationDriven=true;n.spine.rectTransform.anchoredPosition=Vector2.zero;}
        }
        Apply(0);
    }
    private static float At(float[] array,int i,float fallback) {return array!=null && i<array.Length?array[i]:fallback;}
    private static Color ColorAt(float[] keys,float u,Color fallback)
    {
        if(keys==null || keys.Length<5) return fallback;
        int start=0;
        while(start+9<keys.Length && u>keys[start+5]) start+=5;
        var c=new Color(keys[start+1],keys[start+2],keys[start+3],keys[start+4]);
        if(start+9>=keys.Length || u<=keys[start]) return c;
        float span=keys[start+5]-keys[start];if(span<=0) return new Color(keys[start+6],keys[start+7],keys[start+8],keys[start+9]);
        return Color.LerpUnclamped(c,new Color(keys[start+6],keys[start+7],keys[start+8],keys[start+9]),(u-keys[start])/span);
    }
    private static Color Multiply(Color a,Color b) {return new Color(a.r*b.r,a.g*b.g,a.b*b.b,a.a*b.a);}
    private float NodeTime(OriginalFxLib.Node d,float now)
    {
        float start=d.loopStart,end=d.loopEnd;
        if(d.loopMode==-1 && end>start && now>=end) return start+Mathf.Repeat(now-start,end-start);
        return now;
    }
    public void Advance(float dt)
    {
        if(dt<0 || float.IsNaN(dt) || float.IsInfinity(dt)) return;
        Apply(time+dt);if(Completed && destroyWhenComplete) Destroy(gameObject);
    }
    private void Update() {if(!simulationDriven) Advance(Time.deltaTime);}
    public void Apply(float seconds)
    {
        time=Mathf.Max(0,seconds);GeometryVertices=0;
        foreach(var n in nodes)
        {
            var d=n.data;float t=NodeTime(d,time),end=d.t1>d.t0?d.t1:Duration;
            bool active=t>=d.t0 && t<=end && time<=Duration;n.rect.gameObject.SetActive(active);
            n.used=0;if(!active) continue;
            float u=Mathf.Clamp01((t-d.t0)/Mathf.Max(.00001f,end-d.t0));
            float s=OriginalFxLib.Eval(d.scale,u,1);
            n.rect.localPosition=new Vector3(OriginalFxLib.Eval(d.posX,u,d.x),OriginalFxLib.Eval(d.posY,u,d.y),0);
            n.rect.localScale=new Vector3(OriginalFxLib.Eval(d.scaleX,u,At(d.baseScale,0,s)),OriginalFxLib.Eval(d.scaleY,u,At(d.baseScale,1,s)),At(d.baseScale,2,1));
            n.rect.localEulerAngles=new Vector3(OriginalFxLib.Eval(d.rotX,u,At(d.baseRot,0,0)),OriginalFxLib.Eval(d.rotY,u,At(d.baseRot,1,0)),OriginalFxLib.Eval(d.rotZ,u,At(d.baseRot,2,OriginalFxLib.Eval(d.rot,u,0))));
            Color c=d.rgba!=null && d.rgba.Length>=5?ColorAt(d.rgba,u,Color.white):new Color(AtInt(d.tint,0,255)/255f,AtInt(d.tint,1,255)/255f,AtInt(d.tint,2,255)/255f,OriginalFxLib.Eval(d.alpha,u,255)/255f);
            n.color=c;
        }
        // Resolve inherited color independently of serialization order.
        for(int i=0;i<nodes.Count;i++)
        {
            var n=nodes[i];if(!n.rect.gameObject.activeInHierarchy) continue;
            Color c=Multiply(n.color,tint);int parent=n.parent;
            while(parent>=0){var p=nodes[parent];c=Multiply(c,p.color);parent=p.parent;}
            Render(n,c);
            for(int k=n.used;k<n.meshes.Count;k++) n.meshes[k].gameObject.SetActive(false);
        }
    }
    private static int AtInt(int[] a,int i,int fallback) {return a!=null && i<a.Length?a[i]:fallback;}
    private void Render(Node n,Color c)
    {
        var d=n.data;float t=NodeTime(d,time),end=d.t1>d.t0?d.t1:Duration;
        float u=Mathf.Clamp01((t-d.t0)/Mathf.Max(.00001f,end-d.t0));
        switch(d.kind)
        {
            case 0:return;
            case 1:QuadNode(n,u,c);return;
            case 2:Particles(n,t-d.t0,c);return;
            case 3:Meshes(n,u,t-d.t0,c);return;
            case 4:if(n.spine){n.spine.color=c;n.spine.Sample(t-d.t0);GeometryVertices+=n.spine.VertexCount;}return;
            case 5:Trail(n,t,c);return;
            default:throw new FormatException("Unsupported effect node kind "+d.kind);
        }
    }
    private SpineMeshBatch Mesh(Node n,Texture2D texture)
    {
        int index=n.used++;
        if(index==n.meshes.Count)
        {
            var go=new GameObject("Effect geometry "+index,typeof(RectTransform),typeof(CanvasRenderer),typeof(SpineMeshBatch));go.transform.SetParent(n.rect,false);
            var rect=(RectTransform)go.transform;rect.anchorMin=rect.anchorMax=new Vector2(.5f,.5f);rect.anchoredPosition=Vector2.zero;n.meshes.Add(go.GetComponent<SpineMeshBatch>());
        }
        var m=n.meshes[index];m.gameObject.SetActive(true);m.texture=texture;m.vertices.Clear();m.triangles.Clear();
        int src=n.data.blendSrc,dst=n.data.blendDst;if(src==0 && dst==0) {src=770;dst=771;}
        m.material=PortUiMaterials.Get(PortUiMaterials.FromGl(src),PortUiMaterials.FromGl(dst));return m;
    }
    private static void Vertex(SpineMeshBatch m,Vector2 p,Vector2 uv,Color c)
    {var v=UIVertex.simpleVert;v.position=p;v.uv0=uv;v.color=c;m.vertices.Add(v);}
    private void Publish(SpineMeshBatch m) {GeometryVertices+=m.vertices.Count;m.Publish();}
    private static void Quad(SpineMeshBatch mesh,Vector2 center,Vector2 size,float angle,Rect uv,Color color)
    {
        int start=mesh.vertices.Count;float s=Mathf.Sin(angle*Mathf.Deg2Rad),c=Mathf.Cos(angle*Mathf.Deg2Rad);
        Vector2[] corners={new Vector2(-.5f,-.5f),new Vector2(-.5f,.5f),new Vector2(.5f,.5f),new Vector2(.5f,-.5f)};
        for(int i=0;i<4;i++)
        {
            var p=Vector2.Scale(corners[i],size);Vertex(mesh,center+new Vector2(c*p.x-s*p.y,s*p.x+c*p.y),new Vector2(i>=2?uv.xMax:uv.xMin,i==1||i==2?uv.yMax:uv.yMin),color);
        }
        foreach(int i in new[]{0,1,2,2,3,0}) mesh.triangles.Add(start+i);
    }
    private static string[] Frames(OriginalFxLib.Node d) {return d.frameTextures!=null && d.frameTextures.Length>0?d.frameTextures:d.tex;}
    private static Rect Uv(OriginalFxLib.Node d,int frame)
    {
        if(d.frameUVs!=null && frame*4+3<d.frameUVs.Length) {int i=frame*4;return Rect.MinMaxRect(d.frameUVs[i],d.frameUVs[i+1],d.frameUVs[i+2],d.frameUVs[i+3]);}
        int cols=AtInt(d.grid,0,1),rows=AtInt(d.grid,1,1);
        if(cols>0 && rows>0 && cols*rows>1) {int i=frame%(cols*rows);return new Rect((i%cols)/(float)cols,1-(i/cols+1)/(float)rows,1f/cols,1f/rows);}
        return new Rect(0,0,1,1);
    }
    private void QuadNode(Node n,float u,Color c)
    {
        var frames=Frames(n.data);if(frames==null || frames.Length==0) return;
        int total=frames.Length;if(total==1) total=Mathf.Max(1,AtInt(n.data.grid,0,1)*AtInt(n.data.grid,1,1));
        int i=Mathf.Clamp((int)(u*total),0,total-1);var texture=Texture(frames[Mathf.Min(i,frames.Length-1)]);if(!texture) return;
        Vector2 size=new Vector2(AtInt(n.data.size,0,texture.width),AtInt(n.data.size,1,texture.height));if(size.x==0) size.x=texture.width;if(size.y==0) size.y=texture.height;
        var m=Mesh(n,texture);Quad(m,Vector2.zero,size,0,Uv(n.data,i),c);Publish(m);
    }
    private void Meshes(Node n,float u,float elapsed,Color color)
    {
        var d=n.data;if(d.frames15==null || d.frames15.Length==0 || d.meshes15==null) {QuadNode(n,u,color);return;}
        int frame=Mathf.Clamp((int)(u*d.frames15.Length),0,d.frames15.Length-1);var parts=d.frames15[frame].parts;if(parts==null) return;
        foreach(var part in parts)
        {
            if(part.mesh<0 || part.mesh>=d.meshes15.Length) throw new FormatException("Effect mesh index out of range");
            var data=d.meshes15[part.mesh];if(!OriginalSkillMesh15.Valid(data)) throw new FormatException("Effect mesh is invalid");
            var tex=Texture(part.texture);if(!tex) continue;var m=Mesh(n,tex);
            Rect uv=part.uv!=null && part.uv.Length>=4?Rect.MinMaxRect(part.uv[0],part.uv[1],part.uv[2],part.uv[3]):new Rect(0,0,1,1);
            for(int y=0;y<data.b;y++) for(int x=0;x<data.a;x++)
            {
                float px,py,r,g,b,a;OriginalSkillMesh15.Vertex(data,part,y*data.a+x,out px,out py,out r,out g,out b,out a);
                Vertex(m,new Vector2(px,py),new Vector2(Mathf.Lerp(uv.xMin,uv.xMax,x/(float)(data.a-1))+part.speedU*elapsed,Mathf.Lerp(uv.yMin,uv.yMax,y/(float)(data.b-1))+part.speedV*elapsed),Multiply(color,new Color(r,g,b,a)));
            }
            for(int y=0;y<data.b-1;y++) for(int x=0;x<data.a-1;x++)
            {int a=y*data.a+x,b=a+1,c=a+data.a,d2=c+1;m.triangles.Add(a);m.triangles.Add(c);m.triangles.Add(b);m.triangles.Add(b);m.triangles.Add(c);m.triangles.Add(d2);}
            Publish(m);
        }
    }
    private static float Random01(int seed)
    {unchecked {uint x=(uint)seed;x^=x>>16;x*=0x7feb352d;x^=x>>15;x*=0x846ca68b;x^=x>>16;return (x&0xffffff)/16777216f;}}
    private void Particles(Node n,float elapsed,Color color)
    {
        var frames=Frames(n.data);if(n.data.particles==null || frames==null || frames.Length==0) return;
        for(int emitter=0;emitter<n.data.particles.Length;emitter++)
        {
            var p=n.data.particles[emitter];if(p.rate<=0 || p.life<=0) continue;
            int capacity=Mathf.Clamp(p.capacity>0?p.capacity:Mathf.CeilToInt(p.rate*(p.life+Mathf.Abs(p.lifeRandom))),1,2048);
            int last=Mathf.Max(-1,Mathf.FloorToInt((elapsed-p.startDelay)*p.rate));
            int first=Mathf.Max(0,last-capacity+1);var meshes=new Dictionary<int,SpineMeshBatch>();
            for(int i=first;i<=last;i++)
            {
                float born=p.startDelay+i/p.rate;if(p.emitterLife>0 && born-p.startDelay>p.emitterLife) continue;
                int seed=unchecked(definition.id*73856093+emitter*19349663+i*83492791);
                float life=Mathf.Max(.001f,p.life+(Random01(seed)-.5f)*2*p.lifeRandom),age=elapsed-born;if(age<0 || age>=life) continue;
                float u=age/life,angle=(p.angle+(Random01(seed+1)-.5f)*p.spread)*Mathf.Deg2Rad;
                float speed=p.velocity+(Random01(seed+2)-.5f)*2*p.velocityRandom;
                Vector2 origin=new Vector2((Random01(seed+3)-.5f)*p.areaX,(Random01(seed+4)-.5f)*p.areaY);
                Vector2 velocity=new Vector2(p.vx+Mathf.Cos(angle)*speed,p.vy+Mathf.Sin(angle)*speed);
                float travel=p.drag>0?(1-Mathf.Exp(-p.drag*age))/p.drag:age;
                Vector2 pos=origin+velocity*travel+new Vector2(0,-.5f*p.gravity*age*age);
                float radius=OriginalFxLib.Eval(p.radiusCurve,u,0);if(radius!=0) pos+=new Vector2(Mathf.Cos(angle),Mathf.Sin(angle))*radius;
                float ring=OriginalFxLib.Eval(p.ringCurve,u,0);if(ring!=0) {float radians=ring*Mathf.Deg2Rad;pos=new Vector2(Mathf.Cos(radians)*pos.x-Mathf.Sin(radians)*pos.y,Mathf.Sin(radians)*pos.x+Mathf.Cos(radians)*pos.y);}
                int frame=Mathf.Min(frames.Length-1,(int)(u*frames.Length));var tex=Texture(frames[frame]);if(!tex) continue;
                SpineMeshBatch m;if(!meshes.TryGetValue(frame,out m)){m=Mesh(n,tex);meshes.Add(frame,m);}
                Vector2 size=new Vector2(OriginalFxLib.Eval(p.sx,u,tex.width),OriginalFxLib.Eval(p.sy,u,tex.height));
                Color c=Multiply(color,ColorAt(p.opacity,u,Color.white));
                float spin=(p.spin+(Random01(seed+5)-.5f)*2*p.spinRandom)*age+OriginalFxLib.Eval(p.spinCurve,u,0);
                Quad(m,pos,size,spin,Uv(n.data,frame),c);
            }
            foreach(var m in meshes.Values) Publish(m);
        }
    }
    private void Trail(Node n,float t,Color color)
    {
        var d=n.data;var frames=Frames(d);if(d.trail==null || d.trail.Length<4 || frames==null || frames.Length==0) return;
        float interval=Mathf.Max(.001f,At(d.trail,4,.016f));int count=Mathf.Clamp(d.trailCount,2,256);
        if(n.lastTrail>t) {n.trailA.Clear();n.trailB.Clear();n.lastTrail=-1;}
        if(n.lastTrail<0 || t-n.lastTrail>=interval)
        {
            n.trailA.Add(n.rect.TransformPoint(new Vector3(d.trail[0],d.trail[1])));n.trailB.Add(n.rect.TransformPoint(new Vector3(d.trail[2],d.trail[3])));n.lastTrail=t;
            while(n.trailA.Count>count) {n.trailA.RemoveAt(0);n.trailB.RemoveAt(0);}
        }
        if(n.trailA.Count<2) return;var texture=Texture(frames[0]);if(!texture) return;var m=Mesh(n,texture);
        for(int i=0;i<n.trailA.Count;i++)
        {
            float u=i/(float)(n.trailA.Count-1);var c=color;c.a*=u;
            Vertex(m,n.rect.InverseTransformPoint(n.trailA[i]),new Vector2(u,0),c);Vertex(m,n.rect.InverseTransformPoint(n.trailB[i]),new Vector2(u,1),c);
            if(i>0){int a=(i-1)*2;m.triangles.Add(a);m.triangles.Add(a+1);m.triangles.Add(a+2);m.triangles.Add(a+2);m.triangles.Add(a+1);m.triangles.Add(a+3);}
        }
        Publish(m);
    }
}
