# Python 3.11+, fetch_xcode_export.py, GitHub Actions/macOS; fetch an authorized export without transferring a Unity license.
import argparse
import hashlib
import json
import plistlib
import os
from pathlib import Path
import re
import urllib.parse
import urllib.request
import zipfile


class SafeRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        redirected = super().redirect_request(req, fp, code, msg, headers, newurl)
        if redirected is not None and urllib.parse.urlparse(req.full_url).netloc != urllib.parse.urlparse(newurl).netloc:
            redirected.remove_header('Authorization')
        return redirected


def main():
    parser = argparse.ArgumentParser(description='Download and validate an Xcode export asset from this repository')
    parser.add_argument('--asset-id', type=int, required=True)
    parser.add_argument('--sha256', required=True)
    parser.add_argument('--output', type=Path, default=Path('build/export'))
    args = parser.parse_args()
    if args.asset_id <= 0 or not re.fullmatch('[a-f0-9]{64}', args.sha256):
        parser.error('Expected a positive asset ID and lowercase SHA-256')
    target = args.output.resolve()
    if target.exists():
        parser.error('Output directory must not exist')
    target.mkdir(parents=True)
    archive = target.parent / 'xcode-export.zip'
    if archive.exists():
        raise FileExistsError(archive)
    request = urllib.request.Request(f'https://api.github.com/repos/biguci/DragonBall/releases/assets/{args.asset_id}',
        headers={'Authorization': 'Bearer ' + os.environ['GH_TOKEN'], 'Accept': 'application/octet-stream',
                 'User-Agent': 'DragonBall-Xcode-Build', 'X-GitHub-Api-Version': '2022-11-28'})
    digest = hashlib.sha256()
    opener = urllib.request.build_opener(SafeRedirect())
    with opener.open(request, timeout=120) as response, archive.open('xb') as stream:
        while chunk := response.read(1024 * 1024):
            digest.update(chunk)
            stream.write(chunk)
    if digest.hexdigest() != args.sha256:
        raise ValueError('Export download SHA-256 mismatch')
    with zipfile.ZipFile(archive) as zipped:
        for entry in zipped.infolist():
            if not (target / entry.filename).resolve().is_relative_to(target):
                raise ValueError('Export archive contains an unsafe path')
            if entry.external_attr >> 16 & 0o170000 == 0o120000:
                raise ValueError('Export archive contains an unsupported symlink')
        zipped.extractall(target)
    manifest = json.loads((target / 'export-manifest.json').read_text(encoding='utf-8'))
    kind = manifest.get('kind')
    if kind not in ('capability-only', 'offline-preview', 'restored-game') or manifest.get('unity_version') != '6000.6.7f1':
        raise ValueError('Unexpected export manifest kind or Unity version')
    if kind == 'restored-game':
        if not manifest.get('ready_for_ios_build') or not manifest.get('all_gameplay_bodies_reviewed'):
            raise ValueError('Game export does not establish completed restoration')
    if kind == 'offline-preview':
        preview = manifest.get('preview_validation') or {}
        if (not manifest.get('ready_for_ios_build') or manifest.get('all_gameplay_bodies_reviewed') is not False
                or preview.get('kind') != kind or preview.get('buildResult') != 'Succeeded' or preview.get('error')
                or preview.get('unity_version') != '6000.6.7f1' or preview.get('orientation') != 'landscape-left-and-right'
                or preview.get('errors') != 0 or preview.get('integrationChecks', 0) < 137
                or preview.get('playModeChecks', 0) < 10 or preview.get('heroes') != 86 or preview.get('stages') != 4069
                or not preview.get('incomplete') or 'local-save-load' not in preview.get('features', [])):
            raise ValueError('Preview validation is absent or inconsistent')
    if not (target / 'Xcode/Unity-iPhone.xcodeproj/project.pbxproj').is_file():
        raise ValueError('Unity Xcode project is absent')
    if kind == 'offline-preview':
        info = plistlib.loads((target / 'Xcode/Info.plist').read_bytes())
        wanted = {'UIInterfaceOrientationLandscapeLeft', 'UIInterfaceOrientationLandscapeRight'}
        if set(info.get('UISupportedInterfaceOrientations', [])) != wanted:
            raise ValueError('Preview iPhone orientation is not landscape only')
        if 'UISupportedInterfaceOrientations~ipad' in info and set(info['UISupportedInterfaceOrientations~ipad']) != wanted:
            raise ValueError('Preview iPad orientation is not landscape only')
        if preview.get('version') == '0.2-battle-preview':
            if (preview.get('contentChecks', 0) < 198 or preview.get('heroBattleFixtures') != 86
                    or preview.get('effectKinds') != 6 or preview.get('playModeChecks', 0) < 16
                    or info.get('CFBundleShortVersionString') != '0.2'):
                raise ValueError('Battle preview lacks real combat/content/Play Mode verification')
        if preview.get('version') == '0.3-buffs-items-preview':
            if (preview.get('advancedBattleChecks', 0) < 31 or preview.get('inventoryChecks', 0) < 16
                    or preview.get('items') != 889 or preview.get('contentChecks', 0) < 198
                    or preview.get('heroBattleFixtures') != 86 or preview.get('effectKinds') != 6
                    or preview.get('playModeChecks', 0) < 16 or info.get('CFBundleShortVersionString') != '0.3'):
                raise ValueError('0.3 preview lacks validated buff, clone, ultimate, inventory and Play Mode checks')
    prefix = {'restored-game': 'DragonBall-offline', 'offline-preview': 'DragonBall-Offline-Preview', 'capability-only': 'CapabilityOnly-NOT-DragonBall'}[kind]
    if kind == 'offline-preview':
        version = info.get('CFBundleShortVersionString', '')
        if not re.fullmatch(r'\d+\.\d+', version):
            raise ValueError('Invalid preview bundle version')
        prefix += '-' + version + '-landscape'
    with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as output:
        output.write(f'prefix={prefix}\nkind={kind}\n')
    print(json.dumps({'kind': kind, 'sha256': digest.hexdigest(), 'unity_license_required_on_mac': False}))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
