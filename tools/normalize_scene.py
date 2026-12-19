# Python 3.11+, normalize_scene.py, Windows/macOS; Unity serialized-file 23 to 22 conversion.
"""Re-encode scene metadata as generation 22, verifying unchanged serialized object payloads."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / ".local/normalized-scene22")
    args = parser.parse_args()
    import UnityPy
    if args.output.exists() and any(args.output.iterdir()):
        parser.error("output must be absent or empty")
    args.output.mkdir(parents=True, exist_ok=True)
    records = []
    with zipfile.ZipFile(args.apk) as apk:
        names = set(apk.namelist())
        for name in ("globalgamemanagers", "globalgamemanagers.assets", "level0", "sharedassets0.assets"):
            path = "assets/bin/Data/" + name
            parts = sorted((n for n in names if n.startswith(path + ".split")),
                           key=lambda n: int(n.rsplit("split", 1)[1]))
            raw = b"".join(apk.read(n) for n in parts) if parts else apk.read(path)
            environment = UnityPy.load(raw)
            original = next(iter(environment.files.values()))
            if original.header.version != 23:
                raise ValueError(f"Unexpected generation {original.header.version}: {name}")
            payloads = {o.path_id: o.get_raw_data() for o in environment.objects}
            externals = [e.path for e in original.externals]
            original.header.version = 22
            converted = original.save()
            check = UnityPy.load(converted)
            file_check = next(iter(check.files.values()))
            if file_check.header.version != 22 or externals != [e.path for e in file_check.externals]:
                raise ValueError("Header or external-reference verification failed: " + name)
            restored = {o.path_id: o.get_raw_data() for o in check.objects}
            if restored != payloads:
                raise ValueError("Serialized object payloads changed: " + name)
            (args.output / name).write_bytes(converted)
            records.append({"file": name, "source_parts": parts or [path],
                            "source_sha256": hashlib.sha256(raw).hexdigest(),
                            "converted_sha256": hashlib.sha256(converted).hexdigest(),
                            "object_count": len(payloads), "payloads_unchanged": True})
    metadata = ROOT / ".local/metadata-dlls"
    if metadata.is_dir():
        managed = args.output / "Managed"
        managed.mkdir()
        for dll in metadata.glob("*.dll"):
            shutil.copyfile(dll, managed / dll.name)
    (ROOT / "reports/scene-normalization.json").write_text(
        json.dumps({"scope": "Metadata container re-encoding only; not an engine or gameplay downgrade", "files": records}, indent=2), encoding="utf-8")
    print(f"Re-encoded {len(records)} files; all object payloads and external-reference paths unchanged")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
