# Python 3.11+, inspect_sources.py, Windows/macOS; read-only APK/Lua inspection.
"""Compare original Lua globals with managed type names; compile Lua without running it."""
import argparse
from collections import Counter
import hashlib
import json
import logging
from pathlib import Path
import re
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--dll", type=Path, default=ROOT / ".local/metadata-dlls/Assembly-CSharp.dll")
    parser.add_argument("--output", type=Path, default=ROOT / "reports")
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.DEBUG if args.verbose else logging.INFO,
                        format="%(levelname)s %(message)s")
    import dnfile
    from lupa import LuaRuntime

    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    pe = dnfile.dnPE(str(args.dll))
    parents = {id(n.NestedClass.row): n.EnclosingClass.row for n in pe.net.mdtables.NestedClass}

    def qualified_name(entry):
        parent = parents.get(id(entry))
        if parent is not None:
            return qualified_name(parent) + "+" + str(entry.TypeName)
        namespace = str(entry.TypeNamespace)
        return (namespace + "." if namespace else "") + str(entry.TypeName)

    managed = {}
    for entry in pe.net.mdtables.TypeDef:
        name = qualified_name(entry)
        managed[name] = {
            "namespace": str(entry.TypeNamespace),
            "methods": [{"name": str(m.row.Name), "signature_hex": m.row.Signature.value.hex()}
                        for m in entry.MethodList],
            "fields": [str(f.row.Name) for f in entry.FieldList],
        }
    lua = LuaRuntime(encoding=None, unpack_returned_tuples=True)
    compile_only = lua.eval(b"function(source, name) return load(source, name) end")
    bindings = []
    callbacks = []
    syntax = []
    calls = Counter()
    lua_bytes = 0
    with zipfile.ZipFile(args.apk) as apk:
        for info in apk.infolist():
            if not info.filename.endswith(".lua"):
                continue
            raw = apk.read(info)
            lua_bytes += len(raw)
            source = raw.decode("utf-8-sig")
            compiled = compile_only(raw, ("@" + info.filename).encode())
            error = compiled[1].decode("utf-8", errors="replace") if isinstance(compiled, tuple) else None
            syntax.append({"path": info.filename, "bytes": len(raw),
                           "sha256": hashlib.sha256(raw).hexdigest(), "syntax_error": error})
            for match in re.finditer(r"function\s+([\w.:]+)\s*\(([^)]*)\)", source):
                if "_C2L" in match[1] or "_L2C" in match[1]:
                    callbacks.append({"function": match[1], "parameters": match[2],
                                      "path": info.filename, "line": source.count("\n", 0, match.start()) + 1})
            for match in re.finditer(r"\b(C\w+)\s*:\s*GetInstance\s*\(", source):
                prefix = source[:match.start()]
                wrappers = list(re.finditer(r"function\s+(\w+)\s*\(\s*\)", prefix))
                wrapper = wrappers[-1][1] if wrappers else None
                bindings.append({"lua_wrapper": wrapper, "requested_class": match[1],
                                 "managed_type_present": match[1] in managed,
                                 "path": info.filename, "line": prefix.count("\n") + 1})
            calls.update(re.findall(r"\b(\w+)\s*\(\s*\)\s*:\s*(\w+)\s*\(", source))
    call_rows = [{"receiver": r, "method": m, "occurrences": count}
                 for (r, m), count in calls.most_common()]
    errors = sum(x["syntax_error"] is not None for x in syntax)
    summary = {"lua_files": len(syntax), "lua_bytes": lua_bytes,
               "lua_compile_only": {"runtime": lua.lua_implementation.decode(), "errors": errors,
                                    "gameplay_executed": False},
               "managed_type_records": len(managed),
               "managed_method_records": sum(len(t["methods"]) for t in managed.values()),
               "singleton_bindings": len(bindings),
               "singleton_classes_found": sorted({b["requested_class"] for b in bindings if b["managed_type_present"]}),
               "singleton_classes_not_found": sorted({b["requested_class"] for b in bindings if not b["managed_type_present"]}),
               "limits": ["Regex call inventory is not a Lua parser or a complete call graph.",
                          "A missing managed class may still be exposed dynamically as a Lua Table.",
                          "Metadata records establish names and signatures, not function behavior.",
                          "Lua compilation does not verify native bindings or gameplay."]}
    for name, value in (("summary", summary), ("lua-bindings", bindings),
                        ("lua-callbacks", callbacks), ("lua-calls", call_rows),
                        ("lua-syntax", syntax), ("managed-api", managed)):
        (output / (name + ".json")).write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")
    logging.info("%d Lua files checked; %d syntax errors; %d managed types; %d singleton bindings",
                 len(syntax), errors, len(managed), len(bindings))
    return 2 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
