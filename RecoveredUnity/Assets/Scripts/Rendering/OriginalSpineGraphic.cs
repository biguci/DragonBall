// C#, OriginalSpineGraphic.cs, Unity 6000.6/iOS offline port; original public animation API backed by measured-compatible legacy Spine runtime.
using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.UI;
using Spine;
public sealed class OriginalSpineGraphic : MaskableGraphic
{
    private sealed class TexturePages : TextureLoader
    {
        public void Load(AtlasPage page,string path)
        {
            string name=Path.GetFileNameWithoutExtension(path);
            var texture=Resources.Load<Texture2D>("originalspine/png/"+name);
            if(!texture) throw new FileNotFoundException("Skeleton atlas texture missing",name);
            page.width=texture.width;page.height=texture.height;page.rendererObject=texture;
        }
        public void Unload(object texture) {GC.KeepAlive(texture);}
    }
    private static readonly Dictionary<string,SkeletonData> cache=new Dictionary<string,SkeletonData>();
    private static readonly int[] quad={0,1,2,2,3,0};
    private readonly List<SpineMeshBatch> batches=new List<SpineMeshBatch>();
    private readonly Dictionary<Attachment,float[]> positions=new Dictionary<Attachment,float[]>();
    private Skeleton pose;
    private Spine.Animation animationData;
    private string anim,loopAnim;
    private float time,onceLeft;
    private bool hold,once;
    private Rect bounds;
    private int vertexCount;
    public float speed=1f;
    public string skeleton;
    public bool simulationDriven;
    public bool IsFrames {get {return false;}}
    public string Animation {get {return anim;}}
    public bool Busy {get {return onceLeft>0;}}
    public int VertexCount {get {return vertexCount;}}
    public override Texture mainTexture {get {return batches.Count>0?batches[0].mainTexture:Texture2D.whiteTexture;}}
    public static SkeletonData LoadData(string id)
    {
        SkeletonData data;if(cache.TryGetValue(id,out data)) return data;
        var json=Resources.Load<TextAsset>("originalspine/data/"+id);
        var atlasText=Resources.Load<TextAsset>("originalspine/data/"+id+"_atlas");
        if(!json || !atlasText) throw new FileNotFoundException("Skeleton JSON/atlas missing",id);
        var atlas=new Atlas(new StringReader(atlasText.text),"",new TexturePages());
        data=new SkeletonJson(atlas).ReadSkeletonData(new StringReader(LegacySpineDocument.Normalize(json.text)));
        cache[id]=data;return data;
    }
    public static OriginalSpineGraphic Create(Transform parent,string skeleton,string animation,float scale)
    {
        var data=LoadData(skeleton);
        var go=new GameObject("Spine "+skeleton,typeof(RectTransform),typeof(CanvasRenderer),typeof(OriginalSpineGraphic));
        go.transform.SetParent(parent,false);go.transform.localScale=Vector3.one*scale;
        var graphic=go.GetComponent<OriginalSpineGraphic>();graphic.raycastTarget=false;graphic.skeleton=skeleton;graphic.pose=new Skeleton(data);
        graphic.rectTransform.sizeDelta=new Vector2(400,400);graphic.rectTransform.pivot=new Vector2(.5f,0);
        graphic.Play(animation);return graphic;
    }
    private string First()
    {
        foreach(string name in new[]{"stand","idle","wait","idle1"}) if(Has(name)) return name;
        return pose.Data.Animations.Count>0?pose.Data.Animations.Items[0].Name:null;
    }
    public bool Has(string name) {return pose!=null && name!=null && pose.Data.FindAnimation(name)!=null;}
    public IEnumerable<string> AnimationNames
    {get{if(pose!=null)for(int i=0;i<pose.Data.Animations.Count;i++)yield return pose.Data.Animations.Items[i].Name;}}
    public float Duration(string name) {var a=pose==null || name==null?null:pose.Data.FindAnimation(name);return a==null?0:a.Duration;}
    public void Play(string name)
    {
        name=Has(name)?name:First();anim=name;animationData=name==null?null:pose.Data.FindAnimation(name);time=0;hold=false;once=false;onceLeft=0;Changed();
    }
    public void Loop(string name) {if(!Has(name)) return;loopAnim=name;if(!Busy && anim!=name) Play(name);}
    public void StopLoop() {loopAnim=null;}
    public bool PlayOnce(string name) {if(!Has(name)) return false;Play(name);once=true;onceLeft=Duration(name);return true;}
    public void Hold(string name) {if(!Has(name)) return;Play(name);loopAnim=null;hold=true;Changed();}
    public void Advance(float dt)
    {
        if(pose==null || dt<0 || float.IsNaN(dt) || float.IsInfinity(dt)) return;
        if(!hold)
        {
            float elapsed=dt*Mathf.Max(0,speed);time+=elapsed;pose.Update(elapsed);
            if(onceLeft>0)
            {
                onceLeft-=elapsed;
                if(onceLeft<=0)
                {
                    onceLeft=0;
                    if(Has(loopAnim)) {Play(loopAnim);return;}
                    hold=true;time=animationData.Duration;
                }
            }
        }
        Changed();
    }
    public void Sample(float seconds) {if(pose==null) return;time=Mathf.Max(0,seconds);Changed();}
    private void Update() {if(!simulationDriven) Advance(Time.deltaTime);}
    private void Changed()
    {
        if(pose==null) return;
        pose.SetToSetupPose();if(animationData!=null) animationData.Apply(pose,-1,time,!hold && !once,null);
        pose.UpdateWorldTransform();BuildGeometry();
    }
    public List<float> Events(string animation,string name="attack")
    {
        var result=new List<float>();var a=pose==null?null:pose.Data.FindAnimation(animation);
        if(a==null) return result;
        foreach(var timeline in a.Timelines)
        {
            var events=timeline as EventTimeline;if(events==null) continue;
            for(int i=0;i<events.FrameCount;i++) if(events.Events[i].Data.Name==name) result.Add(events.Frames[i]);
        }
        result.Sort();return result;
    }
    public bool BonePoint(string bone,out Vector2 point,out float rotation)
    {
        var b=pose==null?null:pose.FindBone(bone);point=b==null?Vector2.zero:new Vector2(b.WorldX,b.WorldY);rotation=b==null?0:b.WorldRotation;return b!=null;
    }
    public Rect Bounds() {return bounds;}
    public float Top() {return Mathf.Max(1,bounds.yMax);}
    protected override void OnPopulateMesh(VertexHelper vh) {vh.Clear();}
    private SpineMeshBatch Batch(int index,Texture2D texture,Spine.BlendMode blend)
    {
        if(index==batches.Count)
        {
            var go=new GameObject("Spine batch "+index,typeof(RectTransform),typeof(CanvasRenderer),typeof(SpineMeshBatch));go.transform.SetParent(transform,false);
            var r=(RectTransform)go.transform;r.anchorMin=r.anchorMax=rectTransform.pivot;r.anchoredPosition=Vector2.zero;
            batches.Add(go.GetComponent<SpineMeshBatch>());
        }
        var b=batches[index];b.gameObject.SetActive(true);b.texture=texture;b.material=PortUiMaterials.Spine(blend);return b;
    }
    private void BuildGeometry()
    {
        foreach(var b in batches) {b.vertices.Clear();b.triangles.Clear();}
        int batchIndex=-1;SpineMeshBatch current=null;Texture2D currentTexture=null;var currentBlend=Spine.BlendMode.normal;
        float minX=float.PositiveInfinity,minY=float.PositiveInfinity,maxX=float.NegativeInfinity,maxY=float.NegativeInfinity;vertexCount=0;
        foreach(var slot in pose.DrawOrder)
        {
            var attachment=slot.Attachment;if(attachment==null) continue;
            var region=attachment as RegionAttachment;var mesh=attachment as MeshAttachment;var weighted=attachment as SkinnedMeshAttachment;
            float[] uvs;int[] indices;AtlasRegion atlas;Color tint;
            if(region!=null) {uvs=region.UVs;indices=quad;atlas=(AtlasRegion)region.RendererObject;tint=new Color(region.R,region.G,region.B,region.A);}
            else if(mesh!=null) {uvs=mesh.UVs;indices=mesh.Triangles;atlas=(AtlasRegion)mesh.RendererObject;tint=new Color(mesh.R,mesh.G,mesh.B,mesh.A);}
            else if(weighted!=null) {uvs=weighted.UVs;indices=weighted.Triangles;atlas=(AtlasRegion)weighted.RendererObject;tint=new Color(weighted.R,weighted.G,weighted.B,weighted.A);}
            else continue;
            if(slot.A*tint.a<=0) continue;
            float[] points;if(!positions.TryGetValue(attachment,out points)) {points=new float[uvs.Length];positions.Add(attachment,points);}
            if(region!=null) region.ComputeWorldVertices(slot.Bone,points);else if(mesh!=null) mesh.ComputeWorldVertices(slot,points);else weighted.ComputeWorldVertices(slot,points);
            var texture=(Texture2D)atlas.page.rendererObject;var blend=slot.Data.BlendMode;
            if(current==null || texture!=currentTexture || blend!=currentBlend) {current=Batch(++batchIndex,texture,blend);currentTexture=texture;currentBlend=blend;}
            int offset=current.vertices.Count;
            Color32 c=new Color(tint.r*slot.R*pose.R*color.r,tint.g*slot.G*pose.G*color.g,tint.b*slot.B*pose.B*color.b,tint.a*slot.A*pose.A*color.a);
            for(int i=0;i<points.Length;i+=2)
            {
                float x=points[i],y=points[i+1];var vertex=UIVertex.simpleVert;vertex.position=new Vector3(x,y);vertex.uv0=new Vector2(uvs[i],1f-uvs[i+1]);vertex.color=c;current.vertices.Add(vertex);
                minX=Mathf.Min(minX,x);maxX=Mathf.Max(maxX,x);minY=Mathf.Min(minY,y);maxY=Mathf.Max(maxY,y);vertexCount++;
            }
            foreach(int index in indices) current.triangles.Add(offset+index);
        }
        for(int i=0;i<batches.Count;i++) {if(i<=batchIndex) batches[i].Publish();else batches[i].gameObject.SetActive(false);}
        bounds=vertexCount>0?Rect.MinMaxRect(minX,minY,maxX,maxY):new Rect();
    }
}
