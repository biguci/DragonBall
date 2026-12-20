// C#, OriginalLimitedPartner15.cs, Unity 6000.6/iOS; native RVAs 0xE65284-0xE65A78, reward transaction semantics preserved.
using System;
using System.Collections.Generic;

[Serializable]
public sealed class OriginalLimitedPartner15
{
    public long openedAt;
    public long endsAt;
    public long freeAt;
    public int calls;
    public int points;
    public bool rankClaimed;
    public List<int> claimed = new List<int>();

    public void Open(long now, OriginalLimitedPartnerConfig15 c)
    {
        if (openedAt > 0) return;
        openedAt = now;
        endsAt = unchecked(now + c.durationSeconds);
        freeAt = now;
    }

    public bool Active(long now) { return openedAt > 0 && endsAt > now; }

    public bool TryDraw(OriginalLimitedPartnerConfig15 c, int count, int level, long now,
        ref long diamonds, Func<int, int> random, out OriginalLimitedPartnerConfig15.Reward[] rewards, out string error)
    {
        rewards = null;
        error = null;
        try
        {
            if (!Active(now)) { error = "Sự kiện đã kết thúc."; return false; }
            if (level < c.minLevel) { error = "Cần cấp chiến đội " + c.minLevel + "."; return false; }
            if (count != 1 && count != 10) { error = "Số lượt không hợp lệ."; return false; }
            bool paid = count != 1 || freeAt > now;
            int cost = paid ? (count == 1 ? c.singleCost : c.tenCost) : 0;
            if (cost < 0 || diamonds < cost) { error = "Không đủ kim cương."; return false; }
            if (c.pool == null || c.pool.Length == 0) { error = "Chưa có cấu hình phần thưởng."; return false; }
            int totalWeight = 0;
            foreach (OriginalLimitedPartnerConfig15.Reward reward in c.pool)
            {
                if (reward == null || reward.id < 1 || reward.count < 1 || reward.weight < 1
                    || totalWeight > int.MaxValue - reward.weight)
                {
                    error = "Cấu hình phần thưởng không hợp lệ.";
                    return false;
                }
                totalWeight += reward.weight;
            }
            var drawn = new OriginalLimitedPartnerConfig15.Reward[count];
            for (int i = 0; i < count; i++)
            {
                int roll = random(totalWeight);
                if (roll < 0 || roll >= totalWeight) throw new InvalidOperationException();
                foreach (OriginalLimitedPartnerConfig15.Reward reward in c.pool)
                {
                    roll = unchecked(roll - reward.weight);
                    if (roll < 0) { drawn[i] = reward; break; }
                }
            }
            int addedPoints = paid ? (count == 1 ? c.singlePoints : c.tenPoints) : 0;
            if (calls > int.MaxValue - count || addedPoints < 0 || points > int.MaxValue - addedPoints)
            {
                error = "Số lượt đã đạt giới hạn.";
                return false;
            }
            diamonds = unchecked(diamonds - cost);
            calls = unchecked(calls + count);
            points = unchecked(points + addedPoints);
            if (!paid) freeAt = unchecked(now + c.freeCooldownSeconds);
            rewards = drawn;
            return true;
        }
        catch
        {
            error = "Chưa thể tạo phần thưởng. Chưa trừ kim cương.";
            return false;
        }
    }

    public bool ClaimRank(long now, Func<bool> grant)
    {
        if (endsAt > now || points < 1 || rankClaimed || !grant()) return false;
        rankClaimed = true;
        return true;
    }

    public bool Claim(OriginalLimitedPartnerConfig15 c, int i, Func<bool> grant)
    {
        if (claimed == null) claimed = new List<int>();
        if (c == null) throw new NullReferenceException();
        if (i < 0 || c.chests == null || i >= c.chests.Length || claimed.Contains(i)
            || calls < c.chests[i].calls || !grant()) return false;
        claimed.Add(i);
        return true;
    }
}
