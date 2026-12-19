# Python 3.11+, package_ipa.py, macOS / Xcode; package a compiled physical-iPhone app as unsigned IPA.
import argparse
import hashlib
import json
from pathlib import Path
import platform
import plistlib
import shutil
import subprocess
import tempfile
import zipfile


def main():
    parser = argparse.ArgumentParser(description="Validate an Xcode app bundle and package it as unsigned IPA")
    parser.add_argument("products", type=Path)
    parser.add_argument("--output", type=Path, default=Path("artifacts/DragonBall-offline-unsigned.ipa"))
    args = parser.parse_args()
    if platform.system() != "Darwin":
        parser.error("Packaging requires macOS ditto to preserve app permissions and symlinks")
    apps = list(args.products.glob("*.app"))
    if len(apps) != 1:
        parser.error(f"Expected one .app in {args.products}; found {len(apps)}")
    app = apps[0]
    with (app / "Info.plist").open("rb") as stream:
        info = plistlib.load(stream)
    if "iPhoneOS" not in info.get("CFBundleSupportedPlatforms", []):
        raise ValueError("Application was not built for physical iPhoneOS")
    executable_name = info["CFBundleExecutable"]
    if Path(executable_name).name != executable_name:
        raise ValueError("Invalid CFBundleExecutable")
    executable = app / executable_name
    with executable.open("rb") as stream:
        magic = stream.read(4)
    if magic not in (b"\xcf\xfa\xed\xfe", b"\xfe\xed\xfa\xcf", b"\xca\xfe\xba\xbe", b"\xbe\xba\xfe\xca", b"\xca\xfe\xba\xbf"):
        raise ValueError("App executable is not a supported Mach-O image")
    if not (app / "Frameworks/UnityFramework.framework/UnityFramework").is_file():
        raise ValueError("Compiled UnityFramework is absent")
    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists():
        raise FileExistsError("Refusing to replace existing IPA: " + str(output))
    with tempfile.TemporaryDirectory(prefix="dragonball-ipa-") as temporary:
        payload = Path(temporary) / "Payload"
        payload.mkdir()
        shutil.copytree(app, payload / app.name, symlinks=True)
        subprocess.run(["/usr/bin/ditto", "-c", "-k", "--keepParent", str(payload), str(output)], check=True)
    with zipfile.ZipFile(output) as archive:
        failed = archive.testzip()
        if failed:
            raise ValueError("Corrupt archive member: " + failed)
        expected = f"Payload/{app.name}/{executable_name}"
        if expected not in archive.namelist():
            raise ValueError("IPA does not contain the app executable")
    with output.open("rb") as stream:
        sha256 = hashlib.file_digest(stream, "sha256").hexdigest()
    summary = {"file": output.name, "bytes": output.stat().st_size, "sha256": sha256,
               "signing": "unsigned; requires signing before device installation",
               "bundle_id": info.get("CFBundleIdentifier")}
    output.with_suffix(".json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
