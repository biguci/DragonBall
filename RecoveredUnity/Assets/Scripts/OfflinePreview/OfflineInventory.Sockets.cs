// C#, OfflineInventory.Sockets.cs, Unity 6000.6/iOS; native RuneSlot grouping, essence duplicate rules, saved hero*100+slot levels and feed tables.
using System;
using System.Collections.Generic;
using UnityEngine;
public sealed partial class OfflineInventory
{
    [Serializable] private sealed class RuneTable {public RuneNeed[] levels;public RuneFood[] feed;}
    [Serializable] private sealed class RuneNeed {public int star,lv,exp;}
    [Serializable] private sealed class RuneFood {public int id,exp,cat;}
    private RuneTable runeTable;
    private static string RuneType(OriginalGameData.Item item)
    {foreach(var command in OriginalNativeCommands141.Read(item.attrs))return command[0];return "#"+item.id;}
    public bool IsSocketItem(int id){return Array.Exists(data.runes,i=>i.id==id) || Array.Exists(data.crystals,i=>i.id==id);}
    public bool EquipSocket(int id,int heroId,int selectedSlot,out string message)
    {
        message=null;var item=data.AnyItemById(id);if(item==null || !IsSocketItem(id) || !state.owned.Contains(heroId)){message="Chọn nhân vật đã sở hữu và vật phẩm khảm.";return false;}
        bool crystal=Array.Exists(data.crystals,i=>i.id==id);var hero=state.Hero(heroId,data);int slot=crystal?selectedSlot%3:selectedSlot;
        if(slot<0 || slot>=(crystal?3:15)){message="Ô khảm không hợp lệ.";return false;}
        var sockets=crystal?hero.crystals:hero.runes;
        if(sockets[slot]==id){sockets[slot]=0;state.Save();message="Đã tháo "+item.name;return true;}
        if(!crystal && (slot<12?item.cat2!=203 || item.part!=slot/4+1:item.cat2!=204 || item.part!=4)){message="Phù văn này không hợp ô "+(slot+1)+". Ô1–4 loại1; 5–8 loại2; 9–12 loại3; 13–15 tinh hoa.";return false;}
        if(state.Free(id)<1){message="Không còn bản vật phẩm trống.";return false;}
        for(int i=crystal?0:slot>=12?12:sockets.Length;i<sockets.Length;i++)
        {
            if(i==slot || sockets[i]==0)continue;var other=data.AnyItemById(sockets[i]);
            if(crystal?sockets[i]==id:other!=null && (other.id==id || RuneType(other)==RuneType(item))){message="Nhân vật đã có tinh hoa/tinh thể cùng loại.";return false;}
        }
        sockets[slot]=id;state.Save();message="Đã khảm "+item.name+" vào ô "+(slot+1);return true;
    }
    public bool FeedRune(int foodId,int heroId,int slot,out string message)
    {
        message=null;if(!state.owned.Contains(heroId) || slot<12 || slot>=15){message="Chọn nhân vật và ô tinh hoa13–15 để nâng cấp.";return false;}
        var hero=state.Hero(heroId,data);var target=data.AnyItemById(hero.runes[slot]);if(target==null){message="Ô tinh hoa đang trống.";return false;}
        if(runeTable==null)runeTable=JsonUtility.FromJson<RuneTable>(Resources.Load<TextAsset>("originaldata/rune_exp_v15").text);
        var food=Array.Find(runeTable.feed,f=>f.id==foodId);if(food==null || food.exp<1 || state.Free(foodId)<1 || foodId==target.id){message="Không có nguyên liệu phù văn phù hợp.";return false;}
        if(state.runeLv15==null)state.runeLv15=new List<RuneLv15>();int key=checked(heroId*100+slot);var saved=state.runeLv15.Find(r=>r.key==key);int lv=saved==null?1:Math.Max(1,saved.lv);
        if(lv>=200){message="Tinh hoa đã đạt cấp200.";return false;}int xp=checked((saved==null?0:saved.exp)+food.exp);
        while(lv<200){var row=Array.Find(runeTable.levels,l=>l.star==target.star && l.lv==lv);if(row==null || row.exp<1){message="Thiếu bảng EXP cấp tinh hoa; nguyên liệu được giữ lại.";return false;}if(xp<row.exp)break;xp-=row.exp;lv++;}
        if(saved==null){saved=new RuneLv15{key=key};state.runeLv15.Add(saved);}saved.lv=lv;saved.exp=lv>=200?0:xp;state.Take(foodId,1);state.Save();message="Tinh hoa Lv"+lv+" · EXP "+saved.exp;return true;
    }
    public static float RuneMultiplier(OriginalState state,int hero,int slot)
    {if(slot<12 || state.runeLv15==null)return 1;var level=state.runeLv15.Find(r=>r.key==hero*100+slot);return level==null?1:1+.05f*(Math.Max(1,level.lv)-1);}
}
