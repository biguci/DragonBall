# Python 3.11+, verify_preview_ipa.py, Windows/macOS; inspect real iPhone bundle, architecture, orientation and exported metadata identity.
import argparse
import hashlib
import json
from pathlib import Path
import plistlib
import struct
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def arm64_macho(data):
    if data[:4] != b'\xcf\xfa\xed\xfe':
        raise ValueError('Expected a little-endian 64-bit Mach-O')
    _, cpu, subtype, file_type = struct.unpack_from('<4I', data)
    if cpu != 0x0100000C:
        raise ValueError(f'Expected ARM64 CPU, got {cpu:#x}')
    return {'cpu': 'ARM64', 'cpu_subtype': subtype, 'macho_file_type': file_type}


def main():
    parser = argparse.ArgumentParser(description='Verify a physical-iPhone offline preview IPA against the actual Windows Unity export')
    parser.add_argument('ipa', type=Path)
    parser.add_argument('--export-metadata', type=Path, required=True)
    parser.add_argument('--source-manifest', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    manifest = json.loads(args.source_manifest.read_text(encoding='utf-8'))
    preview = manifest.get('preview_validation') or {}
    if manifest.get('kind') != 'offline-preview' or preview.get('orientation') != 'landscape-left-and-right':
        raise ValueError('Manifest is not the validated landscape preview')
    with args.ipa.open('rb') as stream:
        digest = hashlib.file_digest(stream, 'sha256').hexdigest()
    with zipfile.ZipFile(args.ipa) as archive:
        corrupt = archive.testzip()
        if corrupt:
            raise ValueError('Corrupt IPA entry: ' + corrupt)
        names = archive.namelist()
        plists = [n for n in names if n.startswith('Payload/') and n.endswith('.app/Info.plist') and n.count('/') == 2]
        if len(plists) != 1:
            raise ValueError('Expected exactly one app bundle Info.plist')
        info = plistlib.loads(archive.read(plists[0]))
        app = plists[0].removesuffix('Info.plist')
        if info.get('CFBundleIdentifier') != 'com.biguci.dragonball.preview':
            raise ValueError('Wrong application bundle ID')
        if preview.get('version') == '0.2-battle-preview' and info.get('CFBundleShortVersionString') != '0.2':
            raise ValueError('Battle preview is not the current 0.2 application')
        if preview.get('version') == '0.3-buffs-items-preview' and (info.get('CFBundleShortVersionString') != '0.3' or info.get('CFBundleVersion') != '3'):
            raise ValueError('Buff/item preview is not the current 0.3 build3 application')
        if 'iPhoneOS' not in info.get('CFBundleSupportedPlatforms', []):
            raise ValueError('This is not a physical iPhone build')
        expected = {'UIInterfaceOrientationLandscapeLeft', 'UIInterfaceOrientationLandscapeRight'}
        for key in ('UISupportedInterfaceOrientations', 'UISupportedInterfaceOrientations~ipad'):
            if key in info and set(info[key]) != expected:
                raise ValueError('Non-landscape orientation in ' + key)
        if set(info.get('UISupportedInterfaceOrientations', [])) != expected:
            raise ValueError('Missing iPhone landscape orientations')
        executable = info['CFBundleExecutable']
        if Path(executable).name != executable:
            raise ValueError('Invalid app executable path')
        native = arm64_macho(archive.read(app + executable)[:32])
        framework = arm64_macho(archive.read(app + 'Frameworks/UnityFramework.framework/UnityFramework')[:32])
        metadata = [n for n in names if n.startswith(app) and n.endswith('/Managed/Metadata/global-metadata.dat')]
        if len(metadata) != 1:
            raise ValueError('Expected a single bundled IL2CPP metadata file')
        metadata_hash = hashlib.sha256(archive.read(metadata[0])).hexdigest()
        if metadata_hash != hashlib.sha256(args.export_metadata.read_bytes()).hexdigest():
            raise ValueError('Bundled metadata differs from the current landscape Unity export')
        result = {'success': True, 'kind': 'offline-preview', 'file': args.ipa.name, 'bytes': args.ipa.stat().st_size,
                  'sha256': digest, 'bundle_id': info['CFBundleIdentifier'], 'version': info.get('CFBundleShortVersionString'),
                  'build': info.get('CFBundleVersion'), 'minimum_ios': info.get('MinimumOSVersion'),
                  'orientations': info['UISupportedInterfaceOrientations'], 'app_executable': native, 'unity_framework': framework,
                  'metadata_matches_current_unity_export': True, 'metadata_sha256': metadata_hash,
                  'embedded_provisioning_profile': app + 'embedded.mobileprovision' in names,
                  'source_commit': manifest['source_commit'], 'input_asset_id': manifest['asset_id'],
                  'input_sha256': manifest['sha256'], 'integration_checks': preview['integrationChecks'],
                  'play_mode_checks': preview['playModeChecks'], 'advanced_battle_checks': preview.get('advancedBattleChecks'),
                  'inventory_checks': preview.get('inventoryChecks'), 'items': preview.get('items'), 'incomplete': preview['incomplete'],
                  'device_gameplay_observed': False, 'signing': 'unsigned; sign before installing on an iPhone'}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(result, indent=2))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
