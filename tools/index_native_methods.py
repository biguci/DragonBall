# Python 3.11+, index_native_methods.py, Windows/macOS; Cpp2IL attribute-injected method address index.
import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools/python"))


def main():
    parser = argparse.ArgumentParser(description="Index actual AddressAttribute values emitted by Cpp2IL")
    parser.add_argument("--dll", type=Path, default=ROOT / ".local/addressed-dlls/Assembly-CSharp.dll")
    args = parser.parse_args()
    import dnfile
    pe = dnfile.dnPE(str(args.dll))
    parents = {id(n.NestedClass.row): n.EnclosingClass.row for n in pe.net.mdtables.NestedClass}

    def qualified(t):
        parent = parents.get(id(t))
        return qualified(parent) + "+" + str(t.TypeName) if parent else str(t.TypeName)

    attrs = {}
    for attr in pe.net.mdtables.CustomAttribute:
        # AddressAttribute encodes three named string fields; lengths are checked below.
        fields = {}
        blob = attr.Value.value
        for field in (b"RVA", b"Offset", b"Length"):
            match = re.search(rb"[\x53\x54]\x0e" + bytes([len(field)]) + field + rb"(.)((?:0x)[0-9A-Fa-f]+)", blob)
            if match and match[1][0] == len(match[2]):
                fields[field.decode()] = int(match[2], 16)
        if fields:
            attrs[id(attr.Parent.row)] = fields
    rows = []
    for t in pe.net.mdtables.TypeDef:
        for method in t.MethodList:
            values = attrs.get(id(method.row))
            if values:
                rows.append({"owner": qualified(t), "method": str(method.row.Name), **values})
    output = ROOT / "reports/native-methods.json"
    output.write_text(json.dumps(rows, indent=2), encoding="utf-8")
    print(f"Indexed {len(rows)} native methods from emitted AddressAttribute records")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
