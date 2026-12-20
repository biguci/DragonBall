# Python 3.11+, install_unity_macos.py, macOS 14+ / GitHub Actions; official Unity CLI installation.
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import urllib.request

VERSION = "6000.6.7f1"
CHANGESET = "b22767f04f04"
CLI_VERSION = "1.4.0"
CDN = "https://public-cdn.cloud.unity3d.com/hub/prod/cli/"


def main():
    parser = argparse.ArgumentParser(description="Install the verified Unity version and iOS module on a macOS runner")
    parser.add_argument("--root", type=Path, default=Path(os.environ.get("RUNNER_TEMP", ".local")) / "dragonball-unity")
    parser.add_argument("--plan", action="store_true", help="Print fixed versions without downloading or installing")
    parser.add_argument("--editor-only", action="store_true", help="Install only the Editor for an independent activation check")
    args = parser.parse_args()
    if args.plan:
        print(json.dumps({"unity_version": VERSION, "changeset": CHANGESET, "cli_version": CLI_VERSION, "modules": [] if args.editor_only else ["ios"]}, indent=2))
        return 0
    if platform.system() != "Darwin":
        parser.error("Actual installation requires macOS; Windows may use --plan")
    root = args.root.resolve()
    root.mkdir(parents=True, exist_ok=True)
    architecture = "arm64" if platform.machine() == "arm64" else "x86_64"
    release_url = "https://services.api.unity.com/unity/editor/release/v1/releases?version=" + VERSION
    with urllib.request.urlopen(release_url, timeout=30) as response:
        releases = json.load(response)
    release = next(r for r in releases["results"] if r["version"] == VERSION)
    editor_arch = "ARM64" if architecture == "arm64" else "X86_64"
    editor_package = next(d for d in release["downloads"] if d["platform"] == "MAC_OS" and d["architecture"] == editor_arch)
    ios_package = next(m for m in editor_package["modules"] if m["id"] == "ios")
    packages = (editor_package,) if args.editor_only else (editor_package, ios_package)
    required_space = sum(p[k]["value"] for p in packages
                         for k in ("downloadSize", "installedSize")) + 6 * 1024**3
    free_space = shutil.disk_usage(root).free
    if free_space < required_space:
        raise RuntimeError(f"Runner has {free_space} bytes free; installation and build reserve require {required_space}")
    key = "darwin-arm64" if architecture == "arm64" else "darwin-x64"
    with urllib.request.urlopen(CDN + CLI_VERSION + "/latest.json", timeout=30) as response:
        manifest = json.load(response)
    if manifest["version"] != CLI_VERSION:
        raise RuntimeError("Unity CLI manifest version mismatch")
    artifact = manifest["binaries"][key]
    executable = root / "unity-cli"
    urllib.request.urlretrieve(CDN + CLI_VERSION + "/" + artifact["filename"], executable)
    with executable.open("rb") as stream:
        actual_hash = hashlib.file_digest(stream, "sha256").hexdigest()
    if actual_hash != artifact["sha256"]:
        raise RuntimeError("Unity CLI SHA-256 mismatch")
    executable.chmod(0o755)
    editors = root / "editors"
    modules = [] if args.editor_only else ["--module", "ios"]
    subprocess.run([str(executable), "install", VERSION, "--changeset", CHANGESET] + modules +
                    ["--architecture", architecture, "--yes", "--accept-eula",
                    "--non-interactive", "--download-directory", str(editors)], check=True)
    matches = [p for p in editors.rglob("Unity") if p.is_file()
               and p.as_posix().endswith("/Unity.app/Contents/MacOS/Unity")]
    if len(matches) != 1:
        raise RuntimeError(f"Expected one Unity Editor executable after install; found {len(matches)}")
    editor = matches[0]
    if not args.editor_only and not (editor.parents[1] / "PlaybackEngines/iOSSupport").is_dir():
        raise RuntimeError("Unity is installed but the iOS module is absent")
    if "GITHUB_ENV" in os.environ:
        with Path(os.environ["GITHUB_ENV"]).open("a", encoding="utf-8") as stream:
            stream.write("UNITY_EDITOR=" + str(editor) + "\n")
            stream.write("UNITY_CLI=" + str(executable) + "\n")
    print("Installed Unity Editor: " + str(editor))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
