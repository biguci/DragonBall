# Python 3.11+, publish_xcode_export.py, Windows/macOS; publish a draft build input using existing GitHub credentials in RAM.
import argparse
import datetime
import hashlib
import json
import plistlib
from pathlib import Path
import subprocess
import urllib.parse
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
API = 'https://api.github.com/repos/biguci/DragonBall'


def main():
    parser = argparse.ArgumentParser(description='Package a real Unity Xcode export as a draft release input, with explicit gameplay readiness')
    parser.add_argument('xcode', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--capability-report', type=Path, help='Only for the isolated Verification probe; never labeled as the game')
    parser.add_argument('--preview-report', type=Path, help='Successful real offline preview export and runtime checks; incomplete gameplay is explicit')
    args = parser.parse_args()
    if args.capability_report and args.preview_report:
        parser.error('Choose one export kind')
    xcode = args.xcode.resolve(strict=True)
    if not (xcode / 'Unity-iPhone.xcodeproj/project.pbxproj').is_file():
        parser.error('Unity Xcode project is absent')
    if args.output.exists():
        parser.error('Output ZIP must not exist')
    preview = None
    if args.preview_report:
        preview = json.loads(args.preview_report.read_text(encoding='utf-8'))
        if (preview.get('kind') != 'offline-preview' or preview.get('buildResult') != 'Succeeded'
                or preview.get('unity_version') != '6000.6.7f1' or preview.get('orientation') != 'landscape-left-and-right'
                or preview.get('error') or preview.get('errors') != 0 or preview.get('target') != 'iOS'
                or preview.get('integrationChecks', 0) < 137 or preview.get('playModeChecks', 0) < 10
                or preview.get('heroes') != 86 or preview.get('stages') != 4069
                or preview.get('all_gameplay_bodies_reviewed') is not False
                or xcode != args.preview_report.resolve().parent / 'OfflinePreviewXcode'):
            parser.error('Preview must match the real successful export and actual State/Play Mode checks')
        info = plistlib.loads((xcode / 'Info.plist').read_bytes())
        if preview.get('version') == '0.2-battle-preview':
            if (preview.get('contentChecks', 0) < 198 or preview.get('heroBattleFixtures') != 86
                    or preview.get('effectKinds') != 6 or preview.get('playModeChecks', 0) < 16
                    or info.get('CFBundleShortVersionString') != '0.2'):
                parser.error('Battle preview must pass combat, content and actual Play Mode battle checks')
        if preview.get('version') == '0.3-buffs-items-preview':
            if (preview.get('advancedBattleChecks', 0) < 31 or preview.get('inventoryChecks', 0) < 16
                    or preview.get('items') != 889 or preview.get('contentChecks', 0) < 198
                    or preview.get('heroBattleFixtures') != 86 or preview.get('effectKinds') != 6
                    or preview.get('playModeChecks', 0) < 16 or info.get('CFBundleShortVersionString') != '0.3'):
                raise ValueError('0.3 preview lacks validated buff, clone, ultimate, inventory and Play Mode checks')
        wanted = {'UIInterfaceOrientationLandscapeLeft', 'UIInterfaceOrientationLandscapeRight'}
        for key in ('UISupportedInterfaceOrientations', 'UISupportedInterfaceOrientations~ipad'):
            if key in info and set(info[key]) != wanted:
                parser.error('Preview must declare both landscape orientations only')
        if not info.get('UISupportedInterfaceOrientations'):
            parser.error('Preview has no device orientation declaration')
        kind = 'offline-preview'
        ready = True
    elif args.capability_report:
        probe = json.loads(args.capability_report.read_text(encoding='utf-8'))
        if (probe.get('buildResult') != 'Succeeded' or probe.get('editor_exit') != 0 or probe.get('game_build') is not False
                or xcode != args.capability_report.resolve().parent / 'XcodeCapabilityOnly'):
            parser.error('Capability export does not match a successful isolated probe')
        kind = 'capability-only'
        ready = False
    else:
        check = subprocess.run(['python', str(ROOT / 'tools/preflight_ios.py')], cwd=ROOT, check=False)
        if check.returncode:
            parser.error('Game source restoration is incomplete; no game build input will be published')
        review = json.loads((ROOT / 'reports/source-review.json').read_text())
        ready = review.get('all_gameplay_bodies_reviewed') is True
        if not ready:
            parser.error('Gameplay bodies are not reviewed')
        kind = 'restored-game'
    manifest = {'kind': kind, 'unity_version': '6000.6.7f1', 'ready_for_ios_build': ready,
                'all_gameplay_bodies_reviewed': kind == 'restored-game',
                'preview_validation': preview,
                'source_commit': subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip(),
                'license_transfer_to_mac': False}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(args.output, 'x', compression=zipfile.ZIP_DEFLATED, compresslevel=3) as zipped:
        zipped.writestr('export-manifest.json', json.dumps(manifest, indent=2))
        for item in sorted(xcode.rglob('*')):
            if item.is_symlink():
                raise ValueError('Export symlinks require a tar transport preserving their targets')
            if item.is_file():
                zipped.write(item, 'Xcode/' + item.relative_to(xcode).as_posix())
    with args.output.open('rb') as stream:
        digest = hashlib.file_digest(stream, 'sha256').hexdigest()
    auth = subprocess.run(['git', 'credential', 'fill'], cwd=ROOT, input='protocol=https\nhost=github.com\nusername=biguci\n\n',
                          capture_output=True, text=True, check=True)
    credential = dict(line.split('=', 1) for line in auth.stdout.splitlines() if '=' in line)
    headers = {'Authorization': 'Bearer ' + credential['password'], 'User-Agent': 'DragonBall-Xcode-Export',
               'Accept': 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28'}
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%d-%H%M%S')
    body = {'tag_name': 'codex-xcode-' + kind + '-' + stamp, 'target_commitish': manifest['source_commit'], 'draft': True,
            'name': kind + ' Xcode build input ' + stamp,
            'body': 'Automated Xcode build input. Export kind: ' + kind + '. This draft does not claim a completed DragonBall game. SHA-256: ' + digest}
    request = urllib.request.Request(API + '/releases', data=json.dumps(body).encode(), headers={**headers, 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=60) as response:
        release = json.load(response)
    upload_url = release['upload_url'].split('{')[0] + '?name=' + urllib.parse.quote(args.output.name, safe='')
    print(json.dumps({'phase': 'upload', 'kind': kind, 'bytes': args.output.stat().st_size}), flush=True)
    with args.output.open('rb') as stream:
        request = urllib.request.Request(upload_url, data=stream, headers={**headers, 'Content-Type': 'application/zip',
                                         'Content-Length': str(args.output.stat().st_size)})
        with urllib.request.urlopen(request, timeout=300) as response:
            asset = json.load(response)
    if asset.get('digest') and asset['digest'] != 'sha256:' + digest:
        raise ValueError('Uploaded asset digest differs')
    result = {**manifest, 'asset_id': asset['id'], 'release_id': release['id'], 'sha256': digest,
              'bytes': args.output.stat().st_size, 'draft_release': True}
    args.output.with_suffix('.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    request = urllib.request.Request(API + '/actions/workflows/build-xcode-export.yml/dispatches',
        data=json.dumps({'ref': 'main', 'inputs': {'export_asset_id': str(asset['id']), 'export_sha256': digest}}).encode(),
        headers={**headers, 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=60) as response:
        result['dispatch_status'] = response.status
    print(json.dumps(result, indent=2))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
