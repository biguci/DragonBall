# Python 3.11+, inspect_unresolved_thunks.py, ARM64 ELF/IL2CPP; read-only native call evidence.
import argparse
import io
import json
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.tools/python'))


def main():
    parser = argparse.ArgumentParser(description='Identify unresolved ARM64 PLT imports from decoded instructions and ELF relocations')
    parser.add_argument('apk', type=Path)
    parser.add_argument('--output', type=Path, default=ROOT / 'reports/unresolved-native-thunks.json')
    args = parser.parse_args()
    from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
    from elftools.elf.elffile import ELFFile
    from elftools.elf.relocation import RelocationSection
    with zipfile.ZipFile(args.apk) as apk:
        raw = apk.read('lib/arm64-v8a/libil2cpp.so')
    elf = ELFFile(io.BytesIO(raw))
    if elf['e_machine'] != 'EM_AARCH64':
        parser.error('Expected ARM64 ELF')
    segments = [s for s in elf.iter_segments() if s['p_type'] == 'PT_LOAD']
    relocations = {}
    for section in elf.iter_sections():
        if not isinstance(section, RelocationSection):
            continue
        symbols = elf.get_section(section['sh_link'])
        for reloc in section.iter_relocations():
            if reloc['r_info_sym']:
                relocations[reloc['r_offset']] = symbols.get_symbol(reloc['r_info_sym']).name
    progress = json.loads((ROOT / 'reports/managed-recovery-progress.json').read_text(encoding='utf-8'))
    addresses = sorted({int(a, 16) for r in progress for a in r['unresolved_native_calls']})
    decoder = Cs(CS_ARCH_ARM64, CS_MODE_ARM)
    decoder.detail = True
    results = []
    for address in addresses:
        segment = next((s for s in segments if s['p_vaddr'] <= address < s['p_vaddr'] + s['p_filesz']), None)
        if segment is None:
            results.append({'rva': hex(address), 'mapped': False})
            continue
        offset = address - segment['p_vaddr'] + segment['p_offset']
        instructions = list(decoder.disasm(raw[offset:offset + 20], address))
        imported = None
        # Validate the ADRP/LDR/ADD/BR PLT shape before resolving the GOT slot.
        if len(instructions) >= 4:
            a, b, d, e = instructions[:4]
            if (a.mnemonic == 'adrp' and b.mnemonic == 'ldr' and d.mnemonic == 'add'
                    and e.mnemonic == 'br' and b.operands[1].mem.base == a.operands[0].reg
                    and e.operands[0].reg == b.operands[0].reg):
                slot = a.operands[1].imm + b.operands[1].mem.disp
                imported = relocations.get(slot)
        results.append({'rva': hex(address), 'file_offset': hex(offset), 'mapped': True,
                        'verified_plt_import': imported,
                        'instructions': [f'{i.address:X}: {i.mnemonic} {i.op_str}' for i in instructions]})
    args.output.write_text(json.dumps(results, indent=2), encoding='utf-8')
    print(json.dumps({'unresolved_targets': len(results), 'identified_plt_imports':
                      [{'rva': r['rva'], 'import': r['verified_plt_import']} for r in results if r.get('verified_plt_import')]}, indent=2))


if __name__ == '__main__':
    main()
