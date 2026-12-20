// C#, OriginalLimitedPartnerConfig15.cs, Unity 6000.6/iOS; metadata schema and ARM64 defaults 0xE65244/0xE6526C.
using System;

[Serializable]
public sealed class OriginalLimitedPartnerConfig15
{
    [Serializable]
    public sealed class Reward
    {
        public int id;
        public int count = 1;
        public int weight = 1;
        public bool hero;
    }

    [Serializable]
    public sealed class Chest
    {
        public int calls;
        public Reward[] rewards;
    }

    public string source;
    public int hero = 10002;
    public int star = 5;
    public int minLevel = 10;
    public int durationSeconds = 259200;
    public int freeCooldownSeconds = 86400;
    public int singleCost = 180;
    public int tenCost = 1800;
    public int singlePoints = 10;
    public int tenPoints = 110;
    public Reward[] pool;
    public Chest[] chests;
    public Reward[] rankRewards;
}
