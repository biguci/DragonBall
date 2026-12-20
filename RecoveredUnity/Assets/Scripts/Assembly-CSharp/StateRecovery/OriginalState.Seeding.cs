// C#, OriginalState.Seeding.cs, Unity 6000.6/iOS; native RVAs 0xE7EE54/0xE7F10C, release data preserved.
public sealed partial class OriginalState
{
    public void EnsureSeed(OriginalGameData d)
    {
        if (inv.Count > 0) return;
        if (!OriginalBuildProfile14.Current.testAccount)
        {
            SeedRelease16(d);
            return;
        }
        foreach (OriginalGameData.Item item in d.bagItems) Add(item.id, item.useType == 0 ? 5 : 20);
        foreach (OriginalGameData.Item item in d.equips) Add(item.id, item.star < 4 ? 6 : 2);
        foreach (OriginalGameData.Item item in d.runes) Add(item.id, item.star < 4 ? 6 : 2);
        foreach (OriginalGameData.Item item in d.crystals) Add(item.id, 1);
        foreach (OriginalGameData.Hero hero in d.heroes) owned.Add(hero.id);
        Save();
    }

    private void SeedRelease16(OriginalGameData d)
    {
        OriginalBuildProfile14.Settings settings = OriginalBuildProfile14.Current;
        teamLevel = 1;
        teamExp = 0;
        vip = 0;
        vipExp = 0;
        gold = settings.startGold;
        diamond = settings.startDiamond;
        stamina = 240;
        energy = 32;
        adventureLv = 1;
        adventureExp = 0;
        adventureEnergy = 32;
        trainPoints = 0;
        wdhRank = 2000;
        owned.Clear();
        heroes.Clear();
        int startHero = d.HeroById(settings.startHero) != null ? settings.startHero : 10002;
        owned.Add(startHero);
        team = new int[5];
        team[0] = startHero;
        Add(8700, 10);
        guide16 = 100;
        intro16 = 0;
        Save();
    }
}
