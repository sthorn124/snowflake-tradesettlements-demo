#!/usr/bin/env python3
"""prompts/015 Part 2: the agent card's chat half on SO_caseDetail.

Reads SO_caseDetail version 21 (the source deployed by prompts/014) and writes
version 22:
  - part 4 of the agent card, at its foot on every case: a tray holding the
    follow-up chat (a!agentChatField on the chat agent of SO_triageAgentMode)
    and "Sources for the latest answer", one card per platform the mode uses;
  - the Ask card (rule!SO_askPanel) leaves the rail, which then holds Timing
    and Activity. SO_askPanel itself is untouched: the Supervisor page uses it.

With --probe it writes the throwaway probe copy instead: the same source with
the chat's page variables taken from rule inputs (probeMode, probeSf, probeDb,
probeAt), so testInterface can render each state of the source cards.

Usage: p15_tray_patch.py <v21 source> <output> [--probe]
"""
import sys

src_path, out_path = sys.argv[1], sys.argv[2]
probe = "--probe" in sys.argv[3:]
s = open(src_path, encoding="utf-8").read()


def replace_once(text, old, new, what):
    n = text.count(old)
    if n != 1:
        sys.exit(f"anchor '{what}' found {n} times, expected 1")
    return text.replace(old, new)


AGENT_SF = "'agent!{45136da2-b5cc-4d46-9ca4-011899849ad9}SO_AskAgentSnowflake'"
AGENT_DB = "'agent!{be5142b0-da31-4e46-a242-d707d320d0e3}SO_AskAgentDatabricks'"
AGENT_BOTH = "'agent!{23fc8111-f54c-493b-9641-c112a0c945d6}SO_AskAgentBoth'"
TRADE_ID = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'"
DESK = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk'"

# ---------------------------------------------------------------- header comment
s = replace_once(
    s,
    " * There is no Appian logo: no such document is in SO Artifacts (read\n"
    " * 2026-12-14), so part 1 starts with the words. The header row's values carry\n"
    " * no platform mark from this version; Activity moved into the rail under Timing.\n",
    " * There is no Appian logo: no such document is in SO Artifacts (read\n"
    " * 2026-12-14 and again 2026-12-15), so part 1 starts with the words. The header\n"
    " * row's values carry no platform mark; Activity sits in the rail under Timing.\n"
    " * PART 4 (prompts/015, version 22), at the foot of the card on every case: a\n"
    " * tray with the follow-up chat on the left and \"Sources for the latest answer\"\n"
    " * on the right. The chat agent follows SO_triageAgentMode: SO_AskAgentSnowflake,\n"
    " * SO_AskAgentDatabricks or SO_AskAgentBoth. Each hands back one Text output per\n"
    " * platform it asks (snowflakeFinding, databricksFinding): \"none\" when it did not\n"
    " * ask that platform, \"unavailable\" when the platform did not answer, otherwise\n"
    " * one line per question, \"<Label>: <Headline>. <Detail>.\" The page saves them and\n"
    " * the time into page variables; they are gone on reload and never touch the\n"
    " * stored evidence of part 3. A source card carries no table and no record link:\n"
    " * for a free question the table would be the agent's guess. The Ask card left\n"
    " * the rail in this version; SO_askPanel stays for the Supervisor page.\n",
    "header comment",
)

# ---------------------------------------------------------------- page variables
if probe:
    mode_expr = "upper(trim(a!defaultValue(ri!probeMode, rule!SO_triageAgentMode())))"
    sf_init, db_init, at_init = "ri!probeSf", "ri!probeDb", "ri!probeAt"
else:
    mode_expr = "upper(trim(a!defaultValue(rule!SO_triageAgentMode(), \"SNOWFLAKE\")))"
    sf_init = db_init = at_init = "null"

