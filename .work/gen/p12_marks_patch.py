#!/usr/bin/env python3
"""Phase 12 session 5 (prompts/012) Part 1: put SO_databricksMark beside every
SO_snowflakeMark call, so exactly one of the two marks shows on each value.

  prediction places (local!snowPred, the rail's local!riskAllSnow):
      Databricks mark in DATABRICKS and BOTH
  trade, counterparty, instrument and history places (local!snowTrade):
      Databricks mark in DATABRICKS only

The spacer before each label no longer depends on the mode, because one mark
shows in every mode; in SNOWFLAKE mode every text leaf is what it was.

Usage: p12_marks_patch.py <in_dir> <out_dir>
<in_dir> holds the sources as deployed before this session (git: the copies at
.work/p12new/ and .work/SO_kpiCard.sail from commit 1f3efca). Every replacement
asserts how many times its old text occurs, so a source that moved fails loudly
instead of patching the wrong place.
"""
import pathlib, sys

DB_PRED = "rule!SO_databricksMark(showWhen: not(local!snowPred)),"
DB_TRADE = "rule!SO_databricksMark(showWhen: not(local!snowTrade)),"

PATCHES = {
    "SO_analystWatchlist.sail": [
        (""" * PROVENANCE. The mark is rendered by rule!SO_snowflakeMark and by nothing else
 * on this screen. It marks Snowflake INTELLIGENCE only""",
         """ * PROVENANCE. The marks are rendered by rule!SO_snowflakeMark and
 * rule!SO_databricksMark and by nothing else on this screen; at each place the
 * mode decides which one shows (prompts/012). They mark INTELLIGENCE only""", 1),
        ("""     Databricks values carry no mark; their labels and tooltips name Databricks. */""",
         """     From 2026-12-14 (prompts/012) a value read from Databricks carries the
     Databricks mark in the same place, so exactly one mark shows. */""", 1),
        ("""          rule!SO_snowflakeMark(showWhen: local!snowPred),
          a!richTextItem(text: if(local!snowPred, " ", "") & "Predictions live from " """,
         """          rule!SO_snowflakeMark(showWhen: local!snowPred),
          """ + DB_PRED + """
          a!richTextItem(text: " " & "Predictions live from " """, 1),
        ("""            snowMarked: local!snowTrade,""",
         """            snowMarked: local!snowTrade,
            dbMarked: not(local!snowTrade),""", 1),
        ("""                  rule!SO_snowflakeMark(showWhen: local!snowPred),
                  a!richTextItem(text: if(local!snowPred, "  ", "") & "Latest scoring batch\"""",
         """                  rule!SO_snowflakeMark(showWhen: local!snowPred),
                  """ + DB_PRED + """
                  a!richTextItem(text: "  " & "Latest scoring batch\"""", 1),
        ("""                        rule!SO_snowflakeMark(showWhen: local!snowPred),
                        a!richTextItem(text: if(local!snowPred, "  ", "") & "Fail reason\"""",
         """                        rule!SO_snowflakeMark(showWhen: local!snowPred),
                        """ + DB_PRED + """
                        a!richTextItem(text: "  " & "Fail reason\"""", 1),
        ("""                              rule!SO_snowflakeMark(showWhen: and(local!snowPred, index(fv!row, "isSnowCleared", false))),
                              a!richTextItem(text: " ", showWhen: and(local!snowPred, index(fv!row, "isSnowCleared", false)), size: "SMALL"),""",
         """                              rule!SO_snowflakeMark(showWhen: and(local!snowPred, index(fv!row, "isSnowCleared", false))),
                              rule!SO_databricksMark(showWhen: and(not(local!snowPred), index(fv!row, "isSnowCleared", false))),
                              a!richTextItem(text: " ", showWhen: index(fv!row, "isSnowCleared", false), size: "SMALL"),""", 1),
    ],
    "SO_caseDetail.sail": [
        (""" * PROVENANCE, two tiers, via rule!SO_snowflakeMark and nothing else:""",
         """ * PROVENANCE, two tiers, via rule!SO_snowflakeMark and rule!SO_databricksMark
 * and nothing else (the mode decides which shows at each place, prompts/012):""", 1),
        ("""     Databricks values carry no mark; their tooltips name Databricks. */""",
         """     From 2026-12-14 (prompts/012) a value read from Databricks carries the
     Databricks mark in the same place, so exactly one mark shows. */""", 1),
        ("""                a!richTextItem(text: "Fail probability ", color: "#6E7885", size: "SMALL"),
                rule!SO_snowflakeMark(showWhen: local!snowPred),""",
         """                a!richTextItem(text: "Fail probability ", color: "#6E7885", size: "SMALL"),
                rule!SO_snowflakeMark(showWhen: local!snowPred),
                """ + DB_PRED, 1),
        ("""                a!richTextItem(text: "Predicted reason ", color: "#6E7885", size: "SMALL"),
                rule!SO_snowflakeMark(showWhen: local!snowPred),""",
         """                a!richTextItem(text: "Predicted reason ", color: "#6E7885", size: "SMALL"),
                rule!SO_snowflakeMark(showWhen: local!snowPred),
                """ + DB_PRED, 1),
        ("""                        rule!SO_snowflakeMark(showWhen: local!snowTrade),
                        a!richTextItem(text: if(local!snowTrade, " live read", "live read"),""",
         """                        rule!SO_snowflakeMark(showWhen: local!snowTrade),
                        """ + DB_TRADE + """
                        a!richTextItem(text: " live read",""", 2),
        ("""                      a!richTextItem(text: "12-mo fail rate ", color: "#6E7885", size: "SMALL"),
                      rule!SO_snowflakeMark(showWhen: local!snowTrade),""",
         """                      a!richTextItem(text: "12-mo fail rate ", color: "#6E7885", size: "SMALL"),
                      rule!SO_snowflakeMark(showWhen: local!snowTrade),
                      """ + DB_TRADE, 1),
        ("""                    rule!SO_snowflakeMark(showWhen: local!snowTrade),
                    a!richTextItem(
                      text: a!match(
                        value: local!dataMode,
                        equals: "DATABRICKS", then: "Grounded in live Databricks reads""",
         """                    rule!SO_snowflakeMark(showWhen: local!snowTrade),
                    """ + DB_TRADE + """
                    a!richTextItem(
                      text: a!match(
                        value: local!dataMode,
                        equals: "DATABRICKS", then: " Grounded in live Databricks reads""", 1),
    ],
    "SO_supervisorCommand.sail": [
        ("""     notional and settlement history in SNOWFLAKE and BOTH. Databricks values carry
     no mark; their labels and tooltips name Databricks. */""",
         """     notional and settlement history in SNOWFLAKE and BOTH. From 2026-12-14
     (prompts/012) a value read from Databricks carries the Databricks mark in the
     same place, so exactly one mark shows. */""", 1),
        ("""          rule!SO_snowflakeMark(showWhen: local!snowPred),
          a!richTextItem(text: if(local!snowPred, " ", "") & "Predictions live from " """,
         """          rule!SO_snowflakeMark(showWhen: local!snowPred),
          """ + DB_PRED + """
          a!richTextItem(text: " " & "Predictions live from " """, 1),
        ("""            snowMarked: local!snowTrade,""",
         """            snowMarked: local!snowTrade,
            dbMarked: not(local!snowTrade),""", 1),
        ("""                                    rule!SO_snowflakeMark(showWhen: local!snowTrade),
                                    a!richTextItem(text: if(local!snowTrade, " value at risk", "value at risk"),""",
         """                                    rule!SO_snowflakeMark(showWhen: local!snowTrade),
                                    """ + DB_TRADE + """
                                    a!richTextItem(text: " value at risk",""", 1),
        ("""                                        rule!SO_snowflakeMark(showWhen: local!snowPred),
                                        a!richTextItem(text: if(local!snowPred, " predicted reasons", "predicted reasons"),""",
         """                                        rule!SO_snowflakeMark(showWhen: local!snowPred),
                                        """ + DB_PRED + """
                                        a!richTextItem(text: " predicted reasons",""", 1),
    ],
    "SO_watchlistPreviewRail.sail": [
        ("""     history, so its Snowflake mark shows only when both are read from Snowflake:
     SNOWFLAKE mode. Empty is SNOWFLAKE, as SO_dataMode treats it. */""",
         """     history, so its Snowflake mark shows only when both are read from Snowflake:
     SNOWFLAKE mode. Empty is SNOWFLAKE, as SO_dataMode treats it. The mark follows
     the prediction (prompts/012): the Databricks mark shows in DATABRICKS and BOTH. */""", 1),
        ("""              rule!SO_snowflakeMark(showWhen: local!riskAllSnow),""",
         """              rule!SO_snowflakeMark(showWhen: local!riskAllSnow),
              rule!SO_databricksMark(showWhen: not(local!riskAllSnow)),""", 1),
    ],
    "SO_kpiCard.sail": [
        (""" * snowMarked drives the glyph AND the card's accessible tooltip together, so a
 * marked figure can never render the mark without the explanation.""",
         """ * snowMarked drives the glyph AND the card's accessible tooltip together, so a
 * marked figure can never render the mark without the explanation. dbMarked
 * (prompts/012, 2026-12-14) does the same for the Databricks mark; a caller
 * passes at most one of the two as true.""", 1),
        ("""  local!extra: a!defaultValue(ri!tooltip, ""),""",
         """  local!dbNote: if(
    a!defaultValue(ri!dbMarked, false),
    "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here.",
    ""
  ),
  local!extra: a!defaultValue(ri!tooltip, ""),""", 1),
        ("""      tooltip: local!snowNote
        & if(and(len(local!snowNote) > 0, len(local!extra) > 0), "  ", "")
        & local!extra,""",
         """      tooltip: local!snowNote & local!dbNote
        & if(and(len(local!snowNote & local!dbNote) > 0, len(local!extra) > 0), "  ", "")
        & local!extra,""", 1),
        ("""        a!richTextItem(text: if(a!defaultValue(ri!snowMarked, false), "  ", "")),
        rule!SO_snowflakeMark(showWhen: a!defaultValue(ri!snowMarked, false)),""",
         """        a!richTextItem(text: if(or(a!defaultValue(ri!snowMarked, false), a!defaultValue(ri!dbMarked, false)), "  ", "")),
        rule!SO_snowflakeMark(showWhen: a!defaultValue(ri!snowMarked, false)),
        rule!SO_databricksMark(showWhen: a!defaultValue(ri!dbMarked, false)),""", 1),
    ],
}


def main(in_dir, out_dir):
    out = pathlib.Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    for name, reps in PATCHES.items():
        src = (pathlib.Path(in_dir) / name).read_text()
        for old, new, n in reps:
            got = src.count(old)
            if got != n:
                sys.exit(f"{name}: expected {n} of {old[:70]!r}, found {got}")
            src = src.replace(old, new)
        before_sf = src.count("rule!SO_snowflakeMark(")
        after_db = src.count("rule!SO_databricksMark(")
        (out / name).write_text(src)
        print(f"{name}: SO_snowflakeMark calls {before_sf}, SO_databricksMark calls {after_db}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
