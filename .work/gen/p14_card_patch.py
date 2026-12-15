#!/usr/bin/env python3
"""prompts/014 Part 2: the agent card on SO_caseDetail.

Reads SO_caseDetail as deployed at version 19 (.work/p12new/SO_caseDetail.sail
before this change, or the file given as the first argument) and writes the
new source to the second argument (default: the same file).

What it changes, each by an exact, counted replacement:
  1. the case query also reads the four fields triage stores
     (decisionReason, historyFinding, driversFinding, triageDataMode);
  2. new locals for the card, after the penalty locals;
  3. the header row's two marks (fail probability, predicted reason) go;
  4. the agent card goes in under the header row, after the Resolution card,
     so a resolved case has it under that card;
  5. rail card 7a (AGENT ASSESSMENT) goes;
  6. card 6 (ACTIVITY) leaves the main column and goes into the rail after
     TIMING and before ASK.

Run:  python3 .work/gen/p14_card_patch.py [in.sail] [out.sail]
"""
import sys

SRC = sys.argv[1] if len(sys.argv) > 1 else ".work/p12new/SO_caseDetail.sail"
OUT = sys.argv[2] if len(sys.argv) > 2 else SRC

CASE = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields."
F = {
    "decisionReason": CASE + "{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason'",
    "historyFinding": CASE + "{1b2c8724-7a1b-4516-8cec-716baa88fdbd}historyFinding'",
    "driversFinding": CASE + "{af1587cb-ef3e-40a6-a1fb-be105c97900f}driversFinding'",
    "triageDataMode": CASE + "{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode'",
    "failReason": CASE + "{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason'",
    "tradeID": CASE + "{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'",
}

s = open(SRC).read()


def replace_once(text, old, new):
    n = text.count(old)
    assert n == 1, f"expected 1 occurrence, found {n}: {old[:80]!r}"
    return text.replace(old, new)


# ---- 0. header comment ----
s = replace_once(s, " */\na!localVariables(\n", """ *
 * THE AGENT CARD (prompts/014, 2026-12-14; approved from mockups/case_ask_area.html).
 * One full-width card directly under the header row, and under the Resolution
 * card on a resolved case. It replaced rail card 7a (AGENT ASSESSMENT):
 *  1. who and when: "Appian agent", the AI chip, the agent and its run time,
 *     and the lane as a tag, from the stored status through SO_autoReleaseDisplay;
 *  2. the decision: the proposed remediation and the auto-release score (both
 *     MEDIUM_PLUS, the exception the approval made for this card), the bar with
 *     its mark at the gate, "Why this fix" (rule!SO_fixReason), the stored
 *     decisionReason under "Why released / Why escalated / Why held" by the
 *     stored status, and a link that opens the stored assessment in place;
 *  3. evidence at triage: the two findings triage stored, in panes chosen by
 *     the STORED triageDataMode, never the mode the page reads in: BOTH shows a
 *     Snowflake pane (counterparty history) and a Databricks pane (risk
 *     drivers); SNOWFLAKE or DATABRICKS shows one pane for that platform holding
 *     both. A case with none of the four stored fields (every standing case)
 *     shows parts 1 and 2 without the "Why" line, and no part 3.
 * There is no Appian logo: no such document is in SO Artifacts (read
 * 2026-12-14), so part 1 starts with the words. The header row's values carry
 * no platform mark from this version; Activity moved into the rail under Timing.
 */
a!localVariables(
""")

# ---- 1. the case query reads the four stored fields ----
s = replace_once(
    s,
    "      local!dr_case_prediction_failProbability, local!dr_case_prediction_riskTier, local!dr_case_prediction_scoredAt\n    },",
    "      local!dr_case_prediction_failProbability, local!dr_case_prediction_riskTier, local!dr_case_prediction_scoredAt,\n"
    "      " + F["decisionReason"] + ", " + F["historyFinding"] + ",\n"
    "      " + F["driversFinding"] + ", " + F["triageDataMode"] + "\n    },",
)

# the bar: 20 cells, sized for the card's narrow score column
s = replace_once(s, "  local!arCells: 24,\n", "  local!arCells: 20,\n")


