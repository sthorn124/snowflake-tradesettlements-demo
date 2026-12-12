#!/usr/bin/env python3
"""Move a reader's Snowflake references onto SO_dataRef (prompts/011).

  p12_moderefs.py <in.sail> <out.sail> <insert-after-marker> [<mode expression>]

Every literal reference to a Snowflake type that has a key in SO_dataRef (p12_dataref.keys())
is replaced by local!dr_<key with dots as underscores>. One declaration per key used,
  local!dr_<k>: rule!SO_dataRef(dataMode: local!dataMode, key: "<key>"),
is inserted on the line after the first line containing <insert-after-marker>, preceded by
  local!dataMode: <mode expression>,     (default rule!SO_dataMode(); pass - to leave it out)
A literal with no key (a trade-to-prediction crossing outside the case) is left in place and
listed, so the reader can be restructured by hand. Prints the keys used and anything left.
"""
import re, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from p12_dataref import keys

src, out, marker = sys.argv[1:4]
modeExpr = sys.argv[4] if len(sys.argv) > 4 else "rule!SO_dataMode()"
rev = {sf: k for k, _, sf, _ in keys()}
SF = ["8539c3b7-b402-4ba9-b5a0-e8c09a4980bd", "b1967741-7f64-4259-a3af-ef2c6ea2e3bf", "caca5336-9c5e-4fd9-9a75-1e5d72316dd3",
      "553867ce-5f08-44a8-a81c-ed5450f2897d", "c80aeca9-1f81-4f12-864e-1a9723566d33", "1507a3f2-0feb-4df3-80f8-7b1a28e192c7"]
pat = re.compile(r"'recordType!\{[0-9a-f-]+\}[^.']+(?:\.(?:relationships|fields)\.\{[0-9a-f-]+\}\w+)*'")
text = open(src).read()
used, left = [], []

def sub(m):
    s = m.group(0)
    if not any(u in s for u in SF):
        return s
    k = rev.get(s)
    if k is None:
        left.append(s)
        return s
    if k not in used:
        used.append(k)
    return "local!dr_" + k.replace(".", "_")

new = pat.sub(sub, text)
decl = ""
if modeExpr != "-":
    decl += f"  local!dataMode: {modeExpr},\n"
decl += "".join(f'  local!dr_{k.replace(".", "_")}: rule!SO_dataRef(dataMode: local!dataMode, key: "{k}"),\n' for k in used)
lines = new.split("\n")
for i, l in enumerate(lines):
    if marker in l:
        lines.insert(i + 1, decl.rstrip("\n"))
        break
else:
    sys.exit("marker not found")
open(out, "w").write("\n".join(lines))
print(f"{len(used)} keys used: {' '.join(used)}")
for s in sorted(set(left)):
    print("LEFT:", re.sub(r"\{[0-9a-f-]{36}\}", "", s))
