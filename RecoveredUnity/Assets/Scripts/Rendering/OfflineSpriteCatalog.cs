// C#, OfflineSpriteCatalog.cs, Unity 6000.6/iOS; resolve original numeric photo IDs through the shipped sprite index in index order.
using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
public static class OfflineSpriteCatalog
{
    [Serializable] private sealed class Index {public string[] keys;}
    private static Dictionary<int,string> paths;
    private static readonly Dictionary<int,Texture2D> images=new Dictionary<int,Texture2D>();
    public static Texture2D Photo(int id)
    {
        Texture2D image;if(images.TryGetValue(id,out image))return image;
        if(paths==null)
        {
            paths=new Dictionary<int,string>();var asset=Resources.Load<TextAsset>("originaldata/sprite_index");if(!asset)throw new FileNotFoundException("Sprite index missing");
            foreach(string key in JsonUtility.FromJson<Index>(asset.text).keys)
            {int number;if(int.TryParse(Path.GetFileNameWithoutExtension(key),out number) && !paths.ContainsKey(number))paths.Add(number,"originalsprites/"+key.Substring(0,key.Length-4).ToLowerInvariant());}
        }
        string path;if(paths.TryGetValue(id,out path))image=Resources.Load<Texture2D>(path);images[id]=image;return image;
    }
}
