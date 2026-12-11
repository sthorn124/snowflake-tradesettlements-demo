"""Writes one validateExpression per Snowflake/Databricks record-type pair that
compares every mapped field of five named rows, cell by cell, with a negative
control (row 1 of one side against row 2 of the other), and reports the result
through the index-error read (appian-supplemental §3). Phase 12, prompts/009.

Usage: python3 p12_twin_compare.py <pair> '<key1,key2,...>'   (prints the expression)
       python3 p12_twin_compare.py <pair> pick:<i1,i2,...>    (keys = those positions of the twin's ascending key list)
"""
import json, sys, pathlib

MAP = json.loads((pathlib.Path(__file__).parent / "p12_fieldmap.json").read_text())

def ref(rt, fuuid, fname):
    return f"'recordType!{{{rt['uuid']}}}{rt['name']}.fields.{{{fuuid}}}{fname}'"

def expr(pair, keyspec):
    p = MAP[pair]
    sf, db = p["sf"], p["db"]
    sfF = ", ".join(ref(sf, f[1], f[0]) for f in p["fields"])
    dbF = ", ".join(ref(db, f[2], f[0]) for f in p["fields"])
    names = ", ".join(f'"{f[0]}"' for f in p["fields"])
    sfRT = f"'recordType!{{{sf['uuid']}}}{sf['name']}'"
    dbRT = f"'recordType!{{{db['uuid']}}}{db['name']}'"
    if keyspec.startswith("pick:"):
        keys = (f"index(a!queryRecordType(recordType: {sfRT}, fields: {{local!sfF[1]}}, "
                f"pagingInfo: a!pagingInfo(1, 500, a!sortInfo(field: local!sfF[1], ascending: true))).data[local!sfF[1]], "
                f"{{{keyspec[5:]}}}, {{}})")
    else:
        keys = "{" + ", ".join(f'"{k}"' for k in keyspec.split(",")) + "}"
    q = lambda rt, F: (f"a!queryRecordType(recordType: {rt}, fields: {F}, "
                       f"filters: a!queryFilter(field: {F}[1], operator: \"in\", value: local!keys), "
                       f"pagingInfo: a!pagingInfo(1, 50, a!sortInfo(field: {F}[1], ascending: true))).data")
    return f"""a!localVariables(
  local!sfF: {{{sfF}}},
  local!dbF: {{{dbF}}},
  local!names: {{{names}}},
  local!keys: {keys},
  local!sf: {q(sfRT, 'local!sfF')},
  local!db: {q(dbRT, 'local!dbF')},
  local!same: lambda_placeholder,
  local!cmp: a!flatten(a!forEach(items: enumerate(length(local!sf)) + 1, expression: a!localVariables(
    local!r: fv!item,
    a!forEach(items: enumerate(length(local!sfF)) + 1, expression: a!localVariables(
      local!a: index(local!sf, local!r, null)[local!sfF[fv!item]],
      local!b: index(local!db, local!r, null)[local!dbF[fv!item]],
      if(if(a!isNullOrEmpty(local!a), a!isNullOrEmpty(local!b), if(a!isNullOrEmpty(local!b), false, local!a = local!b)),
        "=", index(local!sf, local!r, null)[local!sfF[1]] & "|" & local!names[fv!item] & "|sf " & local!a & "|db " & local!b)
    ))
  ))),
  local!ctl: a!forEach(items: enumerate(length(local!sfF)) + 1, expression: a!localVariables(
    local!a: index(local!sf, 1, null)[local!sfF[fv!item]],
    local!b: index(local!db, 2, null)[local!dbF[fv!item]],
    if(if(a!isNullOrEmpty(local!a), a!isNullOrEmpty(local!b), if(a!isNullOrEmpty(local!b), false, local!a = local!b)), 0, 1)
  )),
  index({{"ok"}}, "keys " & joinarray(local!keys, ",") & " | rows sf=" & length(local!sf) & " db=" & length(local!db)
    & " | cells=" & length(local!cmp) & " equal=" & count(wherecontains("=", local!cmp))
    & " | control row1-vs-row2 differing=" & sum(local!ctl) & "/" & length(local!sfF)
    & " | differences: " & joinarray(remove(local!cmp, wherecontains("=", local!cmp)), "; "))
)""".replace("  local!same: lambda_placeholder,\n", "")

if __name__ == "__main__":
    print(expr(sys.argv[1], sys.argv[2]))
