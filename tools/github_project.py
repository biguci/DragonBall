# Python 3.11+, github_project.py, Windows/macOS; GitHub Actions through existing Git credentials.
import argparse
import json
from pathlib import Path
import subprocess
import urllib.parse
import urllib.request
import zipfile


class SafeRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        redirected = super().redirect_request(req, fp, code, msg, headers, newurl)
        if redirected is not None and urllib.parse.urlparse(req.full_url).netloc != urllib.parse.urlparse(newurl).netloc:
            redirected.remove_header("Authorization")
        return redirected


def main():
    parser = argparse.ArgumentParser(description="Manage recovery workflow runs without logging credentials")
    parser.add_argument("command", choices=["runs", "dispatch", "artifacts", "download", "jobs"])
    parser.add_argument("--workflow", default="build-recovery-tool.yml")
    parser.add_argument("--ref", default="main")
    parser.add_argument("--input", action="append", default=[], help="Workflow input NAME=VALUE, repeatable")
    parser.add_argument("--run-id", type=int)
    parser.add_argument("--artifact-id", type=int)
    parser.add_argument("--output", type=Path, default=Path(".tools/patched-cpp2il"))
    args = parser.parse_args()
    auth = subprocess.run(["git", "credential", "fill"], input="protocol=https\nhost=github.com\nusername=biguci\n\n",
                          text=True, capture_output=True, check=True)
    credential = dict(line.split("=", 1) for line in auth.stdout.splitlines() if "=" in line)
    headers = {"Authorization": "Bearer " + credential["password"], "User-Agent": "DragonBall-iOS-Recovery",
               "Accept": "application/vnd.github+json", "X-GitHub-Api-Version": "2022-11-28"}
    opener = urllib.request.build_opener(SafeRedirect())

    def request(path, value=None):
        payload = json.dumps(value).encode() if value is not None else None
        req = urllib.request.Request("https://api.github.com/repos/biguci/DragonBall" + path, data=payload,
                                     headers={**headers, "Content-Type": "application/json"})
        with opener.open(req, timeout=90) as response:
            raw = response.read()
            return json.loads(raw) if raw else {"http_status": response.status}

    if args.command == "dispatch":
        inputs = {}
        for item in args.input:
            if '=' not in item:
                parser.error('--input requires NAME=VALUE')
            key, value = item.split('=', 1)
            if not key:
                parser.error('Workflow input name must not be empty')
            inputs[key] = value
        payload = {"ref": args.ref}
        if inputs:
            payload['inputs'] = inputs
        print(json.dumps(request("/actions/workflows/" + urllib.parse.quote(args.workflow, safe="") + "/dispatches", payload)))
    elif args.command == "runs":
        runs = request("/actions/workflows/" + urllib.parse.quote(args.workflow, safe="") + "/runs?per_page=5")["workflow_runs"]
        print(json.dumps([{k: r.get(k) for k in ("id", "status", "conclusion", "html_url", "head_sha")} for r in runs], indent=2))
    elif args.command == "jobs":
        if not args.run_id:
            parser.error("--run-id is required")
        jobs = request(f"/actions/runs/{args.run_id}/jobs")["jobs"]
        print(json.dumps([{"id": j["id"], "name": j["name"], "status": j["status"],
                           "conclusion": j["conclusion"], "steps": [
                               {k: s.get(k) for k in ("name", "status", "conclusion")} for s in j.get("steps", [])]}
                          for j in jobs], indent=2))
    elif args.command == "artifacts":
        if not args.run_id:
            parser.error("--run-id is required")
        print(json.dumps(request(f"/actions/runs/{args.run_id}/artifacts"), indent=2))
    else:
        if not args.artifact_id:
            parser.error("--artifact-id is required")
        if args.output.exists() and any(args.output.iterdir()):
            parser.error("output must be absent or empty")
        args.output.mkdir(parents=True, exist_ok=True)
        req = urllib.request.Request(f"https://api.github.com/repos/biguci/DragonBall/actions/artifacts/{args.artifact_id}/zip", headers=headers)
        archive = args.output / "artifact.zip"
        with opener.open(req, timeout=120) as response, archive.open("wb") as stream:
            while chunk := response.read(1024 * 1024):
                stream.write(chunk)
        with zipfile.ZipFile(archive) as zipped:
            target = args.output.resolve()
            for entry in zipped.infolist():
                if not (target / entry.filename).resolve().is_relative_to(target):
                    raise ValueError("Artifact contains a path outside the extraction directory")
            zipped.extractall(target)
        print(json.dumps({"artifact_id": args.artifact_id, "output": str(args.output), "bytes": archive.stat().st_size}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
