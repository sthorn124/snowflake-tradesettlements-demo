#!/usr/bin/env python3
"""prompts/027: writes SO_caseDetail version 30 from the deployed version 29
(.work/p26/SO_caseDetail.sail) into .work/p27/SO_caseDetail.sail.

  Part 0  a page clock (local!clock) passed to SO_caseNextStep as facts.asOf
  Part 1  "What the agent checked · N sources · <run time>", pane labels as questions
  Part 2  the seller's pane as the exchange: our request, then the reply
  Part 5  chat height SHORT_PLUS, the fail reason in the context, BOTH's first question
  Part 6  the score bar: 10 cells of 10 points, the gate mark after the eighth

Every replacement asserts how many times its target occurs.
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / ".work/p26/SO_caseDetail.sail"
DST = ROOT / ".work/p27/SO_caseDetail.sail"
t = SRC.read_text()
MSG = "'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields."
SUBJECT = MSG + "{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject'"
BODY = MSG + "{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body'"
SENTON = MSG + "{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn'"


def sub(old, new, count=1):
    global t
    n = t.count(old)
    if n != count:
        sys.exit(f"expected {count} of {old[:80]!r}, found {n}")
    t = t.replace(old, new)


# ---------------------------------------------------------------- header
sub(""" * agent". Lag minutes are rounded, and a resolved case's lag is plain ink.
 */
a!localVariables(""", """ * agent". Lag minutes are rounded, and a resolved case's lag is plain ink.
 *
 * WHAT EACH BOX IS (prompts/027, 2026-12-18; mockups/approve_plan_form.html,
 * frame A). The evidence heading reads "What the agent checked · N sources ·
 * <the agent's run time>", and each pane's small label is the question it
 * answers. The seller's pane is the exchange: "We asked" (our DELIVERY_REQUEST,
 * sent when the case opened) above "<seller> replied" (the finding, as before),
 * each opening its message in place, then one muted line saying the Appian
 * agent read the reply. The chat is SHORT_PLUS tall, its context names the fail
 * reason, and in BOTH mode its first question asks whether the counterparty's
 * record backs up the prediction. The score bar has 10 cells of 10 points with
 * the gate mark after the eighth. A page clock (local!clock) re-reads with the
 * case row and goes to SO_caseNextStep as facts.asOf.
 */
a!localVariables(""")

# ---------------------------------------------------------------- Part 0: the clock
sub("""  local!krResolvedOn: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
""", """  local!krResolvedOn: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
  /* prompts/027: the page's clock for the next-step strip, re-read on the case
     row's test. SO_caseNextStep reads it as facts.asOf, so "Closing the case."
     turns into "Record the disposition." two minutes after Stock Loan Desk's
     reply without a reload, if the close has not happened by then. */
  local!clock: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    refreshInterval: if(
      and(
        local!krShort > 0,
        or(
          local!status = "In Remediation",
          and(
            local!status = "Resolved - Analyst",
            a!defaultValue(local!krResolvedOn, now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    value: now()
  ),
""")
sub("""        prefilled: and(not(a!isNullOrEmpty(local!stCode)), not(a!isNullOrEmpty(local!storedRemediation)))
      )
    )
  ),""", """        prefilled: and(not(a!isNullOrEmpty(local!stCode)), not(a!isNullOrEmpty(local!storedRemediation))),
        asOf: local!clock
      )
    )
  ),""")

# ---------------------------------------------------------------- Part 6: the score bar
sub("""  local!arCells: 20,
  local!arFill: tointeger(max({ 0, min({ local!arCells, tointeger(round(local!arCells * local!arScore /_26r9 100, 0)) }) })),
  local!arGateCell: tointeger(max({ 1, min({ local!arCells, tointeger(round(local!arCells * local!arGate /_26r9 100, 0)) }) })),
""", """  /* prompts/027: 10 cells of 10 points, filled to the score divided by 10 and
     rounded down; the gate mark is drawn AFTER the cell the gate ends (the
     eighth at 80), so the bar is 11 glyphs and fits a 1,260 px window. */
  local!arCells: 10,
  local!arFill: tointeger(max({ 0, min({ local!arCells, floor(local!arScore / 10) }) })),
  local!arGateAfter: tointeger(max({ 0, min({ local!arCells, floor(local!arGate / 10) }) })),
""")
sub("""                /* THE GLYPH BAR, with the gate drawn on the track: a native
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
                ),""", """                /* THE GLYPH BAR, with the gate drawn on the track: a native
                   progress bar cannot mark the gate. 10 cells and the gate
                   mark between the eighth and the ninth (prompts/027; 20 cells
                   were cut off with "…" at 1,260 px); preventWrapping so it
                   cannot break across lines. Position p is the gate mark when
                   p = gate + 1, otherwise a cell. */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  preventWrapping: true,
                  value: a!forEach(
                    items: enumerate(local!arCells + 1) + 1,
                    expression: a!localVariables(
                      local!cell: if(fv!item <= local!arGateAfter, fv!item, fv!item - 1),
                      a!richTextItem(
                        text: if(fv!item = local!arGateAfter + 1, "┃", "▇"),
                        color: if(fv!item = local!arGateAfter + 1, "#1B2330",
                          if(local!cell <= local!arFill, local!laneColor, "#E9EDF2"))
                      )
                    )
                  )
                ),""")

# ---------------------------------------------------------------- Part 2: the request message
sub("""  local!showReply: false,
""", """  local!showReply: false,
  local!showRequest: false,
