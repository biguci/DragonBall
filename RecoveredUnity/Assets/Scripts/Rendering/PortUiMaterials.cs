// C#, PortUiMaterials.cs, Unity 6000.6/iOS; explicit blend pairs on the recovered stencil/clip-compatible UI shader.
using System;
using System.Collections.Generic;
using UnityEngine;
using Blend=UnityEngine.Rendering.BlendMode;
public static class PortUiMaterials
{
    private static readonly Dictionary<long,Material> materials=new Dictionary<long,Material>();
    public static Material Get(Blend source,Blend destination)
    {
        long key=((long)source<<32)|(uint)destination;Material material;
        if(materials.TryGetValue(key,out material) && material) return material;
        var shader=Resources.Load<Shader>("originalshaders/llnt_uinative141");
        if(!shader) throw new InvalidOperationException("Recovered UI shader is missing");
        material=new Material(shader){name="Offline UI "+source+"/"+destination,hideFlags=HideFlags.HideAndDontSave};
        material.SetFloat("_SrcBlend",(int)source);material.SetFloat("_DstBlend",(int)destination);materials[key]=material;return material;
    }
    public static Material Spine(Spine.BlendMode mode)
    {
        switch(mode)
        {
            case global::Spine.BlendMode.additive:return Get(Blend.SrcAlpha,Blend.One);
            case global::Spine.BlendMode.multiply:return Get(Blend.DstColor,Blend.OneMinusSrcAlpha);
            case global::Spine.BlendMode.screen:return Get(Blend.OneMinusDstColor,Blend.One);
            default:return Get(Blend.SrcAlpha,Blend.OneMinusSrcAlpha);
        }
    }
    public static Blend FromGl(int value)
    {
        switch(value)
        {
            case 0:return Blend.Zero;case 1:return Blend.One;case 768:return Blend.SrcColor;case 769:return Blend.OneMinusSrcColor;
            case 770:return Blend.SrcAlpha;case 771:return Blend.OneMinusSrcAlpha;case 772:return Blend.DstAlpha;
            case 773:return Blend.OneMinusDstAlpha;case 774:return Blend.DstColor;case 775:return Blend.OneMinusDstColor;case 776:return Blend.SrcAlphaSaturate;
            default:throw new ArgumentOutOfRangeException("value",value,"Unknown shipped GL blend factor");
        }
    }
}
