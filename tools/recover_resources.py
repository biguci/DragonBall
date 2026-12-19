# Python 3.11+, recover_resources.py, Windows/macOS; Unity 6000.6.7f1 resource recovery.
"""Recover actual Resources TextAssets using the APK ResourceManager path map."""
import argparse
import hashlib
import json
import logging
from pathlib import Path, PurePosixPath
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--project", type=Path, default=ROOT / "RecoveredUnity")
    parser.add_argument("--all-text", action="store_true", help="Also restore layouts, Spine and effect text; default: combat Lua and data")
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.DEBUG if args.verbose else logging.INFO,
                        format="%(levelname)s %(message)s")
    import UnityPy
    project = args.project.resolve()
    resources = project / "Assets/Resources"
    manifest = []
    with zipfile.ZipFile(args.apk) as apk:
        apk_names = set(apk.namelist())
        manager = UnityPy.load(apk.read("assets/bin/Data/globalgamemanagers"))
        serialized = next(iter(manager.files.values()))
        resource_manager = next(o for o in manager.objects if o.type.name == "ResourceManager")
        mappings = resource_manager.read_typetree()["m_Container"]
        for resource_path, pointer in mappings:
            if not args.all_text and resource_path.split("/")[0] not in ("originalcombatlua", "originaldata"):
                continue
            pure = PurePosixPath(resource_path)
            if pure.is_absolute() or ".." in pure.parts or ":" in resource_path or "\\" in resource_path:
                raise ValueError("Invalid resource path: " + resource_path)
            file_id = pointer["m_FileID"]
            if not 1 <= file_id <= len(serialized.externals):
                raise ValueError(f"Invalid external file index {file_id}")
            asset = "assets/bin/Data/" + serialized.externals[file_id - 1].path.rsplit("/", 1)[-1]
            if asset not in apk_names:
                continue
            environment = UnityPy.load(apk.read(asset))
            objects = {o.path_id: o for o in environment.objects}
            obj = objects.get(pointer["m_PathID"])
            if obj is None or obj.type.name != "TextAsset":
                continue
            raw = obj.read().m_Script.encode("utf-8", errors="surrogateescape")
            destination = resources.joinpath(*pure.parts).with_suffix(pure.suffix + ".txt")
            destination.parent.mkdir(parents=True, exist_ok=True)
            if destination.exists() and destination.read_bytes() != raw:
                raise FileExistsError(f"Refusing to replace changed source: {destination}")
            if not destination.exists():
                destination.write_bytes(raw)
            manifest.append({"resource_path": resource_path, "apk_path": asset,
                             "path_id": obj.path_id, "bytes": len(raw),
                             "sha256": hashlib.sha256(raw).hexdigest(),
                             "file": destination.relative_to(project).as_posix()})
    if not manifest:
        raise RuntimeError("No resources recovered")
    settings = project / "ProjectSettings"
    settings.mkdir(exist_ok=True)
    version_file = settings / "ProjectVersion.txt"
    version = "m_EditorVersion: 6000.6.7f1\n"
    if version_file.exists() and version_file.read_text(encoding="utf-8") != version:
        raise FileExistsError(f"Refusing to change {version_file}")
    version_file.write_text(version, encoding="utf-8")
    report = {"status": "Resources recovered; gameplay C# and executable scene are not restored.",
              "ready_for_ios": False, "all_text_requested": args.all_text,
              "resource_count": len(manifest), "bytes": sum(x["bytes"] for x in manifest),
              "resources": manifest}
    (ROOT / "reports/recovered-resources.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    logging.info("Recovered %d TextAssets, %d bytes; this is not a playable Unity project",
                 len(manifest), report["bytes"])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
