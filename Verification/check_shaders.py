# Python 3.11+, check_shaders.py, Windows D3DCompiler 47; isolated HLSL compilation.
"""Compile every recovered UI shader variant without claiming Unity/Metal validation."""
import ctypes as c
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]


def blob_data(blob):
    if not blob:
        return b''
    table = c.cast(blob, c.POINTER(c.POINTER(c.c_void_p))).contents
    pointer = c.WINFUNCTYPE(c.c_void_p, c.c_void_p)(table[3])(blob)
    size = c.WINFUNCTYPE(c.c_size_t, c.c_void_p)(table[4])(blob)
    data = c.string_at(pointer, size)
    c.WINFUNCTYPE(c.c_ulong, c.c_void_p)(table[2])(blob)
    return data


def main():
    compiler = c.WinDLL('d3dcompiler_47.dll').D3DCompile
    compiler.argtypes = [c.c_void_p, c.c_size_t, c.c_char_p, c.c_void_p, c.c_void_p,
                         c.c_char_p, c.c_char_p, c.c_uint, c.c_uint,
                         c.POINTER(c.c_void_p), c.POINTER(c.c_void_p)]
    compiler.restype = c.c_long
    results = []
    for shader in sorted((ROOT / 'RecoveredUnity/Assets/Resources/originalshaders').glob('*.shader')):
        text = shader.read_text(encoding='utf-8')
        program = text.split('CGPROGRAM', 1)[1].split('ENDCG', 1)[0]
        program = re.sub(r'^\s*#pragma[^\n]*', '', program, flags=re.M)
        program = program.replace('#include "UnityCG.cginc"',
                                  'float4x4 unity_ObjectToWorld, unity_MatrixVP;\n#define UNITY_MATRIX_VP unity_MatrixVP')
        for clip_rect in (False, True):
            for alpha_clip in ((False,) if 'uiadditive' in shader.name else (False, True)):
                defines = ('#define UNITY_UI_CLIP_RECT\n' if clip_rect else '') + ('#define UNITY_UI_ALPHACLIP\n' if alpha_clip else '')
                source = (defines + program).encode('utf-8')
                for entry, profile in ((b'vert', b'vs_4_0'), (b'frag', b'ps_4_0')):
                    code, errors = c.c_void_p(), c.c_void_p()
                    hr = compiler(source, len(source), shader.name.encode(), None, None,
                                  entry, profile, 0x1000, 0, c.byref(code), c.byref(errors))
                    output = blob_data(code)
                    diagnostic = blob_data(errors).decode('utf-8', errors='replace')
                    result = {'shader': shader.name, 'clip_rect': clip_rect, 'alpha_clip': alpha_clip,
                              'entry': entry.decode(), 'hresult': hr, 'bytecode_bytes': len(output), 'diagnostic': diagnostic}
                    results.append(result)
                    if hr < 0:
                        print(json.dumps(result))
    report = {'compiler': 'Windows D3DCompiler 47, Shader Model 4 compatibility mode',
              'unity_or_metal_compilation': False, 'variants': results}
    (ROOT / 'reports/shader-compile.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    failed = sum(r['hresult'] < 0 for r in results)
    print(f'{len(results) - failed}/{len(results)} HLSL entry points compiled; Unity/Metal/device not verified')
    return 2 if failed or len(results) != 20 else 0


if __name__ == '__main__':
    raise SystemExit(main())
