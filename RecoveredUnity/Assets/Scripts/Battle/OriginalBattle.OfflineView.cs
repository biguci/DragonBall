// C#, OriginalBattle.OfflineView.cs, Unity 6000.6/iOS; landscape battle viewport, real actor bars, input, bone-following effects and audio.
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
public sealed partial class OriginalBattle
{
    private sealed class Popup {public Text label;public Vector2 position;public float age;}
    private readonly List<Popup> popups=new List<Popup>();
    private readonly Dictionary<Unit,Text> headLabels=new Dictionary<Unit,Text>();
    private AudioSource music,sound;
    private const float WorldWidth=1280,WorldHeight=700;
    private GameObject Ui(string name,Transform parent,params Type[] types)
    {var go=new GameObject(name,typeof(RectTransform));go.transform.SetParent(parent,false);foreach(var t in types)go.AddComponent(t);return go;}
    private static void Fill(RectTransform r) {r.anchorMin=Vector2.zero;r.anchorMax=Vector2.one;r.offsetMin=r.offsetMax=Vector2.zero;}
    private Text TextAt(Transform parent,string value,int size,Vector2 anchor,Vector2 offset,Vector2 dimensions)
    {
        var go=Ui(value,parent,typeof(Text));var text=go.GetComponent<Text>();text.font=uiFont;text.text=value;text.fontSize=size;text.color=Color.white;text.alignment=TextAnchor.MiddleCenter;text.raycastTarget=false;
        var r=text.rectTransform;r.anchorMin=r.anchorMax=anchor;r.pivot=anchor;r.anchoredPosition=offset;r.sizeDelta=dimensions;return text;
    }
    private Button ButtonAt(Transform parent,string value,Vector2 anchor,Vector2 offset,Vector2 size,Action action)
    {
        var go=Ui(value,parent,typeof(Image),typeof(Button));go.GetComponent<Image>().color=new Color(.11f,.16f,.24f,.94f);
        var r=(RectTransform)go.transform;r.anchorMin=r.anchorMax=anchor;r.pivot=anchor;r.anchoredPosition=offset;r.sizeDelta=size;
        var text=TextAt(go.transform,value,20,new Vector2(.5f,.5f),Vector2.zero,size-Vector2.one*8);var button=go.GetComponent<Button>();button.onClick.AddListener(()=>action());return button;
    }
    private void BuildView()
    {
        uiFont=Resources.Load<Font>("originalfonts/font");if(!uiFont)throw new InvalidOperationException("Battle font missing");
        var background=Ui("Battle map "+stage.map,transform,typeof(RawImage));Fill((RectTransform)background.transform);
        var map=Resources.Load<Texture2D>("originalmaps/"+stage.map);if(!map)throw new InvalidOperationException("Battle map missing: "+stage.map);background.GetComponent<RawImage>().texture=map;
        var safe=Ui("Battle safe area",transform);hud=(RectTransform)safe.transform;
        Rect area=Screen.safeArea;hud.anchorMin=new Vector2(area.xMin/Screen.width,area.yMin/Screen.height);hud.anchorMax=new Vector2(area.xMax/Screen.width,area.yMax/Screen.height);hud.offsetMin=hud.offsetMax=Vector2.zero;
        var world=Ui("Battle world",hud);arena=(RectTransform)world.transform;arena.anchorMin=arena.anchorMax=new Vector2(.5f,.5f);arena.sizeDelta=new Vector2(WorldWidth,WorldHeight);arena.anchoredPosition=new Vector2(0,-15);
        var a=Ui("Actors",arena);actorLayer=(RectTransform)a.transform;Fill(actorLayer);
        var fx=Ui("Effects",arena);effectLayer=(RectTransform)fx.transform;Fill(effectLayer);
        heading=TextAt(hud,stage.name,24,new Vector2(.5f,1),new Vector2(0,-8),new Vector2(700,42));
        message=TextAt(hud,"",21,new Vector2(.5f,1),new Vector2(0,-48),new Vector2(700,35));
        ButtonAt(hud,"Tạm dừng",new Vector2(0,1),new Vector2(12,-12),new Vector2(150,52),()=>{paused=!paused;message.text=paused?"Đang tạm dừng":"Tiếp tục chiến đấu";});
        ButtonAt(hud,"Thoát trận",new Vector2(1,1),new Vector2(-12,-12),new Vector2(150,52),()=>{if(onClose!=null)onClose();});
        ButtonAt(hud,"Tự dùng nộ: Bật/Tắt",new Vector2(1,0),new Vector2(-12,12),new Vector2(235,54),()=>{autoUltimate=!autoUltimate;message.text=autoUltimate?"Tự động dùng kỹ năng nộ":"Bấm chân dung để yêu cầu kỹ năng nộ";});
        music=gameObject.AddComponent<AudioSource>();music.loop=true;music.playOnAwake=false;music.clip=Resources.Load<AudioClip>("originalmusic/"+stage.music);if(music.clip)music.Play();
        sound=gameObject.AddComponent<AudioSource>();sound.playOnAwake=false;
        Canvas.ForceUpdateCanvases();ResizeArena();
    }
    private void ResizeArena()
    {
        if(!arena || !hud)return;
        float scale=Mathf.Min(hud.rect.width/WorldWidth,Mathf.Max(1,hud.rect.height-155)/WorldHeight);arena.localScale=Vector3.one*(scale*spotZoom);
    }
    private void CreateHeadButton(Unit unit,int index)
    {
        var button=ButtonAt(hud,unit.name,new Vector2(0,0),new Vector2(12+index*155,12),new Vector2(147,58),()=>{
            if(!InputAllowed14(unit))return;unit.wantUlt=true;message.text=unit.mp>=unit.maxMp?"Đã yêu cầu kỹ năng nộ":"Chưa đủ nộ: "+Mathf.FloorToInt(unit.mp)+"/"+unit.maxMp;
        });headLabels[unit]=button.GetComponentInChildren<Text>();
    }
    private void CreateBars(Unit u)
    {
        var bar=Ui("Health "+u.name,actorLayer,typeof(Image));u.bar=(RectTransform)bar.transform;u.bar.sizeDelta=new Vector2(100,9);bar.GetComponent<Image>().color=new Color(0,0,0,.8f);
        var fill=Ui("Fill",u.bar,typeof(Image));u.barFill=fill.GetComponent<Image>();u.barFill.color=u.side==0?new Color(.18f,.9f,.35f):new Color(.95f,.22f,.19f);Fill((RectTransform)fill.transform);
    }
    private void UpdateBars(Unit u)
    {
        if(!u.bar)return;u.bar.gameObject.SetActive(!u.dead);
        float fraction=u.maxHp>0?Mathf.Clamp01(u.hp/u.maxHp):0;u.barFill.rectTransform.anchorMax=new Vector2(fraction,1);
        Text label;if(headLabels.TryGetValue(u,out label))label.text=u.name+"\nHP "+Mathf.CeilToInt(u.hp)+" · Nộ "+Mathf.FloorToInt(u.mp);
    }
    private void PlaceOffline(Unit u)
    {
        if(!u.r)return;
        u.r.anchoredPosition=u.pos-new Vector2(WorldWidth*.5f,WorldHeight*.5f);
        if(u.bar)u.bar.anchoredPosition=u.r.anchoredPosition+new Vector2(0,u.top+12);
    }
    private void UpdateHud()
    {
        ResizeArena();
        if(heading)heading.text=stage.name+" · Đợt "+wave+"/"+waves.Count+" · "+Mathf.CeilToInt(timeLeft)+"s";
        foreach(var u in units){PlaceOffline(u);UpdateBars(u);}
        // Higher ground-plane Y is behind lower Y; all health bars remain above actor meshes.
        var sorted=new List<Unit>(units);sorted.Sort((a,b)=>b.pos.y.CompareTo(a.pos.y));foreach(var u in sorted)if(u.r)u.r.SetAsLastSibling();foreach(var u in sorted)if(u.bar)u.bar.SetAsLastSibling();
        if(spot!=null && spot.r)spot.r.SetAsLastSibling();
    }
    private void Floating(Unit u,string value,Color color)
    {
        var label=TextAt(effectLayer,value,25,new Vector2(.5f,.5f),u.pos-new Vector2(WorldWidth*.5f,WorldHeight*.5f)+new Vector2(0,u.top),new Vector2(190,40));label.color=color;
        popups.Add(new Popup {label=label,position=label.rectTransform.anchoredPosition});
    }
    private static void Release(UnityEngine.Object target)
    {
        if(!target)return;
        if(Application.isPlaying)Destroy(target);else DestroyImmediate(target);
    }
    private void ScheduleFx(OriginalFxLib.Ref[] refs,Unit owner,bool screen,bool? flip=null)
    {
        if(refs==null || owner==null)return;
        foreach(var item in refs)if(item!=null && item.eff>0)pendingFx.Add(new TimedFx {remaining=item.delay,data=item,owner=owner,screen=screen,flip=flip??owner.side!=0});
    }
    private Vector2 BonePosition(Unit owner,string bone)
    {
        Vector2 local;float rotation;
        if(owner.g && owner.g.BonePoint(bone,out local,out rotation))return effectLayer.InverseTransformPoint(owner.r.TransformPoint(local));
        float y=bone=="head"?owner.top:bone=="chest"?owner.top*.6f:0;
        return owner.pos-new Vector2(WorldWidth*.5f,WorldHeight*.5f)+new Vector2(0,y);
    }
    private void AdvanceEffects(float dt)
    {
        AdvanceUltimateSounds(dt);
        AdvanceProjectiles(dt);
        for(int i=pendingFx.Count-1;i>=0;i--)
        {
            var item=pendingFx[i];item.remaining-=dt;if(item.remaining>0)continue;pendingFx.RemoveAt(i);
            var offset=new Vector2(item.flip?-item.data.x:item.data.x,item.data.y);
            var point=(item.screen?Vector2.zero:BonePosition(item.owner,item.data.bone))+offset;
            var effect=OfflineEffectPlayer.Play(effectLayer,item.data.eff,point,1,item.flip);if(!effect)continue;
            effect.simulationDriven=true;effect.destroyWhenComplete=false;EffectSpawns++;
            liveFx.Add(new LiveFx {effect=effect,owner=item.owner,bone=item.data.bone,offset=offset,follow=!item.screen && item.data.mode==0});
        }
        for(int i=liveFx.Count-1;i>=0;i--)
        {
            var live=liveFx[i];if(!live.effect){liveFx.RemoveAt(i);continue;}
            if(live.follow && live.owner.r)((RectTransform)live.effect.transform).anchoredPosition=BonePosition(live.owner,live.bone)+live.offset;
            live.effect.Advance(dt);if(live.effect.Completed){Release(live.effect.gameObject);liveFx.RemoveAt(i);}
        }
        for(int i=popups.Count-1;i>=0;i--)
        {
            var popup=popups[i];popup.age+=dt;if(!popup.label || popup.age>=.8f){if(popup.label)Release(popup.label.gameObject);popups.RemoveAt(i);continue;}
            popup.label.rectTransform.anchoredPosition=popup.position+new Vector2(0,popup.age*70);var c=popup.label.color;c.a=1-popup.age/.8f;popup.label.color=c;
        }
    }
    private void PlaySound(string name) {if(string.IsNullOrEmpty(name) || !sound)return;var clip=Resources.Load<AudioClip>("originalmusic/"+name);if(clip)sound.PlayOneShot(clip);}
}
