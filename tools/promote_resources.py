# Python 3.11+, promote_resources.py, Windows/macOS; full Resources recovery with original-path aliases.
import argparse
from collections import defaultdict
import hashlib
import json
from pathlib import Path
import re
import shutil
import sys
import uuid
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description="Promote exported real assets, preserve raw runtime data, restore missing aliases")
    parser.add_argument("apk", type=Path)
    parser.add_argument("--export", type=Path, default=ROOT / ".local/full-export22-complete/ExportedProject/Assets/Resources")
    args = parser.parse_args()
    import UnityPy
    source = args.export.resolve()
    previous_source = ROOT / ".local/full-export22/ExportedProject/Assets/Resources"
    target = ROOT / "RecoveredUnity/Assets/Resources"
    if not source.is_dir():
        parser.error("Complete AssetRipper export is unavailable")
    resource_map = json.loads((ROOT / "reports/resource-map.json").read_text(encoding="utf-8"))
    raw_manifest = json.loads((ROOT / "reports/recovered-resources.json").read_text(encoding="utf-8"))
    raw_keys = {r["resource_path"] for r in raw_manifest["resources"]}
    source_by_key = defaultdict(list)
    for p in source.rglob("*"):
        if p.is_file() and p.suffix != ".meta":
            source_by_key[p.relative_to(source).with_suffix("").as_posix().lower()].append(p)
    existing_by_key = defaultdict(list)
    for p in target.rglob("*"):
        if p.is_file() and p.suffix != ".meta":
            existing_by_key[p.relative_to(target).with_suffix("").as_posix().lower()].append(p)
    copied, preserved, unresolved_shaders = [], [], []

    def copy_new(src, dst):
        dst.parent.mkdir(parents=True, exist_ok=True)
        if dst.exists():
            if dst.read_bytes() != src.read_bytes():
                previous = previous_source / src.relative_to(source)
                if not previous.is_file() or dst.read_bytes() != previous.read_bytes():
                    raise FileExistsError("Changed destination already exists: " + str(dst))
                shutil.copyfile(src, dst)
        else:
            shutil.copyfile(src, dst)

    for key, files in source_by_key.items():
        for p in files:
            if p.suffix == ".shader" and "DummyShaderTextExporter" in p.read_text(encoding="utf-8-sig"):
                unresolved_shaders.append(key)
                continue
            if key in raw_keys and key in existing_by_key:
                if p.suffix not in (".json", ".txt") or len(existing_by_key[key]) != 1:
                    raise ValueError("Unexpected preexisting Resources object: " + key)
                dst = existing_by_key[key][0]
                if p.suffix == ".json":
                    if json.loads(dst.read_text(encoding="utf-8-sig")) != json.loads(p.read_text(encoding="utf-8-sig")):
                        raise ValueError("Runtime table differs from exporter output: " + key)
                elif dst.read_text(encoding="utf-8-sig") != p.read_text(encoding="utf-8-sig"):
                    raise ValueError("Runtime text differs from exporter output: " + key)
                meta = Path(str(p) + ".meta")
                if meta.is_file():
                    copy_new(meta, Path(str(dst) + ".meta"))
                preserved.append(key)
                continue
            dst = target / p.relative_to(source)
            copy_new(p, dst)
            meta = Path(str(p) + ".meta")
            if meta.is_file():
                copy_new(meta, Path(str(dst) + ".meta"))
            copied.append({"path": dst.relative_to(ROOT / "RecoveredUnity").as_posix(), "bytes": dst.stat().st_size})
    by_pointer = defaultdict(list)
    for key, pointer in resource_map["container"]:
        by_pointer[(pointer["m_FileID"], pointer["m_PathID"])].append(key)
    aliases = []
    missing_from_export = {key for key, _ in resource_map["container"] if key not in source_by_key}
    with zipfile.ZipFile(args.apk) as apk:
        for key, pointer in resource_map["container"]:
            if key not in missing_from_export:
                continue
            pointer_key = (pointer["m_FileID"], pointer["m_PathID"])
            filename = resource_map["externals"][pointer_key[0] - 1].rsplit("/", 1)[-1]
            env = UnityPy.load(apk.read("assets/bin/Data/" + filename))
            obj = next(o for o in env.objects if o.path_id == pointer_key[1])
            extensions = {"Sprite": (".asset",), "Texture2D": (".png",), "TextAsset": (".json", ".txt"),
                          "Font": (".ttf",), "AudioClip": (".ogg", ".wav")}.get(obj.type.name)
            if not extensions:
                raise ValueError("Unsupported alias type: " + obj.type.name)
            candidates = [(alias, p) for alias in by_pointer[pointer_key]
                          for p in source_by_key.get(alias, ()) if p.suffix in extensions]
            if not candidates:
                raise ValueError("No exported canonical object for alias: " + key)
            canonical_key, p = candidates[0]
            dst = target / (key + p.suffix)
            copy_new(p, dst)
            meta_source = Path(str(p) + ".meta")
            meta_target = Path(str(dst) + ".meta")
            if not meta_target.exists():
                meta = meta_source.read_text(encoding="utf-8-sig")
                guid = uuid.uuid5(uuid.NAMESPACE_URL, "https://github.com/biguci/DragonBall/resource/" + key + "/" + obj.type.name).hex
                meta = re.sub(r"(?m)^guid: [0-9a-f]{32}$", "guid: " + guid, meta, count=1)
                meta_target.write_text(meta, encoding="utf-8")
            aliases.append({"path": key, "canonical": canonical_key, "type": obj.type.name,
                            "sha256": hashlib.sha256(dst.read_bytes()).hexdigest()})
    result = {"copied_files": len(copied), "bytes": sum(x["bytes"] for x in copied),
              "preserved_raw_text_resources": preserved, "recovered_alias_objects": aliases,
              "excluded_exporter_shader_paths": sorted(set(unresolved_shaders)),
              "notes": ["Alias files preserve object payloads under distinct source asset GUIDs; runtime identity has not been tested.",
                        "Resources path presence and export success do not establish a playable game."]}
    (ROOT / "reports/full-resources.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Promoted {len(copied)} assets, kept {len(preserved)} raw runtime TextAssets, restored {len(aliases)} alias objects")
    print("Excluded dummy shader programs:", len(set(unresolved_shaders)), "; reconstructed programs tracked in reports/restored-shaders.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
