// C#, SpineRenderingAudit.cs, Unity 6000.6 Editor; render real rigged actors and verify action geometry, events and bounds.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
public static class SpineRenderingAudit
{
    [Serializable] private class Result {public bool success;public int actors;public int vertices;public string error;}
    public static void Run()
    {
        var result=new Result();string root=Directory.GetParent(Application.dataPath).FullName;
        try
        {
            EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
            var camera=new GameObject("Camera",typeof(Camera)).GetComponent<Camera>();camera.clearFlags=CameraClearFlags.SolidColor;camera.backgroundColor=new Color(.12f,.15f,.22f);
            var canvas=new GameObject("Canvas",typeof(Canvas),typeof(CanvasScaler)).GetComponent<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceCamera;canvas.worldCamera=camera;canvas.planeDistance=10;
            var target=new RenderTexture(1280,720,24);target.Create();camera.targetTexture=target;
            var scaler=canvas.GetComponent<CanvasScaler>();scaler.uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;scaler.referenceResolution=new Vector2(1280,720);
            string[] ids={"1000","1001","1188","2005"};
            for(int i=0;i<ids.Length;i++)
            {
                var actor=OriginalSpineGraphic.Create(canvas.transform,ids[i],"stand",1);actor.simulationDriven=true;
                if(actor.VertexCount<4 || actor.Bounds().height<1 || !actor.Has("skill0")) throw new Exception("Invalid actor "+ids[i]);
                string previous=actor.Animation;if(actor.PlayOnce("missing-animation") || actor.Animation!=previous) throw new Exception("Unknown animation changes state");
                actor.rectTransform.anchoredPosition=new Vector2(-460+i*300,-100);
                actor.rectTransform.localScale=Vector3.one*(230/actor.Top());
                actor.Loop(previous);actor.PlayOnce("skill0");actor.Advance(actor.Duration("skill0")*.33f);
                if(actor.VertexCount<4) throw new Exception("Missing action geometry");
                result.actors++;result.vertices+=actor.VertexCount;
            }
            Canvas.ForceUpdateCanvases();camera.Render();RenderTexture.active=target;
            var image=new Texture2D(1280,720,TextureFormat.RGB24,false);image.ReadPixels(new Rect(0,0,1280,720),0,0);image.Apply();
            File.WriteAllBytes(Path.Combine(root,"spine-render-audit.png"),image.EncodeToPNG());RenderTexture.active=null;camera.targetTexture=null;target.Release();result.success=true;
        }
        catch(Exception e) {result.error=e.ToString();}
        File.WriteAllText(Path.Combine(root,"spine-render-audit.json"),JsonUtility.ToJson(result,true));EditorApplication.Exit(result.success?0:2);
    }
}
