// C#, PreviewVisualAudit.cs, Unity 6000.6 Editor; capture the actual landscape shop and rigged appearance UI.
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
public static class PreviewVisualAudit
{
    public static void Run()
    {
        try
        {
            EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
            var camera=new GameObject("Camera",typeof(Camera)).GetComponent<Camera>();camera.clearFlags=CameraClearFlags.SolidColor;
            var preview=new GameObject("Preview",typeof(OfflinePreview)).GetComponent<OfflinePreview>();preview.Initialize();
            var canvas=UnityEngine.Object.FindFirstObjectByType<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceCamera;canvas.worldCamera=camera;canvas.planeDistance=10;
            var target=new RenderTexture(1280,720,24);target.Create();camera.targetTexture=target;
            Find("Kho").onClick.Invoke();Capture(camera,target,"offline-inventory-0.3.png");
            Find("Shop").onClick.Invoke();Capture(camera,target,"offline-shop-0.3.png");
            Find("Ngoại hình").onClick.Invoke();
            var card=UnityEngine.Object.FindFirstObjectByType<RawImage>();if(!card)throw new Exception("No hero card");card.GetComponentInParent<Button>().onClick.Invoke();
            var actor=UnityEngine.Object.FindFirstObjectByType<OriginalSpineGraphic>();if(!actor || actor.VertexCount<4)throw new Exception("No live appearance mesh");
            actor.Play("skill0");actor.Advance(.3f);Capture(camera,target,"offline-appearance-0.3.png");
            camera.targetTexture=null;target.Release();EditorApplication.Exit(0);
        }
        catch(Exception e){Debug.LogException(e);EditorApplication.Exit(2);}
    }
    private static Button Find(string name)
    {foreach(var b in UnityEngine.Object.FindObjectsByType<Button>(FindObjectsSortMode.None))if(b.name==name)return b;throw new Exception("Button missing "+name);}
    private static void Capture(Camera camera,RenderTexture target,string file)
    {
        Canvas.ForceUpdateCanvases();Canvas.ForceUpdateCanvases();camera.Render();RenderTexture.active=target;
        var image=new Texture2D(1280,720,TextureFormat.RGB24,false);image.ReadPixels(new Rect(0,0,1280,720),0,0);image.Apply();File.WriteAllBytes(Path.Combine(Directory.GetParent(Application.dataPath).FullName,file),image.EncodeToPNG());RenderTexture.active=null;
    }
}
