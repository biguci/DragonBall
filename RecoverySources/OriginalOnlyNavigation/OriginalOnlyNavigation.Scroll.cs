// C#, OriginalOnlyNavigation.Scroll.cs, Unity 6000.6/iOS; native 0xCFE900 and static store 0xDE64F0.
using System.Collections.Generic;
using UnityEngine;

public sealed partial class OriginalOnlyNavigation
{
    private static readonly Dictionary<GameObject, string> listSig113 = new Dictionary<GameObject, string>();

    private static Vector2 KeepScroll113(GameObject listNode, Transform old, string sig, out bool same)
    {
        if (listSig113.Count >= 301)
        {
            var destroyed = new List<GameObject>();
            foreach (GameObject key in listSig113.Keys)
                if (key == null) destroyed.Add(key);
            foreach (GameObject key in destroyed) listSig113.Remove(key);
        }
        string previous;
        same = old != null && listSig113.TryGetValue(listNode, out previous) && previous == sig;
        listSig113[listNode] = sig;
        var rect = old as RectTransform;
        return rect != null ? rect.anchoredPosition : Vector2.zero;
    }
}