locals_block = f'''
  /* ---- the agent card, part 4: the follow-up chat (prompts/015) ----
     The chat agent follows SO_triageAgentMode: the platform whose triage agent
     runs now, so the chat and the next triage ask the same platforms. The
     outputs and the time they arrived are page variables: a reload clears
     them, and they never touch the evidence stored at triage. */
  local!chatMode: {mode_expr},
  local!chatPlatforms: a!match(
    value: local!chatMode,
    equals: "BOTH", then: {{ "SNOWFLAKE", "DATABRICKS" }},
    equals: "DATABRICKS", then: {{ "DATABRICKS" }},
    default: {{ "SNOWFLAKE" }}
  ),
  local!chatSf: {sf_init},
  local!chatDb: {db_init},
  local!chatAt: {at_init},
  local!chatCpty: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), ""),
  /* The context is the line the Ask card composed, ending with the
     prediction's risk tier and fail probability. */
  local!chatContext: "For context, the case in front of me is trade "
    & a!defaultValue(index(local!c, {TRADE_ID}, ""), "")
    & " (" & a!defaultValue(index(local!c, local!dr_case_instrument_ticker, ""), "") & "), asset class "
    & rule!SO_assetClassDisplay(assetClass: local!ac)
    & ", notional " & rule!SO_fmtMoney(amount: local!notional, currency: local!ccy, compact: true)
    & ", counterparty " & if(local!chatCpty = "", "unknown", local!chatCpty)
    & ", desk " & a!defaultValue(index(local!c, {DESK}, ""), "")
    & ", risk tier " & a!defaultValue(index(local!c, local!dr_case_prediction_riskTier, ""), "unknown")
    & ", fail probability " & if(a!isNullOrEmpty(local!prob), "unknown", tointeger(round(100 * local!prob, 0)) & "%") & ".",
  /* The welcome: the scripted question, then the Ask card's first two
     questions as it composed them. */
  local!chatWelcome: "Ask your own question, or try one of these:"
    & char(10) & "How unusual is this trade?"
    & char(10) & "How does " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & "'s settlement fail rate compare with the rest of the book?"
    & char(10) & "What are the most common fail reasons for " & rule!SO_assetClassDisplay(assetClass: local!ac) & " trades?",
'''

s = replace_once(
    s,
    "\n  a!formLayout(\n    backgroundColor: \"#F3F5F8\",",
    locals_block + "\n  a!formLayout(\n    backgroundColor: \"#F3F5F8\",",
    "formLayout start",
)


# ---------------------------------------------------------------- the tray
def chat_field(mode, agent, saves):
    return f'''                  a!agentChatField(
                    showWhen: local!chatMode = "{mode}",
                    agent: {agent},
                    inputs: {{ context: local!chatContext }},
                    title: "Ask a follow-up",
                    placeholder: "Your question",
                    welcomeMessage: local!chatWelcome,
                    showSessionPicker: false,
                    height: "MEDIUM",
                    shape: "SEMI_ROUNDED",
                    showBorder: true,
                    outputsSaveInto: {{
{saves}
                      a!save(local!chatAt, now())
                    }}
                  )'''


SAVE_SF = '                      a!save(local!chatSf, index(save!value, "snowflakeFinding", null)),'
SAVE_DB = '                      a!save(local!chatDb, index(save!value, "databricksFinding", null)),'

