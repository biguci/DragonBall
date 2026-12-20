# Python 3.11+, check_recovered_state_cache.py, Windows/.NET Framework; compile the actual recovered cache getter in isolated fixtures.
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def member(source, signature):
    start = source.index(signature)
    end = source.index('{', start) + 1
    balance = 1
    while balance:
        balance += (source[end] == '{') - (source[end] == '}')
        end += 1
    result = source[start:end]
    if any(marker in result for marker in ('NoteDecompilerIssue', 'Cpp2ILHelpers', '//IL_')):
        raise ValueError('Getter still has unresolved analysis output: ' + signature)
    return result


def main():
    parser = argparse.ArgumentParser(description='Check the actual OriginalState.Current cache control flow; fixture Load is not restored gameplay')
    parser.add_argument('--source', type=Path, required=True)
    args = parser.parse_args()
    source = args.source.read_text(encoding='utf-8-sig')
    key = member(source, 'private static string Key')
    current = member(source, 'public static OriginalState Current')
    directory = ROOT / '.local/state-cache-check'
    directory.mkdir(exist_ok=True)
    fixture = '''// C#, isolated getter test doubles only; never copied into Unity Assets.
using System;
public static class TTRTSession { public static string SaveKey; }
public static class OriginalBuildProfile14 {
    public sealed class Settings { public bool testAccount; }
    public static Settings Current = new Settings();
}
public sealed class OriginalState {
    private static OriginalState cur;
    private static string curKey;
    public static int Loads;
    public static bool FailLoad;
    public static OriginalState Cached { get { return cur; } }
    private static OriginalState Load() {
        Loads++;
        if (FailLoad) throw new InvalidOperationException("fixture load failed");
        return new OriginalState();
    }
''' + key + '\n' + current + '''
}
public static class CacheChecks {
    private static int count;
    private static void Check(bool value) { if (!value) throw new Exception("Cache check " + count); count++; }
    public static void Main() {
        TTRTSession.SaveKey = "account-A";
        var first = OriginalState.Current;
        Check(first != null && OriginalState.Loads == 1);
        Check(Object.ReferenceEquals(first, OriginalState.Current) && OriginalState.Loads == 1);
        TTRTSession.SaveKey = new string("account-A".ToCharArray());
        Check(Object.ReferenceEquals(first, OriginalState.Current) && OriginalState.Loads == 1);
        TTRTSession.SaveKey = "account-B";
        var second = OriginalState.Current;
        Check(!Object.ReferenceEquals(first, second) && OriginalState.Loads == 2);
        TTRTSession.SaveKey = "";
        OriginalBuildProfile14.Current.testAccount = true;
        var offline = OriginalState.Current;
        Check(!Object.ReferenceEquals(second, offline) && OriginalState.Loads == 3);
        TTRTSession.SaveKey = null;
        Check(Object.ReferenceEquals(offline, OriginalState.Current) && OriginalState.Loads == 3);
        OriginalBuildProfile14.Current.testAccount = false;
        var release = OriginalState.Current;
        Check(!Object.ReferenceEquals(offline, release) && OriginalState.Loads == 4);
        TTRTSession.SaveKey = "account-C";
        OriginalState.FailLoad = true;
        bool raised = false;
        try { var failed = OriginalState.Current; } catch (InvalidOperationException) { raised = true; }
        Check(raised && Object.ReferenceEquals(release, OriginalState.Cached) && OriginalState.Loads == 5);
        OriginalState.FailLoad = false;
        var retried = OriginalState.Current;
        Check(!Object.ReferenceEquals(release, retried) && OriginalState.Loads == 6);
        Console.WriteLine(count + " actual OriginalState.Current getter checks passed; Load is an isolated test double");
    }
}
'''
    fixture_path = directory / 'StateCacheChecks.cs'
    fixture_path.write_text(fixture, encoding='utf-8-sig')
    compiler = Path(os.environ['WINDIR']) / 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    executable = directory / 'StateCacheChecks.exe'
    build = subprocess.run([str(compiler), '/nologo', '/target:exe', '/out:' + str(executable), str(fixture_path)])
    if build.returncode:
        return build.returncode
    check = subprocess.run([str(executable)])
    if check.returncode:
        return check.returncode
    output = ROOT / 'reports/native-recovery/reviewed/OriginalState.Current.cs.txt'
    output.parent.mkdir(exist_ok=True)
    output.write_text('// Reviewed cache getter only; OriginalState remains incomplete.\n' + current + '\n', encoding='utf-8')
    report = {'type': 'OriginalState', 'member': 'Current', 'native_rva': '0xE6C838',
              'getter_sha256': hashlib.sha256(current.encode()).hexdigest(),
              'compiler_exit': build.returncode, 'checks_exit': check.returncode, 'checks_count': 9,
              'load_body_is_test_double': True, 'game_type_restored': False, 'unity_or_ios_execution': False,
              'evidence': output.relative_to(ROOT).as_posix()}
    (ROOT / 'reports/state-cache-check.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
