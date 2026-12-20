// C#, SpineMeshBatch.cs, Unity 6000.6/iOS; contiguous blend/texture batches preserve original Spine slot draw order and UI masking.
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
public sealed class SpineMeshBatch : MaskableGraphic
{
    public readonly List<UIVertex> vertices=new List<UIVertex>();
    public readonly List<int> triangles=new List<int>();
    public Texture2D texture;
    public override Texture mainTexture {get {return texture?texture:Texture2D.whiteTexture;}}
    protected override void OnPopulateMesh(VertexHelper vh) {vh.Clear();if(vertices.Count>0) vh.AddUIVertexStream(vertices,triangles);}
    public void Publish() {raycastTarget=false;SetVerticesDirty();SetMaterialDirty();}
}
