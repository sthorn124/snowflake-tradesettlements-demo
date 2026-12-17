#!/usr/bin/env python3
"""prompts/021 checks on saved testInterface renders.

  p21_marks.py count <render.json> [...]      logos in each render, by platform
  p21_marks.py diff <before.json> <after.json> what changed, as ordered leaves

A logo is counted by its caption, "Live from Snowflake" or "Live from
Databricks", which SO_snowflakeMark and SO_databricksMark put on the document
image (and on nothing else), as prompts/012 counted them. A mark rendered as
its fallback icon (SO_MARK_USE_LOGO false) has no caption and is counted by its
icon name instead: "snowflake-o" or "cubes" with altText naming the platform.

`diff` flattens each render into an ordered list of "key=value" leaves (no
list indices, so a component taken out does not shift every leaf after it),
leaves out _cId and saveInto, which change on every render, and prints only
the runs that differ, with the path of the first leaf of each run.

The input is a testInterface response as JSON ({"result": ..., "diagnostics":
...}), or the client's saved tool-result file, which may wrap that JSON in a
list of text blocks.
"""
import difflib
import json
import re
import sys

SKIP = {"_cId", "saveInto"}


def load(path):
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if isinstance(data, list) and data and isinstance(data[0], dict) and "text" in data[0]:
        data = json.loads("".join(b.get("text", "") for b in data))
    if isinstance(data, dict) and "text" in data and "result" not in data:
        data = json.loads(data["text"])
    return data


def walk(o, path=""):
    if isinstance(o, dict):
        for k, v in o.items():
            if k in SKIP:
                continue
            yield from walk(v, path + "/" + k)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from walk(v, path + "[%d]" % i)
    else:
        yield path, o


def marks(data):
    snow = db = 0
    places = []
    for path, v in walk(data):
        key = path.rsplit("/", 1)[-1]
        if key == "caption" and v == "Live from Snowflake":
            snow += 1
            places.append(("Snowflake", path))
        elif key == "caption" and v == "Live from Databricks":
            db += 1
            places.append(("Databricks", path))
    return snow, db, places


def context_text(data, path):
    """The nearest text leaves after a mark, to say where it sits."""
    leaves = list(walk(data))
    idx = next(i for i, (p, _) in enumerate(leaves) if p == path)
    texts = []
    for p, v in leaves[idx + 1: idx + 40]:
        if re.search(r"/(text|label)(\[\d+\])?$", p) and isinstance(v, str) and v.strip():
            texts.append(v.strip())
        if len(texts) == 2:
            break
    return " | ".join(texts)[:90]


def flat(data):
    out = []
    for path, v in walk(data):
        key = "/".join(re.sub(r"\[\d+\]", "", path).split("/")[-2:])
        out.append((path, "%s=%s" % (key, v)))
    return out


def main():
    cmd = sys.argv[1]
    if cmd == "count":
        for p in sys.argv[2:]:
            d = load(p)
            err = (d.get("diagnostics") or {}).get("error") if isinstance(d, dict) else None
            s, b, places = marks(d)
            print("%-60s Snowflake %d  Databricks %d  total %d  error=%s" % (p.rsplit("/", 1)[-1], s, b, s + b, err))
            for plat, path in places:
                print("    %-10s %s" % (plat, context_text(d, path)))
    elif cmd == "diff":
        a, b = flat(load(sys.argv[2])), flat(load(sys.argv[3]))
        sa, sb = [x[1] for x in a], [x[1] for x in b]
        sm = difflib.SequenceMatcher(a=sa, b=sb, autojunk=False)
        n = 0
        for tag, i1, i2, j1, j2 in sm.get_opcodes():
            if tag == "equal":
                continue
            n += 1
            where = a[i1][0] if i1 < len(a) else (b[j1][0] if j1 < len(b) else "")
            print("--- %s at %s" % (tag, where[:140]))
            for x in sa[i1:i2]:
                print("  - " + x[:220])
            for x in sb[j1:j2]:
                print("  + " + x[:220])
        print("leaves: %d before, %d after; %d runs differ" % (len(sa), len(sb), n))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
