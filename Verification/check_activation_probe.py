# Python 3.11+, check_activation_probe.py, Windows/macOS; isolated private-file and cleanup regression.
import contextlib
import io
import json
import os
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ci import check_unity_activation as probe


def main():
    sensitive = '<License account="private-name"><Email>someone@example.com</Email><Serial>ABCD-1234-SECRET-5678</Serial></License>'
    redacted = '\n'.join(probe.redact_diagnostic('ERROR for someone@example.com private-name ABCD-1234-SECRET-5678', sensitive))
    assert 'someone@example.com' not in redacted and 'private-name' not in redacted and 'ABCD-1234-SECRET-5678' not in redacted
    original = Path.cwd()
    for method, import_exit in (('editor', 0), ('editor', 1), ('cli', 0), ('cli', 1)):
        with tempfile.TemporaryDirectory(prefix='dragonball-probe-test-') as directory:
            root = Path(directory)
            fixture = 'LOCAL_TEST_FIXTURE_NOT_A_LICENSE'

            def fake_editor(arguments, **kwargs):
                license_file = root / 'unity-license-probe/license.ulf'
                assert license_file.read_text(encoding='utf-8') == fixture
                is_cli = arguments[0] == 'mock-cli'
                assert kwargs['stdout'] == (probe.subprocess.PIPE if is_cli else probe.subprocess.DEVNULL)
                assert kwargs['stderr'] == (probe.subprocess.PIPE if is_cli else probe.subprocess.DEVNULL)
                if '-createProject' in arguments:
                    version = Path(arguments[arguments.index('-createProject') + 1]) / 'ProjectSettings/ProjectVersion.txt'
                    version.parent.mkdir(parents=True)
                    version.write_text('mock project', encoding='utf-8')
                return SimpleNamespace(returncode=import_exit, stdout='{"success": true}' if is_cli else '', stderr='')

            try:
                os.chdir(root)
                with patch.dict(os.environ, {'RUNNER_TEMP': str(root), 'UNITY_LICENSE': fixture, 'UNITY_EDITOR': 'mock-editor',
                                           'UNITY_CLI': 'mock-cli', 'UNITY_LICENSE_IMPORT_METHOD': method, 'UNITY_CHECK_CLOCK': '0'}), \
                        patch.object(probe.subprocess, 'run', fake_editor), contextlib.redirect_stdout(io.StringIO()) as output:
                    result = probe.main()
                assert result == (0 if import_exit == 0 else 2)
                assert fixture not in output.getvalue()
                assert not (root / 'unity-license-probe/license.ulf').exists()
                report = json.loads((root / 'reports/unity-activation-ci.json').read_text())
                assert report['license_import_exit'] == import_exit
                assert report['activation_method'] == method
            finally:
                os.chdir(original)
    print('Activation probe file creation, success/failure and cleanup checks passed with a mocked Editor; no real activation')


if __name__ == '__main__':
    main()
