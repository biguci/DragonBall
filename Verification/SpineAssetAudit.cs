// C#, SpineAssetAudit.cs, .NET Framework 4.x; parse every shipped skeleton/atlas and sample real animation geometry without Unity substitutes.
using System;
using System.IO;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using Spine;
public static class SpineAssetAudit
{
    private sealed class Loader : TextureLoader
    {
        private readonly string root;
        public Loader(string root) {this.root=root;}
        public void Load(AtlasPage page,string path)
        {
            byte[] png=File.ReadAllBytes(Path.Combine(root,Path.GetFileName(path)));
            if(png.Length<24 || png[0]!=137 || png[1]!=80) throw new Exception("Invalid PNG page "+path);
            page.width=(png[16]<<24)|(png[17]<<16)|(png[18]<<8)|png[19];page.height=(png[20]<<24)|(png[21]<<16)|(png[22]<<8)|png[23];
            page.rendererObject=Path.GetFileName(path);
        }
        public void Unload(object texture) { GC.KeepAlive(texture); }
    }
    public static void Main(string[] args)
    {
        string root=args[0];int files=0,animations=0,vertices=0;var errors=new List<string>();
        foreach(string f in Directory.GetFiles(Path.Combine(root,"data"),"*.json"))
        {
            string id=Path.GetFileNameWithoutExtension(f);
            try
            {
                var atlas=new Atlas(new StringReader(File.ReadAllText(Path.Combine(root,"data",id+"_atlas.txt"))),"",new Loader(Path.Combine(root,"png")));
                string json=LegacySpineDocument.Normalize(File.ReadAllText(f));
                var data=new SkeletonJson(atlas).ReadSkeletonData(new StringReader(json));var skeleton=new Skeleton(data);
                foreach(var anim in data.Animations)
                {
                    animations++;
                    foreach(float t in new[]{0f,anim.Duration*.37f,anim.Duration*.81f})
                    {
                        skeleton.SetToSetupPose();anim.Apply(skeleton,-1f,t,false,null);skeleton.UpdateWorldTransform();
                        foreach(var slot in skeleton.DrawOrder)
                        {
                            var region=slot.Attachment as RegionAttachment;var mesh=slot.Attachment as MeshAttachment;var weighted=slot.Attachment as SkinnedMeshAttachment;
                            float[] points=null;
                            if(region!=null){points=new float[8];region.ComputeWorldVertices(slot.Bone,points);}
                            else if(mesh!=null){points=new float[mesh.UVs.Length];mesh.ComputeWorldVertices(slot,points);}
                            else if(weighted!=null){points=new float[weighted.UVs.Length];weighted.ComputeWorldVertices(slot,points);}
                            if(points==null)continue;
                            foreach(float x in points) if(float.IsNaN(x)||float.IsInfinity(x)) throw new Exception("Non-finite geometry "+anim.Name);
                            vertices+=points.Length/2;
                        }
                    }
                }
                files++;
            }
            catch(Exception e){errors.Add(id+": "+e);}
        }
        Console.WriteLine("FILES="+files+" ANIMATIONS="+animations+" VERTICES="+vertices+" ERRORS="+errors.Count);
        for(int i=0;i<Math.Min(3,errors.Count);i++) Console.WriteLine(errors[i]);
        File.WriteAllLines(args[1],errors.ToArray());Environment.ExitCode=errors.Count==0?0:2;
    }
}
