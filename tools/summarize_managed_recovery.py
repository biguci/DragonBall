# Python 3.11+, summarize_managed_recovery.py, Windows/macOS; diagnostic evidence only.
"""Preserve isolated ILSpy results outside Unity Assets, with explicit unresolved counts."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--generation', choices=['v3', 'v5', 'v7', 'v9'], default='v3')
    args = parser.parse_args()
    generation = args.generation
    native = json.loads((ROOT / 'reports/native-methods.json').read_text(encoding='utf-8'))
    results = []
    for short, name in [('state', 'OriginalState'), ('battle', 'OriginalBattle'), ('navigation', 'OriginalOnlyNavigation')]:
        prefix = {'v7': 'ret2-', 'v9': 'address-'}.get(generation, 'patched-' + generation + '-')
        source = ROOT / '.local' / (prefix + name + '.cs')
        if not source.is_file():
            raise FileNotFoundError(source)
        text = source.read_text(encoding='utf-8-sig')
        target_dir = ROOT / 'reports/native-recovery'
        if generation != 'v3':
            target_dir /= generation
        target_dir.mkdir(exist_ok=True)
        target = target_dir / (name + '.diagnostic.cs.txt')
        shutil.copyfile(source, target)
        log_path = ROOT / '.local' / (prefix + short + '.log') if generation in ('v7', 'v9') else ROOT / ('cpp2il-' + generation + '-' + short + '-recovery.log')
        log = log_path.read_text(encoding='utf-8-sig')
        success = re.search(r'(\d+)% of methods successfully decompiled \((\d+) / (\d+)\)', log)
        results.append({'type': name, 'source_evidence': target.relative_to(ROOT).as_posix(),
                        'sha256': hashlib.sha256(target.read_bytes()).hexdigest(),
                        'native_direct_methods': sum(x['owner'] == name for x in native),
                        'cpp2il_reported_counts': list(map(int, success.groups())) if success else None,
                        'note_decompiler_issue_count': text.count('NoteDecompilerIssue'),
                        'system_canon_count': text.count('System.__Canon'),
                        'unresolved_native_calls': sorted(set(re.findall(r'Method not found @([0-9A-Fa-f]+)', text))),
                        'generation': generation,
                        'included_returning_blocks': re.findall(r'Included measured returning block (0x[0-9A-F]+) in (.+?) \((\d+) instructions\)', log),
                        'analysis_skips': re.findall(r'\[Warn\].*Skipping (.+)', log),
                        'ilspy_error_markers': re.findall(r'Error decompiling[^\r\n]*', text),
                        'usable_gameplay_source': False,
                        'limitations': ['v3 filters nested bodies; v5 includes nested bodies and verified returning native blocks.',
                                        'Generic sharing, interface dispatch and some native field accesses remain unresolved.',
                                        'Cpp2IL success counters do not establish valid C# or original behavior.']})
    manifest = 'managed-recovery-progress.json' if generation == 'v3' else 'managed-recovery-' + generation + '.json'
    (ROOT / 'reports' / manifest).write_text(json.dumps(results, indent=2), encoding='utf-8')
    print(json.dumps([{k: r[k] for k in ('type', 'native_direct_methods', 'note_decompiler_issue_count')} for r in results], indent=2))


if __name__ == '__main__':
    main()
