// C#, OriginalCombatRoles13.cs, Unity 6000.6/iOS; ARM64 RVAs 0xE579BC-0xE57C1C, provenance in pure-source-evidence.json.
using System;

public static class OriginalCombatRoles13
{
    public static bool Ranged(int attackType, float nativeRange, string description)
    {
        string text = (description ?? "").ToLowerInvariant();
        return attackType == 1 || nativeRange >= 200f || text.Contains("tầm xa")
            || text.Contains("đánh xa") || text.Contains("từ xa");
    }

    public static float Reach(bool ranged, float nativeRange)
    {
        return ranged ? Math.Max(280f, nativeRange) : Math.Max(18f, Math.Min(95f, nativeRange));
    }

    public static float SpawnX(float x, bool ranged, int side)
    {
        int offset = ranged ? -105 : 30;
        if (side != 0) offset = -offset;
        return Math.Max(140f, Math.Min(1140f, x + offset));
    }

    public static bool Retreat(bool ranged, float distance, float verticalDistance)
    {
        // The supplied build's complete native body is MOV W0, WZR; RET.
        return false;
    }
}
