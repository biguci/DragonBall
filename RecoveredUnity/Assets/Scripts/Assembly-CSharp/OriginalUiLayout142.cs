// C#, OriginalUiLayout142.cs, Unity 6000.6/iOS; ARM64 RVAs 0xE81CC8-0xE81E5C, provenance in pure-source-evidence.json.
using System;

public static class OriginalUiLayout142
{
    public static float RelativePivot(float itemPosition, float framePosition, float framePivot, float frameSize, float frameScale)
    {
        float pivotOffset = framePivot * frameSize;
        pivotOffset *= frameScale;
        return itemPosition - (framePosition - pivotOffset);
    }

    public static float VisualRatio(float currentSize, float currentScale, float authoredSize, float authoredScale)
    {
        float denominator = authoredSize * authoredScale;
        if (!(Math.Abs(denominator) > 0.0001f)) return 1f;
        return Math.Abs(currentSize * currentScale / denominator);
    }

    public static float HistoryContentHeight(int count)
    {
        return Math.Max(385, unchecked(60 + Math.Max(0, count) * 35));
    }

    public static float HistoryRowY(int index)
    {
        return unchecked(-60 + Math.Max(0, index) * -35);
    }
}
