// C#, OfflineInventory.cs, Unity 6000.6/iOS; catalog, equipment ownership and confirmed consumable operations; unsupported items remain unconsumed.
using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using UnityEngine;
public sealed partial class OfflineInventory
{
    [Serializable] private sealed class Levels {public Level[] levels;}
    [Serializable] private sealed class Level {public int lv,exp,teamExp;}
    private readonly OriginalGameData data;
    private readonly OriginalState state;
    private readonly Level[] levels;
    public readonly List<OriginalGameData.Item> Items=new List<OriginalGameData.Item>();
    public OfflineInventory(OriginalGameData data,OriginalState state)
    {
        this.data=data;this.state=state;var ids=new HashSet<int>();
        foreach(var list in new[]{data.bagItems,data.equips,data.runes,data.crystals})foreach(var item in list)if(ids.Add(item.id))Items.Add(item);
        foreach(var item in JsonUtility.FromJson<OriginalGameData.IndexList>(Resources.Load<TextAsset>("originaldata/item_index").text).items)
            if(ids.Add(item.id))Items.Add(new OriginalGameData.Item{id=item.id,photo=item.photo,star=item.star,name=item.name,remark="Bản ghi chỉ mục gốc; APK không có định nghĩa công dụng trong bốn bảng vật phẩm."});
        levels=JsonUtility.FromJson<Levels>(Resources.Load<TextAsset>("originaldata/v13").text).levels;
    }
    private static int First(string text){var m=Regex.Match(text??"","\\d+");int n;return m.Success && int.TryParse(m.Value,out n)?n:0;}
    public bool IsEquipment(int id){return Array.Exists(data.equips,i=>i.id==id);}
    public bool Equip(int id,int heroId,out string message)
    {
        var item=data.AnyItemById(id);message=null;
        if(item==null || !IsEquipment(id) || item.part<0 || item.part>=6){message="Món này không phải trang bị sáu vị trí.";return false;}
        if(!state.owned.Contains(heroId)){message="Chọn một nhân vật đã sở hữu.";return false;}
        var hero=state.Hero(heroId,data);
        if(hero.equips[item.part]==id){hero.equips[item.part]=0;message="Đã tháo "+item.name;state.Save();return true;}
        if(state.Free(id)<1){message="Không còn bản trang bị trống.";return false;}
        hero.equips[item.part]=id;state.Save();message="Đã trang bị "+item.name+" cho "+data.HeroById(heroId).name;return true;
    }
    public bool Use(int id,int heroId,out string message)
    {
        message=null;var item=data.AnyItemById(id);
        if(item==null || state.Free(id)<1){message="Không còn vật phẩm có thể dùng.";return false;}
        bool used;int consumed;
        if(TryExpandedUse(item,heroId,out used,out consumed,out message))
        {if(used){if(!state.Take(id,consumed))throw new InvalidOperationException("Inventory changed during item transaction");state.Save();}return used;}
        int amount=Math.Max(1,First(item.remark));
        if(item.cat2==103)
        {
            if(!state.owned.Contains(heroId)){message="Chọn nhân vật nhận EXP trong Đội hình trước.";return false;}
            var hero=state.Hero(heroId,data);int cap=Math.Max(1,Math.Min(300,state.teamLevel));
            if(hero.lv>=cap){message="Nhân vật đã đạt giới hạn cấp đội.";return false;}
            long xp=(long)state.HeroExp(heroId)+amount;
            while(hero.lv<cap){var row=Array.Find(levels,l=>l.lv==hero.lv);if(row==null || row.exp<=0 || xp<row.exp)break;xp-=row.exp;hero.lv++;}
            state.SetHeroExp(heroId,hero.lv>=cap?0:(int)Math.Min(int.MaxValue,xp));state.Inc12(OriginalTasks12.POTION);
            message="Đã dùng "+item.name+" · nhân vật Lv"+hero.lv;
        }
        else if(item.cat2==106 || item.cat2==119)
        {if(state.stamina>int.MaxValue-amount){message="Thể lực đã đầy.";return false;}state.stamina+=amount;message="Thể lực +"+amount;}
        else if(item.cat2==1)
        {if(state.adventureEnergy>int.MaxValue-amount){message="Năng lượng đã đầy.";return false;}state.adventureEnergy+=amount;message="Năng lượng mạo hiểm +"+amount;}
        else if(item.cat2==109){state.diamond=checked(state.diamond+100);message="Kim cương +100";}
        else if(id>=8780 && id<=8782)
        {
            var pool=Array.FindAll(data.heroes,h=>h.id<=89999 && h.star==item.star && h.intel<=99 && !string.IsNullOrEmpty(h.anim) && !string.IsNullOrEmpty(h.card) && (h.name??"").Trim()!="Stay tuned");
            if(pool.Length==0){message="Không tìm thấy nhân vật phù hợp với kẹo.";return false;}
            var hero=pool[UnityEngine.Random.Range(0,pool.Length)];bool duplicate=state.owned.Contains(hero.id);state.owned.Add(hero.id);
            message="Nhận "+hero.name+(duplicate?" · thêm một bản dự trữ":" · nhân vật mới");
        }
        else
        {
            // The original OpenOne dispatch chooses equipment/rune pools by the item's actual remark and star.
            var candidates=new List<OriginalGameData.Item>();string text=item.remark??"";var starMatch=Regex.Match(item.name??"","(\\d)\\s*sao");int star=starMatch.Success?int.Parse(starMatch.Groups[1].Value):item.star;
            if(item.useType==2 && text.Contains("trang bị") && text.Contains("ngẫu nhiên"))candidates.AddRange(Array.FindAll(data.equips,r=>r.star==star));
            else if(item.useType==2 && (text.Contains("Phù Văn") || text.Contains("Tinh Hoa")) && text.Contains("ngẫu nhiên"))
            {bool essence=text.Contains("Tinh Hoa");candidates.AddRange(Array.FindAll(data.runes,r=>r.star==star && (r.part==4)==essence));}
            if(candidates.Count==0){message="Chưa khôi phục thao tác riêng của món này. Vật phẩm vẫn ở trong kho.";return false;}
            var reward=candidates[UnityEngine.Random.Range(0,candidates.Count)];if(state.Has(reward.id)==int.MaxValue){message="Kho đã đầy.";return false;}state.Add(reward.id,1);message="Nhận "+reward.name;
        }
        if(!state.Take(id,1))throw new InvalidOperationException("Inventory changed during local transaction");state.Save();return true;
    }
}
