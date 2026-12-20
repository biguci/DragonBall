# Python 3.11+, check_recovered_state_save.py, Windows/.NET Framework; verify an actual recovered Save body against explicit isolated collaborators.
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
from check_recovered_state_cache import member

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description='Check actual recovered OriginalState.Save ordering and real DateTime formatting; not Unity persistence or restored gameplay')
    parser.add_argument('--source', type=Path, required=True)
    args = parser.parse_args()
    body = member(args.source.read_text(encoding='utf-8-sig'), 'public void Save()')
    directory = ROOT / '.local/state-save-check'
    directory.mkdir(exist_ok=True)
    fixture = '''// C#, isolated Save tests only; collaborators below are explicit test doubles, not game source.
using System;
using System.Collections.Generic;
public static class Calls { public static List<string> Values = new List<string>(); }
public static class JsonUtility {
    public static string ToJson(object value) { Calls.Values.Add("json"); return "fixture-json"; }
}
public static class PlayerPrefs {
    public static string Key, Value;
    public static int Flushes;
    public static void SetString(string key, string value) { Calls.Values.Add("set"); Key = key; Value = value; }
    public static void Save() { Calls.Values.Add("flush"); Flushes++; }
}
public static class TTRTSession {
    public static string Saved;
    public static bool Fail;
    public static void OnSaved(string value) {
        Calls.Values.Add("saved"); Saved = value;
        if (Fail) throw new InvalidOperationException("fixture callback failed");
    }
}
public sealed class OriginalState {
    private static OriginalState cur;
    private static string Key { get { return "fixture-key"; } }
    public int spend113;
    public string spendDay113;
    public bool FailWatch;
    public static void Select(OriginalState state) { cur = state; }
    private void Watch12() {
        Calls.Values.Add("watch");
        if (FailWatch) throw new InvalidOperationException("fixture watch failed");
    }
    private int Day12(int key) {
        if (key != 32) throw new Exception("Wrong original counter key");
        Calls.Values.Add("day"); return 17;
    }
''' + body + '''
}
public static class SaveChecks {
    private static int count;
    private static void Check(bool value) { if (!value) throw new Exception("Save check " + count); count++; }
    public static void Main() {
        var state = new OriginalState();
        state.Save();
        Check(Calls.Values.Count == 0 && PlayerPrefs.Flushes == 0);
        OriginalState.Select(state);
        string before = DateTime.Now.ToString("yyyy-MM-dd");
        state.Save();
        string after = DateTime.Now.ToString("yyyy-MM-dd");
        Check(state.spend113 == 17 && (state.spendDay113 == before || state.spendDay113 == after));
        Check(String.Join(",", Calls.Values.ToArray()) == "watch,day,json,set,flush,saved");
        Check(PlayerPrefs.Key == "fixture-key" && PlayerPrefs.Value == "fixture-json" && TTRTSession.Saved == PlayerPrefs.Value);
        Calls.Values.Clear(); state.FailWatch = true;
        bool raised = false;
        try { state.Save(); } catch (InvalidOperationException) { raised = true; }
        Check(raised && PlayerPrefs.Flushes == 1 && String.Join(",", Calls.Values.ToArray()) == "watch");
        Calls.Values.Clear(); state.FailWatch = false; TTRTSession.Fail = true; raised = false;
        try { state.Save(); } catch (InvalidOperationException) { raised = true; }
        Check(raised && PlayerPrefs.Flushes == 2 && String.Join(",", Calls.Values.ToArray()) == "watch,day,json,set,flush,saved");
        Console.WriteLine(count + " actual OriginalState.Save body checks passed; collaborators are isolated fixtures");
    }
}
'''
    source = directory / 'StateSaveChecks.cs'
    source.write_text(fixture, encoding='utf-8-sig')
    compiler = Path(os.environ['WINDIR']) / 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    executable = directory / 'StateSaveChecks.exe'
    build = subprocess.run([str(compiler), '/nologo', '/target:exe', '/out:' + str(executable), str(source)])
    if build.returncode:
        return build.returncode
    check = subprocess.run([str(executable)])
    if check.returncode:
        return check.returncode
    output = ROOT / 'reports/native-recovery/reviewed/OriginalState.Save.cs.txt'
    output.write_text('// Reviewed Save body only; collaborators and full OriginalState remain incomplete.\n' + body + '\n', encoding='utf-8')
    report = {'type': 'OriginalState', 'member': 'Save', 'native_rva': '0xE7EC0C',
              'body_sha256': hashlib.sha256(body.encode()).hexdigest(), 'compiler_exit': build.returncode,
              'checks_exit': check.returncode, 'checks_count': 6, 'collaborators_are_test_doubles': True,
              'actual_system_datetime_used': True, 'game_type_restored': False, 'unity_or_ios_execution': False,
              'evidence': output.relative_to(ROOT).as_posix()}
    (ROOT / 'reports/state-save-check.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
