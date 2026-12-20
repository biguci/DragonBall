// C#, EffectRenderingAudit.cs, Unity 6000.6 Editor; execute original effect node families and render representative timed frames.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
public static class EffectRenderingAudit
{
    [Serializable] private class Result {public bool success;public int effects;public int vertices;public int missingTextures;public string error;}
    public static void Run()
    {
        string root=Directory.GetParent(Application.dataPath).FullName;var result=new Result();
        try
        {
            EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
            var camera=new GameObject("Camera",typeof(Camera)).GetComponent<Camera>();camera.clearFlags=CameraClearFlags.SolidColor;camera.backgroundColor=new Color(.08f,.10f,.15f);
            var canvas=new GameObject("Canvas",typeof(Canvas)).GetComponent<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceCamera;canvas.worldCamera=camera;canvas.planeDistance=10;
            var target=new RenderTexture(1280,720,24);target.Create();camera.targetTexture=target;
            int[] ids={100,103,714,715,718,957,958,40214};
            for(int i=0;i<ids.Length;i++)
            {
                var effect=OfflineEffectPlayer.Play(canvas.transform,ids[i],new Vector2(-450+(i%4)*300,120-(i/4)*350),.6f);if(!effect) throw new Exception("Missing effect "+ids[i]);
                effect.simulationDriven=true;effect.destroyWhenComplete=false;
                for(int f=0;f<45;f++) effect.Advance(.016f);
                result.vertices+=effect.GeometryVertices;result.effects++;
            }
            Canvas.ForceUpdateCanvases();camera.Render();RenderTexture.active=target;
            var image=new Texture2D(1280,720,TextureFormat.RGB24,false);image.ReadPixels(new Rect(0,0,1280,720),0,0);image.Apply();File.WriteAllBytes(Path.Combine(root,"effect-render-audit.png"),image.EncodeToPNG());
            RenderTexture.active=null;camera.targetTexture=null;target.Release();result.missingTextures=OfflineEffectPlayer.MissingTextureCount;result.success=result.vertices>0;
        }
        catch(Exception e) {result.error=e.ToString();}
        File.WriteAllText(Path.Combine(root,"effect-render-audit.json"),JsonUtility.ToJson(result,true));EditorApplication.Exit(result.success?0:2);
    }
}