# ---- 2. the card's locals ----
def finding_locals(p, field):
    """Locals that split one stored finding into figure, rest of headline and detail."""
    return f"""  local!{p}_raw: trim(a!defaultValue(index(local!c, {F[field]}, ""), "")),
  local!{p}_none: or(
    a!isNullOrEmpty(local!{p}_raw),
    lower(trim(stripwith(local!{p}_raw, "."))) = "unavailable"
  ),
  local!{p}_cut: find(". ", local!{p}_raw),
  local!{p}_head: if(
    local!{p}_cut > 0,
    left(local!{p}_raw, local!{p}_cut - 1),
    if(right(local!{p}_raw, 1) = ".", left(local!{p}_raw, len(local!{p}_raw) - 1), local!{p}_raw)
  ),
  local!{p}_detail: if(local!{p}_cut > 0, trim(mid(local!{p}_raw, local!{p}_cut + 2, len(local!{p}_raw))), ""),
  local!{p}_top: find(" is the top driver", local!{p}_head),
  local!{p}_first: index(split(local!{p}_head, " "), 1, ""),
  local!{p}_isNum: and(
    len(local!{p}_first) > 0,
    len(stripwith(local!{p}_first, "0123456789,.%")) = 0
  ),
  local!{p}_fig: if(
    local!{p}_top > 0,
    left(local!{p}_head, local!{p}_top - 1),
    if(local!{p}_isNum, local!{p}_first, "")
  ),
  local!{p}_rest: if(
    local!{p}_fig = "",
    local!{p}_head,
    right(local!{p}_head, len(local!{p}_head) - len(local!{p}_fig))
  ),
"""


CARD_LOCALS = """
  /* ---- the agent card (prompts/014) ----
     Everything here is read from the record: the stored status, score and
     remediation, the decisionReason, the two findings and the mode triage ran
     in. Nothing on the card is re-derived from the clock or the current mode. */
  local!showAssessment: false,
  local!tradeIdVal: a!defaultValue(index(local!c, """ + F["tradeID"] + """, ""), ""),
  local!triMode: upper(trim(a!defaultValue(index(local!c, """ + F["triageDataMode"] + """, ""), ""))),
  local!hasEvidence: contains({ "SNOWFLAKE", "DATABRICKS", "BOTH" }, local!triMode),
  local!decisionReason: trim(a!defaultValue(index(local!c, """ + F["decisionReason"] + """, ""), "")),
  /* The label follows the stored status: a released case says why it was
     released, an escalated one why it was escalated, every other case why it
     was held, including one a person has since resolved. */
  local!whyLabel: a!match(
    value: local!status,
    equals: "Resolved - Straight Through", then: "Why released",
    equals: "Escalated", then: "Why escalated",
    default: "Why held"
  ),
  /* "Why this fix": no line when the remediation rule no longer returns the
     text the case stores (SO_fixReason checks it). */
  local!fixReason: if(
    not(local!found),
    null,
    rule!SO_fixReason(
      failReason: index(local!c, """ + F["failReason"] + """, null),
      direction: index(local!c, local!dr_case_trade_direction, null),
      onwardDeliveries: local!onward,
      proposedRemediation: local!storedRemediation
    )
  ),
  /* WHICH PANE HOLDS WHICH FINDING, from the stored mode: in BOTH the history
     finding is Snowflake's and the drivers finding Databricks'; otherwise the
     one platform triage ran on holds both. The record links follow the same
     mode through SO_dataRef, which splits BOTH the same way. */
  local!hPlat: if(local!triMode = "DATABRICKS", "DATABRICKS", "SNOWFLAKE"),
  local!dPlat: if(local!triMode = "SNOWFLAKE", "SNOWFLAKE", "DATABRICKS"),
  local!hLineage: if(local!hPlat = "DATABRICKS", "asked of Genie", "asked of the Cortex agent"),
  local!dLineage: a!match(
    value: local!triMode,
    equals: "SNOWFLAKE", then: "asked of the Cortex agent",
    equals: "DATABRICKS", then: "read live",
    default: "asked of Genie"
  ),
  local!hTable: if(local!hPlat = "DATABRICKS", "settlement_history", "SETTLEMENT_HISTORY"),
  local!dTable: if(local!dPlat = "DATABRICKS", "trade_predictions", "TRADE_PREDICTIONS"),
  local!hRt: if(local!hasEvidence, rule!SO_dataRef(dataMode: local!triMode, key: "rt.counterparty"), null),
  local!dRt: if(local!hasEvidence, rule!SO_dataRef(dataMode: local!triMode, key: "rt.prediction"), null),
""" + finding_locals("h", "historyFinding") + finding_locals("d", "driversFinding")

