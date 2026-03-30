Shader "Custom/FurShell"
{
    Properties
    {
        [Header(Base)]
        _BaseColor    ("Base Color",          Color)        = (1,1,1,1)
        _FurMask      ("Fur Mask",            2D)           = "white" {}

        [Header(Fur Shape)]
        _FurLength    ("Fur Length",          Range(0,0.3)) = 0.05
        _FurDensity   ("Fur Density",         Range(1,100)) = 30
        _Cutoff       ("Tip Cutoff",          Range(0,1))   = 0.5
        _GravityDir   ("Gravity Direction",   Vector)       = (0,-1,0,0)
        _GravityStrength ("Gravity Strength", Range(0,1))   = 0.3

        [Header(Lighting)]
        _AOStrength   ("AO Strength",         Range(0,1))   = 0.7
        _ShadowColor  ("Shadow Color",        Color)        = (0.3,0.3,0.3,1)

        [HideInInspector]
        _ShellIndex   ("Shell Index",         Range(0,1))   = 0
        _NoiseTex     ("Noise Texture",       2D)           = "white" {}
    }

    SubShader
    {
        Tags { "RenderType"="TransparentCutout" "Queue"="AlphaTest" }
        Cull Off

        // -------------------------------------------------------
        // ForwardBase Pass
        // -------------------------------------------------------
        Pass
        {
            Tags { "LightMode"="ForwardBase" }

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdbase
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 uv     : TEXCOORD0;
            };

            struct v2f
            {
                float4 pos        : SV_POSITION;
                float2 uv         : TEXCOORD0;
                float2 rawUV      : TEXCOORD1;
                float  shellIndex : TEXCOORD2;
                float3 worldNormal: TEXCOORD3;
                SHADOW_COORDS(4)
            };

            float4    _BaseColor;
            float     _FurLength;
            float     _ShellIndex;
            float     _FurDensity;
            float     _Cutoff;
            float     _AOStrength;
            float4    _GravityDir;
            float     _GravityStrength;
            float4    _ShadowColor;
            sampler2D _NoiseTex;
            sampler2D _FurMask;

            v2f vert (appdata v)
            {
                v2f o;

                // 法线方向偏移（基础Shell）
                float3 normalOffset = v.normal * _FurLength * _ShellIndex;

                // 重力方向偏移：越外层弯曲越大，模拟毛发自然下垂
                float3 gravityOffset = _GravityDir.xyz * _GravityStrength
                                       * _FurLength * _ShellIndex * _ShellIndex;

                v.vertex.xyz += normalOffset + gravityOffset;

                o.pos        = UnityObjectToClipPos(v.vertex);
                o.rawUV      = v.uv;
                o.uv         = v.uv * _FurDensity;
                o.shellIndex = _ShellIndex;
                o.worldNormal = UnityObjectToWorldNormal(v.normal);
                TRANSFER_SHADOW(o);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float mask = tex2D(_FurMask, i.rawUV).r;
                clip(mask - 0.1);

                float noise = tex2D(_NoiseTex, i.uv).r;
                float threshold = _Cutoff + i.shellIndex * (1.0 - _Cutoff);
                clip(noise - threshold);

                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);
                float NdotL = max(0, dot(normalize(i.worldNormal), lightDir));

                float shadow = SHADOW_ATTENUATION(i);
                float3 ambient = ShadeSH9(float4(i.worldNormal, 1.0));
                float ao = lerp(1.0 - _AOStrength, 1.0, i.shellIndex);

                float3 lighting = _LightColor0.rgb * NdotL * shadow + ambient;
                float3 col = _BaseColor.rgb * lighting * ao;

                return fixed4(col, 1.0);
            }
            ENDCG
        }

        // -------------------------------------------------------
        // ForwardAdd Pass
        // -------------------------------------------------------
        Pass
        {
            Tags { "LightMode"="ForwardAdd" }
            Blend One One
            ZWrite Off
            Cull Off

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdadd_fullshadows
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 uv     : TEXCOORD0;
            };

            struct v2f
            {
                float4 pos        : SV_POSITION;
                float2 uv         : TEXCOORD0;
                float2 rawUV      : TEXCOORD1;
                float  shellIndex : TEXCOORD2;
                float3 worldNormal: TEXCOORD3;
                float3 worldPos   : TEXCOORD4;
                SHADOW_COORDS(5)
            };

            float4    _BaseColor;
            float     _FurLength;
            float     _ShellIndex;
            float     _FurDensity;
            float     _Cutoff;
            float     _AOStrength;
            float4    _GravityDir;
            float     _GravityStrength;
            sampler2D _NoiseTex;
            sampler2D _FurMask;

            v2f vert (appdata v)
            {
                v2f o;
                float3 normalOffset  = v.normal * _FurLength * _ShellIndex;
                float3 gravityOffset = _GravityDir.xyz * _GravityStrength
                                       * _FurLength * _ShellIndex * _ShellIndex;
                v.vertex.xyz += normalOffset + gravityOffset;

                o.pos         = UnityObjectToClipPos(v.vertex);
                o.rawUV       = v.uv;
                o.uv          = v.uv * _FurDensity;
                o.shellIndex  = _ShellIndex;
                o.worldNormal = UnityObjectToWorldNormal(v.normal);
                o.worldPos    = mul(unity_ObjectToWorld, v.vertex).xyz;
                TRANSFER_SHADOW(o);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float mask = tex2D(_FurMask, i.rawUV).r;
                clip(mask - 0.1);

                float noise = tex2D(_NoiseTex, i.uv).r;
                float threshold = _Cutoff + i.shellIndex * (1.0 - _Cutoff);
                clip(noise - threshold);

                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz - i.worldPos * _WorldSpaceLightPos0.w);
                float NdotL = max(0, dot(normalize(i.worldNormal), lightDir));

                UNITY_LIGHT_ATTENUATION(atten, i, i.worldPos);
                float ao = lerp(1.0 - _AOStrength, 1.0, i.shellIndex);

                float3 col = _BaseColor.rgb * _LightColor0.rgb * NdotL * atten * ao;
                return fixed4(col, 1.0);
            }
            ENDCG
        }

        // -------------------------------------------------------
        // ShadowCaster Pass
        // -------------------------------------------------------
        Pass
        {
            Tags { "LightMode"="ShadowCaster" }
            Cull Off

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_shadowcaster
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 uv     : TEXCOORD0;
            };

            struct v2f
            {
                float2 rawUV      : TEXCOORD0;
                float2 uv         : TEXCOORD1;
                float  shellIndex : TEXCOORD2;
                V2F_SHADOW_CASTER;
            };

            float     _FurLength;
            float     _ShellIndex;
            float     _FurDensity;
            float     _Cutoff;
            float4    _GravityDir;
            float     _GravityStrength;
            sampler2D _NoiseTex;
            sampler2D _FurMask;

            v2f vert (appdata v)
            {
                v2f o;
                float3 normalOffset  = v.normal * _FurLength * _ShellIndex;
                float3 gravityOffset = _GravityDir.xyz * _GravityStrength
                                       * _FurLength * _ShellIndex * _ShellIndex;
                v.vertex.xyz += normalOffset + gravityOffset;

                o.rawUV      = v.uv;
                o.uv         = v.uv * _FurDensity;
                o.shellIndex = _ShellIndex;
                TRANSFER_SHADOW_CASTER_NORMALOFFSET(o);
                return o;
            }

            float4 frag (v2f i) : SV_Target
            {
                float mask = tex2D(_FurMask, i.rawUV).r;
                clip(mask - 0.1);

                float noise = tex2D(_NoiseTex, i.uv).r;
                float threshold = _Cutoff + i.shellIndex * (1.0 - _Cutoff);
                clip(noise - threshold);

                SHADOW_CASTER_FRAGMENT(i);
            }
            ENDCG
        }
    }
    CustomEditor "FurShaderEditor" 
}