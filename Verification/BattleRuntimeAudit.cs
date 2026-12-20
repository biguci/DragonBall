// C#, BattleRuntimeAudit.cs, Unity 6000.6 Editor; deterministic campaign simulation over actual Resources and rendered actors.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
public static class BattleRuntimeAudit
{
    [Serializable] private class Result {public bool success;public int checks,damageEvents,effects,vertices;public float elapsed;public string phase,error;public string[] unsupported;}
    private static void Check(Result r,bool ok,string message){if(!ok)throw new Exception(message);r.checks++;}
    public static void Run()
    {
        var result=new Result();string root=Directory.GetParent(Application.dataPath).FullName;
        string oldKey=TTRTSession.SaveKey;string key="dragonball_battle_audit_"+Guid.NewGuid().ToString("N");
        try
        {
            EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);UnityEngine.Random.InitState(27182);
            TTRTSession.SaveKey=key;OriginalState.Forget();var data=OriginalGameData.LoadAll();var state=OriginalState.Current;state.EnsureSeed(data);
            var camera=new GameObject("Camera",typeof(Camera)).GetComponent<Camera>();camera.clearFlags=CameraClearFlags.SolidColor;
            var canvas=new GameObject("Canvas",typeof(Canvas),typeof(CanvasScaler)).GetComponent<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceCamera;canvas.worldCamera=camera;canvas.planeDistance=10;
            canvas.GetComponent<CanvasScaler>().uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;canvas.GetComponent<CanvasScaler>().referenceResolution=new Vector2(1280,720);
            var target=new RenderTexture(1280,720,24);target.Create();camera.targetTexture=target;
            var go=new GameObject("Battle",typeof(RectTransform),typeof(OriginalBattle));go.transform.SetParent(canvas.transform,false);var rect=(RectTransform)go.transform;rect.anchorMin=Vector2.zero;rect.anchorMax=Vector2.one;rect.offsetMin=rect.offsetMax=Vector2.zero;
            var battle=go.GetComponent<OriginalBattle>();battle.data=data;battle.stage=data.StageById(2000);int wins=0,losses=0;battle.onWin=n=>wins++;battle.onLose=()=>losses++;battle.Begin(state.team);
            Check(result,battle.phase==OriginalBattle.Phase.Fighting,"Begin failed: "+battle.failure);
            float before=battle.Elapsed;battle.paused=true;battle.AdvanceOffline(1);Check(result,battle.Elapsed==before,"Pause advanced combat");battle.paused=false;
            bool captured=false;
            for(int frame=0;frame<9000 && !battle.AcceptsResult && battle.phase!=OriginalBattle.Phase.Invalid;frame++)
            {
                battle.AdvanceOffline(1f/30f);
                if(!captured && battle.Elapsed>=3)
                {
                    Canvas.ForceUpdateCanvases();camera.Render();RenderTexture.active=target;
                    var image=new Texture2D(1280,720,TextureFormat.RGB24,false);image.ReadPixels(new Rect(0,0,1280,720),0,0);image.Apply();File.WriteAllBytes(Path.Combine(root,"battle-runtime-audit.png"),image.EncodeToPNG());RenderTexture.active=null;captured=true;
                }
            }
            result.phase=battle.phase.ToString();result.elapsed=battle.Elapsed;result.damageEvents=battle.DamageEvents;result.effects=battle.EffectSpawns;result.unsupported=new System.Collections.Generic.List<string>(battle.UnsupportedCommands).ToArray();
            Check(result,battle.AcceptsResult,"No valid settlement: "+battle.failure);Check(result,battle.Won,"Seed team lost first stage");Check(result,wins==1 && losses==0,"Result callback count");
            Check(result,battle.DamageEvents>0,"No real damage");Check(result,battle.EffectSpawns>0,"No skill effects");
            foreach(var unit in battle.Units){result.vertices+=unit.g.VertexCount;if(unit.side==1)Check(result,unit.dead && unit.hp==0,"Enemy survived victory");}
            Check(result,result.vertices>0,"No actor geometry");battle.AdvanceOffline(20);Check(result,wins==1,"Duplicate win reward");
            result.success=true;camera.targetTexture=null;target.Release();
        }
        catch(Exception e){result.error=e.ToString();}
        finally{PlayerPrefs.DeleteKey(key);TTRTSession.SaveKey=oldKey;OriginalState.Forget();}
        File.WriteAllText(Path.Combine(root,"battle-runtime-audit.json"),JsonUtility.ToJson(result,true));EditorApplication.Exit(result.success?0:2);
    }
}