s = replace_once(s, "  a!formLayout(\n    backgroundColor", CARD_LOCALS + "\n  a!formLayout(\n    backgroundColor")

# ---- 3. the header row's values carry no platform mark ----
for label in ("Fail probability", "Predicted reason"):
    s = replace_once(
        s,
        f'                a!richTextItem(text: "{label} ", color: "#6E7885", size: "SMALL"),\n'
        "                rule!SO_snowflakeMark(showWhen: local!snowPred),\n"
        "                rule!SO_databricksMark(showWhen: not(local!snowPred)),\n",
        f'                a!richTextItem(text: "{label}", color: "#6E7885", size: "SMALL"),\n',
    )


# ---- 4. the agent card ----
def pane_header(plat_expr, name_snow, name_db):
    """The platform's mark and name, for a pane whose platform is plat_expr."""
    return f"""a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        marginBelow: "STANDARD",
                        value: {{
                          rule!SO_snowflakeMark(showWhen: {plat_expr} = "SNOWFLAKE"),
                          rule!SO_databricksMark(showWhen: {plat_expr} = "DATABRICKS"),
                          a!richTextItem(text: if({plat_expr} = "SNOWFLAKE", " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                          a!richTextItem(text: if({plat_expr} = "SNOWFLAKE", " · {name_snow}", " · {name_db}"), color: "#6E7885", size: "STANDARD")
                        }}
                      )"""


def finding_block(p, label, plat, lineage, table, rt, ident, link_text):
    """One finding beside its lineage, as two relative columns."""
    return f"""a!columnsLayout(
                        alignVertical: "TOP",
                        marginBelow: "NONE",
                        columns: {{
                          a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {{
                              a!richTextItem(text: "{label}", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              char(10),
                              if(
                                local!{p}_none,
                                a!richTextItem(text: "No answer at triage.", color: "#6E7885", size: "STANDARD"),
                                {{
                                  a!richTextItem(showWhen: local!{p}_fig <> "", text: local!{p}_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(text: local!{p}_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: local!{p}_detail <> "", text: char(10) & local!{p}_detail, color: "#454F5C", size: "STANDARD")
                                }}
                              )
                            }}
                          )),
                          /* LINEAGE: the platform's table, an arrow, then the
                             record link to the Appian record. */
                          a!columnLayout(width: "2X", contents: a!cardLayout(
                            style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                            contents: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {{
                                a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " · " & {lineage}, color: "#6E7885", size: "SMALL"),
                                char(10),
                                rule!SO_snowflakeMark(showWhen: {plat} = "SNOWFLAKE"),
                                rule!SO_databricksMark(showWhen: {plat} = "DATABRICKS"),
                                a!richTextItem(text: " " & {table}, color: "#1B2330", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " table", color: "#6E7885", size: "SMALL"),
                                char(10),
                                a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                a!richTextItem(
                                  text: {link_text},
                                  link: if(a!isNullOrEmpty({ident}), null, a!recordLink(recordType: {rt}, identifier: {ident})),
                                  linkStyle: "STANDALONE",
                                  size: "SMALL", style: "STRONG"
                                )
                              }}
                            )
                          ))
                        }}
                      )"""


H_BLOCK = finding_block(
    "h", "Counterparty history", "local!hPlat", "local!hLineage", "local!hTable",
    "local!hRt", "local!cptyId",
    'a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), "Counterparty")',
)
D_BLOCK = finding_block(
    "d", "Risk drivers", "local!dPlat", "local!dLineage", "local!dTable",
    "local!dRt", "local!tradeIdVal", '"Prediction " & local!tradeIdVal',
)

