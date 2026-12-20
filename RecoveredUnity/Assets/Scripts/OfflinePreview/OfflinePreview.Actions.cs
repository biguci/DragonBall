// C#, OfflinePreview.Actions.cs, Unity 6000.6/iOS; playable campaign entry, original-price shop and live appearance preview.
using System;
using UnityEngine;
using UnityEngine.UI;
public sealed partial class OfflinePreview
{
    private OfflineInventory inventory;
    private OfflineGoldShop shop;
    private int selectedStage=2000,selectedItem,selectedGood;
    private bool allItems;
    private int socketSlot=12;
    private GameObject overlay;
    public OriginalBattle ActiveBattle {get;private set;}
    private void PrimaryAction()
    {
        if(tab==0){EquipSelected();return;}
        if(tab==3){EnterStage(selectedStage);return;}
        if(tab==4){string error;message=shop.Buy(selectedGood,1,DateTime.Now,out error)?"Đã mua và lưu vật phẩm vào kho.":error;Refresh();return;}
        if(tab==1)
        {string result;if(inventory.IsEquipment(selectedItem))inventory.Equip(selectedItem,selected,out result);else if(inventory.IsSocketItem(selectedItem))inventory.EquipSocket(selectedItem,selected,socketSlot,out result);else inventory.Use(selectedItem,selected,out result);message=result;Refresh();return;}
        if(tab==5){var hero=data.HeroById(selected);if(hero!=null)ShowAppearance(hero);}
    }
    private void AddItemIcon(Button button,int photo)
    {
        var texture=OfflineSpriteCatalog.Photo(photo);if(!texture)return;
        var image=Node("Original item icon",button.transform,typeof(RawImage)).GetComponent<RawImage>();image.texture=texture;image.raycastTarget=false;
        var rect=image.rectTransform;rect.anchorMin=rect.anchorMax=new Vector2(.5f,.67f);rect.sizeDelta=new Vector2(72,72);rect.anchoredPosition=Vector2.zero;
        var label=button.GetComponentInChildren<Text>();label.fontSize=18;label.rectTransform.anchorMax=new Vector2(1,.42f);
    }
    private void ShowShop()
    {
        var goods=Array.FindAll(shop.Goods,g=>state.teamLevel>=g.level);page=Math.Min(page,Math.Max(0,(goods.Length-1)/24));
        for(int i=page*24;i<Math.Min(goods.Length,(page+1)*24);i++)
        {
            var good=goods[i];var item=data.AnyItemById(good.id);if(item==null)continue;
            var button=Button(content,item.name+"\n"+good.cost.ToString("N0")+" vàng"+(shop.Bought(good,DateTime.Now)?" · Hết lượt":""),()=>{selectedGood=good.id;message=item.name+"\n"+item.remark+"\nGiá: "+good.cost.ToString("N0")+" vàng / món\n"+(good.limit>0?"Giới hạn "+good.limit+" mỗi đợt.":"Không giới hạn.")+"\nLàm mới 0h, 9h, 12h, 18h, 21h.\nBấm Thực hiện để mua 1.";details.text=message;},190);
            AddItemIcon(button,item.photo);
        }
    }
    private RectTransform OpenOverlay(string name)
    {
        safe.gameObject.SetActive(false);overlay=Node(name,safe.parent,typeof(Image));overlay.GetComponent<Image>().color=Ink;
        var rect=(RectTransform)overlay.transform;Fill(rect);return rect;
    }
    public void CloseOverlay()
    {
        if(overlay){overlay.SetActive(false);Destroy(overlay);}overlay=null;ActiveBattle=null;safe.gameObject.SetActive(true);Refresh();
    }
    public bool EnterStage(int id)
    {
        if(overlay)return false;var campaign=new OfflineCampaign(data,state);var stage=data.StageById(id);string error;
        if(!campaign.CanEnter(stage,out error)){message=error;Refresh();return false;}
        var root=OpenOverlay("Offline campaign");var battle=root.gameObject.AddComponent<OriginalBattle>();ActiveBattle=battle;
        battle.onClose=CloseOverlay;
        battle.onWin=stars=>{if(campaign.Settle(battle))message="Thắng "+stage.name+" · "+stars+"★ · +"+stage.money+" vàng / +"+stage.teamExp+" EXP đội. Đã lưu.";};
        battle.onLose=()=>{campaign.Settle(battle);message="Thất bại. Đã lưu thể lực đã dùng.";};
        if(!campaign.Enter(stage,battle,out error)){message=error;CloseOverlay();return false;}return true;
    }
    private void ShowAppearance(OriginalGameData.Hero hero)
    {
        var root=OpenOverlay("Appearance "+hero.id);
        try
        {
            var actor=OriginalSpineGraphic.Create(root,hero.anim,"stand",1);actor.rectTransform.anchoredPosition=new Vector2(0,-220);
            actor.rectTransform.localScale=Vector3.one*(360/Mathf.Max(1,actor.Top()));
            var title=Label(root,hero.name+" · mô hình và animation gốc",28,60);title.alignment=TextAnchor.MiddleCenter;
            title.rectTransform.anchorMin=new Vector2(0,1);title.rectTransform.anchorMax=Vector2.one;title.rectTransform.pivot=new Vector2(.5f,1);title.rectTransform.sizeDelta=new Vector2(0,60);title.rectTransform.anchoredPosition=Vector2.zero;
            var actions=Row(root,58);var rect=(RectTransform)actions;rect.anchorMin=Vector2.zero;rect.anchorMax=new Vector2(1,0);rect.pivot=new Vector2(.5f,0);rect.anchoredPosition=new Vector2(0,12);rect.sizeDelta=new Vector2(-24,58);
            foreach(string name in actor.AnimationNames){string animation=name;var button=Button(actions,animation,()=>{actor.StopLoop();actor.Loop(animation);actor.Play(animation);},58);button.GetComponentInChildren<Text>().fontSize=18;}
            Button(actions,"Quay lại",CloseOverlay,58);
        }
        catch(Exception e){message="Không mở được mô hình: "+e.Message;CloseOverlay();}
    }
}
