# Python 3.11+, resolve_native_literals.py, Windows/macOS; IL2CPP 108 / ELF ARM64 static references.
"""Resolve constant global loads from Cpp2IL's reference output to metadata string literals."""
import argparse
import io
import json
from pathlib import Path
import re
import struct
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--reference", type=Path, default=ROOT / "reports/native-recovery/OriginalBattleLua15.cs.txt")
    parser.add_argument("--output", type=Path, default=ROOT / "reports/battle-lua-native-literals.json")
    args = parser.parse_args()
    from elftools.elf.elffile import ELFFile
    from elftools.elf.relocation import RelocationSection
    with zipfile.ZipFile(args.apk) as apk:
        native = apk.read("lib/arm64-v8a/libil2cpp.so")
        metadata = apk.read("assets/bin/Data/Managed/Metadata/global-metadata.dat")
    if struct.unpack_from("<II", metadata) != (0xFAB11BAF, 108):
        parser.error("Only the inspected metadata version 108 is supported")
    offset, size, count = struct.unpack_from("<III", metadata, 8)
    data_offset, data_size, data_count = struct.unpack_from("<III", metadata, 20)
    if size != count * 4 or count != data_count + 1 or offset + size > len(metadata) or data_offset + data_size > len(metadata):
        parser.error("Invalid string-literal section extents or sentinel count")
    indices = struct.unpack_from("<" + "I" * count, metadata, offset)
    if any(a > b for a, b in zip(indices, indices[1:])) or indices[-1] > data_size:
        parser.error("Invalid string-literal offsets")
    elf = ELFFile(io.BytesIO(native))
    if elf.elfclass != 64 or not elf.little_endian or elf['e_machine'] != 'EM_AARCH64':
        parser.error("Expected little-endian ARM64 ELF")
    segments = [s for s in elf.iter_segments() if s["p_type"] == "PT_LOAD"]
    relocations = {r["r_offset"]: r["r_addend"] for section in elf.iter_sections()
                   if isinstance(section, RelocationSection) and section.is_RELA()
                   for r in section.iter_relocations() if r["r_info_type"] == 1027}
    results = []
    source = args.reference.read_text(encoding="utf-8-sig")
    for address in dict.fromkeys(re.findall(r"Unmanaged memory load: \[([0-9A-F]+)\]", source)):
        va = int(address, 16)
        pointer = relocations.get(va)
        if pointer is None:
            continue
        segment = next((s for s in segments if s["p_vaddr"] <= pointer and pointer + 8 <= s["p_vaddr"] + s["p_filesz"]), None)
        if segment is None:
            continue
        file_offset = pointer - segment["p_vaddr"] + segment["p_offset"]
        encoded = struct.unpack_from("<Q", native, file_offset)[0]
        # IL2CPP >106.1 removed an earlier usage kind: encoded kind 4 denotes a string literal.
        if encoded >> 32 or not encoded & 1 or (encoded & 0xE0000000) >> 29 != 4:
            continue
        index = (encoded & 0x1FFFFFFF) >> 1
        if index + 1 >= len(indices):
            continue
        literal = metadata[data_offset + indices[index]:data_offset + indices[index + 1]].decode("utf-8").rstrip("\0")
        results.append({"global_va": hex(va), "metadata_usage_va": hex(pointer),
                        "string_literal_index": index, "literal": literal})
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Resolved {len(results)} static string references; these are ELF VAs, not runtime addresses")
    return 0 if results else 2


if __name__ == "__main__":
    raise SystemExit(main())
