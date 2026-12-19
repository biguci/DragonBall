# Python 3.11+, check_unity_activation.py, macOS Unity runner; real activation and empty-project probe.
import json
import os
from pathlib import Path
import subprocess


def main():
    root = Path(os.environ['RUNNER_TEMP']) / 'unity-license-probe'
    root.mkdir(mode=0o700, exist_ok=True)
    license_path = root / 'license.ulf'
    result = {'license_import_exit': None, 'project_probe_exit': None, 'project_created': False,
              'game_project_compiled': False}
    editor = os.environ['UNITY_EDITOR']
    try:
        with open(license_path, 'w', encoding='utf-8', opener=lambda p, flags: os.open(p, flags, 0o600)) as stream:
            stream.write(os.environ['UNITY_LICENSE'])
        activation = subprocess.run([editor, '-batchmode', '-nographics', '-quit', '-manualLicenseFile',
                                     str(license_path), '-logFile', str(root / 'activation-private.log')],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300)
        result['license_import_exit'] = activation.returncode
        if activation.returncode == 0:
            project = root / 'EmptyActivationProbe'
            probe = subprocess.run([editor, '-batchmode', '-nographics', '-quit', '-createProject', str(project),
                                    '-logFile', str(root / 'probe-private.log')],
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600)
            result['project_probe_exit'] = probe.returncode
            result['project_created'] = (project / 'ProjectSettings/ProjectVersion.txt').is_file()
        # Keep only fixed error categories; activation logs can contain account identifiers.
        log = root / 'activation-private.log'
        if log.is_file():
            text = log.read_text(encoding='utf-8', errors='replace').lower()
            result['diagnostic_flags'] = {name: needle in text for name, needle in {
                'license_invalid': 'invalid license', 'license_activation_failed': 'activation failed',
                'machine_mismatch': 'machine binding', 'license_missing': 'no valid unity editor license',
                'manual_activation_unsupported': 'not supported'}.items()}
    except subprocess.TimeoutExpired:
        result['timeout'] = True
    finally:
        license_path.unlink(missing_ok=True)
        output = Path('reports/unity-activation-ci.json')
        output.parent.mkdir(exist_ok=True)
        output.write_text(json.dumps(result, indent=2), encoding='utf-8')
        print(json.dumps(result))
    return 0 if result['project_probe_exit'] == 0 and result['project_created'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
