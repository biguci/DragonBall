# Python 3.11+, normalize_scene.py, Windows/macOS; Unity serialized-file 23 to 22 conversion.
"""Re-encode scene metadata as generation 22, verifying unchanged serialized object payloads."""
import argparse
import hashlib
import json
import re
from pathlib import Path, PurePosixPath
import shutil
import struct
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / ".local/normalized-scene22")
    parser.add_argument("--all-assets", action="store_true", help="Normalize all serialized files and copy external media resources")
    parser.add_argument("--resume", action="store_true", help="Reuse byte-identical converted files and add newly discovered files")
    args = parser.parse_args()
    import UnityPy
    if args.output.exists() and any(args.output.iterdir()) and not args.resume:
        parser.error("output must be absent or empty")
    args.output.mkdir(parents=True, exist_ok=True)
    records = []
    with zipfile.ZipFile(args.apk) as apk:
        names = set(apk.namelist())
        selected = {"globalgamemanagers", "globalgamemanagers.assets", "level0", "sharedassets0.assets"}
        if args.all_assets:
            for full_name in names:
                if not full_name.startswith("assets/bin/Data/"):
                    continue
                short = full_name.removeprefix("assets/bin/Data/")
                pure = PurePosixPath(short)
                if pure.is_absolute() or ".." in pure.parts or "\\" in short or ":" in short:
                    raise ValueError("Invalid APK asset path")
                if short.startswith("Managed/"):
                    continue
                if re.fullmatch(r"[0-9a-f]{32}", short) or short.endswith(".assets") or re.fullmatch(r"level\d+", short):
                    selected.add(short)
                elif short.endswith(".resource") or short.endswith(".resS"):
                    target = args.output / short
                    target.parent.mkdir(parents=True, exist_ok=True)
                    media = apk.read(full_name)
                    if target.exists() and target.read_bytes() != media:
                        raise FileExistsError("Existing external media differs: " + short)
                    if not target.exists():
                        target.write_bytes(media)
                elif not re.search(r"\.split\d+$", short):
                    with apk.open(full_name) as stream:
                        header = stream.read(20)
                    if len(header) >= 20 and struct.unpack_from(">I", header, 8)[0] in (22, 23):
                        selected.add(short)
        for position, name in enumerate(sorted(selected)):
            path = "assets/bin/Data/" + name
            parts = sorted((n for n in names if n.startswith(path + ".split")),
                           key=lambda n: int(n.rsplit("split", 1)[1]))
            raw = b"".join(apk.read(n) for n in parts) if parts else apk.read(path)
            environment = UnityPy.load(raw)
            original = next(iter(environment.files.values()))
            if original.header.version not in (22, 23):
                raise ValueError(f"Unexpected generation {original.header.version}: {name}")
            payloads = {o.path_id: o.get_raw_data() for o in environment.objects}
            object_types = {o.path_id: int(o.type) for o in environment.objects}
            externals = [e.path for e in original.externals]
            original.header.version = 22
            converted = original.save()
            check = UnityPy.load(converted)
            file_check = next(iter(check.files.values()))
            if file_check.header.version != 22 or externals != [e.path for e in file_check.externals]:
                raise ValueError("Header or external-reference verification failed: " + name)
            restored = {o.path_id: o.get_raw_data() for o in check.objects}
            restored_types = {o.path_id: int(o.type) for o in check.objects}
            if restored != payloads or restored_types != object_types:
                raise ValueError("Serialized object payloads changed: " + name)
            destination = args.output / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            if destination.exists() and destination.read_bytes() != converted:
                raise FileExistsError("Existing normalized file differs: " + name)
            if not destination.exists():
                destination.write_bytes(converted)
            records.append({"file": name, "source_parts": parts or [path],
                            "source_sha256": hashlib.sha256(raw).hexdigest(),
                            "converted_sha256": hashlib.sha256(converted).hexdigest(),
                            "object_count": len(payloads), "payloads_unchanged": True, "object_types_unchanged": True})
            if (position + 1) % 1000 == 0:
                print(f"Verified {position + 1}/{len(selected)} serialized files", flush=True)
    metadata = ROOT / ".local/metadata-dlls"
    if metadata.is_dir():
        managed = args.output / "Managed"
        managed.mkdir(exist_ok=True)
        for dll in metadata.glob("*.dll"):
            destination = managed / dll.name
            if destination.exists() and destination.read_bytes() != dll.read_bytes():
                raise FileExistsError("Existing metadata DLL differs: " + dll.name)
            if not destination.exists():
                shutil.copyfile(dll, destination)
    report_name = "full-normalization.json" if args.all_assets else "scene-normalization.json"
    (ROOT / "reports" / report_name).write_text(
        json.dumps({"scope": "Metadata container re-encoding only; not an engine or gameplay downgrade", "files": records}, indent=2), encoding="utf-8")
    print(f"Re-encoded {len(records)} files; all object payloads and external-reference paths unchanged")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