CARD = """      /* ============ AGENT CARD — the triage agent's decision (prompts/014) ============
         Under the header row; on a resolved case under the Resolution card,
         because that card comes first in this list and shows only then.
         THE LANE TAG, THE SCORE AND THE "WHY" LABEL COME FROM THE STORED
         STATUS AND SCORE, never re-derived. The figures and the proposal are
         MEDIUM_PLUS, the exception the approval made for this card. */
      a!cardLayout(
        showWhen: local!found,
        padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
        decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
        contents: {
          /* ---- 1 · who and when ----
             No agent is named and no time stamped on an untriaged case: that
             would claim provenance for reasoning that does not exist. */
          a!richTextDisplayField(
            showWhen: not(local!scored),
            labelPosition: "COLLAPSED",
            value: {
              a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG"),
              a!richTextItem(text: "   Not yet scored", color: "#6E7885", size: "STANDARD", style: "STRONG"),
              char(10),
              a!richTextItem(text: "Triage has not run on this case yet.", color: "#6E7885", size: "SMALL")
            }
          ),
          a!sideBySideLayout(
            showWhen: local!scored,
            alignVertical: "MIDDLE", marginBelow: "STANDARD",
            items: {
              a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG")
              )),
              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                labelPosition: "COLLAPSED", marginBelow: "NONE",
                tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
              )),
              a!sideBySideItem(item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: a!richTextItem(
                  text: "SO Triage Agent"
                    & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                  color: "#6E7885", size: "SMALL"
                )
              )),
              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                labelPosition: "COLLAPSED", align: "END", marginBelow: "NONE",
                tags: a!tagItem(text: index(local!ar, "pill", ""), backgroundColor: local!laneColor)
              ))
            }
          ),

          /* ---- 2 · the decision ---- */
          a!columnsLayout(
            showWhen: local!scored,
            alignVertical: "TOP", marginBelow: "STANDARD",
            columns: {
              a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: "Proposed remediation", color: "#6E7885", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: a!defaultValue(local!storedRemediation, "—"), color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG")
                }
              )),
              a!columnLayout(width: "2X", contents: {
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginBelow: "NONE",
                  value: {
                    a!richTextItem(text: "Auto-release score", color: "#6E7885", size: "SMALL", style: "STRONG"),
                    char(10),
                    a!richTextItem(text: local!arScore, color: local!laneColor, size: "MEDIUM_PLUS", style: "STRONG"),
                    a!richTextItem(text: "  releases at " & local!arGate, color: "#454F5C", size: "STANDARD")
                  }
                ),
                /* THE GLYPH BAR, with the gate drawn on the track: a native
                   progress bar cannot mark the gate. 20 cells for this column;
                   preventWrapping so it cannot break across lines. */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  preventWrapping: true,
                  value: a!forEach(
                    items: enumerate(local!arCells) + 1,
                    expression: a!richTextItem(
                      text: if(fv!item = local!arGateCell, "┃", "▇"),
                      color: if(fv!item = local!arGateCell, "#1B2330",
                        if(fv!item <= local!arFill, local!laneColor, "#E9EDF2"))
                    )
                  )
                ),
                /* WHERE THE SCORE AND THE LANE DIVERGE, THE SCREEN SAYS SO: a
                   fail reason escalated a case whose score cleared the gate.
                   A case that stores its decisionReason says why in the "Why"
                   line, so the note shows only on a case that does not. */
                a!richTextDisplayField(
                  showWhen: and(local!decisionReason = "", a!defaultValue(index(local!ar, "laneNote", ""), "") <> ""),
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(text: index(local!ar, "laneNote", ""), color: "#454F5C", size: "SMALL")
                )
              }),
              a!columnLayout(width: "5X", contents: {
                a!sideBySideLayout(
                  showWhen: not(a!isNullOrEmpty(local!fixReason)),
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "Why this fix", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!fixReason, color: "#1B2330", size: "STANDARD")))
                  }
                ),
                a!sideBySideLayout(
                  showWhen: local!decisionReason <> "",
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!whyLabel, color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!decisionReason, color: "#1B2330", size: "STANDARD")))
                  }
                ),
                /* THE STORED ASSESSMENT, opened in place: the whole record,
                   identity opening included, exactly as triage wrote it. */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(
                    text: {
                      if(local!showAssessment, "Hide the full assessment ", "Read the full assessment "),
                      a!richTextIcon(icon: if(local!showAssessment, "angle-up", "angle-down"))
                    },
                    link: a!dynamicLink(saveInto: a!save(local!showAssessment, not(local!showAssessment))),
                    linkStyle: "STANDALONE",
                    size: "STANDARD", style: "STRONG"
                  )
                )
              })
            }
          ),
          a!cardLayout(
            showWhen: and(local!scored, local!showAssessment),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "STANDARD",
            contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(text: local!assessmentText, color: "#1B2330", size: "STANDARD")
            )
          ),

          /* ---- 3 · evidence at triage ----
             Stored with the decision; a later question never changes it. The
             panes follow the STORED mode, so a case triaged on one platform
             reads the same whatever the demo is set up with now. */
          a!richTextDisplayField(
            showWhen: and(local!scored, local!hasEvidence),
            labelPosition: "COLLAPSED",
            marginBelow: "LESS",
            value: a!richTextItem(text: "Evidence at triage", color: "#6E7885", size: "SMALL", style: "STRONG")
          ),
          /* BOTH: two panes side by side, Snowflake then Databricks. */
          a!columnsLayout(
            showWhen: and(local!scored, local!triMode = "BOTH"),
            alignVertical: "TOP", marginBelow: "NONE",
            columns: {
              a!columnLayout(contents: a!cardLayout(
                style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                contents: {
                  """ + pane_header("local!hPlat", "Cortex Agent", "Genie") + """,
                  """ + H_BLOCK + """
                }
              )),
              a!columnLayout(contents: a!cardLayout(
                style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                contents: {
                  """ + pane_header("local!dPlat", "Cortex Agent", "Genie") + """,
                  """ + D_BLOCK + """
                }
              ))
            }
          ),
          /* SNOWFLAKE or DATABRICKS: one full-width pane holding both
             findings; the other platform is named nowhere. */
          a!cardLayout(
            showWhen: and(local!scored, or(local!triMode = "SNOWFLAKE", local!triMode = "DATABRICKS")),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            contents: {
              """ + pane_header("local!triMode", "Cortex Agent", "Genie") + """,
              a!columnsLayout(
                alignVertical: "TOP", marginBelow: "NONE",
                columns: {
                  a!columnLayout(contents: """ + H_BLOCK + """),
                  a!columnLayout(contents: """ + D_BLOCK + """)
                }
              )
            }
          )
        }
      ),

"""

