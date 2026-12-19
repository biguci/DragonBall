// ShaderLab/HLSL, recovered from APK GLES variants; Unity 6000.6, built-in UI.
// Properties, stencil, clipping order and blend semantics: reports/native-shaders/.
Shader "LLNT/UISequence15" {
Properties {

_MainTex ("Texture", 2D) = "white" { }

_SrcBlend ("Source", Float) = 5.0

_DstBlend ("Destination", Float) = 10.0

_StencilComp ("Stencil Comparison", Float) = 8.0

_Stencil ("Stencil ID", Float) = 0.0

_StencilOp ("Stencil Operation", Float) = 0.0

_StencilWriteMask ("Stencil Write Mask", Float) = 255.0

_StencilReadMask ("Stencil Read Mask", Float) = 255.0

_ColorMask ("Color Mask", Float) = 15.0

[Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Alpha Clip", Float) = 0.0

}
SubShader {
        Tags { "Queue"="Transparent" "IgnoreProjector"="true" "RenderType"="Transparent"  }
        Stencil {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }
        Cull Off
        ZWrite Off
        ZTest Always
        Blend [_SrcBlend] [_DstBlend]
        ColorMask [_ColorMask]
        Pass {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP
            #include "UnityCG.cginc"
            sampler2D _MainTex;
            float4 _MainTex_ST, _Color, _TextureSampleAdd, _ClipRect;
            float _SrcBlend;
            struct Attributes {
                float4 position : POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
                float4 atlas : TEXCOORD1;
                float4 sequence : TEXCOORD2;
            };
            struct Varyings {
                float4 position : SV_POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
                float4 atlas : TEXCOORD1;
                float4 sequence : TEXCOORD2;
                float4 localPosition : TEXCOORD3;
            };
            Varyings vert(Attributes v) {
                Varyings o;
                // Native code treats the source position as a point, irrespective of input w.
                o.position = mul(UNITY_MATRIX_VP, mul(unity_ObjectToWorld, float4(v.position.xyz, 1.0)));
                o.color = v.color;
                o.uv = v.uv;
                o.atlas = v.atlas;
                o.sequence = v.sequence;
                o.localPosition = v.position;
                return o;
            }
            float4 frag(Varyings i) : SV_Target {
                float2 uv = i.uv;
                if (i.sequence.z > 0.5) uv = frac(uv + float2(i.sequence.x, -i.sequence.y));
                float2 atlas = i.atlas.xw + uv * (i.atlas.zy - i.atlas.xw);
                float4 color = tex2D(_MainTex, float2(atlas.x, 1.0 - atlas.y)) * i.color;
                float mask = 1.0;
                #ifdef UNITY_UI_CLIP_RECT
                float2 inside = step(_ClipRect.xy, i.localPosition.xy) * step(i.localPosition.xy, _ClipRect.zw);
                mask = inside.x * inside.y;
                #endif
                
                #ifdef UNITY_UI_ALPHACLIP
                clip(color.a - 0.001);
                #endif
        
                if (_SrcBlend > 0.5 && _SrcBlend < 1.5) color.rgb *= color.a;
                color *= mask;
                return color;
            }
            ENDCG
        }
    }
}
