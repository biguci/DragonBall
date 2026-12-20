// C#, OriginalState.Hero.cs, Unity 6000.6/iOS; native RVA 0xE7FAC0, including uncached PlainHero113 behavior.
public sealed partial class OriginalState
{
    public HeroState Hero(int id, OriginalGameData d)
    {
        if (PlainHero113 != 0 && PlainHero113 == id)
        {
            OriginalGameData.Hero definition = d == null ? null : d.HeroById(id);
            return new HeroState { id = id, star = definition == null ? 1 : definition.star };
        }
        foreach (HeroState hero in heroes)
            if (hero.id == id)
            {
                if (hero.runes == null || hero.runes.Length < 15) hero.runes = new int[15];
                if (hero.crystals == null || hero.crystals.Length < 3) hero.crystals = new int[3];
                if (hero.equips == null || hero.equips.Length < 6) hero.equips = new int[6];
                return hero;
            }
        var created = new HeroState { id = id };
        OriginalGameData.Hero source = d.HeroById(id);
        created.star = source == null ? 1 : source.star;
        heroes.Add(created);
        return created;
    }
}
