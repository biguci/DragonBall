# Python 3.11+, set_unity_secret.py, Windows; upload an authorized local license to GitHub Secrets.
import argparse
import base64
import json
from pathlib import Path
import subprocess
import sys
import urllib.request

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / '.tools/python'))


def main():
    from nacl.public import PublicKey, SealedBox
    parser = argparse.ArgumentParser(description='Set UNITY_LICENSE without printing license or credentials')
    parser.add_argument('--license', type=Path, default=Path('C:/ProgramData/Unity/Unity_lic.ulf'))
    args = parser.parse_args()
    license_bytes = args.license.read_bytes()
    if not license_bytes.strip() or len(license_bytes) > 48000:
        parser.error('License file is empty or exceeds the supported secret size')
    auth = subprocess.run(['git', 'credential', 'fill'], input='protocol=https\nhost=github.com\nusername=biguci\n\n',
                          text=True, capture_output=True, check=True)
    credential = dict(line.split('=', 1) for line in auth.stdout.splitlines() if '=' in line)
    headers = {'Authorization': 'Bearer ' + credential['password'], 'User-Agent': 'DragonBall-Recovery',
               'Accept': 'application/vnd.github+json', 'Content-Type': 'application/json'}
    base = 'https://api.github.com/repos/biguci/DragonBall/actions/secrets'

    def request(url, method='GET', data=None):
        req = urllib.request.Request(url, data=json.dumps(data).encode() if data else None, headers=headers, method=method)
        with urllib.request.urlopen(req, timeout=45) as response:
            raw = response.read()
            return json.loads(raw) if raw else {'status': response.status}

    key = request(base + '/public-key')
    encrypted = SealedBox(PublicKey(base64.b64decode(key['key']))).encrypt(license_bytes)
    result = request(base + '/UNITY_LICENSE', 'PUT',
                     {'key_id': key['key_id'], 'encrypted_value': base64.b64encode(encrypted).decode()})
    metadata = request(base + '/UNITY_LICENSE')
    print(json.dumps({'status': result['status'], 'name': metadata['name'], 'updated_at': metadata['updated_at']}))


if __name__ == '__main__':
    main()