""")
sub("""    items: { "STOCK_LOAN_NOTE", "SELLER_REPLY", "STOCK_LOAN_REPLY" },""",
    """    items: { "STOCK_LOAN_NOTE", "SELLER_REPLY", "STOCK_LOAN_REPLY", "DELIVERY_REQUEST" },""")
sub("""  local!slAt: if(local!slConfirmed, index(local!slReply, """ + SENTON + """, null), null),
""", """  local!slAt: if(local!slConfirmed, index(local!slReply, """ + SENTON + """, null), null),
  /* prompts/027: our delivery request to the seller, which SO_intakeRun sends
     when the case opens: the first box of the seller's pane. */
  local!request: index(local!msgOfKind, 4, null),
  local!requestOn: index(local!request, """ + SENTON + """, null),
""")

# ---------------------------------------------------------------- Part 1: heading and count
sub("""  local!twoRows: and(local!triMode = "BOTH", local!hasSeller, local!hasPast),
""", """  local!twoRows: and(local!triMode = "BOTH", local!hasSeller, local!hasPast),
  /* prompts/027: the panes the evidence block shows, for its heading. */
  local!evidenceCount: if(local!hasSeller, 1, 0) + if(local!hasPast, 1, 0) + if(local!triMode = "BOTH", 2, 1),
