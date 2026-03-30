using UnityEngine;

[ExecuteInEditMode]
public class FurRenderer : MonoBehaviour
{
    public Material furMaterial;
    public int shellCount = 24;

    private Material[] _shells;
    private Mesh _mesh;

    void OnEnable()  { BuildShells(); }
    void OnDisable() { Cleanup(); }

    void OnValidate()
    {
        UnityEditor.EditorApplication.delayCall += () =>
        {
            if (this != null) BuildShells();
        };
    }

    void BuildShells()
    {
        Cleanup();
        if (furMaterial == null) return;

        _mesh = GetComponent<MeshFilter>().sharedMesh;
        _shells = new Material[shellCount];

        for (int i = 0; i < shellCount; i++)
        {
            _shells[i] = new Material(furMaterial);
            _shells[i].SetFloat("_ShellIndex", (float)i / (shellCount - 1));
        }
    }

    void SyncProperties()
    {
        if (_shells == null || furMaterial == null) return;
        for (int i = 0; i < _shells.Length; i++)
        {
            if (_shells[i] == null) continue;

            // 每帧把原始材质的所有参数同步过来，只保留 ShellIndex 不变
            _shells[i].CopyPropertiesFromMaterial(furMaterial);
            _shells[i].SetFloat("_ShellIndex", (float)i / (_shells.Length - 1));
        }
    }

    void Update()
    {
        if (_shells == null) return;

        // 同步参数（这样改原始材质能实时看到变化）
        SyncProperties();

        foreach (var mat in _shells)
        {
            Graphics.DrawMesh(
                _mesh,
                transform.localToWorldMatrix,
                mat,
                gameObject.layer
            );
        }
    }

    void Cleanup()
    {
        if (_shells == null) return;
        foreach (var mat in _shells)
            if (mat != null) DestroyImmediate(mat);
        _shells = null;
    }
}