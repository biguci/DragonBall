// C#, OfflinePreview.cs, Unity 6000.6/iOS; explicit offline preview UI over restored data/State, not the original navigation or battle renderer.
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
public sealed partial class OfflinePreview : MonoBehaviour
{
    public const string Version = "0.3-buffs-items-preview";
    private OriginalGameData data;
    private OriginalState state;
    private OriginalLimitedPartnerConfig15 eventConfig;
    private Font font;
    private Text status, details, balance;
    private Transform content;
    private RectTransform safe;
    private GridLayoutGroup grid;
    private readonly Dictionary<string, Texture2D> cards = new Dictionary<string, Texture2D>();
    private int tab, slot, page, selected;
    private bool eventFixture;
    private string message="Chọn đội hình rồi vào Màn chơi để đánh trận.";
    private static readonly Color Ink = new Color(.075f,.10f,.16f);
    private static readonly Color Panel = new Color(.13f,.18f,.27f);
    public bool Ready { get; private set; }
    public string Failure { get; private set; }
    public int HeroCount { get { return data == null ? 0 : data.heroes.Length; } }
    public int StageCount { get { return data == null ? 0 : data.stages.Length; } }
    public void Initialize()
    {
        if (Ready) return;
        font=Resources.Load<Font>("originalfonts/font");
        if (!font) throw new InvalidOperationException("Original Vietnamese font missing");
        data=OriginalGameData.LoadAll();
        var config=Resources.Load<TextAsset>("originaldata/limited_partner_v15");
        if (!config) throw new InvalidOperationException("Offline event fixture missing");
        eventConfig=JsonUtility.FromJson<OriginalLimitedPartnerConfig15>(config.text);
        UseProfile(false);
        BuildUi(); Ready=true; Refresh();
    }
    private void Start()
    {
        try { Initialize(); }
        catch(Exception e)
        {
            Failure=e.ToString(); Debug.LogException(e);
            if(status) status.text="Không nạp được bản thử: "+e.Message;
        }
    }
    private void UseProfile(bool fixture)
    {
        eventFixture=fixture;
        TTRTSession.Account=fixture?"ios-preview-event":"ios-preview";
        TTRTSession.SaveKey=fixture?"dragonball_ios_event_preview_v1":"dragonball_ios_preview_v1";
        TTRTSession.Online=false;
        OriginalState.Forget(); state=OriginalState.Current;
        bool fresh=state.inv.Count==0;
        state.EnsureSeed(data);
        if(fixture && fresh) {state.teamLevel=10; state.Save();}
        if(state.limitedPartner15==null)
        {
            state.limitedPartner15=new OriginalLimitedPartner15();
            state.limitedPartner15.Open(DateTimeOffset.UtcNow.ToUnixTimeSeconds(),eventConfig);
            state.Save();
        }
        inventory=new OfflineInventory(data,state);shop=new OfflineGoldShop(data,state);
    }
    private GameObject Node(string name, Transform parent, params Type[] components)
    {
        var go=new GameObject(name,typeof(RectTransform)); go.transform.SetParent(parent,false);
        foreach(var c in components) go.AddComponent(c);
        return go;
    }
    private void Size(GameObject go, float height, float width=-1)
    {
        var l=go.GetComponent<LayoutElement>() ?? go.AddComponent<LayoutElement>();
        l.preferredHeight=height; l.minHeight=height;
        if(width>=0) {l.preferredWidth=width;l.minWidth=width;}
    }
    private Text Label(Transform parent,string value,int size=24,float height=50)
    {
        var go=Node("Text",parent,typeof(Text)); var t=go.GetComponent<Text>();
        t.font=font;t.fontSize=size;t.text=value;t.color=Color.white;t.alignment=TextAnchor.MiddleLeft;
        t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Truncate;
        t.raycastTarget=false;Size(go,height);return t;
    }
    private Button Button(Transform parent,string text,Action action,float height=58)
    {
        var go=Node(text,parent,typeof(Image),typeof(Button));go.GetComponent<Image>().color=Panel;
        var b=go.GetComponent<Button>(); b.onClick.AddListener(()=>action());Size(go,height);
        var label=Label(go.transform,text,22,height); label.alignment=TextAnchor.MiddleCenter;
        Fill(label.rectTransform,8);return b;
    }
    private static void Fill(RectTransform rect,float pad=0)
    {
        rect.anchorMin=Vector2.zero;rect.anchorMax=Vector2.one;rect.offsetMin=new Vector2(pad,pad);rect.offsetMax=new Vector2(-pad,-pad);
    }
    private Transform Row(Transform parent,int height)
    {
        var r=Node("Row",parent,typeof(HorizontalLayoutGroup));Size(r,height);
        var l=r.GetComponent<HorizontalLayoutGroup>();l.spacing=6;l.childControlHeight=true;l.childControlWidth=true;l.childForceExpandWidth=true;l.childForceExpandHeight=false;
        return r.transform;
    }
    private Transform Column(Transform parent,string name)
    {
        var go=Node(name,parent,typeof(VerticalLayoutGroup));var l=go.GetComponent<VerticalLayoutGroup>();
        l.spacing=8;l.childControlHeight=true;l.childControlWidth=true;l.childForceExpandHeight=false;l.childForceExpandWidth=true;
        return go.transform;
    }
    private void BuildUi()
    {
        var canvas=Node("Offline Preview Canvas",transform,typeof(Canvas),typeof(CanvasScaler),typeof(GraphicRaycaster));
        canvas.GetComponent<Canvas>().renderMode=RenderMode.ScreenSpaceOverlay;
        var scaler=canvas.GetComponent<CanvasScaler>();scaler.uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution=new Vector2(1280,720);scaler.screenMatchMode=CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;scaler.matchWidthOrHeight=1;
        var bg=Node("Background",canvas.transform,typeof(Image));bg.GetComponent<Image>().color=Ink;Fill((RectTransform)bg.transform);
        var body=Column(canvas.transform,"Safe area");safe=(RectTransform)body;UpdateSafeArea();
        body.GetComponent<VerticalLayoutGroup>().padding=new RectOffset(18,18,10,10);
        Label(body,"DRAGONBALL · OFFLINE PREVIEW 0.3",28,36);
        status=Label(body,"Bản thử chiến đấu offline.",20,28);
        balance=Label(body,"",22,36);
        var workspace=Node("Landscape workspace",body,typeof(HorizontalLayoutGroup));workspace.AddComponent<LayoutElement>().flexibleHeight=1;
        var horizontal=workspace.GetComponent<HorizontalLayoutGroup>();horizontal.spacing=14;horizontal.childControlHeight=true;horizontal.childControlWidth=true;
        horizontal.childForceExpandHeight=true;horizontal.childForceExpandWidth=false;
        var main=Column(workspace.transform,"Catalog");var mainSize=main.gameObject.AddComponent<LayoutElement>();mainSize.flexibleWidth=1;mainSize.minWidth=360;
        var sidebar=Column(workspace.transform,"Details and actions");var sideSize=sidebar.gameObject.AddComponent<LayoutElement>();sideSize.minWidth=300;sideSize.preferredWidth=300;sideSize.flexibleWidth=0;
        var tabs=Row(main,52);string[] names={"Đội hình","Kho","Triệu hồi","Màn chơi","Shop","Ngoại hình"};
        for(int i=0;i<names.Length;i++) {int n=i;Button(tabs,names[i],()=>{tab=n;page=0;Refresh();},52);}
        var viewportHost=Node("Scroll",main,typeof(Image),typeof(ScrollRect));viewportHost.GetComponent<Image>().color=new Color(.09f,.12f,.19f);
        viewportHost.AddComponent<LayoutElement>().flexibleHeight=1;
        var viewport=Node("Viewport",viewportHost.transform,typeof(RectMask2D));Fill((RectTransform)viewport.transform);
        var items=Node("Grid",viewport.transform,typeof(GridLayoutGroup),typeof(ContentSizeFitter));content=items.transform;
        var rect=(RectTransform)content;rect.anchorMin=new Vector2(0,1);rect.anchorMax=Vector2.one;rect.pivot=new Vector2(.5f,1);rect.anchoredPosition=Vector2.zero;rect.sizeDelta=Vector2.zero;
        grid=items.GetComponent<GridLayoutGroup>();grid.constraint=GridLayoutGroup.Constraint.FixedColumnCount;grid.constraintCount=4;
        grid.cellSize=new Vector2(180,190);grid.spacing=new Vector2(10,10);grid.padding=new RectOffset(12,12,12,12);
        items.GetComponent<ContentSizeFitter>().verticalFit=ContentSizeFitter.FitMode.PreferredSize;
        var scroll=viewportHost.GetComponent<ScrollRect>();scroll.content=rect;scroll.viewport=(RectTransform)viewport.transform;scroll.horizontal=false;scroll.vertical=true;scroll.movementType=ScrollRect.MovementType.Clamped;
        var navigation=Row(main,44);
        Button(navigation,"Trang trước",()=>{page=Math.Max(0,page-1);Refresh();},44);
        Button(navigation,"Trang sau",()=>{page++;Refresh();},44);
        Label(sidebar,"CHI TIẾT / THAO TÁC",22,28);
        details=Label(sidebar,"",21,190);var detailSize=details.GetComponent<LayoutElement>();detailSize.minHeight=80;detailSize.flexibleHeight=1;
        Button(sidebar,"Đổi hồ sơ: gốc ↔ mẫu thử sự kiện Lv10",()=>{UseProfile(!eventFixture);message="Đã đổi hồ sơ riêng; tiến trình của mỗi hồ sơ được lưu độc lập.";Refresh();},72);
        Button(sidebar,"Vị trí đội: 1–5",()=>{slot=(slot+1)%5;message="Vị trí đang chọn: "+(slot+1);Refresh();},52);
        Button(sidebar,"Thực hiện",PrimaryAction,52);
        Button(sidebar,"Kho: sở hữu / tất cả",()=>{allItems=!allItems;page=0;tab=1;Refresh();},44);
        Button(sidebar,"Ô khảm: đổi 1–15",()=>{socketSlot=(socketSlot+1)%15;message="Ô phù văn "+(socketSlot+1)+" / ô tinh thể "+(socketSlot%3+1);Refresh();},44);
        Button(sidebar,"Dùng món chọn nâng tinh hoa",()=>{string result;inventory.FeedRune(selectedItem,selected,socketSlot,out result);message=result;Refresh();},44);
        Button(sidebar,"Lưu / đọc lại",()=>{state.Save();OriginalState.Forget();state=OriginalState.Current;message="Đã lưu xuống máy và đọc lại tiến trình.";Refresh();},52);
        if(!FindFirstObjectByType<UnityEngine.EventSystems.EventSystem>())
            Node("EventSystem",transform,typeof(UnityEngine.EventSystems.EventSystem),typeof(UnityEngine.EventSystems.StandaloneInputModule));
    }
    private void UpdateGridColumns()
    {
        if(!grid || !content) return;
        float width=((RectTransform)content).rect.width;
        int columns=Mathf.Max(1,Mathf.FloorToInt((width-14f)/(grid.cellSize.x+grid.spacing.x)));
        if(grid.constraintCount!=columns) grid.constraintCount=columns;
    }
    private void UpdateSafeArea()
    {
        if(!safe || Screen.width<1 || Screen.height<1) return;
        var r=Screen.safeArea; safe.anchorMin=new Vector2(r.xMin/Screen.width,r.yMin/Screen.height);
        safe.anchorMax=new Vector2(r.xMax/Screen.width,r.yMax/Screen.height);safe.offsetMin=safe.offsetMax=Vector2.zero;
    }
    private void Update() { UpdateSafeArea(); UpdateGridColumns(); }
    private void OnApplicationPause(bool pause) {if(pause && Ready) state.Save();}
    private void OnApplicationQuit() {if(Ready) state.Save();}
    private void OnGUI() { if(!string.IsNullOrEmpty(Failure)) GUI.Label(new Rect(20,20,Screen.width-40,Screen.height-40),"Lỗi khởi động bản thử: "+Failure); }
    private void Clear()
    {
        for(int i=content.childCount-1;i>=0;i--) {var go=content.GetChild(i).gameObject;go.SetActive(false);Destroy(go);}
    }
    private void Refresh()
    {
        Clear(); balance.text=(eventFixture?"MẪU SỰ KIỆN":"HỒ SƠ GỐC")+" · Lv"+state.teamLevel+" · Vàng "+state.gold.ToString("N0")+" · KC "+state.diamond.ToString("N0")+" · TL "+state.stamina;
        status.text="0.3 · "+data.heroes.Length+" nhân vật / "+data.stages.Length+" màn / "+inventory.Items.Count+" vật phẩm · "+(tab==3?"Chọn màn → Thực hiện":tab==4?"Chọn món → Thực hiện để mua":tab==1?"Chọn món → Thực hiện để dùng / mặc":tab==5?"Chọn nhân vật để xem mô hình":"Chọn nhân vật → Thực hiện để xếp đội");
        grid.cellSize=new Vector2(180,190);
        if(tab==0 || tab==5) ShowHeroes(); else if(tab==1) ShowItems(); else if(tab==2) ShowEvent(); else if(tab==3) ShowStages();else ShowShop();
        Canvas.ForceUpdateCanvases();UpdateGridColumns();
        details.text=(tab==2 ? "Sự kiện Lv10 · Lượt "+state.limitedPartner15.calls+" · Điểm "+state.limitedPartner15.points+"\n" : "")+message;
    }
    private void ShowHeroes()
    {
        const int size=24;page=Math.Min(page,Math.Max(0,(data.heroes.Length-1)/size));
        for(int i=page*size;i<Math.Min(data.heroes.Length,(page+1)*size);i++)
        {
            var h=data.heroes[i];bool owned=state.owned.Contains(h.id);
            var b=Button(content,"",()=>{selected=h.id;if(tab==5){ShowAppearance(h);return;}message=h.name+" · "+h.star+"★ · "+(owned?"Đã sở hữu":"Chưa sở hữu")+"\nHP "+h.hp+" / ATK "+h.atk+" / DEF "+h.def+"\n"+h.desc+"\nĐang chọn vị trí "+(slot+1);details.text=message;},190);
            Texture2D texture;
            if(!string.IsNullOrEmpty(h.card))
            {
                if(!cards.TryGetValue(h.card,out texture)) {texture=Resources.Load<Texture2D>("originalsprites/herocard/"+h.card);cards.Add(h.card,texture);}
                if(texture)
                {
                    var image=Node("Original hero card",b.transform,typeof(RawImage));var raw=image.GetComponent<RawImage>();raw.texture=texture;raw.raycastTarget=false;
                    var r=(RectTransform)image.transform;r.anchorMin=r.anchorMax=new Vector2(.5f,.64f);
                    float width=Mathf.Min(160f,120f*texture.width/texture.height);
                    r.sizeDelta=new Vector2(width,width*texture.height/texture.width);r.anchoredPosition=Vector2.zero;
                }
            }
            var label=b.GetComponentInChildren<Text>();label.text=h.name+"\n"+(owned?"Đã có":"Xem dữ liệu");label.fontSize=19;
            label.rectTransform.anchorMax=new Vector2(1,.28f);label.rectTransform.offsetMin=new Vector2(6,4);label.rectTransform.offsetMax=new Vector2(-6,-4);
        }
    }
    private void ShowItems()
    {
        var list=allItems?inventory.Items:inventory.Items.FindAll(item=>state.Has(item.id)>0);
        int count=list.Count;page=Math.Min(page,Math.Max(0,(count-1)/24));
        for(int i=page*24;i<Math.Min(count,(page+1)*24);i++)
        {
            var item=list[i];var b=Button(content,item.name+"\n× "+state.Has(item.id),()=>{selectedItem=item.id;message=item.name+" (#"+item.id+")\n"+inventory.Purpose(item.id)+"\n"+item.remark+"\nĐã mặc: "+state.Worn(item.id)+" · Nhân vật chọn: "+selected;details.text=message;},190);
            AddItemIcon(b,item.photo);
        }
    }
    public bool Draw(int count)
    {
        OriginalLimitedPartnerConfig15.Reward[] rewards; string error;
        if(!state.limitedPartner15.TryDraw(eventConfig,count,state.teamLevel,DateTimeOffset.UtcNow.ToUnixTimeSeconds(),ref state.diamond,n=>UnityEngine.Random.Range(0,n),out rewards,out error)) {message=error;return false;}
        var lines=new List<string>();
        foreach(var reward in rewards)
        {
            if(reward.hero)
            {
                var hero=data.HeroById(reward.id);bool duplicate=state.owned.Contains(reward.id);
                state.owned.Add(reward.id);
                lines.Add((hero==null?reward.id.ToString():hero.name)+(duplicate?" (thêm bản dự trữ)":" (mới)"));
            }
            else {state.Add(reward.id,reward.count);var item=data.ItemById(reward.id);lines.Add((item==null?reward.id.ToString():item.name)+" ×"+reward.count);}
        }
        state.Save();message=string.Join(" · ",lines.ToArray());return true;
    }
    private void ShowEvent()
    {
        grid.cellSize=new Vector2(180,120);
        Button(content,"Quay 1\nMiễn phí / "+eventConfig.singleCost+" KC",()=>{Draw(1);Refresh();},120);
        Button(content,"Quay 10\n"+eventConfig.tenCost+" KC",()=>{Draw(10);Refresh();},120);
        foreach(var chest in eventConfig.chests)
        {
            int index=Array.IndexOf(eventConfig.chests,chest);
            Button(content,"Mốc "+chest.calls+" lượt\n"+(state.limitedPartner15.claimed.Contains(index)?"Đã nhận":"Nhận thưởng"),()=>{
                bool granted=state.limitedPartner15.Claim(eventConfig,index,()=>{foreach(var r in chest.rewards) state.Add(r.id,r.count);return true;});
                if(granted) state.Save();message=granted?"Đã nhận và lưu thưởng mốc.":"Chưa đủ lượt hoặc đã nhận.";Refresh();},120);
        }

    }
    private void ShowStages()
    {
        grid.cellSize=new Vector2(180,120);page=Math.Min(page,Math.Max(0,(data.stages.Length-1)/36));
        for(int i=page*36;i<Math.Min(data.stages.Length,(page+1)*36);i++)
        {
            var s=data.stages[i];Button(content,s.id+" · "+s.name+"\n"+state.StarOf(s.id)+"★",()=>{selectedStage=s.id;message=s.name+"\nChương "+s.chapterId+" · Thể lực "+OfflineCampaign.Cost(s)+" · Cấp "+s.level+"\nThưởng "+s.money+" vàng / "+s.teamExp+" EXP đội\nBấm Thực hiện để vào đánh.";details.text=message;},120);
        }
    }
    public void EquipSelected()
    {
        if(selected==0 || !state.owned.Contains(selected)) {message="Chọn một nhân vật đã sở hữu trước.";}
        else
        {
            for(int i=0;i<state.team.Length;i++) if(state.team[i]==selected) state.team[i]=0;
            state.team[slot]=selected;state.Save();message="Đã lưu đội hình: "+string.Join(", ",Array.ConvertAll(state.team,id=>id.ToString()));
        }
        Refresh();
    }
}
