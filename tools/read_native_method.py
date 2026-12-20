# Python 3.11+, read_native_method.py, ARM64 APK; bounded static evidence for source reconstruction.
import argparse
import hashlib
import io
import json
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.tools/python'))
EXPECTED_NATIVE = '2d2919ac46e667606eeb53570892151eef15b40e714bb5bd7559bd5c99d01e17'


def main():
    parser = argparse.ArgumentParser(description='Read actual ARM64 method bytes and preserve per-method evidence')
    parser.add_argument('apk', type=Path)
    parser.add_argument('--type', default='OriginalState')
    parser.add_argument('--method', action='append', default=[])
    parser.add_argument('--output', type=Path, help='Write JSON evidence and print only the method inventory')
    args = parser.parse_args()
    from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
    from elftools.elf.elffile import ELFFile
    with zipfile.ZipFile(args.apk) as zipped:
        native = zipped.read('lib/arm64-v8a/libil2cpp.so')
    digest = hashlib.sha256(native).hexdigest()
    if digest != EXPECTED_NATIVE:
        parser.error('Native binary does not match the reviewed APK build')
    elf = ELFFile(io.BytesIO(native))
    segments = [segment for segment in elf.iter_segments() if segment['p_type'] == 'PT_LOAD']
    methods = json.loads((ROOT / 'reports/native-methods.json').read_text(encoding='utf-8'))
    selected = [m for m in methods if m['owner'] == args.type and (not args.method or m['method'] in args.method)]
    if not selected or set(args.method) - {m['method'] for m in selected}:
        parser.error('Requested type or method is absent from the measured address index')
    decoder = Cs(CS_ARCH_ARM64, CS_MODE_ARM)
    result = {'native_sha256': digest, 'runtime_execution': False, 'methods': []}
    for method in selected:
        address, size = method['RVA'], method['Length']
        if not 0 < size <= 1024 * 1024:
            raise ValueError('Method extent is outside the static reader limit')
        segment = next(s for s in segments if s['p_vaddr'] <= address and address + size <= s['p_vaddr'] + s['p_filesz'])
        offset = address - segment['p_vaddr'] + segment['p_offset']
        code = native[offset:offset + size]
        instructions = [f'{i.address:X}: {i.mnemonic} {i.op_str}' for i in decoder.disasm(code, address)]
        row = {**method, 'sha256': hashlib.sha256(code).hexdigest(), 'instructions': instructions}
        result['methods'].append(row)
        print(f"{method['owner']}::{method['method']} RVA=0x{address:X} bytes={size}")
        if not args.output:
            print('\n'.join(instructions))
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
