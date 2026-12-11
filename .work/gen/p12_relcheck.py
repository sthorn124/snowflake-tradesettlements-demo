"""Prints one validateExpression that exercises each of the eight relationships
among the five record types, on the Snowflake side and the Databricks side, and
reports the two values side by side (index-error read). Phase 12, prompts/009 Part 2."""
import json, pathlib
M = json.loads((pathlib.Path(__file__).parent / "p12_fieldmap.json").read_text())
REL = {  # relationship uuids, read back with listRecordTypeRelationships 2026-12-11
  "sf": {"trade.tradePredictions": "7f009e9f-4b6e-4372-beb0-4b155aa300d5", "trade.counterparty": "eab4eb75-cb43-43fc-a4a5-bea724b02294",
         "trade.instrument": "2cbb6339-86b2-4618-8f47-59aa1081075e", "prediction.trade": "b043f244-ac93-4a94-b022-bf7e4b302e6c",
         "counterparty.trade": "08d51d40-2608-45db-9495-904f061ef73c", "instrument.trade": "a2734e45-20f3-4e2b-b10b-aa6733714f1a",
         "history.trade": "68a4ae92-1d2c-4dc1-8943-5dfcb1875738", "history.counterparty": "4e2bbc45-0d86-4c79-932a-7c71a2e6564e"},
  "db": {"trade.tradePredictions": "24e7272c-d047-49c5-9439-50c2dc4acfd9", "trade.counterparty": "ff841e87-8be1-4152-80d2-ba5630df63a9",
         "trade.instrument": "eea3c531-4ab0-49c4-a577-fb778d942674", "prediction.trade": "3fe92c71-4854-4cc2-9218-2b95aca8cde3",
         "counterparty.trade": "0b77fcfc-2888-4bc0-9b01-bc9beb9c521d", "instrument.trade": "92507985-5f72-44e5-ba9f-c260b49b0d97",
         "history.trade": "07634856-3b52-451c-bb7e-1c06e77f925a", "history.counterparty": "9d5b850b-8b44-4781-9c77-f99a73818551"},
}
def rt(side, t): r = M[t][side]; return f"'recordType!{{{r['uuid']}}}{r['name']}'"
def fid(side, t, name):
    i = 1 if side == "sf" else 2
    f = next(x for x in M[t]["fields"] if x[0] == name)
    return f[i]
def fld(side, t, name):
    r = M[t][side]; return f"'recordType!{{{r['uuid']}}}{r['name']}.fields.{{{fid(side,t,name)}}}{name}'"
def rel(side, t, relname, tt, name):
    r = M[t][side]; ru = REL[side][f"{t}.{relname}"]
    return f"'recordType!{{{r['uuid']}}}{r['name']}.relationships.{{{ru}}}{relname}.fields.{{{fid(side,tt,name)}}}{name}'"
def one(side, t, key, keyval, relname, tt, name):
    return (f"index(a!queryRecordType(recordType: {rt(side,t)}, fields: {{{rel(side,t,relname,tt,name)}}}, "
            f"filters: a!queryFilter(field: {fld(side,t,key)}, operator: \"=\", value: \"{keyval}\"), pagingInfo: a!pagingInfo(1, 1)).data, 1, null)[{rel(side,t,relname,tt,name)}]")
def cnt(side, t, key, keyval, tt):
    # one-to-many: count of related trades, read through the relationship
    return (f"index(a!queryRecordType(recordType: {rt(side,t)}, fields: a!aggregationFields(groupings: a!grouping(field: {fld(side,t,key)}, alias: \"k\"), "
            f"measures: a!measure(function: \"COUNT\", field: {rel(side,t,'trade',tt,'tradeId')}, alias: \"n\")), "
            f"filters: a!queryFilter(field: {fld(side,t,key)}, operator: \"=\", value: \"{keyval}\"), pagingInfo: a!pagingInfo(1, 1)).data, 1, null).n")
def direct(side, t, fname, val):
    return (f"a!queryRecordType(recordType: {rt(side,t)}, filters: a!queryFilter(field: {fld(side,t,fname)}, operator: \"=\", value: \"{val}\"), "
            f"pagingInfo: a!pagingInfo(1, 1), fetchTotalCount: true).totalCount")
probes = [
  ("Trade.tradePredictions riskTier", lambda s: one(s, "trade", "tradeId", "TRD012727", "tradePredictions", "prediction", "riskTier")),
  ("Trade.counterparty name", lambda s: one(s, "trade", "tradeId", "TRD012727", "counterparty", "counterparty", "name")),
  ("Trade.instrument ticker", lambda s: one(s, "trade", "tradeId", "TRD012727", "instrument", "instrument", "ticker")),
  ("Prediction.trade desk", lambda s: one(s, "prediction", "tradeId", "TRD012727", "trade", "trade", "desk")),
  ("History.trade desk", lambda s: one(s, "history", "tradeId", "TRD012727", "trade", "trade", "desk")),
  ("History.counterparty name", lambda s: one(s, "history", "tradeId", "TRD012727", "counterparty", "counterparty", "name")),
  ("Counterparty.trade count CP0013", lambda s: cnt(s, "counterparty", "counterpartyId", "CP0013", "trade")),
  ("trades with counterpartyId CP0013 (direct)", lambda s: direct(s, "trade", "counterpartyId", "CP0013")),
  ("Instrument.trade count INS0100", lambda s: cnt(s, "instrument", "instrumentId", "INS0100", "trade")),
  ("trades with instrumentId INS0100 (direct)", lambda s: direct(s, "trade", "instrumentId", "INS0100")),
]
parts = [f"\"{lbl}: sf \" & {f('sf')} & \" db \" & {f('db')}" for lbl, f in probes]
print("index({\"ok\"}, joinarray({\n  " + ",\n  ".join(parts) + "\n}, \"; \"))")