""")
sub("""            value: a!richTextItem(text: "Evidence at triage", color: "#6E7885", size: "SMALL", style: "STRONG")
          ),""", """            value: {
              a!richTextItem(text: "What the agent checked", color: "#1B2330", size: "SMALL", style: "STRONG"),
              a!richTextItem(
                text: " · " & local!evidenceCount & if(local!evidenceCount = 1, " source", " sources")
                  & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                color: "#6E7885", size: "SMALL"
              )
            }
          ),""")
sub('a!richTextItem(text: "Past cases", color: "#6E7885", size: "SMALL", style: "STRONG")',
    'a!richTextItem(text: "How did cases like this end before?", color: "#6E7885", size: "SMALL", style: "STRONG")', 3)
sub('a!richTextItem(text: "Counterparty history", color: "#6E7885", size: "SMALL", style: "STRONG")',
    'a!richTextItem(text: "How has this counterparty failed before?", color: "#6E7885", size: "SMALL", style: "STRONG")', 2)
sub('a!richTextItem(text: "Risk drivers", color: "#6E7885", size: "SMALL", style: "STRONG")',
    'a!richTextItem(text: "Why did the model flag this trade?", color: "#6E7885", size: "SMALL", style: "STRONG")', 2)

# ---------------------------------------------------------------- Part 2: the seller's pane
NEW_PANE = """a!cardLayout(
  style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
  decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
  contents: {
    a!richTextDisplayField(
      labelPosition: "COLLAPSED",
      marginBelow: "STANDARD",
      value: {
        a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
        a!richTextItem(text: " · Delivery check with the seller", color: "#6E7885", size: "STANDARD")
      }
    ),
    /* prompts/027, frame A: the exchange. First our request, which intake
       sent when the case opened; its body opens in place. */
    a!cardLayout(
      showWhen: not(a!isNullOrEmpty(local!request)),
      style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "LESS",
      contents: {
        a!sideBySideLayout(
          alignVertical: "MIDDLE", marginBelow: "NONE",
          items: {
            a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
              labelPosition: "COLLAPSED", marginBelow: "NONE",
              tags: a!tagItem(text: "SYS", backgroundColor: "#ECEFF3", textColor: "#4A5462")
            )),
            a!sideBySideItem(item: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: "We asked", color: "#454F5C", size: "SMALL", style: "STRONG"),
                a!richTextItem(
                  text: if(a!isNullOrEmpty(local!requestOn), "", " · " & text(local!requestOn, "d mmm hh:mm"))
                    & " · sent automatically when the case opened",
                  color: "#6E7885", size: "SMALL"
                )
              }
            ))
          }
        ),
        a!richTextDisplayField(
          labelPosition: "COLLAPSED",
          value: {
            a!richTextItem(text: index(local!request, """ + SUBJECT + """, ""), color: "#1B2330", size: "STANDARD"),
            char(10),
            a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
            a!richTextItem(
              text: if(local!showRequest, "Hide our request", "Read our request"),
              link: a!dynamicLink(saveInto: a!save(local!showRequest, not(local!showRequest))),
              linkStyle: "STANDALONE",
              size: "SMALL", style: "STRONG"
            )
          }
        ),
        a!richTextDisplayField(
          showWhen: local!showRequest,
          labelPosition: "COLLAPSED",
          marginAbove: "LESS",
          value: a!richTextItem(text: index(local!request, """ + BODY + """, ""), color: "#1B2330", size: "SMALL")
        )
      }
    ),
    /* Then the seller's reply: who replied and when, the finding the Appian
       agent read from it (headline and detail as before), and the message. */
    a!cardLayout(
      style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "NONE",
      contents: {
        a!sideBySideLayout(
          alignVertical: "MIDDLE", marginBelow: "NONE",
          items: {
            a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
              labelPosition: "COLLAPSED", marginBelow: "NONE",
              tags: a!tagItem(text: "EXT", backgroundColor: "#F2EEE6", textColor: "#5F5647")
            )),
            a!sideBySideItem(item: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: if(local!replyFrom = "", "The seller", local!replyFrom) & " replied", color: "#454F5C", size: "SMALL", style: "STRONG"),
                a!richTextItem(
                  showWhen: not(a!isNullOrEmpty(local!replyOn)),
                  text: " · " & text(local!replyOn, "d mmm hh:mm"),
                  color: "#6E7885", size: "SMALL"
                )
              }
            ))
          }
        ),
        a!richTextDisplayField(
          labelPosition: "COLLAPSED",
          value: {
            a!richTextItem(showWhen: local!s_fig <> "", text: local!s_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
            a!richTextItem(text: local!s_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
            a!richTextItem(showWhen: local!s_detail <> "", text: char(10) & local!s_detail, color: "#454F5C", size: "STANDARD"),
            a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: char(10) & "→ ", color: "#6E7885", size: "SMALL"),
            a!richTextItem(
              showWhen: not(a!isNullOrEmpty(local!reply)),
              text: if(local!showReply, "Hide the reply", "Read the reply"),
              link: a!dynamicLink(saveInto: a!save(local!showReply, not(local!showReply))),
              linkStyle: "STANDALONE",
              size: "SMALL", style: "STRONG"
            )
          }
        ),
        a!richTextDisplayField(
          showWhen: and(local!showReply, not(a!isNullOrEmpty(local!reply))),
          labelPosition: "COLLAPSED",
          marginAbove: "LESS",
          value: {
            a!richTextItem(text: index(local!reply, """ + SUBJECT + """, ""), color: "#1B2330", size: "SMALL", style: "STRONG"),
            char(10),
            a!richTextItem(text: index(local!reply, """ + BODY + """, ""), color: "#1B2330", size: "SMALL")
          }
        )
      }
    ),
    a!richTextDisplayField(
      labelPosition: "COLLAPSED",
      marginAbove: "LESS",
      value: a!richTextItem(
        text: if(local!hasPlan, "The Appian agent read the reply and built the plan from it.", "The Appian agent read the reply."),
        color: "#6E7885", size: "SMALL"
      )
    )
  }
)"""


def enclosing(text, pos, opener):
    i = pos
    while True:
        i = text.rfind(opener, 0, i)
        if i < 0:
            return None
        k = i + len(opener) - 1
        depth = 0
        while k < len(text):
            ch = text[k]
            if ch == '"':
                k = text.index('"', k + 1)
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0:
                    break
            k += 1
        if k > pos:
            return (i, k + 1)


def norm(s):
    return "\n".join(l.strip() for l in s.splitlines())


key = "\" · Seller's reply\""
spans = []
for m in re.finditer(re.escape(key), t):
    b = enclosing(t, m.start(), "a!cardLayout(")
    if b not in spans:
        spans.append(b)
if len(spans) != 3:
    sys.exit(f"expected 3 seller panes, found {len(spans)}")
if len({norm(t[a:b]) for a, b in spans}) != 1:
    sys.exit("the three seller panes differ")
for a, b in sorted(spans, reverse=True):
    line_start = t.rfind("\n", 0, a) + 1
    indent = " " * (a - line_start)
    lines = NEW_PANE.split("\n")
    new = lines[0] + "".join("\n" + (indent + l if l else l) for l in lines[1:])
    t = t[:a] + new + t[b:]
for gone in ("text: \" · Seller's reply\"", "text: \"Seller's reply\"", "read by the Appian agent", "Read the message"):
    if gone in t:
        sys.exit(f"left behind: {gone}")

# ---------------------------------------------------------------- Part 5: the chat
sub("""    & ", desk " & a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', ""), "")
""", """    & ", desk " & a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', ""), "")
    & ", fail reason " & lower(index(local!fr, "label", ""))
""")
sub("""  local!chatWelcome: "Ask your own question, or try one of these:"
    & if(""", """  local!chatWelcome: "Ask your own question, or try one of these:"
    /* prompts/027: in BOTH mode the first question asks for the two platforms
       side by side, the prediction (Databricks) against the record
       (Snowflake). The other two modes keep their lists. */
    & if(
      local!chatMode = "BOTH",
      char(10) & "Does " & if(
        local!chatCpty = "",
        "this counterparty's",
        local!chatCpty & if(right(local!chatCpty, 1) = "s", "'", "'s")
      ) & " record back up this prediction?",
      ""
    )
    & if(""")
sub("""                    height: "MEDIUM",""", """                    height: "SHORT_PLUS",""", 3)

DST.write_text(t)
print(f"wrote {DST.relative_to(ROOT)} ({t.count(chr(10)) + 1} lines)")
