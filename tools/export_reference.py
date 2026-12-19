# Python 3.11+, export_reference.py, Windows/macOS; AssetRipper 2.0.0 reference export.
"""Export APK resources into a new directory, without replacing existing files."""
import argparse
import json
import logging
import os
from pathlib import Path
import socket
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--assetripper", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=Path(".local/reference-export"))
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.DEBUG if args.verbose else logging.INFO,
                        format="%(levelname)s %(message)s")
    apk, executable, output = (p.resolve() for p in
                                (args.apk, args.assetripper, args.output))
    if not (apk.is_file() or apk.is_dir()) or not executable.is_file():
        parser.error("APK/input directory and AssetRipper executable must exist")
    if output.exists() and any(output.iterdir()):
        parser.error("output must be absent or empty; refusing to replace files")
    output.parent.mkdir(parents=True, exist_ok=True)
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        port = probe.getsockname()[1]
    base = f"http://127.0.0.1:{port}"
    log_path = output.parent / (output.name + ".log")
    with log_path.open("wb") as log:
        process = subprocess.Popen(
            [str(executable), "--headless", "--port", str(port),
             "--log-path", str(output.parent / (output.name + ".internal.log"))],
            cwd=output.parent, stdout=log,
            stderr=subprocess.STDOUT,
            creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0)
        try:
            for _ in range(100):
                if process.poll() is not None:
                    raise RuntimeError(f"AssetRipper exited {process.returncode}; see {log_path}")
                try:
                    with urllib.request.urlopen(base + "/openapi.json", timeout=2) as response:
                        schema = json.load(response)
                    break
                except (OSError, urllib.error.URLError):
                    time.sleep(0.3)
            else:
                raise TimeoutError("AssetRipper did not start within 30 seconds")
            load_route = "/LoadFolder" if apk.is_dir() else "/LoadFile"
            for route in (load_route, "/Export/UnityProject"):
                if "post" not in schema.get("paths", {}).get(route, {}):
                    raise RuntimeError(f"AssetRipper does not expose expected route {route}")
            for route, path in ((load_route, apk), ("/Export/UnityProject", output)):
                logging.info("%s %s", route, path)
                request = urllib.request.Request(
                    base + route, urllib.parse.urlencode({"Path": str(path)}).encode(),
                    headers={"Content-Type": "application/x-www-form-urlencoded"})
                with urllib.request.urlopen(request, timeout=900) as response:
                    response.read()
            projects = list(output.rglob("ProjectVersion.txt"))
            scenes = list(output.rglob("*.unity"))
            if not projects or not scenes:
                raise RuntimeError(f"No Unity project and scene exported; inspect {log_path}")
            summary = {"project_version_files": [str(p.relative_to(output)) for p in projects],
                       "scenes": [str(p.relative_to(output)) for p in scenes],
                       "status": "Reference export only; gameplay bodies require verification."}
            (output / "REFERENCE-ONLY.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
            logging.info("Exported %d scenes. This does not establish playable gameplay.", len(scenes))
            return 0
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait(timeout=10)
            logging.info("AssetRipper stopped, exit code %s", process.returncode)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, RuntimeError, TimeoutError) as error:
        logging.error("%s", error)
        raise SystemExit(1)
