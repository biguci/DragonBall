// C#, OfflineGoldShop.cs, Unity 6000.6/iOS; original 32-row GoldShop14 table and local-time five-period claim keys.
using System;
using UnityEngine;
public sealed class OfflineGoldShop
{
    [Serializable] public sealed class Good {public int id,cost,level,limit,count;}
    [Serializable] private sealed class Table {public int currency;public Good[] rows;public int[] refreshHours;}
    private readonly Table table;
    private readonly OriginalGameData data;
    private readonly OriginalState state;
    public Good[] Goods {get {return table.rows;}}
    public OfflineGoldShop(OriginalGameData data,OriginalState state)
    {this.data=data;this.state=state;table=JsonUtility.FromJson<Table>(Resources.Load<TextAsset>("offlineport/gold_shop").text);if(table.currency!=5044 || table.rows.Length!=32)throw new FormatException("GoldShop14 table mismatch");}
    public int Period(DateTime now)
    {int bucket=0;for(int i=0;i<table.refreshHours.Length;i++)if(now.Hour>=table.refreshHours[i])bucket=i;return (int)(now.Date-new DateTime(2020,1,1)).TotalDays*table.refreshHours.Length+bucket;}
    public int ClaimKey(Good good,DateTime now){return 9000000+Period(now)%1000*1000+good.id%100;}
    public bool Bought(Good good,DateTime now){return good.limit>0 && state.claimed.Contains(ClaimKey(good,now));}
    public bool Buy(int id,int quantity,DateTime now,out string error)
    {
        error=null;var good=Array.Find(table.rows,g=>g.id==id);
        if(good==null || quantity<1 || quantity>99){error="Số lượng hoặc mặt hàng không hợp lệ.";return false;}
        if(state.teamLevel<good.level){error="Cần cấp đội "+good.level;return false;}
        if(good.limit>0 && (quantity>good.limit || Bought(good,now))){error="Đã hết lượt mua trong đợt này.";return false;}
        if(data.AnyItemById(id)==null && data.ItemById(id)==null){error="Không tìm thấy vật phẩm.";return false;}
        long total=(long)good.cost*quantity;if(total<0 || state.gold<total){error="Không đủ vàng.";return false;}
        if(state.Has(id)>int.MaxValue-good.count*quantity){error="Kho vật phẩm đã đầy.";return false;}
        state.gold-=total;state.Add(id,good.count*quantity);
        if(good.limit>0)
        {
            int periodStart=9000000+Period(now)%1000*1000;
            state.claimed.RemoveAll(k=>k>=9000000 && k<10000000 && (k<periodStart || k>periodStart+999));
            state.claimed.Add(ClaimKey(good,now));
        }
        state.Inc12(OriginalTasks12.BUY,quantity);state.Save();return true;
    }
}
