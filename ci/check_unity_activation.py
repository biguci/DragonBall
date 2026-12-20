# Python 3.11+, check_unity_activation.py, macOS Unity runner; real activation and empty-project probe.
import json
import os
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
import urllib.request
import urllib.error


def redact_diagnostic(text, license_text):
    values = {license_text}
    try:
        for element in ET.fromstring(license_text).iter():
            values.update(str(value).strip() for value in element.attrib.values())
            if element.text:
                values.add(element.text.strip())
    except ET.ParseError:
        pass
    for value in sorted((v for v in values if len(v) >= 3), key=len, reverse=True):
        text = text.replace(value, '[license-field]')
    text = re.sub(r'[\w.+-]+@[\w.-]+', '[email]', text)
    text = re.sub(r'\b[0-9a-fA-F]{8}-[0-9a-fA-F-]{27,}\b', '[identifier]', text)
    text = re.sub(r'[A-Za-z0-9+/=_-]{24,}', '[long-token]', text)
    lines = [line for line in text.splitlines() if re.search(r'error|fail|exception|not supported|exit', line, re.I)]
    if not lines:
        lines = text.splitlines()[-8:]
    return [line[:240] for line in lines[-16:]]


def main():
    root = Path(os.environ['RUNNER_TEMP']) / 'unity-license-probe'
    root.mkdir(mode=0o700, exist_ok=True)
    license_path = root / 'license.ulf'
    result = {'license_import_exit': None, 'project_probe_exit': None, 'project_created': False,
              'game_project_compiled': False}
    editor = os.environ['UNITY_EDITOR']
    result['activation_method'] = os.environ.get('UNITY_LICENSE_IMPORT_METHOD', 'editor')
    result['clock_checks'] = []
    if os.environ.get('UNITY_CHECK_CLOCK') == '1':
        for url in ('https://license.unity3d.com/', 'https://api.github.com/'):
            before = datetime.now(timezone.utc)
            try:
                try:
                    response = urllib.request.urlopen(urllib.request.Request(url, method='HEAD', headers={'Cache-Control': 'no-cache'}), timeout=20)
                except urllib.error.HTTPError as error:
                    response = error
                with response:
                    server_date = response.headers.get('Date')
                after = datetime.now(timezone.utc)
                delta = (parsedate_to_datetime(server_date) - before).total_seconds()
                result['clock_checks'].append({'source': url, 'local_utc': before.isoformat(), 'server_date': server_date,
                                               'server_minus_local_seconds': delta, 'round_trip_seconds': (after - before).total_seconds()})
            except Exception as error:
                result['clock_checks'].append({'source': url, 'error_type': type(error).__name__})
    try:
        with open(license_path, 'w', encoding='utf-8', opener=lambda p, flags: os.open(p, flags, 0o600)) as stream:
            stream.write(os.environ['UNITY_LICENSE'])
        if result['activation_method'] == 'cli':
            activation = subprocess.run([os.environ['UNITY_CLI'], 'license', 'activate', '--file', str(license_path),
                                         '--non-interactive', '--json'], stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                        text=True, timeout=300)
            (root / 'activation-private.log').write_text((activation.stdout or '') + '\n' + (activation.stderr or ''), encoding='utf-8')
        else:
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
            raw_text = log.read_text(encoding='utf-8', errors='replace')
            result['redacted_activation_diagnostic'] = redact_diagnostic(raw_text, os.environ['UNITY_LICENSE'])
            text = raw_text.lower()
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
