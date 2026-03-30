# ShellFur-Unity

Shell-Based Fur Shader implemented in Unity Built-in Render Pipeline. No plugins, pure HLSL.

## Files

| File | Description |
|------|-------------|
| `FurShell.shader` | Core shader — shell offset, lighting, shadow |
| `FurRenderer.cs` | Instantiates shell layers at runtime via `Graphics.DrawMesh` |
| `FurShaderEditor.cs` | Custom Inspector UI |

## How It Works

Each shell layer offsets vertices along normals by `_FurLength × _ShellIndex`, then clips fragments using a noise texture. Outer layers use a higher threshold, making fur tips progressively thinner.

Gravity bending is applied on top of the normal offset:

```hlsl
float3 offset  = v.normal * _FurLength * _ShellIndex;
float3 gravity = _GravityDir.xyz * _GravityStrength
                 * _FurLength * _ShellIndex * _ShellIndex;
v.vertex.xyz  += offset + gravity;
```

## Parameters

| Parameter | Description |
|-----------|-------------|
| `_FurLength` | Fur length |
| `_FurDensity` | Noise UV tiling — higher = denser |
| `_Cutoff` | Tip cutoff threshold |
| `_FurMask` | Growth mask (white = fur, black = none) |
| `_GravityDir` | Growth direction (XYZ) |
| `_GravityStrength` | Bend amount (0 = upright, 1 = full bend) |
| `_AOStrength` | Root occlusion darkness |

## Requirements

- Unity 2019 LTS or later
- Built-in Render Pipeline
