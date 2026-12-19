# Python 3.11+, summarize_managed_recovery.py, Windows/macOS; diagnostic evidence only.
"""Preserve isolated ILSpy results outside Unity Assets, with explicit unresolved counts."""
import hashlib
import json
from pathlib import Path
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]


def main():
    native = json.loads((ROOT / 'reports/native-methods.json').read_text(encoding='utf-8'))
    results = []
    for short, name in [('state', 'OriginalState'), ('battle', 'OriginalBattle'), ('navigation', 'OriginalOnlyNavigation')]:
        source = ROOT / '.local' / ('patched-v3-' + name + '.cs')
        if not source.is_file():
            raise FileNotFoundError(source)
        text = source.read_text(encoding='utf-8-sig')
        target = ROOT / 'reports/native-recovery' / (name + '.diagnostic.cs.txt')
        shutil.copyfile(source, target)
        log = (ROOT / ('cpp2il-v3-' + short + '-recovery.log')).read_text(encoding='utf-8-sig')
        success = re.search(r'(\d+)% of methods successfully decompiled \((\d+) / (\d+)\)', log)
        results.append({'type': name, 'source_evidence': target.relative_to(ROOT).as_posix(),
                        'sha256': hashlib.sha256(target.read_bytes()).hexdigest(),
                        'native_direct_methods': sum(x['owner'] == name for x in native),
                        'cpp2il_reported_counts': list(map(int, success.groups())) if success else None,
                        'note_decompiler_issue_count': text.count('NoteDecompilerIssue'),
                        'system_canon_count': text.count('System.__Canon'),
                        'unresolved_native_calls': sorted(set(re.findall(r'Method not found @([0-9A-Fa-f]+)', text))),
                        'usable_gameplay_source': False,
                        'limitations': ['Direct type bodies only; nested constructors may be stubs in diagnostic v3.',
                                        'Generic sharing, interface dispatch and some native field accesses remain unresolved.',
                                        'Cpp2IL success counters do not establish valid C# or original behavior.']})
    (ROOT / 'reports/managed-recovery-progress.json').write_text(json.dumps(results, indent=2), encoding='utf-8')
    print(json.dumps([{k: r[k] for k in ('type', 'native_direct_methods', 'note_decompiler_issue_count')} for r in results], indent=2))


if __name__ == '__main__':
    main()