s = replace_once(s, "      /* ================= COLUMNS: main + rail ================= */\n",
                 CARD + "      /* ================= COLUMNS: main + rail ================= */\n")

# ---- 6 (cut first). ACTIVITY leaves the main column ----
act_marker = ",\n\n            /* ---- 6 · ACTIVITY"
assert s.count(act_marker) == 1
cut = s.index(act_marker)
end_marker = "\n          }),\n          a!columnLayout(width: \"MEDIUM_PLUS\""
assert s.count(end_marker) == 1
end = s.index(end_marker)
activity = s[cut + 3:end]  # from "            /* ---- 6 · ACTIVITY" to the card's closing ")"
assert activity.startswith("            /* ---- 6 · ACTIVITY") and activity.rstrip().endswith(")")
s = s[:cut] + s[end:]

# ---- 5. rail card 7a goes ----
a7 = "            /* ---- 7a · AGENT ASSESSMENT"
b7 = "            /* ---- 7b · TIMING"
assert s.count(a7) == 1 and s.count(b7) == 1
s = s[:s.index(a7)] + s[s.index(b7):]

# ---- 6. ACTIVITY goes into the rail after TIMING, before ASK ----
activity = activity.replace(
    "/* ---- 6 · ACTIVITY — the audit trail: events, and the notes people wrote ---- */",
    "/* ---- 6 · ACTIVITY — the audit trail: events, and the notes people wrote ----\n"
    "               In the rail under Timing from prompts/014 (it was at the foot of the\n"
    "               main column); each entry is a chip beside wrapping text, so it\n"
    "               reflows in the narrower column. */",
)
c7 = "            /* ---- 7c · ASK ABOUT THIS CASE"
assert s.count(c7) == 1
s = s[:s.index(c7)] + activity + ",\n\n" + s[s.index(c7):]

s = replace_once(
    s,
    "               PLACEMENT: immediately after the agent's assessment (7a) and its\n               timing (7b),",
    "               PLACEMENT (from prompts/014: last in the rail, after Timing and\n               Activity; the agent card above the columns replaced 7a). Before:\n               immediately after the agent's assessment (7a) and its\n               timing (7b),",
)

open(OUT, "w").write(s)
print("wrote", OUT, len(s), "bytes")
