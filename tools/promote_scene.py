# Python 3.11+, promote_scene.py, Windows/macOS; promote recovered scene without dummy gameplay scripts.
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import sys
import uuid
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description="Promote recovered scene and constructor-verified data classes")
    parser.add_argument("apk", type=Path)
    args = parser.parse_args()
    from capstone import Cs, CS_ARCH_ARM64, CS_MODE_LITTLE_ENDIAN
    export = ROOT / ".local/scene-export22/ExportedProject"
    project = ROOT / "RecoveredUnity"
    rows = json.loads((ROOT / "reports/native-methods.json").read_text(encoding="utf-8"))
    with zipfile.ZipFile(args.apk) as apk:
        native = apk.read("lib/arm64-v8a/libil2cpp.so")
    names = ("OriginalLayout", "OriginalNode", "OriginalMailAttachment14", "OriginalSummon141", "PetOwn15", "RuneLv15")
    verified = []
    for name in names:
        method = next(m for m in rows if m["owner"] == name and m["method"] == ".ctor")
        raw = native[method["Offset"]:method["Offset"] + method["Length"]]
        instructions = [(i.mnemonic, i.op_str) for i in Cs(CS_ARCH_ARM64, CS_MODE_LITTLE_ENDIAN).disasm(raw, method["RVA"])]
        expected = [("mov", "x1, xzr"), ("b", "#0x18c31cc")]
        if name in ("PetOwn15", "RuneLv15"):
            expected = [("mov", "w8, #1"), ("mov", "x1, xzr"), ("str", "w8, [x0, #0x14]"), ("b", "#0x18c31cc")]
        if instructions != expected:
            raise ValueError("Native constructor differs from reviewed implementation: " + name)
        verified.append({"class": name, "constructor": method, "native_sha256": hashlib.sha256(raw).hexdigest(),
                         "instructions": instructions})
    for folder in ("Assets/Scenes", "ProjectSettings", "Packages"):
        for source in (export / folder).rglob("*"):
            if source.is_file():
                destination = project / source.relative_to(export)
                destination.parent.mkdir(parents=True, exist_ok=True)
                if destination.exists() and destination.read_bytes() != source.read_bytes():
                    raise FileExistsError("Refusing to overwrite changed project file: " + str(destination))
                if not destination.exists():
                    shutil.copyfile(source, destination)
    for name in names:
        source = export / "Assets/Scripts/Assembly-CSharp" / (name + ".cs")
        content = source.read_text(encoding="utf-8-sig")
        if name == "PetOwn15":
            content = content.replace("public int star;", "public int star = 1;")
        if name == "RuneLv15":
            content = content.replace("public int lv;", "public int lv = 1;")
        content = "// C# 5+, " + source.name + ", Unity 6000.6.7f1; metadata fields and native constructor verified.\n" + content
        destination = project / "Assets/Scripts/Assembly-CSharp" / source.name
        if destination.exists() and destination.read_text(encoding="utf-8") != content:
            raise FileExistsError("Refusing to overwrite changed C#: " + str(destination))
        if not destination.exists():
            destination.write_text(content, encoding="utf-8")
        meta = destination.with_suffix(".cs.meta")
        original_meta = source.with_suffix(".cs.meta")
        if not meta.exists():
            if original_meta.exists():
                shutil.copyfile(original_meta, meta)
            else:
                guid = uuid.uuid5(uuid.NAMESPACE_URL, "https://github.com/biguci/DragonBall/" + destination.relative_to(project).as_posix()).hex
                meta.write_text("fileFormatVersion: 2\nguid: " + guid + "\n", encoding="utf-8")
    (ROOT / "reports/data-constructors.json").write_text(json.dumps(verified, indent=2), encoding="utf-8")
    print("Promoted one scene, recovered project settings, packages and six constructor-verified data classes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
