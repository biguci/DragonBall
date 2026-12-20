# Python 3.11+, probe_ios_export.py, Windows/macOS Unity Editor; isolated iOS export capability probe, no game or IPA.
import argparse
import json
from pathlib import Path
import shutil
import subprocess


def main():
    parser = argparse.ArgumentParser(description='Test actual iOS Xcode export using the installed Unity Editor and its existing license')
    parser.add_argument('--editor', type=Path, required=True)
    parser.add_argument('--project', type=Path, required=True, help='New, empty directory outside the recovered game')
    parser.add_argument('--include-recovered-runtime', action='store_true', help='Also compile the actual restored runtime classes and MoonSharp in the isolated project')
    parser.add_argument('--include-recovered-shaders', action='store_true', help='Build all recovered UI shader keyword combinations for iOS/Metal')
    args = parser.parse_args()
    editor = args.editor.resolve(strict=True)
    project = args.project.resolve()
    if project.exists():
        parser.error('The capability project directory must not already exist')
    if shutil.disk_usage(project.parent).free < 3 * 1024**3:
        parser.error('Capability export requires at least 3 GiB of free workspace')
    (project / 'Assets/Editor').mkdir(parents=True)
    (project / 'Packages').mkdir()
    (project / 'ProjectSettings').mkdir()
    (project / 'Packages/manifest.json').write_text('{"dependencies": {}}\n', encoding='utf-8')
    (project / 'ProjectSettings/ProjectVersion.txt').write_text('m_EditorVersion: 6000.6.7f1\nm_EditorVersionWithRevision: 6000.6.7f1 (b22767f04f04)\n', encoding='utf-8')
    shutil.copyfile(Path(__file__).with_name('IosExportCapabilityProbe.cs'), project / 'Assets/Editor/IosExportCapabilityProbe.cs')
    if args.include_recovered_shaders:
        root = Path(__file__).resolve().parents[1] / 'RecoveredUnity/Assets/Resources/originalshaders'
        shutil.copytree(root, project / 'Assets/Resources/originalshaders')
    if args.include_recovered_runtime:
        root = Path(__file__).resolve().parents[1] / 'RecoveredUnity/Assets'
        shutil.copytree(root / 'Scripts/Assembly-CSharp', project / 'Assets/RecoveredRuntime')
        (project / 'Assets/Plugins').mkdir()
        shutil.copyfile(root / 'Plugins/MoonSharp.Interpreter.dll', project / 'Assets/Plugins/MoonSharp.Interpreter.dll')
    command = [str(editor), '-batchmode', '-nographics', '-quit', '-projectPath', str(project),
               '-buildTarget', 'iOS', '-executeMethod', 'IosExportCapabilityProbe.Run',
               '-logFile', str(project / 'editor.log')]
    run = subprocess.run(command, check=False)
    report_path = project / 'capability-result.json'
    result = json.loads(report_path.read_text(encoding='utf-8-sig')) if report_path.exists() else {
        'buildResult': 'NoResult', 'log': str(project / 'editor.log')}
    result.update(editor_exit=run.returncode, game_build=False, ipa_created=False,
                  recovered_runtime_included=args.include_recovered_runtime,
                  recovered_shaders_included=args.include_recovered_shaders)
    report_path.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(result, ensure_ascii=True))
    return 0 if run.returncode == 0 and result.get('buildResult') == 'Succeeded' and result.get('xcodeProjectExists') else 1


if __name__ == '__main__':
    raise SystemExit(main())
