#!/usr/bin/env python3
"""The data comparison of prompts/011 Part 3, checks 2 and 3 (2026-12-12).
  p12_modecheck.py <mode> <session id>  > expression     (for validateExpression)
  p12_modecheck.py --rule                > rule body      (inputs dataMode, session; saved as zz_p12modeCheck)
Prints one expression. It returns its answer as the text of an
`index({"ok"}, <text>)` error (appian-supplemental validateExpression/index-error-reads-text).

For every case of the session it reads the case's trade and prediction values the way the screens
read them: through rule!SO_dataRef(dataMode: <mode>, key: "case.trade.<f>" / "case.prediction.<f>").
It then reads the same trade id directly, by literal reference, from SO Databricks Trade, SO Databricks
Trade Prediction, SO Trade and SO Trade Predictions, and reports per case:
  trade fields equal to Databricks / to Snowflake, prediction fields equal to Databricks / to Snowflake,
  each out of the number of fields; and the case's scored-at and matched-at as read, with each
  platform's own value. Equality is on tostring() of the value, null equal only to null.
It also counts TRD9 trades and predictions on each platform.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from p12_dataref import keys, FM

RULE = sys.argv[1] == "--rule"
if RULE:
    mode, session = "\" & ri!dataMode & \"", "\" & ri!session & \""   # spliced into string literals below
else:
    mode, session = sys.argv[1:3]
K = {k: (sf, db) for k, _, sf, db in keys()}
CASE = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
CASE_ID = CASE + ".fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'"
CASE_TRADE = CASE + ".fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'"
CASE_SESSION = CASE + ".fields.{1f2150e5-7908-447c-a9a7-0483983c6693}sessionID'"
CASE_RT = CASE + "'"
tf = [f[0] for f in FM["trade"]["fields"]]
pf = [f[0] for f in FM["prediction"]["fields"]]

def side_i(side):
    return 0 if side == "sf" else 1

def lits(kind, side, fields):
    return "{" + ", ".join(K[f"{kind}.{f}"][side_i(side)] for f in fields) + "}"

def direct(kind, side, flist):
    """the trade id's row on one platform, by literal reference; values in field order"""
    rt = K[f"rt.{kind}"][side_i(side)]
    idlit = K[f"{kind}.tradeId"][side_i(side)]
    return (f"a!localVariables(local!row: index(a!queryRecordType(recordType: {rt}, fields: {flist}, "
            f"filters: a!queryFilter(field: {idlit}, operator: \"=\", value: local!tid), "
            f"pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data, 1, null), "
            f"a!forEach(items: {flist}, expression: tostring(index(local!row, fv!item, null))))")

def count(kind, side):
    rt = K[f"rt.{kind}"][side_i(side)]
    idlit = K[f"{kind}.tradeId"][side_i(side)]
    return (f"tointeger(a!defaultValue(index(index(a!queryRecordType(recordType: {rt}, "
            f"fields: a!aggregationFields(measures: a!measure_26r9(field: {idlit}, function: \"COUNT\", alias: \"n\")), "
            f"filters: a!queryFilter(field: {idlit}, operator: \"starts with\", value: \"TRD9\"), "
            f"pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data, 1, null), \"n\", 0), 0))")

def eq(a, b, n):
    return (f"sum(a!forEach(items: enumerate({n}) + 1, expression: "
            f"if(a!defaultValue(index({a}, fv!item, \"\"), \"\") = a!defaultValue(index({b}, fv!item, \"\"), \"\"), 1, 0)))")

tnames = "{" + ", ".join(f'"{f}"' for f in tf) + "}"
pnames = "{" + ", ".join(f'"{f}"' for f in pf) + "}"
expr = f"""a!localVariables(
  local!tRefs: a!forEach(items: {tnames}, expression: rule!SO_dataRef(dataMode: "{mode}", key: "case.trade." & fv!item)),
  local!pRefs: a!forEach(items: {pnames}, expression: rule!SO_dataRef(dataMode: "{mode}", key: "case.prediction." & fv!item)),
  local!tDbF: {lits("trade", "db", tf)},
  local!tSfF: {lits("trade", "sf", tf)},
  local!pDbF: {lits("prediction", "db", pf)},
  local!pSfF: {lits("prediction", "sf", pf)},
  local!cases: a!queryRecordType(recordType: {CASE_RT}, fields: a!flatten({{{CASE_ID}, {CASE_TRADE}, local!tRefs, local!pRefs}}),
    filters: a!queryFilter(field: {CASE_SESSION}, operator: "=", value: "{session}"),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 50, sort: a!sortInfo(field: {CASE_ID}, ascending: true))).data,
  local!lines: a!forEach(items: local!cases, expression: a!localVariables(
    local!c: fv!item,
    local!tid: tostring(index(local!c, {CASE_TRADE}, null)),
    local!tRead: a!forEach(items: local!tRefs, expression: tostring(index(local!c, fv!item, null))),
    local!pRead: a!forEach(items: local!pRefs, expression: tostring(index(local!c, fv!item, null))),
    local!tDb: {direct("trade", "db", "local!tDbF")},
    local!tSf: {direct("trade", "sf", "local!tSfF")},
    local!pDb: {direct("prediction", "db", "local!pDbF")},
    local!pSf: {direct("prediction", "sf", "local!pSfF")},
    "SO-" & index(local!c, {CASE_ID}, null) & " " & local!tid
      & " | trade =db " & {eq("local!tRead", "local!tDb", len(tf))} & " =sf " & {eq("local!tRead", "local!tSf", len(tf))} & " of {len(tf)}"
      & " | prediction =db " & {eq("local!pRead", "local!pDb", len(pf))} & " =sf " & {eq("local!pRead", "local!pSf", len(pf))} & " of {len(pf)}"
      & " | scoredAt read " & index(local!pRead, {pf.index("scoredAt") + 1}, "") & " db " & index(local!pDb, {pf.index("scoredAt") + 1}, "") & " sf " & index(local!pSf, {pf.index("scoredAt") + 1}, "")
      & " | matchedAt read " & index(local!tRead, {tf.index("matchedAt") + 1}, "") & " db " & index(local!tDb, {tf.index("matchedAt") + 1}, "") & " sf " & index(local!tSf, {tf.index("matchedAt") + 1}, "")
      & " | notional " & index(local!tRead, {tf.index("notional") + 1}, "") & " p " & index(local!pRead, {pf.index("failProbability") + 1}, "")
  )),
  index({{"ok"}}, "mode {mode} session {session} | TRD9 trades sf " & {count("trade", "sf")} & " db " & {count("trade", "db")}
    & " | TRD9 predictions sf " & {count("prediction", "sf")} & " db " & {count("prediction", "db")}
    & " | cases " & count(local!cases) & " || " & joinarray(local!lines, " || "))
)"""
if RULE:
    # the rule returns the text itself; the quoted literals become ri! references
    expr = expr.replace('dataMode: "" & ri!dataMode & ""', "dataMode: ri!dataMode")
    expr = expr.replace('value: "" & ri!session & ""', "value: ri!session")
    expr = expr.replace('index({"ok"}, "mode " & ri!dataMode & " session " & ri!session & "', '("mode " & ri!dataMode & " session " & ri!session & "')
print(expr)
