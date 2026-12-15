#!/usr/bin/env python3
"""Generate SO_dataRef, the one lookup from (data mode, key) to a record reference (prompts/011).

  p12_dataref.py <out.sail>        write the rule
  p12_dataref.py --keys            print every key with its Snowflake and Databricks literal

Keys are <root>.<path>.<field>, or rt.<type> for a record type:
  case.trade.F  case.instrument.F  case.counterparty.F  case.prediction.F   (from SO Settlement Case)
  trade.F  trade.instrument.F  trade.counterparty.F                          (from the trade type)
  prediction.F                                                              (from the prediction type)
  counterparty.F  instrument.F                                              (from those types)
  history.F  history.trade.F  history.trade.instrument.F  history.counterparty.F
  rt.trade  rt.prediction  rt.counterparty  rt.instrument  rt.history

Modes: SNOWFLAKE returns the Snowflake reference, DATABRICKS the Databricks twin.
BOTH returns Databricks for prediction keys (case.prediction.*, prediction.*, rt.prediction) and
Snowflake for every other key. There is deliberately no key that crosses from a trade to its
prediction (or back) outside the case: in BOTH those halves live on different platforms, so a
reader that needs both outside a case runs two queries and joins them by trade id.

Every UUID comes from p12_fieldmap.json (read from NY 2026-12-11) or from the relationship table
in BUILD_LOG.md (2026-12-11 session 2) and getRecordType on SO Settlement Case (2026-12-12).
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
FM = json.load(open(os.path.join(HERE, "p12_fieldmap.json")))

CASE = ("09405a10-06c7-4368-9d5e-41a148dffd15", "SO Settlement Case")
# relationship name -> (Snowflake uuid, Databricks uuid); names are the same on both twins
REL = {
    ("trade", "prediction"): ("tradePredictions", "7f009e9f-4b6e-4372-beb0-4b155aa300d5", "24e7272c-d047-49c5-9439-50c2dc4acfd9"),
    ("trade", "counterparty"): ("counterparty", "eab4eb75-cb43-43fc-a4a5-bea724b02294", "ff841e87-8be1-4152-80d2-ba5630df63a9"),
    ("trade", "instrument"): ("instrument", "2cbb6339-86b2-4618-8f47-59aa1081075e", "eea3c531-4ab0-49c4-a577-fb778d942674"),
    ("prediction", "trade"): ("trade", "b043f244-ac93-4a94-b022-bf7e4b302e6c", "3fe92c71-4854-4cc2-9218-2b95aca8cde3"),
    ("history", "trade"): ("trade", "68a4ae92-1d2c-4dc1-8943-5dfcb1875738", "07634856-3b52-451c-bb7e-1c06e77f925a"),
    ("history", "counterparty"): ("counterparty", "4e2bbc45-0d86-4c79-932a-7c71a2e6564e", "9d5b850b-8b44-4781-9c77-f99a73818551"),
}
# the case's relationships: Snowflake goes through trade; Databricks through its own two
CASE_TRADE = {"sf": ("trade", "1507a3f2-0feb-4df3-80f8-7b1a28e192c7"), "db": ("databricksTrade", "22080c0c-bbed-4f50-9d92-d7d3e27e7709")}
CASE_PRED_DB = ("databricksPrediction", "4d2f0c6b-c438-4b0a-8394-1dcb97042bbf")


def rt(kind, side):
    t = FM[kind][side]
    return t["uuid"], t["name"]


def field(kind, side, name):
    for f in FM[kind]["fields"]:
        if f[0] == name:
            return f[1] if side == "sf" else f[2]
    raise KeyError((kind, name))


def lit(root, rels, kind, side, fname):
    """root = (uuid, name); rels = [(relName, relUuid), ...]; field of `kind` on `side`."""
    s = "'recordType!{%s}%s" % root
    for name, uid in rels:
        s += ".relationships.{%s}%s" % (uid, name)
    s += ".fields.{%s}%s'" % (field(kind, side, fname), fname)
    return s


def rel(a, b, side):
    name, sfu, dbu = REL[(a, b)]
    return (name, sfu if side == "sf" else dbu)


def keys():
    out = []  # (key, isPrediction, sfLiteral, dbLiteral)
    def names(kind):
        return [f[0] for f in FM[kind]["fields"]]
    for side_pair in [None]:
        pass
    # from the case
    for kind, path in [("trade", []), ("instrument", ["instrument"]), ("counterparty", ["counterparty"])]:
        for f in names(kind):
            sf = lit(CASE, [CASE_TRADE["sf"]] + [rel("trade", p, "sf") for p in path], kind, "sf", f)
            db = lit(CASE, [CASE_TRADE["db"]] + [rel("trade", p, "db") for p in path], kind, "db", f)
            out.append((f"case.{kind}.{f}", False, sf, db))
    for f in names("prediction"):
        sf = lit(CASE, [CASE_TRADE["sf"], rel("trade", "prediction", "sf")], "prediction", "sf", f)
        db = lit(CASE, [CASE_PRED_DB], "prediction", "db", f)
        out.append((f"case.prediction.{f}", True, sf, db))
    # Databricks-only prediction fields (prompts/014, 2026-12-14): no Snowflake twin field, so
    # the Snowflake side is null. Read in DATABRICKS and BOTH, like every prediction key.
    for f, fu in FM["prediction"].get("dbOnly", []):
        db = "'recordType!{%s}%s" % CASE + ".relationships.{%s}%s" % (CASE_PRED_DB[1], CASE_PRED_DB[0]) + ".fields.{%s}%s'" % (fu, f)
        out.append((f"case.prediction.{f}", True, "null", db))
    # from the trade type
    for kind, path in [("trade", []), ("instrument", ["instrument"]), ("counterparty", ["counterparty"])]:
        for f in names(kind):
            key = "trade." + f if not path else f"trade.{kind}.{f}"
            sf = lit(rt("trade", "sf"), [rel("trade", p, "sf") for p in path], kind, "sf", f)
            db = lit(rt("trade", "db"), [rel("trade", p, "db") for p in path], kind, "db", f)
            out.append((key, False, sf, db))
    # single types
    for kind in ["prediction", "counterparty", "instrument", "history"]:
        for f in names(kind):
            out.append((f"{kind}.{f}", kind == "prediction", lit(rt(kind, "sf"), [], kind, "sf", f), lit(rt(kind, "db"), [], kind, "db", f)))
    # from settlement history
    for kind, path, key in [("trade", [("history", "trade")], "history.trade"),
                            ("instrument", [("history", "trade"), ("trade", "instrument")], "history.trade.instrument"),
                            ("counterparty", [("history", "counterparty")], "history.counterparty")]:
        for f in names(kind):
            sf = lit(rt("history", "sf"), [rel(a, b, "sf") for a, b in path], kind, "sf", f)
            db = lit(rt("history", "db"), [rel(a, b, "db") for a, b in path], kind, "db", f)
            out.append((f"{key}.{f}", False, sf, db))
    # record types
    for kind in ["trade", "prediction", "counterparty", "instrument", "history"]:
        out.append((f"rt.{kind}", kind == "prediction", "'recordType!{%s}%s'" % rt(kind, "sf"), "'recordType!{%s}%s'" % rt(kind, "db")))
    assert len({k for k, *_ in out}) == len(out)
    return out


HEADER = """/*
 * SO_dataRef: the record reference a reader uses for one key in one data mode (prompts/011,
 * Phase 12). GENERATED by .work/gen/p12_dataref.py from the twin field map; edit the script,
 * not this rule.
 *
 * dataMode  SNOWFLAKE, DATABRICKS or BOTH, as SO_dataMode returns it. Empty or anything else
 *           is SNOWFLAKE.
 * key       <root>.<path>.<field>, or rt.<type> for a record type:
 *             case.trade.F, case.instrument.F, case.counterparty.F, case.prediction.F
 *             (case.prediction.topRiskFactors is Databricks only: null in SNOWFLAKE mode)
 *             trade.F, trade.instrument.F, trade.counterparty.F, prediction.F,
 *             counterparty.F, instrument.F, history.F, history.trade.F,
 *             history.trade.instrument.F, history.counterparty.F, rt.<type>
 *           An unknown key returns null.
 *
 * SNOWFLAKE returns today's reference; DATABRICKS the Databricks twin (through the case, the
 * paths databricksTrade and databricksPrediction). BOTH returns Databricks for the prediction
 * keys (case.prediction.*, prediction.*, rt.prediction) and Snowflake for every other key.
 * No key crosses from a trade to its prediction outside the case: in BOTH the two halves are
 * on different platforms, so such a reader runs two queries and joins them by trade id.
 *
 * Each reader calls SO_dataMode once and passes the mode to this rule for each reference it
 * uses (measured 2026-12-11, prompts/008 Part 2: a reference returned by a rule works in fields,
 * filters, sorts, row reads, relationship paths, a!queryRecordType and a!recordLink).
 */
a!localVariables(
  local!mode: upper(trim(tostring(a!defaultValue(ri!dataMode, "")))),
  /* every key but the prediction keys */
  local!db: local!mode = "DATABRICKS",
  /* the prediction keys: Databricks in DATABRICKS and in BOTH */
  local!dbPred: or(local!mode = "DATABRICKS", local!mode = "BOTH"),
  a!match(
    value: tostring(ri!key),
"""


def write(path):
    ks = keys()
    lines = []
    for k, isPred, sf, db in ks:
        flag = "local!dbPred" if isPred else "local!db"
        lines.append(f'    equals: "{k}", then: if({flag}, {db}, {sf}),')
    body = HEADER + "\n".join(lines) + "\n    default: null\n  )\n)\n"
    open(path, "w").write(body)
    print(f"{len(ks)} keys, {len(body)} characters -> {path}")


if __name__ == "__main__":
    if sys.argv[1] == "--keys":
        for k, p, sf, db in keys():
            print(k, "PRED" if p else "", sf, db)
    else:
        write(sys.argv[1])
