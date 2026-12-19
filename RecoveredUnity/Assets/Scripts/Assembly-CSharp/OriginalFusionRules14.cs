// C#, OriginalFusionRules14.cs, Unity 6000.6/iOS; native ARM64 RVA 0xE5E7A0.
using System;
using System.Collections.Generic;

public static class OriginalFusionRules14
{
    public static bool Validate(int[] slots, Func<int, int> qualityOf, Func<int, int> available, out string reason)
    {
        reason = null;
        if (slots == null || slots.Length != 5)
        {
            reason = "Cần đúng 5 ô nguyên liệu.";
            return false;
        }
        var counts = new Dictionary<int, int>();
        int filled = 0, quality = 0;
        foreach (int item in slots)
        {
            if (item < 1) continue;
            filled++;
            int currentQuality = qualityOf(item);
            if (currentQuality <= 0)
            {
                reason = "Nguyên liệu không hợp lệ.";
                return false;
            }
            if (quality != 0 && quality != currentQuality)
            {
                reason = "Cần 5 nguyên liệu cùng phẩm chất.";
                return false;
            }
            quality = currentQuality;
            int count;
            counts.TryGetValue(item, out count);
            counts[item] = count + 1;
        }
        if (filled != 5)
        {
            reason = "Cần đủ 5 nguyên liệu (đang có " + filled.ToString() + "/5).";
            return false;
        }
        foreach (var pair in counts)
        {
            if (available(pair.Key) >= pair.Value) continue;
            reason = "Không đủ nguyên liệu rảnh. Hãy chọn lại.";
            return false;
        }
        return true;
    }
}
