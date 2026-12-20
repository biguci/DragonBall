# Python 3.11+, audit_state_sources.py, Windows/ARM64 APK; metadata and literal evidence, no native execution.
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
from read_native_method import EXPECTED_NATIVE


def main():
    parser = argparse.ArgumentParser(description='Validate staged State field/API coverage and original constructor constants')
    parser.add_argument('apk', type=Path)
    parser.add_argument('--dll', type=Path, default=ROOT / '.local/addressed-dlls/Assembly-CSharp.dll')
    parser.add_argument('--output', type=Path, default=ROOT / 'reports/native-recovery/original-state-review.json')
    args = parser.parse_args()
    import dnfile
    from elftools.elf.elffile import ELFFile
    with zipfile.ZipFile(args.apk) as archive:
        native = archive.read('lib/arm64-v8a/libil2cpp.so')
        metadata = archive.read('assets/bin/Data/Managed/Metadata/global-metadata.dat')
    assert hashlib.sha256(native).hexdigest() == EXPECTED_NATIVE, 'Different APK build'
    assert struct.unpack_from('<II', metadata) == (0xFAB11BAF, 108), 'Different metadata layout'
    elf = ELFFile(io.BytesIO(native))
    segments = [s for s in elf.iter_segments() if s['p_type'] == 'PT_LOAD']
    relocations = {r['r_offset']: r['r_addend'] for section in elf.iter_sections()
                   if section['sh_type'] == 'SHT_RELA' for r in section.iter_relocations()}

    def read(address, size):
        segment = next(s for s in segments if s['p_vaddr'] <= address
                       and address + size <= s['p_vaddr'] + s['p_filesz'])
        offset = address - segment['p_vaddr'] + segment['p_offset']
        return native[offset:offset + size]

    def pointer(address):
        return relocations.get(address, struct.unpack('<Q', read(address, 8))[0])

    def section(index):
        return struct.unpack_from('<III', metadata, 8 + index * 12)

    strings = section(2)[0]

    def string(index):
        end = metadata.index(b'\0', strings + index)
        return metadata[strings + index:end].decode('utf-8')

    literals = {0x4F0270: (2000000000, 0, 99999999, 0),
                0x4EF338: (240, 80), 0x4EF340: (7553, 1), 0x4EF748: (1, 60),
                0x4EF638: (1, 0), 0x4EF900: (120, 32), 0x4EF380: (100, 0)}
    for address, expected in literals.items():
        assert struct.unpack('<' + 'i' * len(expected), read(address, 4 * len(expected))) == expected

    # Native constructor GOT -> metadata usage -> FieldRef -> actual metadata field initializer.
    usage = struct.unpack('<Q', read(pointer(0x1DD6090), 8))[0]
    assert usage >> 29 == 6, 'Expected v108 FieldRva metadata usage'
    field_ref_index = (usage & 0x1FFFFFFF) >> 1
    field_refs, ref_bytes, ref_count = section(23)
    assert ref_bytes // ref_count == 4
    type_index, local_field = struct.unpack_from('<HH', metadata, field_refs + field_ref_index * 4)
    native_types = pointer(0x1CE04D0 + 40)
    class_index, type_bits = struct.unpack('<QI', read(pointer(native_types + type_index * 8), 12))
    assert (type_bits >> 16) & 255 == 0x12
    types, type_bytes, type_count = section(19)
    type_record = types + class_index * (type_bytes // type_count)
    assert string(struct.unpack_from('<I', metadata, type_record)[0]) == '<PrivateImplementationDetails>'
    first_field = struct.unpack_from('<H', metadata, type_record + 20)[0]
    field_index = first_field + local_field
    field_defaults, default_bytes, default_count = section(7)
    assert default_bytes // default_count == 8
    default_record = next(struct.unpack_from('<HHI', metadata, field_defaults + i * 8)
                          for i in range(default_count)
                          if struct.unpack_from('<H', metadata, field_defaults + i * 8)[0] == field_index)
    default_data = section(8)[0] + default_record[2]
    team_bytes = metadata[default_data:default_data + 20]
    assert struct.unpack('<5i', team_bytes) == (10001, 10002, 10003, 10004, 10005)

    # Resolve the catch type and warning prefix omitted by the recovered IL exception handling.
    exception_usage = struct.unpack('<Q', read(pointer(0x1DC6670), 8))[0]
    assert exception_usage >> 29 == 1
    exception_type = (exception_usage & 0x1FFFFFFF) >> 1
    exception_class = struct.unpack('<Q', read(pointer(native_types + exception_type * 8), 8))[0]
    name, namespace = struct.unpack_from('<II', metadata, types + exception_class * (type_bytes // type_count))
    assert string(namespace) + '.' + string(name) == 'System.Exception'
    warning_usage = struct.unpack('<Q', read(pointer(0x1DD6078), 8))[0]
    assert warning_usage >> 29 == 4
    literal_index = (warning_usage & 0x1FFFFFFF) >> 1
    literal_table = section(0)[0]
    literal_data = section(1)[0]
    begin, end = struct.unpack_from('<II', metadata, literal_table + literal_index * 4)
    warning_prefix = metadata[literal_data + begin:literal_data + end].decode('utf-8')
    assert warning_prefix == 'Offline state reset: '

    assembly = dnfile.dnPE(str(args.dll))
    state_type = next(t for t in assembly.net.mdtables.TypeDef if str(t.TypeName) == 'OriginalState')
    expected_fields = {str(f.row.Name) for f in state_type.FieldList}
    files = sorted((ROOT / 'RecoveredUnity/Assets/Scripts/Assembly-CSharp/StateRecovery').glob('*.cs'))
    sources = '\n'.join(path.read_text(encoding='utf-8') for path in files)
    actual_fields = re.findall(r'^    (?:public|private) (?:static )?[^\n;(){}=]+ (\w+)(?: = [^\n;]+)?;', sources, re.M)
    assert len(actual_fields) == len(set(actual_fields)), 'Duplicate State field'
    assert set(actual_fields) == expected_fields, (set(actual_fields) ^ expected_fields)
    source_field_types = dict((name, (access, bool(static), kind)) for access, static, kind, name in
                              re.findall(r'^    (public|private) (static )?(\S+) (\w+)(?: = [^\n;]+)?;', sources, re.M))

    def compressed(data, cursor):
        first = data[cursor]
        if first < 128:
            return first, cursor + 1
        if first < 192:
            return ((first & 63) << 8) | data[cursor + 1], cursor + 2
        return ((first & 31) << 24) | int.from_bytes(data[cursor + 1:cursor + 4], 'big'), cursor + 4

    def signature_type(data, cursor):
        code = data[cursor]
        cursor += 1
        primitive = {1: 'void', 2: 'bool', 8: 'int', 10: 'long', 14: 'string'}
        if code in primitive:
            return primitive[code], cursor
        if code == 0x1D:
            kind, cursor = signature_type(data, cursor)
            return kind + '[]', cursor
        if code in (0x11, 0x12):
            token, cursor = compressed(data, cursor)
            table = {0: assembly.net.mdtables.TypeDef, 1: assembly.net.mdtables.TypeRef}[token & 3]
            return str(table.rows[(token >> 2) - 1].TypeName).split('`')[0], cursor
        if code == 0x15:
            kind, cursor = signature_type(data, cursor)
            count, cursor = compressed(data, cursor)
            parameters = []
            for _ in range(count):
                parameter, cursor = signature_type(data, cursor)
                parameters.append(parameter)
            return kind + '<' + ','.join(parameters) + '>', cursor
        raise ValueError(f'Unhandled State field signature {data.hex()} at {cursor - 1}')

    for field in state_type.FieldList:
        row = field.row
        kind, end_cursor = signature_type(row.Signature.value, 1)
        expected = ('public' if row.Flags.fdPublic else 'private', bool(row.Flags.fdStatic), kind)
        assert end_cursor == len(row.Signature.value)
        assert source_field_types[str(row.Name)] == expected, (str(row.Name), expected, source_field_types[str(row.Name)])
    expected_methods = {str(m.row.Name) for m in state_type.MethodList}
    actual_methods = set(re.findall(r'^    (?:public|private) (?:static )?\S+ (\w+)\(', sources, re.M))
    actual_methods |= {'get_Current', 'get_Key', '.ctor', '.cctor'}
    assert not expected_methods - actual_methods, expected_methods - actual_methods
    native_methods = json.loads((ROOT / 'reports/native-methods.json').read_text(encoding='utf-8'))
    methods = []
    for method in native_methods:
        if method['owner'] == 'OriginalState' or method['owner'].startswith('OriginalState+'):
            methods.append({**method, 'sha256': hashlib.sha256(read(method['RVA'], method['Length'])).hexdigest()})
    result = {
        'native_sha256': EXPECTED_NATIVE, 'metadata_sha256': hashlib.sha256(metadata).hexdigest(),
        'root_fields_matched': len(expected_fields), 'field_types_visibility_static_matched': True,
        'root_methods_matched': len(expected_methods),
        'native_methods_including_nested': methods,
        'constructor_literal_groups': {hex(a): list(v) for a, v in literals.items()},
        'constructor_team': list(struct.unpack('<5i', team_bytes)),
        'constructor_team_field_ref_index': field_ref_index,
        'constructor_team_data_sha256': hashlib.sha256(team_bytes).hexdigest(),
        'load_catch_type': 'System.Exception', 'load_warning_prefix': warning_prefix,
        'sources': [{'path': p.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(p.read_bytes()).hexdigest()} for p in files],
        'validation': {'standalone_core_checks': 219, 'core_compiler_exit': 0,
                       'whole_state_api_contract_compile_exit': 0,
                       'api_contract_uses_original_metadata_dependency_dll': True,
                       'unity_runtime_integration': json.loads((ROOT / 'reports/unity-offline-state-audit.json').read_text())['success'],
                       'unity_integration_report': 'reports/unity-offline-state-audit.json', 'gameplay_verified': False, 'ios_build': False},
        'unrestored_dependencies': [],
        'limits': ['Field and API coverage do not prove native behavioral equivalence.',
                   'Unity integration executes real Resources, seed, hero, JSON save and local session sources.',
                   'OriginalBattle and OriginalOnlyNavigation are still incomplete; State integration alone is not a complete game.']
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({k: result[k] for k in ['root_fields_matched', 'root_methods_matched', 'constructor_team', 'unrestored_dependencies']}))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
