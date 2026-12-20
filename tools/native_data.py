# Python 3.11+, native_data.py, measured ARM64 APK; read-only metadata, literals and static array initializers.
import hashlib
import io
from pathlib import Path
import struct
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.tools/python'))
from elftools.elf.elffile import ELFFile


class NativeApk:
    def __init__(self, path):
        with zipfile.ZipFile(path) as archive:
            self.native = archive.read('lib/arm64-v8a/libil2cpp.so')
            self.metadata = archive.read('assets/bin/Data/Managed/Metadata/global-metadata.dat')
        assert hashlib.sha256(self.native).hexdigest() == '2d2919ac46e667606eeb53570892151eef15b40e714bb5bd7559bd5c99d01e17'
        assert struct.unpack_from('<II', self.metadata) == (0xFAB11BAF, 108)
        self.elf = ELFFile(io.BytesIO(self.native))
        self.segments = [s for s in self.elf.iter_segments() if s['p_type'] == 'PT_LOAD']
        self.relocations = {r['r_offset']: r['r_addend'] for s in self.elf.iter_sections()
                            if s['sh_type'] == 'SHT_RELA' for r in s.iter_relocations()}
        self.types = self.pointer(0x1CE04D0 + 40)

    def read(self, address, size):
        assert 0 <= size <= 1024 * 1024
        segment = next(s for s in self.segments if s['p_vaddr'] <= address
                       and address + size <= s['p_vaddr'] + s['p_filesz'])
        offset = address - segment['p_vaddr'] + segment['p_offset']
        return self.native[offset:offset + size]

    def pointer(self, address):
        return self.relocations.get(address, struct.unpack('<Q', self.read(address, 8))[0])

    def section(self, index):
        return struct.unpack_from('<III', self.metadata, 8 + index * 12)

    def name(self, index):
        begin = self.section(2)[0] + index
        return self.metadata[begin:self.metadata.index(b'\0', begin)].decode('utf-8')

    def literal(self, got):
        usage = struct.unpack('<Q', self.read(self.pointer(got), 8))[0]
        assert usage >> 29 == 4, (hex(got), hex(usage))
        index = (usage & 0x1FFFFFFF) >> 1
        table, _, count = self.section(0)
        data, size, _ = self.section(1)
        begin = struct.unpack_from('<I', self.metadata, table + index * 4)[0]
        end = struct.unpack_from('<I', self.metadata, table + (index + 1) * 4)[0] if index + 1 < count else size
        return self.metadata[data + begin:data + end].decode('utf-8')

    def type_record(self, index):
        pointer = self.pointer(self.types + index * 8)
        class_index, bits = struct.unpack('<QI', self.read(pointer, 12))
        assert bits >> 16 & 255 in (0x0E, 0x11, 0x12, 0x1C)
        table, size, count = self.section(19)
        return table + class_index * (size // count)

    def type_name(self, got):
        usage = struct.unpack('<Q', self.read(self.pointer(got), 8))[0]
        assert usage >> 29 == 1
        record = self.type_record((usage & 0x1FFFFFFF) >> 1)
        name, namespace = struct.unpack_from('<II', self.metadata, record)
        return (self.name(namespace) + '.' + self.name(name)).lstrip('.')

    def field_array(self, got, count, element='i'):
        usage = struct.unpack('<Q', self.read(self.pointer(got), 8))[0]
        assert usage >> 29 == 6
        index = (usage & 0x1FFFFFFF) >> 1
        table, size, records = self.section(23)
        assert size // records == 4
        type_index, local_field = struct.unpack_from('<HH', self.metadata, table + index * 4)
        record = self.type_record(type_index)
        first_field = struct.unpack_from('<H', self.metadata, record + 20)[0]
        field = first_field + local_field
        defaults, size, records = self.section(7)
        assert size // records == 8
        value = next(struct.unpack_from('<HHI', self.metadata, defaults + i * 8)
                     for i in range(records) if struct.unpack_from('<H', self.metadata, defaults + i * 8)[0] == field)
        data = self.section(8)[0] + value[2]
        return struct.unpack_from('<' + str(count) + element, self.metadata, data)
