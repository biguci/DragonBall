// C#, OriginalCocosTransform.cs, Unity 6000.6/iOS; native ARM64 RVA 0xE56C74.
using System;

public static class OriginalCocosTransform
{
    public static bool TryOrthogonal(float skewX, float skewY, out float angle, out float ySign)
    {
        angle = 0f;
        ySign = 1f;
        double radiansY = (double)skewY * Math.PI / 180.0;
        double radiansX = (double)skewX * Math.PI / 180.0;
        double sinY = Math.Sin(radiansY), cosY = Math.Cos(radiansY);
        double sinX = Math.Sin(radiansX), cosX = Math.Cos(radiansX);
        double error = Math.Abs(sinX * cosY - cosX * sinY);
        // Native B.GT admits unordered values into this block, but its final CSET.LE returns false.
        if (error > 0.0001) return false;
        angle = (float)(Math.Atan2(-sinY, cosY) * 180.0 / Math.PI);
        ySign = cosX * cosY + sinX * sinY < 0.0 ? -1f : 1f;
        return error <= 0.0001;
    }
}
