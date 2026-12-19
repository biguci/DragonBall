// C#, OriginalCombatGeometry.cs, Unity 6000.6/iOS; native ARM64 RVA 0xE57520.
// Coordinates are the game's 2D plane; facing < 0 mirrors the source-relative X axis. Angles are degrees.
using System;

public static class OriginalCombatGeometry
{
    public static bool Contains(string geometry, float extent, float heightOrAngle,
        float sx, float sy, float tx, float ty, float x, float y, float facing)
    {
        if (geometry == "team") return true;
        float targetX = x - tx, targetY = y - ty;
        if (geometry == "circle")
            return targetX * targetX + targetY * targetY <= extent * extent;
        float sourceX = x - sx, sourceY = y - sy;
        if (geometry == "circlemine")
            return sourceX * sourceX + sourceY * sourceY <= extent * extent;
        float forward = facing < 0f ? -sourceX : sourceX;
        if (geometry == "rect")
        {
            if (forward < 0f || !(forward <= extent)) return false;
            return Math.Abs(sourceY) <= heightOrAngle * 0.5f;
        }
        if (geometry == "sector")
        {
            if (!(sourceX * sourceX + sourceY * sourceY <= extent * extent)) return false;
            double degrees = Math.Atan2((double)sourceY, (double)forward) * 180.0 / Math.PI;
            return Math.Abs(degrees) <= (double)(heightOrAngle * 0.5f);
        }
        // Native lock/empty/unrecognized geometry uses a strict squared-distance threshold.
        return targetX * targetX + targetY * targetY < 0.01f;
    }
}
