# Python 3.11+, preflight_ios.py, Windows/macOS/Linux; inspect source completeness before a costly build.
import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description="Check actual scene, managed script and Resources completeness for iOS")
    parser.add_argument("--project", type=Path, default=ROOT / "RecoveredUnity")
    parser.add_argument("--output", type=Path, default=ROOT / "reports/ios-preflight.json")
    args = parser.parse_args()
    project = args.project
    unity = json.loads((ROOT / "reports/unity-objects.json").read_text(encoding="utf-8"))
    required = {o["m_ClassName"] for o in unity["selected_objects"]
                if o["type"] == "MonoScript" and o.get("m_AssemblyName", "").removesuffix(".dll") == "Assembly-CSharp"}
    declared = set()
    broken = []
    for source in (project / "Assets").rglob("*.cs"):
        text = source.read_text(encoding="utf-8-sig")
        declared.update(re.findall(r"\b(?:class|struct|enum)\s+(\w+)", text))
        if "NoteDecompilerIssue(" in text or "Cpp2ILInjected" in text:
            broken.append(source.relative_to(project).as_posix())
    missing = sorted(required - declared)
    scene = project / "Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity"
    resource_map = json.loads((ROOT / "reports/resource-map.json").read_text(encoding="utf-8"))
    resources = project / "Assets/Resources"
    restored_paths = {p.relative_to(resources).with_suffix("").as_posix().lower()
                      for p in resources.rglob("*") if p.is_file() and p.suffix != ".meta"}
    expected_paths = {path for path, _ in resource_map["container"]}
    missing_resources = sorted(expected_paths - restored_paths)
    blockers = []
    if not scene.is_file():
        blockers.append("Original startup scene is missing")
    if missing:
        blockers.append(f"{len(missing)} referenced managed script classes are not restored")
    if broken:
        blockers.append("Unresolved decompiler output is present in Assets")
    if missing_resources:
        blockers.append(f"{len(missing_resources)} Resources paths are not restored")
    review = ROOT / "reports/source-review.json"
    if not review.is_file() or not json.loads(review.read_text(encoding="utf-8")).get("all_gameplay_bodies_reviewed", False):
        blockers.append("Gameplay body restoration is not complete or reviewed")
    result = {"ready_for_ios_build": not blockers, "blockers": blockers,
              "missing_managed_script_classes": missing, "unresolved_source_files": broken,
              "missing_resource_paths": missing_resources, "scene_present": scene.is_file()}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({k: v for k, v in result.items() if k not in ("missing_resource_paths", "missing_managed_script_classes")}, indent=2))
    return 0 if not blockers else 2


if __name__ == "__main__":
    raise SystemExit(main())
