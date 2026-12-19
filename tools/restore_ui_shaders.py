# Python 3.11+, restore_ui_shaders.py, Unity 6000.6 built-in renderer/iOS.
"""Restore ShaderLab from the measured APK's GLES programs and serialized properties."""
import hashlib
import json
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]


def main():
    exported = ROOT / '.local/full-export22-complete/ExportedProject/Assets/Resources'
    target = ROOT / 'RecoveredUnity/Assets/Resources'
    report = []
    for name, kind in [('llnt_uiadditive', 'additive'), ('llnt_uinative141', 'native'), ('llnt_uisequence15', 'sequence')]:
        evidence = ROOT / 'reports/native-shaders' / (name + '.shader.txt')
        properties = evidence.read_text(encoding='utf-8-sig').split('Shader ', 1)[1].split('SubShader', 1)[0]
        matches = list(exported.rglob(name + '.shader'))
        if len(matches) != 1:
            raise ValueError(f'Expected exactly one exported shader: {name}')
        dst = target / matches[0].relative_to(exported)
        extra_tags = '"CanUseSpriteAtlas"="true" "PreviewType"="Plane"' if kind != 'sequence' else ''
        blend = 'SrcAlpha One' if kind == 'additive' else '[_SrcBlend] [_DstBlend]'
        keywords = '' if kind == 'additive' else '#pragma multi_compile_local _ UNITY_UI_ALPHACLIP'
        color = 'v.color' if kind == 'sequence' else 'v.color * _Color'
        uv = 'v.uv * _MainTex_ST.xy + _MainTex_ST.zw' if kind == 'additive' else 'v.uv'
        sample = 'float4 color = tex2D(_MainTex, i.uv) * i.color;'
        if kind == 'native':
            sample = 'float4 color = (tex2D(_MainTex, i.uv) + _TextureSampleAdd) * i.color;'
        if kind == 'sequence':
            sample = '''float2 uv = i.uv;
                if (i.sequence.z > 0.5) uv = frac(uv + float2(i.sequence.x, -i.sequence.y));
                float2 atlas = i.atlas.xw + uv * (i.atlas.zy - i.atlas.xw);
                float4 color = tex2D(_MainTex, float2(atlas.x, 1.0 - atlas.y)) * i.color;'''
        alpha_clip = '' if kind == 'additive' else '''
                #ifdef UNITY_UI_ALPHACLIP
                clip(color.a%s - 0.001);
                #endif
        ''' % (' * mask' if kind == 'native' else '')
        finish = 'color.a *= mask;' if kind == 'additive' else '''
                if (_SrcBlend > 0.5 && _SrcBlend < 1.5) color.rgb *= color.a;
                color *= mask;'''
        text = '''// ShaderLab/HLSL, recovered from APK GLES variants; Unity 6000.6, built-in UI.
// Properties, stencil, clipping order and blend semantics: reports/native-shaders/.
Shader ''' + properties + '''SubShader {
        Tags { "Queue"="Transparent" "IgnoreProjector"="true" "RenderType"="Transparent" ''' + extra_tags + ''' }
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
        Blend ''' + blend + '''
        ColorMask [_ColorMask]
        Pass {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            ''' + keywords + '''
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
                o.color = ''' + color + ''';
                o.uv = ''' + uv + ''';
                o.atlas = v.atlas;
                o.sequence = v.sequence;
                o.localPosition = v.position;
                return o;
            }
            float4 frag(Varyings i) : SV_Target {
                ''' + sample + '''
                float mask = 1.0;
                #ifdef UNITY_UI_CLIP_RECT
                float2 inside = step(_ClipRect.xy, i.localPosition.xy) * step(i.localPosition.xy, _ClipRect.zw);
                mask = inside.x * inside.y;
                #endif
                ''' + alpha_clip + finish + '''
                return color;
            }
            ENDCG
        }
    }
}
'''
        dst.parent.mkdir(parents=True, exist_ok=True)
        if dst.exists() and dst.read_text(encoding='utf-8') != text:
            raise FileExistsError(dst)
        dst.write_text(text, encoding='utf-8')
        shutil.copyfile(str(matches[0]) + '.meta', str(dst) + '.meta')
        report.append({'path': dst.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(dst.read_bytes()).hexdigest(),
                       'evidence': [p.relative_to(ROOT).as_posix() for p in sorted(evidence.parent.glob(name + '.*.txt'))],
                       'unity_compiled': False, 'device_verified': False})
    (ROOT / 'reports/restored-shaders.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print('Restored 3 UI shaders from native programs; Unity/Metal compilation remains unverified')


if __name__ == '__main__':
    main()
