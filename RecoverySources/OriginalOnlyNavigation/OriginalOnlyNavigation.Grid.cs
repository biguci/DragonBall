// C#, OriginalOnlyNavigation.Grid.cs, Unity 6000.6/iOS; native 0xC9BF18 and DisplayClass641 callbacks, staged outside Assets.
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public sealed partial class OriginalOnlyNavigation : MonoBehaviour
{
    private sealed class Layer
    {
        public string name;
        public GameObject root;
        public OriginalView view;
        public bool popup;
    }

    private List<OriginalView> BuildGrid(Layer L, GameObject listNode, string layout, string itemKey,
        int count, int cols, float hGap, float vGap, Action<int, OriginalView> fill,
        Action<int, OriginalView> pick, Action<int, OriginalView, string> buttons = null)
    {
        var views = new List<OriginalView>();
        if (listNode == null) return views;
        OriginalLayout definition = OriginalUiRenderer.Read(layout);
        OriginalNode template = null;
        if (definition != null)
            foreach (OriginalNode node in definition.nodes)
                if (node.key == itemKey)
                {
                    template = node;
                    break;
                }
        if (template == null)
        {
            Debug.LogWarning("Missing template " + layout + "/" + itemKey);
            return views;
        }

        float cellWidth = template.w * Mathf.Abs(template.sx);
        float cellHeight = template.h * Mathf.Abs(template.sy);
        Transform old = listNode.transform.Find("DATA CONTENT");
        bool same;
        Vector2 saved = KeepScroll113(listNode, old, layout + "#" + count + "#" + cols, out same);
        if (old != null)
        {
            old.SetParent(null);
            UnityEngine.Object.Destroy(old.gameObject);
        }

        RectTransform viewport = listNode.GetComponent<RectTransform>();
        float viewportWidth = viewport.sizeDelta.x;
        int rows = cols > 0 ? unchecked(count + cols - 1) / cols : 0;
        var content = new GameObject("DATA CONTENT", typeof(RectTransform)).GetComponent<RectTransform>();
        content.SetParent(listNode.transform, false);
        content.anchorMax = new Vector2(0, 1);
        content.anchorMin = new Vector2(0, 1);
        content.pivot = new Vector2(0, 1);
        content.anchoredPosition = Vector2.zero;
        float rowPitch = cellHeight + vGap;
        content.sizeDelta = new Vector2(viewportWidth, Mathf.Max(viewport.sizeDelta.y, rows * rowPitch));
        OriginalUiRenderer.MakeScroll(listNode, content, true);
        float left = Mathf.Max(0, (viewportWidth - (cols * cellWidth + unchecked(cols - 1) * hGap)) * 0.5f);
        ScrollRect scroll = listNode.GetComponent<ScrollRect>();
        var slots = new RectTransform[count];
        var made = new bool[count];
        for (int i = 0; i < count; i++)
        {
            var slot = new GameObject("Item " + i, typeof(RectTransform), typeof(Image), typeof(Button))
                .GetComponent<RectTransform>();
            // ARM64 SDIV returns zero for a zero divisor; slot creation precedes the cols>0 refresh guard.
            int row = cols == 0 ? 0 : i / cols;
            int column = unchecked(i - row * cols);
            slot.SetParent(content, false);
            slot.anchorMax = new Vector2(0, 1);
            slot.anchorMin = new Vector2(0, 1);
            slot.pivot = new Vector2(0, 1);
            slot.sizeDelta = new Vector2(cellWidth, cellHeight);
            slot.anchoredPosition = new Vector2(left + (cellWidth + hGap) * column, rowPitch * unchecked(-row));
            slot.GetComponent<Image>().color = new Color(1, 1, 1, 0.004f);
            slot.GetComponent<Button>().transition = Selectable.Transition.None;
            slots[i] = slot;
        }

        Action<int> make = index =>
        {
            if (index < 0 || index >= count || made[index]) return;
            made[index] = true;
            OriginalView cell = null;
            cell = OriginalUiRenderer.Render(layout, slots[index], key =>
            {
                if (buttons != null) buttons(index, cell, key);
                else if (pick != null) pick(index, cell);
            }, itemKey);
            if (cell == null) return;
            if (pick != null) slots[index].GetComponent<Button>().onClick.AddListener(() => pick(index, cell));
            if (fill != null) fill(index, cell);
            views.Add(cell);
        };
        float rowH = Mathf.Max(1, rowPitch);
        Action refresh = () =>
        {
            if (content == null) return;
            int first = Math.Max(0, unchecked(Mathf.FloorToInt(content.anchoredPosition.y / rowH) - 1));
            int last = Math.Min(unchecked(rows - 1), unchecked(first + Mathf.CeilToInt(viewport.sizeDelta.y / rowH) + 2));
            for (int row = first; row <= last; row++)
                for (int column = 0; column < cols; column++) make(unchecked(row * cols + column));
        };
        if (same)
        {
            float maxY = Mathf.Max(0, content.sizeDelta.y - viewport.sizeDelta.y);
            content.anchoredPosition = new Vector2(0, Mathf.Clamp(saved.y, 0, maxY));
        }
        refresh();
        if (scroll != null)
        {
            scroll.onValueChanged.RemoveAllListeners();
            scroll.onValueChanged.AddListener(position => refresh());
        }
        return views;
    }
}
