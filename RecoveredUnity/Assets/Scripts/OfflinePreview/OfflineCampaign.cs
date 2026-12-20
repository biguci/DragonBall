// C#, OfflineCampaign.cs, Unity 6000.6/iOS; offline entry/reward transaction using exported campaign costs, rewards and team-level table.
using System;
using UnityEngine;
public sealed class OfflineCampaign
{
    [Serializable] private sealed class Levels {public Level[] levels;}
    [Serializable] private sealed class Level {public int lv,teamExp;}
    private readonly OriginalGameData data;
    private readonly OriginalState state;
    private readonly Level[] levels;
    private bool entered,settled;
    private OriginalGameData.Stage stage;
    public OfflineCampaign(OriginalGameData data,OriginalState state)
    {this.data=data;this.state=state;levels=JsonUtility.FromJson<Levels>(Resources.Load<TextAsset>("originaldata/v13").text).levels;}
    public static int Cost(OriginalGameData.Stage stage){return stage.power>0?stage.power:6;}
    public bool CanEnter(OriginalGameData.Stage selected,out string error)
    {
        error=null;if(entered){error="Đã vào trận.";return false;}
        if(selected==null || data.StageById(selected.id)!=selected){error="Màn chơi không hợp lệ.";return false;}
        if(state.teamLevel<selected.level){error="Cần cấp đội "+selected.level;return false;}
        var list=data.StagesOf(selected.chapterId);int index=list.FindIndex(s=>s.id==selected.id);
        if(index>0 && state.StarOf(list[index-1].id)<1){error="Hãy vượt màn trước.";return false;}
        bool owned=false;foreach(int id in state.team){if(id==0)continue;if(!state.owned.Contains(id) || data.HeroById(id)==null){error="Đội hình có nhân vật chưa sở hữu.";return false;}owned=true;}
        if(!owned){error="Cần ít nhất một nhân vật trong đội.";return false;}
        if(state.stamina<Cost(selected)){error="Không đủ thể lực: cần "+Cost(selected);return false;}return true;
    }
    public bool Enter(OriginalGameData.Stage selected,OriginalBattle battle,out string error)
    {
        if(!CanEnter(selected,out error))return false;
        battle.data=data;battle.stage=selected;battle.Begin(state.team);
        if(battle.phase!=OriginalBattle.Phase.Fighting){error=battle.failure;return false;}
        state.stamina-=Cost(selected);state.Save();stage=selected;entered=true;return true;
    }
    public bool Settle(OriginalBattle battle)
    {
        if(!entered || settled || !battle.AcceptsResult || battle.stage!=stage)return false;settled=true;
        if(battle.Won)
        {
            state.SetStar(stage.id,Math.Max(1,battle.ResultStars));state.gold=checked(state.gold+Math.Max(0,stage.money));
            state.teamExp=checked(state.teamExp+Math.Max(0,stage.teamExp));
            while(state.teamLevel<300)
            {var next=Array.Find(levels,l=>l.lv==state.teamLevel);if(next==null || next.teamExp<=0 || state.teamExp<next.teamExp)break;state.teamExp-=next.teamExp;state.teamLevel++;}
            if(stage.reward>0 && (data.AnyItemById(stage.reward)!=null || data.ItemById(stage.reward)!=null))state.Add(stage.reward,1);
            state.Inc12(OriginalTasks12.STAGE,1);state.Inc12(stage.type==0?OriginalTasks12.NORMAL:OriginalTasks12.ELITE,1);
        }
        state.Save();return true;
    }
}
