"""prompts/018 Part 3: the SO_intakePlan fix and its throwaway probes.

  python3 .work/gen/p18_intake_probe.py <SO_intakePlan v4 source> <out dir>

Writes:
  SO_intakePlan.sail       the fix: line 136's wherecontains() is not called on an
                           empty desk list (an empty record query keeps its record
                           type, and wherecontains() refuses Text against it)
  zz_p18intakeOld.sail     v4 with two probe switches
  zz_p18intakeNew.sail     the fix with the same two switches
Probe switches (inputs, default false):
  forceTradesEmpty  the desk query asks for an id no trade has, so it returns no rows
                    while the predictions query still returns the run's rows
  ignoreCased       the run's existing cases are not read, so toCreate carries every
                    at-risk row with its desk (to compare the join on a loaded run)
"""
import os, sys

src, out = sys.argv[1], sys.argv[2]
v4 = open(src, encoding="utf-8").read()


def swap(s, old, new):
    if s.count(old) != 1:
        raise SystemExit(f"expected 1: {old[:70]!r}")
    return s.replace(old, new)


OLD_DP = "          local!dp: wherecontains(local!id, local!deskIds),\n"
NEW_DP = (
    "          /* An empty desk list is not searched (2026-12-17, prompts/018): a record query\n"
    "             that finds no rows returns a list that keeps its record type, and\n"
    "             wherecontains() refuses Text against it. That happens in BOTH mode for a\n"
    "             few seconds of a Prepare, when the predictions are in Databricks and the\n"
    "             trades are not yet in Snowflake; the row then has no desk. */\n"
    "          local!dp: if(a!isNullOrEmpty(local!deskIds), {}, wherecontains(local!id, local!deskIds)),\n"
)
fixed = swap(v4, OLD_DP, NEW_DP)


def probe(s):
    s = swap(s,
        "      filters: a!queryFilter(field: local!fTTradeId, operator: \"in\", value: local!atRiskIds),\n",
        "      filters: a!queryFilter(field: local!fTTradeId, operator: \"in\", value: if(a!defaultValue(ri!forceTradesEmpty, false), {\"TRD9ZZNONE01\"}, local!atRiskIds)),\n")
    s = swap(s,
        "  local!casedTradeIds: if(\n    a!isNullOrEmpty(local!name),\n",
        "  local!casedTradeIds: if(\n    or(a!isNullOrEmpty(local!name), a!defaultValue(ri!ignoreCased, false)),\n")
    return "/* THROWAWAY (prompts/018 Part 3): deleted the same session. */\n" + s


os.makedirs(out, exist_ok=True)
open(os.path.join(out, "SO_intakePlan.sail"), "w").write(fixed)
open(os.path.join(out, "zz_p18intakeOld.sail"), "w").write(probe(v4))
open(os.path.join(out, "zz_p18intakeNew.sail"), "w").write(probe(fixed))
print("written to", out)
