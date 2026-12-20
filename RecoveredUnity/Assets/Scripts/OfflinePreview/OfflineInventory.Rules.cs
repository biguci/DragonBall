// C#, OfflineInventory.Rules.cs, Unity 6000.6/iOS; original ItemKind/OpenOne categories, extracted candy mappings, piece recipes and atomic named gifts.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;
using UnityEngine;
public sealed partial class OfflineInventory
{
    [Serializable] private sealed class Piece {public int id,hero,need;}
    [Serializable] private sealed class Pieces {public Piece[] items;}
    [Serializable] private sealed class Candy {public int item,hero;}
    [Serializable] private sealed class Candies {public Candy[] items;}
    private sealed class Prize {public int kind,id;public long count;}
    private Piece[] pieceRecipes;
    private Candy[] candyMap;
    private static bool Contains(string value,string token){return (value??"").IndexOf(token,StringComparison.OrdinalIgnoreCase)>=0;}
    private static int Star(string text,int fallback)
    {var m=Regex.Match(text??"","(\\d)\\s*sao",RegexOptions.IgnoreCase);return m.Success?int.Parse(m.Groups[1].Value):fallback;}
    private int Kind(OriginalGameData.Item item)
    {
        string name=item.name??"",remark=item.remark??"";int id=item.id,cat=item.cat2;
        if(cat==125)return 25;if(item.useType==2 && (Contains(remark,"mảnh anh hùng") || Contains(name,"mảnh anh hùng")))return 26;
        if(id==8037)return 23;if(id==8435)return 21;if(cat==128 || id==8938)return 16;
        if(id==8773 || id==8774 || id==8865 || id==8960)return 17;
        if(cat==106 || cat==119)return 4;if(cat==109)return 7;if(cat==1)return 5;if(cat==103)return 3;
        if(id==8717)return 6;if(cat==110)return 8;if(cat==113)return 9;if(cat==127)return 11;
        if(item.useType==2 && Contains(remark,"kinh nghiệm VIP"))return 10;
        if(cat==111 || cat==112 || cat==121 || cat==126 || id==8772)return 20;if(cat==135)return 19;
        if(id==8283 || id==8284)return 22;if(id==8046 || id==8047)return 15;if(cat==104 && item.useType==0)return 18;
        if(item.useType!=2 && cat!=104)return cat==120 || cat==114 || cat==124?24:cat==0 && (Contains(remark,"đổi") || Contains(remark,"Hoạt động"))?20:0;
        if(Contains(remark,"anh hùng") && (Contains(remark,"ngẫu nhiên") || remark.Contains("~")))return 2;
        if(cat==0 && (Contains(remark,"anh hùng") || Contains(name,"Kẹo")))return 1;
        if(Contains(remark,"Phù Văn") || Contains(remark,"Tinh Hoa"))return 12;
        if(Contains(remark,"trang bị") && !remark.Contains("*"))return 13;
        return remark.Contains("*") || Contains(remark,"Có:")?14:15;
    }
    public string Purpose(int id)
    {
        var item=data.AnyItemById(id);if(item==null)return "Không có bản ghi vật phẩm.";
        if(IsEquipment(id))return "Mặc/tháo theo vị trí trang bị của nhân vật đang chọn.";
        if(Array.Exists(data.runes,r=>r.id==id))return "Khảm/tháo phù văn ở ô đang chọn.";
        if(Array.Exists(data.crystals,r=>r.id==id))return "Khảm/tháo tinh thể ở ô đang chọn.";
        switch(Kind(item))
        {
            case 1:case 2:return "Dùng để nhận nhân vật; bản trùng được giữ làm bản dự trữ.";
            case 3:return "Bình EXP: chọn nhân vật trước; giới hạn theo cấp đội.";
            case 4:return "Hồi thể lực.";case 5:return "Hồi năng lượng mạo hiểm.";case 6:return "Nhận vàng.";case 7:case 11:return "Nhận kim cương.";
            case 8:return "Nhận EXP đội.";case 9:return "Thẻ cấp VIP.";case 10:return "Nhận EXP VIP.";
            case 12:case 13:case 14:case 15:return "Mở quà theo bảng phần thưởng và nội dung gốc.";
            case 16:return "Dùng thẻ tăng EXP tiến giai cho nhân vật đang chọn.";
            case 25:return "Ghép đủ số mảnh trong công thức để nhận nhân vật.";case 26:return "Mở để nhận mảnh nhân vật.";
            default:return item.remark;
        }
    }
    private bool TryExpandedUse(OriginalGameData.Item item,int heroId,out bool used,out int consumed,out string message)
    {
        used=false;consumed=1;message=null;int kind=Kind(item);
        if(kind==25)
        {
            if(pieceRecipes==null)pieceRecipes=JsonUtility.FromJson<Pieces>(Resources.Load<TextAsset>("ttrt/hero_pieces").text).items;
            var recipe=Array.Find(pieceRecipes,p=>p.id==item.id);var hero=recipe==null?null:data.HeroById(recipe.hero);
            if(recipe==null || hero==null || recipe.need<1){message="Công thức mảnh chưa có nhân vật khả dụng; giữ nguyên vật phẩm.";return true;}
            if(state.Free(item.id)<recipe.need){message="Cần "+recipe.need+" mảnh để ghép "+hero.name+" · hiện có "+state.Free(item.id);return true;}
            consumed=recipe.need;state.owned.Add(hero.id);message="Đã ghép "+hero.name;used=true;return true;
        }
        if(kind==16)return UseGradeCard(item,heroId,out used,out message);
        if(kind==3 || kind==4 || kind==5)return false;
        var prizes=new List<Prize>();
        if(item.id==8046 || item.id==8047){prizes.Add(new Prize{kind=0,id=new[]{8041,8042,8043}[UnityEngine.Random.Range(0,3)],count=1});}
        else if(kind==1 || kind==2)
        {
            if(item.id==8318){message="Cell Max bị ẩn trong cấu hình APK này; kẹo được giữ lại.";return true;}
            if(candyMap==null)candyMap=JsonUtility.FromJson<Candies>(Resources.Load<TextAsset>("offlineport/candy_heroes").text).items;
            var row=Array.Find(candyMap,c=>c.item==item.id);OriginalGameData.Hero hero=null;
            if(row!=null)hero=data.HeroById(row.hero);
            else
            {
                int low=Star(item.remark,item.star),high=low;var match=Regex.Match(item.remark??"","(\\d)\\s*[~\\-]\\s*(\\d)\\s*sao");
                if(match.Success){low=int.Parse(match.Groups[1].Value);high=int.Parse(match.Groups[2].Value);}
                var pool=Array.FindAll(data.heroes,h=>h.id<=89999 && h.star>=low && h.star<=high && h.intel<=99 && !string.IsNullOrEmpty(h.card) && !string.IsNullOrEmpty(h.anim) && (h.name??"").Trim()!="Stay tuned");
                if(pool.Length>0)hero=pool[UnityEngine.Random.Range(0,pool.Length)];
            }
            if(hero==null){message="Nhân vật phần thưởng đang ẩn hoặc thiếu dữ liệu; kẹo được giữ lại.";return true;}prizes.Add(new Prize{kind=4,id=hero.id,count=1});
        }
        else if(kind==6)prizes.Add(new Prize{kind=1,count=100000});
        else if(kind==7 || kind==11)prizes.Add(new Prize{kind=2,count=100});
        else if(kind==8)prizes.Add(new Prize{kind=5,count=1000});
        else if(kind==9)prizes.Add(new Prize{kind=7,count=Math.Max(1,First(item.name))});
        else if(kind==10)prizes.Add(new Prize{kind=8,count=First(item.remark)>0?First(item.remark):10});
        else if(kind==12 || kind==13)
        {
            int star=Star(item.name,item.star);bool essence=Contains(item.remark,"Tinh Hoa");var pool=kind==13?Array.FindAll(data.equips,r=>r.star==star):Array.FindAll(data.runes,r=>r.star==star && (r.part==4)==essence);
            if(pool.Length>0)prizes.Add(new Prize{kind=0,id=pool[UnityEngine.Random.Range(0,pool.Length)].id,count=1});
        }
        else if(kind==26)
        {
            if(pieceRecipes==null)pieceRecipes=JsonUtility.FromJson<Pieces>(Resources.Load<TextAsset>("ttrt/hero_pieces").text).items;
            int low=Star(item.remark,item.star),high=low;var match=Regex.Match(item.remark??"","(\\d)\\s*[~\\-]\\s*(\\d)\\s*sao");if(match.Success){low=int.Parse(match.Groups[1].Value);high=int.Parse(match.Groups[2].Value);}
            var pool=Array.FindAll(pieceRecipes,p=>{var hero=data.HeroById(p.hero);return hero!=null && hero.star>=low && hero.star<=high;});
            if(pool.Length>0)prizes.Add(new Prize{kind=0,id=pool[UnityEngine.Random.Range(0,pool.Length)].id,count=1});
        }
        else if(kind==14 || kind==15)
        {
            long low,high;
            if(kind==15 && GoldRange(item.remark,out low,out high))prizes.Add(new Prize{kind=1,count=low+(long)(UnityEngine.Random.value*(high-low))});
            else if(!ParseGift(item.remark,prizes,out message))return true;
        }
        else return false;
        if(prizes.Count==0){message="Bảng phần thưởng chưa có lựa chọn khả dụng; vật phẩm được giữ lại.";return true;}
        if(!GrantPrizes(prizes,out message))return true;used=true;return true;
    }
    private static long GoldUnit(string unit)
    {switch((unit??"").Trim().ToLowerInvariant()){case "vạn":case "w":return 10000;case "ức":return 100000000;case "k":return 1000;default:return 1;}}
    private static bool GoldRange(string text,out long low,out long high)
    {
        low=high=0;var m=Regex.Match(text??"","(\\d+)\\s*(vạn|ức|w|k)?\\s*[-~–]\\s*(\\d+)\\s*(vạn|ức|w|k)?\\s*vàng",RegexOptions.IgnoreCase);
        if(m.Success){low=checked(long.Parse(m.Groups[1].Value)*GoldUnit(m.Groups[2].Value.Length>0?m.Groups[2].Value:m.Groups[4].Value));high=checked(long.Parse(m.Groups[3].Value)*GoldUnit(m.Groups[4].Value));if(high<low){long temp=low;low=high;high=temp;}return low>0;}
        m=Regex.Match(text??"","nhận\\s+(\\d+)\\s*(vạn|ức|w|k)?\\s*vàng",RegexOptions.IgnoreCase);if(!m.Success)return false;low=high=checked(long.Parse(m.Groups[1].Value)*GoldUnit(m.Groups[2].Value));return low>0;
    }
    private bool ParseGift(string text,List<Prize> prizes,out string error)
    {
        error=null;text=text??"";int start=Math.Max(text.LastIndexOf(':'),text.LastIndexOf('：'));if(start>=0)text=text.Substring(start+1);else{start=text.IndexOf("nhận",StringComparison.OrdinalIgnoreCase);if(start>=0)text=text.Substring(start+4);}
        foreach(string entry in text.Split(new[]{',','，'},StringSplitOptions.RemoveEmptyEntries))
        {
            string name=entry.Trim().TrimEnd('.','。');long count=1;var m=Regex.Match(name,"^(.*?)\\s*\\*\\s*(\\d+)$");if(m.Success){name=m.Groups[1].Value.Trim();count=long.Parse(m.Groups[2].Value);}
            m=Regex.Match(name,"^Vàng\\s*(\\d+)\\s*([WwKk]?)",RegexOptions.IgnoreCase);if(m.Success){prizes.Add(new Prize{kind=1,count=checked(long.Parse(m.Groups[1].Value)*GoldUnit(m.Groups[2].Value)*count)});continue;}
            m=Regex.Match(name,"^(\\d+)\\s*(thể lực|Kim Cương)",RegexOptions.IgnoreCase);if(m.Success){prizes.Add(new Prize{kind=Contains(m.Groups[2].Value,"thể lực")?3:2,count=checked(long.Parse(m.Groups[1].Value)*count)});continue;}
            var item=Items.Find(i=>string.Equals(i.name,name,StringComparison.OrdinalIgnoreCase));
            if(item==null)item=Items.Find(i=>i.name!=null && (string.Equals(i.name.Replace(" ",""),name.Replace(" ",""),StringComparison.OrdinalIgnoreCase)));
            if(item!=null){prizes.Add(new Prize{kind=0,id=item.id,count=count});continue;}
            int star=Star(name,0);var hero=star>0?Array.Find(data.heroes,h=>h.star==star && Contains(name,h.name) && !Contains(name,"Kẹo") && !Contains(name,"Viên")):null;
            if(hero!=null){prizes.Add(new Prize{kind=4,id=hero.id,count=count});continue;}
            error="Chưa đọc được phần thưởng ‘"+name+"’; không trừ hộp quà.";return false;
        }
        return true;
    }
    private bool GrantPrizes(List<Prize> prizes,out string message)
    {
        message=null;long gold=state.gold,diamond=state.diamond;int stamina=state.stamina,teamXp=state.teamExp,vipXp=state.vipExp;var items=new Dictionary<int,int>();
        try
        {
            foreach(var p in prizes)
            {
                if(p.count<=0 || p.count>int.MaxValue && p.kind!=1 && p.kind!=2)throw new OverflowException();
                switch(p.kind){case 0:int previous;items.TryGetValue(p.id,out previous);items[p.id]=checked(previous+(int)p.count);if((long)state.Has(p.id)+items[p.id]>int.MaxValue)throw new OverflowException();break;case 1:gold=checked(gold+p.count);break;case 2:diamond=checked(diamond+p.count);break;case 3:stamina=checked(stamina+(int)p.count);break;case 5:teamXp=checked(teamXp+(int)p.count);break;case 8:vipXp=checked(vipXp+(int)p.count);break;case 4:if(p.count>1000 || data.HeroById(p.id)==null)throw new InvalidOperationException("Invalid hero reward");break;}
            }
        }
        catch(Exception e) when(e is OverflowException || e is InvalidOperationException){message="Phần thưởng vượt giới hạn; vật phẩm được giữ lại.";return false;}
        state.gold=gold;state.diamond=diamond;state.stamina=stamina;state.teamExp=teamXp;state.vipExp=vipXp;var names=new List<string>();
        foreach(var p in prizes){if(p.kind==0){state.Add(p.id,(int)p.count);names.Add((data.AnyItemById(p.id)?.name??p.id.ToString())+" ×"+p.count);}else if(p.kind==4){for(int i=0;i<p.count;i++)state.owned.Add(p.id);names.Add(data.HeroById(p.id).name+" ×"+p.count);}else if(p.kind==7){state.vip=Math.Max(state.vip,Math.Min(16,(int)p.count));names.Add("VIP "+state.vip);}else names.Add((p.kind==1?"Vàng":p.kind==2?"KC":p.kind==3?"Thể lực":p.kind==5?"EXP đội":"EXP VIP")+" +"+p.count);}
        while(state.teamLevel<300){var row=Array.Find(levels,l=>l.lv==state.teamLevel);if(row==null || row.teamExp<=0 || state.teamExp<row.teamExp)break;state.teamExp-=row.teamExp;state.teamLevel++;}
        message=string.Join(" · ",names);return true;
    }
    private bool UseGradeCard(OriginalGameData.Item item,int heroId,out bool used,out string message)
    {
        used=false;message=null;if(!state.owned.Contains(heroId)){message="Chọn nhân vật nhận EXP tiến giai trước.";return true;}
        var hero=state.Hero(heroId,data);if(hero.strengthenLv>=Math.Min(20,OriginalProgression13.GradeLimit(hero.strengthenLimit))){message="Đã tới mốc cần đột phá; thẻ được giữ lại.";return true;}
        int value=item.id==8004?20:item.id==8005?100:item.id==8006?500:item.id==8007 || item.id==8938?2500:item.id==8008?12500:item.id==8009?62500:0;
        if(value==0){message="Không tìm thấy giá trị EXP của thẻ.";return true;}if(state.gold<10000){message="Cần 10.000 vàng để dùng thẻ tiến giai.";return true;}
        var doc=JsonUtility.FromJson<GradeTable>(Resources.Load<TextAsset>("originaldata/v13").text);int grade=hero.strengthenLv,xp=checked(state.StarExp(heroId)+value);
        OriginalProgression13.Advance(ref grade,Math.Min(20,hero.strengthenLimit),ref xp,next=>{if(hero.star>=7 && next>=1 && next<=20)return 62500;var row=Array.Find(doc.grades,g=>g.quality==hero.star && g.grade==next);return row==null?int.MaxValue:Math.Max(1,row.exp);});
        state.gold-=10000;hero.strengthenLv=grade;state.SetStarExp(heroId,xp);used=true;message="Tiến giai +"+grade+" · EXP "+xp;return true;
    }
    [Serializable] private sealed class GradeTable {public GradeRow[] grades;}
    [Serializable] private sealed class GradeRow {public int quality,grade,exp;}
}
