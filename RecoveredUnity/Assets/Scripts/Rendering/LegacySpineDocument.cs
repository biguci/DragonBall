// C#, LegacySpineDocument.cs, Unity/.NET Framework; lossless-in-memory compatibility for the shipped Spine 2.x/3.0 attachment encodings.
using System;
using System.Collections.Generic;
using System.IO;
public static class LegacySpineDocument
{
    public static string Normalize(string json)
    {
        var root=Spine.Json.Deserialize(new StringReader(json)) as Dictionary<string,object>;
        if(root==null) throw new FormatException("Skeleton JSON root must be an object");
        object value;
        if(root.TryGetValue("skeleton",out value))
        {
            var header=(Dictionary<string,object>)value;
            if(!header.ContainsKey("hash")) header["hash"]="";
        }
        if(root.TryGetValue("skins",out value))
            foreach(var skin in (Dictionary<string,object>)value)
                foreach(var slot in (Dictionary<string,object>)skin.Value)
                    foreach(var entry in (Dictionary<string,object>)slot.Value)
                    {
                        var attachment=(Dictionary<string,object>)entry.Value;
                        object type,vertices,uvs;
                        if(!attachment.TryGetValue("type",out type)) continue;
                        bool weighted=(string)type=="weightedmesh";
                        if((string)type=="mesh" && attachment.TryGetValue("vertices",out vertices) && attachment.TryGetValue("uvs",out uvs))
                            weighted=((List<object>)vertices).Count!=((List<object>)uvs).Count;
                        if(weighted) attachment["type"]="skinnedmesh";
                    }
        if(root.TryGetValue("animations",out value)) RemoveTerminalCurves(value);
        return Spine.Json.Serialize(root);
    }
    private static void RemoveTerminalCurves(object value)
    {
        var map=value as Dictionary<string,object>;
        if(map!=null) { foreach(var entry in map) RemoveTerminalCurves(entry.Value); return; }
        var list=value as List<object>;
        if(list==null) return;
        // A terminal key has no following segment; its interpolation curve is never evaluated.
        if(list.Count>0) { var last=list[list.Count-1] as Dictionary<string,object>; if(last!=null) last.Remove("curve"); }
        foreach(var entry in list) RemoveTerminalCurves(entry);
    }
}
