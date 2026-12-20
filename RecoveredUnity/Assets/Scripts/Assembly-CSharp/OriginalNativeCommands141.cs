// C#, OriginalNativeCommands141.cs, .NET/Unity; original invariant-culture command token and percentage parsing API.
using System;
using System.Collections.Generic;
using System.Globalization;
public static class OriginalNativeCommands141
{
    public static IEnumerable<string[]> Read(string source)
    {
        foreach(string term in (source??"").Split(';'))
        {
            if(string.IsNullOrWhiteSpace(term)) continue;
            string[] fields=term.Trim().Split(',');for(int i=0;i<fields.Length;i++) fields[i]=fields[i].Trim();yield return fields;
        }
    }
    public static int Int(string[] fields,int index,int fallback=0)
    {
        int value;return fields.Length>index && int.TryParse(fields[index],NumberStyles.Integer,CultureInfo.InvariantCulture,out value)?value:fallback;
    }
    public static float Number(string text,float basis=1)
    {
        if(string.IsNullOrWhiteSpace(text)) return 0;
        bool percentage=text.EndsWith("%",StringComparison.Ordinal);float value;
        if(!float.TryParse(percentage?text.Substring(0,text.Length-1):text,NumberStyles.Float,CultureInfo.InvariantCulture,out value) || float.IsNaN(value) || float.IsInfinity(value)) return 0;
        return percentage?value*basis/100:value;
    }
    public static bool TargetIsCaster(string[] command) {return command.Length>=5 && Int(command,4)==0;}
}
