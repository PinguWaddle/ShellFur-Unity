using UnityEngine;
using UnityEditor;

public class FurShaderEditor : ShaderGUI
{
    public override void OnGUI(MaterialEditor editor, MaterialProperty[] props)
    {
        Material mat = editor.target as Material;

        // ── 基础设置 ──────────────────────────────
        GUILayout.Label("基础设置", EditorStyles.boldLabel);

        MaterialProperty baseColor = FindProperty("_BaseColor", props);
        MaterialProperty furMask   = FindProperty("_FurMask",   props);
        MaterialProperty noiseTex  = FindProperty("_NoiseTex",  props);

        editor.ColorProperty(baseColor, "绒毛颜色");
        editor.TextureProperty(furMask,  "生长区域遮罩");
        editor.TextureProperty(noiseTex, "噪声贴图");

        EditorGUILayout.Space();

        // ── 毛发形态 ──────────────────────────────
        GUILayout.Label("毛发形态", EditorStyles.boldLabel);

        MaterialProperty furLength   = FindProperty("_FurLength",       props);
        MaterialProperty furDensity  = FindProperty("_FurDensity",      props);
        MaterialProperty cutoff      = FindProperty("_Cutoff",          props);
        MaterialProperty gravDir     = FindProperty("_GravityDir",      props);
        MaterialProperty gravStr     = FindProperty("_GravityStrength", props);

        editor.RangeProperty(furLength,  "毛发长度  (值越大毛越长)");
        editor.RangeProperty(furDensity, "毛发密度  (值越大毛越密)");
        editor.RangeProperty(cutoff,     "毛尖裁剪  (值越大毛尖越细)");

        EditorGUILayout.Space();
        GUILayout.Label("生长方向", EditorStyles.miniBoldLabel);
        EditorGUILayout.HelpBox(
            "XYZ 分别控制左右/上下/前后方向，例如 (0,-1,0) 表示向下垂。" +
            "\n建议数值范围 -1 到 1，组合使用可得到任意倒伏方向。",
            MessageType.None);
        editor.VectorProperty(gravDir, "方向 (X / Y / Z)");
        editor.RangeProperty(gravStr, "重力强度");

        EditorGUILayout.Space();

        // ── 光照 ──────────────────────────────────
        GUILayout.Label("光照", EditorStyles.boldLabel);

        MaterialProperty aoStr     = FindProperty("_AOStrength",  props);

        editor.RangeProperty(aoStr,     "根部遮蔽强度");

        EditorGUILayout.Space();



        EditorGUILayout.Space();
        editor.RenderQueueField();
    }
}