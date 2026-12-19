# Python 3.11+, scan_unity.py, Windows/macOS; UnityPy read-only Unity asset inspection.
"""Inspect serialized objects directly from an APK without bulk unpacking textures."""
import argparse
from collections import Counter
import json
import logging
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
    parser.add_argument("--output", type=Path, default=ROOT / "reports/unity-objects.json")
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.DEBUG if args.verbose else logging.INFO,
                        format="%(levelname)s %(message)s")
    import UnityPy
    types = Counter()
    records, failures, text_assets = [], [], []
    with zipfile.ZipFile(args.apk) as apk:
        files = []
        for info in apk.infolist():
            if not info.filename.startswith("assets/bin/Data/") or info.is_dir():
                continue
            short = info.filename.removeprefix("assets/bin/Data/")
            if short.startswith("Managed/") or re.search(r"\.split\d+$", short) or short.endswith((".resource", ".resS")):
                continue
            with apk.open(info) as stream:
                header = stream.read(20)
            if len(header) == 20 and struct.unpack_from(">I", header, 8)[0] in (22, 23):
                files.append(info)
        split_groups = {}
        for info in apk.infolist():
            match = re.fullmatch(r"(assets/bin/Data/.+)\.split(\d+)", info.filename)
            if match:
                split_groups.setdefault(match[1], []).append((int(match[2]), info.filename))
        inputs = [(i.filename, None) for i in files]
        inputs.extend((name, sorted(parts)) for name, parts in split_groups.items())
        for index, (asset_path, parts) in enumerate(inputs):
            try:
                raw = b"".join(apk.read(name) for _, name in parts) if parts else apk.read(asset_path)
                env = UnityPy.load(raw)
                for obj in env.objects:
                    types[obj.type.name] += 1
                    if obj.type.name in ("MonoScript", "MonoBehaviour", "TextAsset", "BuildSettings", "GameObject"):
                        record = {"apk_path": asset_path, "path_id": obj.path_id, "type": obj.type.name}
                        try:
                            data = obj.read()
                            for field in ("m_Name", "m_ClassName", "m_Namespace", "m_AssemblyName", "scenes"):
                                value = getattr(data, field, None)
                                if value is not None:
                                    record[field] = value
                            if obj.type.name == "TextAsset":
                                source = data.m_Script
                                record["characters"] = len(source)
                                if source.lstrip().startswith(("function ", "--", "local ")):
                                    text_assets.append({**record, "source": source})
                        except Exception as error:
                            record["read_error"] = str(error)
                        records.append(record)
            except Exception as error:
                failures.append({"apk_path": asset_path, "error": str(error)})
            if (index + 1) % 1000 == 0:
                logging.info("Inspected %d/%d serialized files", index + 1, len(inputs))
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps({"files": len(inputs), "object_types": types,
                                      "selected_objects": records, "failures": failures},
                                     ensure_ascii=False, indent=2), encoding="utf-8")
    (args.output.parent / "embedded-lua.json").write_text(
        json.dumps(text_assets, ensure_ascii=False, indent=2), encoding="utf-8")
    logging.info("%d files inspected; %d failed; %d Lua-like TextAssets", len(inputs), len(failures), len(text_assets))
    return 2 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
