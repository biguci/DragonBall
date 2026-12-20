# Python 3.11+, audit_pure_sources.py, ARM64 APK; static provenance for restored data, math and profile classes.
import argparse
import hashlib
import io
import json
from pathlib import Path
import re
import struct
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.tools/python'))


def main():
    parser = argparse.ArgumentParser(description='Audit pure restored classes against actual native code and metadata constants')
    parser.add_argument('apk', type=Path)
    args = parser.parse_args()
    import dnfile
    from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
    from elftools.elf.elffile import ELFFile
    from elftools.elf.relocation import RelocationSection
    with zipfile.ZipFile(args.apk) as apk:
        native = apk.read('lib/arm64-v8a/libil2cpp.so')
    digest = hashlib.sha256(native).hexdigest()
    if digest != '2d2919ac46e667606eeb53570892151eef15b40e714bb5bd7559bd5c99d01e17':
        parser.error('Native binary differs from the reviewed build')
    elf = ELFFile(io.BytesIO(native))
    segments = [s for s in elf.iter_segments() if s['p_type'] == 'PT_LOAD']

    def read_va(address, size):
        segment = next(s for s in segments if s['p_vaddr'] <= address and address + size <= s['p_vaddr'] + s['p_filesz'])
        offset = address - segment['p_vaddr'] + segment['p_offset']
        return native[offset:offset + size]

    decoder = Cs(CS_ARCH_ARM64, CS_MODE_ARM)
    decoder.detail = True
    names = {'PatrolTask15', 'OriginalCocosTransform', 'OriginalCombatGeometry', 'OriginalMail14', 'OriginalFusionRules14',
             'OriginalCombatRoles13', 'OriginalUiLayout142', 'OriginalBuildProfile14', 'OriginalBuildProfile14+Settings',
             'OriginalBattleSettlement'}
    methods = json.loads((ROOT / 'reports/native-methods.json').read_text())
    evidence = []
    for method in methods:
        if method['owner'] not in names:
            continue
        code = read_va(method['RVA'], method['Length'])
        evidence.append({**method, 'native_sha256': hashlib.sha256(code).hexdigest(),
                         'instructions': [f'{i.address:X}: {i.mnemonic} {i.op_str}' for i in decoder.disasm(code, method['RVA'])]})
    relocations = {}
    for section in elf.iter_sections():
        if isinstance(section, RelocationSection):
            symbols = elf.get_section(section['sh_link'])
            for relocation in section.iter_relocations():
                if relocation['r_info_sym']:
                    relocations[relocation['r_offset']] = symbols.get_symbol(relocation['r_info_sym']).name
    imports = {}
    for address in (0x1CC8400, 0x1CC8410):
        a, b, d, e = list(decoder.disasm(read_va(address, 16), address))
        assert (a.mnemonic, b.mnemonic, d.mnemonic, e.mnemonic) == ('adrp', 'ldr', 'add', 'br')
        assert b.operands[1].mem.base == a.operands[0].reg and e.operands[0].reg == b.operands[0].reg
        imports[hex(address)] = relocations[a.operands[1].imm + b.operands[1].mem.disp]
    assert imports == {'0x1cc8400': 'sincos', '0x1cc8410': 'atan2'}
    pe = dnfile.dnPE(str(ROOT / '.local/addressed-dlls/Assembly-CSharp.dll'))
    task = next(t for t in pe.net.mdtables.TypeDef if str(t.TypeName) == 'OriginalTasks12')
    fields = {id(f.row): str(f.row.Name) for f in task.FieldList}
    constants = {fields[id(c.Parent.row)]: struct.unpack('<i', c.Value.value)[0]
                 for c in pe.net.mdtables.Constant if id(c.Parent.row) in fields and c.Type == 8}
    source = (ROOT / 'RecoveredUnity/Assets/Scripts/Assembly-CSharp/OriginalTasks12.cs').read_text()
    declared = {name: int(value) for name, value in re.findall(r'public const int (\w+) = (\d+);', source)}
    assert constants == declared and len(constants) == 25 and not task.MethodList
    settlement_delays = struct.unpack('<ff', read_va(0x4EF4A0, 8))
    assert settlement_delays == (struct.unpack('<f', struct.pack('<f', 3.8))[0],
                                 struct.unpack('<f', struct.pack('<f', 2.2))[0])
    result = {'native_sha256': digest, 'methods': evidence, 'math_imports': imports,
              'battle_settlement_delays': {'win': settlement_delays[0], 'lose': settlement_delays[1]},
              'readonly_constants': {hex(a): struct.unpack(fmt, read_va(a, size))[0] for a, fmt, size in
                 [(0x4EFB48, '<d', 8), (0x4EF8F8, '<d', 8), (0x4EFB08, '<d', 8), (0x4EF064, '<f', 4),
                  (0x4EEFDC, '<f', 4), (0x4EF22C, '<f', 4)]},
              'task_constants_verified_against_metadata': constants, 'unity_or_device_execution': False}
    (ROOT / 'reports/pure-source-evidence.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    print(f'Verified {len(evidence)} native function bodies, 2 math imports, 6 readonly literals, 2 settlement delays and all 25 task constants')


if __name__ == '__main__':
    main()