tray = f'''
          /* ---- 4 · the follow-up chat and the sources of its latest answer ----
             On every case, scored or not. The chat on the left (3X), the
             source cards on the right (2X): the chat field is allowed in a
             column, not in a side-by-side layout. ONE chat field shows, the
             one for SO_triageAgentMode; the other two are hidden and so not
             evaluated. Each saves only the outputs its agent has.
             A CARD CANNOT SHOW "ASKING": the page hears nothing until the run
             ends, so while the agent works the cards still show the last
             answer, or "Standing by". */
          a!cardLayout(
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            marginAbove: "STANDARD",
            contents: a!columnsLayout(
              alignVertical: "TOP", marginBelow: "NONE",
              columns: {{
                a!columnLayout(width: "3X", contents: {{
{chat_field("SNOWFLAKE", AGENT_SF, SAVE_SF)},
{chat_field("DATABRICKS", AGENT_DB, SAVE_DB)},
{chat_field("BOTH", AGENT_BOTH, SAVE_SF + chr(10) + SAVE_DB)}
                }}),
                a!columnLayout(width: "2X", contents: {{
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "LESS",
                    value: a!richTextItem(text: "Sources for the latest answer", color: "#6E7885", size: "SMALL", style: "STRONG")
                  ),
                  /* One card per platform the mode uses, Snowflake first. The
                     saved output decides the state: empty or "none" is Standing
                     by, "unavailable" is No answer, anything else is Live, one
                     finding per line, "<Label>: <Headline>. <Detail>." The
                     finding is drawn as the evidence panes draw one: the label
                     small, the headline with its leading figure large, the
                     detail under it. A line with no label or no leading figure
                     shows whole. No table and no record link: for a free
                     question the table would be the agent's guess. */
                  a!forEach(
                    items: local!chatPlatforms,
                    expression: a!localVariables(
                      local!sc_isSf: fv!item = "SNOWFLAKE",
                      local!sc_raw: trim(a!defaultValue(if(local!sc_isSf, local!chatSf, local!chatDb), "")),
                      local!sc_norm: lower(trim(stripwith(local!sc_raw, "."))),
                      local!sc_state: if(
                        or(local!sc_raw = "", local!sc_norm = "none"), "STANDBY",
                        if(local!sc_norm = "unavailable", "NOANSWER", "LIVE")
                      ),
                      local!sc_time: if(a!isNullOrEmpty(local!chatAt), "", " · " & text(local!chatAt, "hh:mm")),
                      local!sc_split: if(
                        local!sc_state <> "LIVE",
                        {{}},
                        a!forEach(
                          items: split(substitute(local!sc_raw, char(13), ""), char(10)),
                          expression: trim(fv!item)
                        )
                      ),
                      local!sc_lines: if(
                        a!isNullOrEmpty(local!sc_split),
                        {{}},
                        index(local!sc_split, where(len(local!sc_split) > 0), {{}})
                      ),
                      a!cardLayout(
                        style: "#FFFFFF", showBorder: true, padding: "STANDARD", shape: "SEMI_ROUNDED",
                        marginBelow: "STANDARD",
                        decorativeBarPosition: "TOP",
                        decorativeBarColor: if(local!sc_isSf, "#29B5E8", "#FF3621"),
                        contents: {{
                          a!sideBySideLayout(
                            alignVertical: "MIDDLE", marginBelow: "STANDARD",
                            items: {{
                              a!sideBySideItem(item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: {{
                                  rule!SO_snowflakeMark(showWhen: local!sc_isSf),
                                  rule!SO_databricksMark(showWhen: not(local!sc_isSf)),
                                  a!richTextItem(text: if(local!sc_isSf, " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(text: if(local!sc_isSf, " · Cortex Agent", " · Genie"), color: "#6E7885", size: "STANDARD")
                                }}
                              )),
                              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                labelPosition: "COLLAPSED", align: "END", marginBelow: "NONE",
                                tags: a!match(
                                  value: local!sc_state,
                                  equals: "LIVE", then: a!tagItem(text: "Live" & local!sc_time, backgroundColor: "#E9F5F1", textColor: "#17715B"),
                                  equals: "NOANSWER", then: a!tagItem(text: "No answer" & local!sc_time, backgroundColor: "#FCF3E3", textColor: "#96590A"),
                                  default: a!tagItem(text: "Standing by", backgroundColor: "#EEF1F5", textColor: "#4A5462")
                                )
                              ))
                            }}
                          ),
                          a!richTextDisplayField(
                            showWhen: local!sc_state = "STANDBY",
                            labelPosition: "COLLAPSED",
                            value: a!richTextItem(
                              text: if(
                                local!chatMode = "BOTH",
                                if(local!sc_isSf, "Answers on trades and settlement history.", "Answers on fail predictions."),
                                "Answers on trades, settlement history and fail predictions."
                              ),
                              color: "#454F5C", size: "STANDARD"
                            )
                          ),
                          a!richTextDisplayField(
                            showWhen: local!sc_state = "NOANSWER",
                            labelPosition: "COLLAPSED",
                            value: a!richTextItem(
                              text: if(local!sc_isSf, "Snowflake", "Databricks") & " did not return an answer to this question.",
                              color: "#454F5C", size: "STANDARD"
                            )
                          ),
                          a!forEach(
                            items: local!sc_lines,
                            expression: a!localVariables(
                              local!f_line: fv!item,
                              local!f_colon: find(": ", local!f_line),
                              local!f_hasLabel: and(local!f_colon > 1, local!f_colon <= 41),
                              local!f_label: if(local!f_hasLabel, left(local!f_line, local!f_colon - 1), ""),
                              local!f_body: if(local!f_hasLabel, trim(mid(local!f_line, local!f_colon + 2, len(local!f_line))), local!f_line),
                              local!f_cut: find(". ", local!f_body),
                              local!f_head: if(
                                local!f_cut > 0,
                                left(local!f_body, local!f_cut - 1),
                                if(right(local!f_body, 1) = ".", left(local!f_body, len(local!f_body) - 1), local!f_body)
                              ),
                              local!f_detail: if(local!f_cut > 0, trim(mid(local!f_body, local!f_cut + 2, len(local!f_body))), ""),
                              local!f_top: find(" is the top driver", local!f_head),
                              local!f_first: index(split(local!f_head, " "), 1, ""),
                              local!f_isNum: and(
                                len(local!f_first) > 0,
                                len(stripwith(local!f_first, "0123456789,.%")) = 0
                              ),
                              local!f_fig: if(
                                local!f_top > 0,
                                left(local!f_head, local!f_top - 1),
                                if(local!f_isNum, local!f_first, "")
                              ),
                              local!f_rest: if(
                                local!f_fig = "",
                                local!f_head,
                                right(local!f_head, len(local!f_head) - len(local!f_fig))
                              ),
                              /* A line with no label or no figure shows whole, as written. */
                              local!f_whole: or(not(local!f_hasLabel), local!f_fig = ""),
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginBelow: "STANDARD",
                                value: {{
                                  a!richTextItem(showWhen: local!f_whole, text: local!f_line, color: "#1B2330", size: "STANDARD"),
                                  a!richTextItem(showWhen: not(local!f_whole), text: local!f_label & char(10), color: "#6E7885", size: "SMALL", style: "STRONG"),
                                  a!richTextItem(showWhen: not(local!f_whole), text: local!f_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(showWhen: not(local!f_whole), text: local!f_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: and(not(local!f_whole), local!f_detail <> ""), text: char(10) & local!f_detail, color: "#454F5C", size: "STANDARD")
                                }}
                              )
                            )
                          ),
                          a!richTextDisplayField(
                            showWhen: local!sc_state = "LIVE",
                            labelPosition: "COLLAPSED",
                            value: {{
                              a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: if(local!sc_isSf, " · asked of the Cortex agent", " · asked of Genie"), color: "#6E7885", size: "SMALL")
                            }}
                          )
                        }}
                      )
                    )
                  )
                }})
              }}
            )
          )'''

s = replace_once(
    s,
    "\n          )\n        }\n      ),\n\n      /* ================= COLUMNS: main + rail ================= */",
    "\n          )," + tray + "\n        }\n      ),\n\n      /* ================= COLUMNS: main + rail ================= */",
    "agent card end",
)

# ---------------------------------------------------------------- Ask card out of the rail
start_anchor = ",\n\n            /* ---- 7c · ASK ABOUT THIS CASE"
end_anchor = 'placeholder: "Ask about this counterparty, this instrument, or the book…"\n            )'
if s.count(start_anchor) != 1 or s.count(end_anchor) != 1:
    sys.exit("Ask card anchors not unique")
a = s.index(start_anchor)
b = s.index(end_anchor) + len(end_anchor)
s = s[:a] + s[b:]

open(out_path, "w", encoding="utf-8").write(s)
print(f"wrote {out_path} ({'probe' if probe else 'version 22'}), {s.count(chr(10)) + 1} lines")
