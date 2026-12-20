# Python 3.11+, check_recovered_state_key.py, Windows/.NET Framework; compile an actual decompiled getter in isolated fixtures.
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description='Check recovered OriginalState.Key independently of the unfinished game')
    parser.add_argument('--source', type=Path, required=True)
    args = parser.parse_args()
    source = args.source.read_text(encoding='utf-8-sig')
    start = source.index('private static string Key')
    opening = source.index('{', start)
    balance = 1
    end = opening + 1
    while balance:
        balance += (source[end] == '{') - (source[end] == '}')
        end += 1
    getter = source[start:end]
    if 'NoteDecompilerIssue' in getter or 'Cpp2ILHelpers' in getter:
        raise ValueError('The selected getter still contains unresolved native instructions')
    directory = ROOT / '.local/state-key-check'
    directory.mkdir(exist_ok=True)
    fixture = '''// C#, generated isolated fixture; this is not game source.
using System;
public static class TTRTSession { public static string SaveKey; }
public static class OriginalBuildProfile14 {
    public class Settings { public bool testAccount; }
    public static Settings Value;
    public static int Calls;
    public static Settings Current { get { Calls++; return Value; } }
}
public static class RecoveredKeyOnly {
''' + getter + '''
    public static string Read() { return Key; }
}
public static class StateKeyChecks {
    private static int count;
    private static void Check(bool value) { if (!value) throw new Exception("Key check " + count); count++; }
    public static void Main() {
        OriginalBuildProfile14.Value = new OriginalBuildProfile14.Settings { testAccount = true };
        TTRTSession.SaveKey = null;
        Check(RecoveredKeyOnly.Read() == "llnt_offline_state_v5");
        OriginalBuildProfile14.Value.testAccount = false;
        Check(RecoveredKeyOnly.Read() == "llnt_release_state_v16");
        TTRTSession.SaveKey = "";
        Check(RecoveredKeyOnly.Read() == "llnt_release_state_v16");
        TTRTSession.SaveKey = new string(new[] { 'u', 's', 'e', 'r' });
        OriginalBuildProfile14.Value = null;
        OriginalBuildProfile14.Calls = 0;
        Check(Object.ReferenceEquals(RecoveredKeyOnly.Read(), TTRTSession.SaveKey));
        Check(OriginalBuildProfile14.Calls == 0);
        TTRTSession.SaveKey = null;
        bool raised = false;
        try { RecoveredKeyOnly.Read(); } catch (NullReferenceException) { raised = true; }
        Check(raised);
        Console.WriteLine(count + " recovered OriginalState.Key checks passed; isolated fixtures, no Unity/iOS execution");
    }
}
'''
    fixture_path = directory / 'StateKeyChecks.cs'
    fixture_path.write_text(fixture, encoding='utf-8-sig')
    compiler = Path(os.environ['WINDIR']) / 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    executable = directory / 'StateKeyChecks.exe'
    build = subprocess.run([str(compiler), '/nologo', '/target:exe', '/out:' + str(executable), str(fixture_path)])
    if build.returncode:
        return build.returncode
    check = subprocess.run([str(executable)])
    if check.returncode:
        return check.returncode
    output = ROOT / 'reports/native-recovery/reviewed/OriginalState.Key.cs.txt'
    output.parent.mkdir(exist_ok=True)
    output.write_text('// Reviewed isolated getter only; OriginalState as a whole remains incomplete.\n' + getter + '\n', encoding='utf-8')
    report = {'type': 'OriginalState', 'member': 'Key', 'native_rva': '0xE7DABC',
              'getter_sha256': hashlib.sha256(getter.encode()).hexdigest(), 'compiler_exit': build.returncode,
              'checks_exit': check.returncode, 'checks_count': 6, 'game_type_restored': False,
              'unity_or_ios_execution': False, 'evidence': output.relative_to(ROOT).as_posix()}
    (ROOT / 'reports/state-key-check.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
