#!/usr/bin/env python3
"""prompts/032: the watchlist grid fits its width; the case screen's agent card
says what happened and collapses what the agent checked.

Reads the live sources saved at the start of the session (.work/p32/live_*.sail)
and writes the new ones beside them (.work/p32/SO_*.sail). Every edit is an
exact replacement of a text that must occur once (or a slice between two
markers that must each occur once), so a source that has moved since the
session read it stops the script instead of being patched blind.

  SO_analystWatchlist  Part 1: no preventWrapping on the Fail risk cell (both
                       queues) or the Agent cell (Needs your action); every
                       column of both queues on relative widths
  SO_caseDetail        Part 2: WHAT HAPPENED under the card's first line; the
                       evidence becomes one line that opens a stack of cards

usage: p32_patch.py
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
P32 = os.path.join(HERE, "..", "p32")


def rd(name):
    return open(os.path.join(P32, name), encoding="utf-8").read()


def wr(name, text):
    open(os.path.join(P32, name), "w", encoding="utf-8").write(text)


def rep(src, old, new, label):
    n = src.count(old)
    if n != 1:
        sys.exit(f"{label}: expected 1 occurrence, found {n}:\n{old[:300]}")
    return src.replace(old, new)


def between(src, start, end, label):
    """(before, middle, after) around the one occurrence of start ... end."""
    if src.count(start) != 1 or src.count(end) != 1:
        sys.exit(f"{label}: markers not unique ({src.count(start)}, {src.count(end)})")
    i = src.index(start)
    j = src.index(end)
    if j < i:
        sys.exit(f"{label}: end marker before start marker")
    return src[:i], src[i:j], src[j:]


# ================================================================ watchlist
WIDTH_NOTE = """                    /* COLUMN WIDTHS (prompts/032): ALL RELATIVE, never a
                       fixed width beside them and never AUTO beside weighted
                       widths (the docs, Grid Column). Seven fixed NARROW_PLUS
                       and NARROW columns came to about 1,024 px before the
                       Instrument column took its share, against roughly
                       1,000 px of grid at 1,440 with the preview panel open, so
                       the grid scrolled sideways. Relative widths share what
                       the grid has. Budgeted from the longest unbroken word
                       each column must seat, header included, at about 32 px
                       a unit on a 1,000 px grid (estimates, not measurements):
                       Trade "TRD9DEMO01" bold, one line (4X) · Instrument, the
                       instrument's name, which wraps (5X) · Counterparty its
                       header and "Securities" (4X) · Value "18.7M" (3X) ·
                       Fail risk the bar of ten cells (4X) · Agent the score bar
                       of eleven (4X) · Cutoff "1h 43m" (3X) · Next step
                       "disposition", "Unassigned" (4X). Each bar now sits on
                       its own line: no preventWrapping on those cells. The
                       Escalated queue takes the same first five widths, so its
                       edges line up with this one; Escalation takes 8X and
                       Status 3X. Whether each bar keeps one line and nothing
                       scrolls at the presenter's width is a browser check. */
"""


def watchlist():
    s = rd("live_SO_analystWatchlist.sail")

    # the needs grid and the escalated grid, each patched inside its own slice
    pre, needs, post = between(
        s,
        'emptyGridMessage: "Nothing needs your action.',
        "                    pageSize: 50,\n                    selectable: true,",
        "needs grid",
    )
    needs = rep(needs, """                          align: "RIGHT",
                          preventWrapping: true
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "NARROW_PLUS\"""", """                          align: "RIGHT"
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "4X\"""", "needs fail risk")
    needs = rep(needs, """                          tooltip: if(index(fv!row, "agentHeld", false), index(fv!row, "agentTip", ""), null),
                          preventWrapping: index(fv!row, "agentHeld", false),
""", """                          tooltip: if(index(fv!row, "agentHeld", false), index(fv!row, "agentTip", ""), null),
""", "needs agent preventWrapping")
    needs = rep(needs, """                        sortField: "agentLine",
                        width: "NARROW_PLUS\"""", """                        sortField: "agentLine",
                        width: "4X\"""", "needs agent width")
    needs = rep(needs, """                        sortField: "tradeId",
                        width: "NARROW_PLUS\"""", """                        sortField: "tradeId",
                        width: "4X\"""", "needs trade")
    needs = rep(needs, """                        sortField: "ticker",
                        width: "AUTO\"""", """                        sortField: "ticker",
                        width: "5X\"""", "needs instrument")
    needs = rep(needs, """                        sortField: "counterparty",
                        width: "NARROW_PLUS\"""", """                        sortField: "counterparty",
                        width: "4X\"""", "needs counterparty")
    needs = rep(needs, """                        sortField: "notional",
                        align: "END",
                        width: "NARROW\"""", """                        sortField: "notional",
                        align: "END",
                        width: "3X\"""", "needs value")
    needs = rep(needs, """                        backgroundColor: index(fv!row, "cutoffTint", "NONE"),
                        width: "NARROW\"""", """                        backgroundColor: index(fv!row, "cutoffTint", "NONE"),
                        width: "3X\"""", "needs cutoff")
    needs = rep(needs, """                        sortField: "nextShort",
                        width: "NARROW_PLUS\"""", """                        sortField: "nextShort",
                        width: "4X\"""", "needs next step")
    needs = rep(needs, """                    data: local!needsVisible,
                    columns: {
""", """                    data: local!needsVisible,
""" + WIDTH_NOTE + """                    columns: {
""", "needs width note")
    s = pre + needs + post

    pre, esc, post = between(
        s,
        'emptyGridMessage: "Nothing escalated.",',
        "                    pageSize: 25,\n                    selectable: false,",
        "escalated grid",
    )
    esc = rep(esc, """                          align: "RIGHT",
                          preventWrapping: true
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "NARROW\"""", """                          align: "RIGHT"
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "4X\"""", "esc fail risk")
    esc = rep(esc, """                        sortField: "tradeId",
                        width: "NARROW_PLUS\"""", """                        sortField: "tradeId",
                        width: "4X\"""", "esc trade")
    esc = rep(esc, """                        sortField: "ticker",
                        width: "AUTO\"""", """                        sortField: "ticker",
                        width: "5X\"""", "esc instrument")
    esc = rep(esc, """                        sortField: "counterparty",
                        width: "NARROW_PLUS\"""", """                        sortField: "counterparty",
                        width: "4X\"""", "esc counterparty")
    esc = rep(esc, """                        sortField: "notional",
                        align: "END",
                        width: "NARROW\"""", """                        sortField: "notional",
                        align: "END",
                        width: "3X\"""", "esc value")
    esc = rep(esc, """                        sortField: "escLine",
                        width: "MEDIUM\"""", """                        sortField: "escLine",
                        width: "8X\"""", "esc escalation")
    esc = rep(esc, """                        sortField: "statusLabel",
                        width: "NARROW\"""", """                        sortField: "statusLabel",
                        width: "3X\"""", "esc status")
    esc = rep(esc, """                    data: local!escalated,
                    columns: {
""", """                    data: local!escalated,
                    /* COLUMN WIDTHS (prompts/032): relative, the Needs your
                       action queue's first five, so the two queues' edges line
                       up; see the note there. Its Fail risk was NARROW, too
                       narrow for the ten-cell bar on a line of its own. */
                    columns: {
""", "esc width note")
    s = pre + esc + post

    s = rep(s, """ * NEEDS YOUR ACTION IS ORDERED BY PRIORITY (2026-11-13).""",
""" * THE GRID FITS ITS WIDTH (prompts/032, 2026-12-18). Scott: the grid scrolled
 * sideways. The Fail risk and Agent cells had preventWrapping with their bar
 * after a line break, which pulls the bar onto the number's line and makes the
 * cell one long unbroken line; without it each bar sits on its own line. Every
 * column of both queues is on a relative width, budgeted from the longest word
 * it must seat (the note at the Needs your action grid).
 *
 * NEEDS YOUR ACTION IS ORDERED BY PRIORITY (2026-11-13).""", "watchlist header")
    wr("SO_analystWatchlist.sail", s)


# ================================================================ case screen
MSG = "'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields."
M_FROM = MSG + "{435119be-9af6-4966-908a-9472258fd8ce}fromName'"
M_TO = MSG + "{a54ffed1-ddaf-4902-9acd-b6a48bffddcc}toName'"
M_SUBJ = MSG + "{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject'"
M_BODY = MSG + "{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body'"
M_ON = MSG + "{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn'"
EV = "'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History"
EV_TS = EV + ".fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp'"
EV_NAME = EV + ".relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName'"

WHAT_LOCALS = f"""
  /* ---- WHAT HAPPENED (prompts/032) ----
     One line per step, oldest first, each from a stored fact: the Case
     Created event (found by its type's name in the events this page reads,
     newest first, so the last match is the first), our DELIVERY_REQUEST, the
     seller's SELLER_REPLY with the first two sentences of the stored finding,
     and the agent's run. A line whose fact is missing is left out. */
  local!showExchange: false,
  local!showEvidence: false,
  local!evNames: if(
    a!isNullOrEmpty(local!events),
    {{""}},
    a!forEach(items: local!events, expression: tostring(index(fv!item, {EV_NAME}, "")))
  ),
  local!openedIdx: wherecontains("Case Created", local!evNames),
  local!openedAt: if(
    length(local!openedIdx) = 0,
    null,
    index(index(local!events, index(local!openedIdx, length(local!openedIdx), 0), null), {EV_TS}, null)
  ),
  local!requestTo: a!defaultValue(index(local!request, {M_TO}, ""), ""),
  local!s_parts: if(local!s_raw = "", {{""}}, split(local!s_raw, ". ")),
  local!s_two: if(
    local!s_raw = "",
    "",
    a!localVariables(
      local!t: joinarray(index(local!s_parts, if(length(local!s_parts) >= 2, {{1, 2}}, {{1}}), {{}}), ". "),
      if(right(local!t, 1) = ".", local!t, local!t & ".")
    )
  ),
  local!wh1: if(
    or(a!isNullOrEmpty(local!openedAt), a!isNullOrEmpty(local!prob)),
    "",
    "Case opened. " & local!platPred & " scored the trade " & tointeger(round(100 * local!prob, 0))
      & "% likely to fail (" & index(local!c, local!dr_case_prediction_riskTier, "") & ")."
  ),
  local!wh2: if(
    a!isNullOrEmpty(local!request),
    "",
    "We asked " & if(local!requestTo = "", "the seller", local!requestTo)
      & " to confirm delivery. Sent automatically when the case opened."
  ),
  local!wh3: if(
    a!isNullOrEmpty(local!reply),
    "",
    if(local!replyFrom = "", "The seller", local!replyFrom) & " replied"
      & if(local!s_two = "", ".", ": " & local!s_two)
  ),
  /* "the plan below" only where the card shows a plan; a reply with no plan
     reads as any other assessed case. */
  local!wh4: if(
    or(not(local!scored), a!isNullOrEmpty(local!assessmentAt)),
    "",
    if(
      and(not(a!isNullOrEmpty(local!reply)), local!hasPlan),
      "The Appian agent read the reply and proposed the plan below.",
      "The Appian agent assessed the case and proposed the fix below."
    )
  ),
  local!whAny: or(local!wh1 <> "", local!wh2 <> "", local!wh3 <> "", local!wh4 <> ""),
  local!exchange: if(
    a!isNullOrEmpty(local!reply),
    {{}},
    if(a!isNullOrEmpty(local!request), {{local!reply}}, {{local!request, local!reply}})
  ),
"""


def tline(cond, at, text, last=False):
    """One step of WHAT HAPPENED: the time (SMALL, muted), two spaces, the
    sentence (STANDARD, ink). Each line starts on a new paragraph."""
    return f"""              a!richTextItem(
                showWhen: {cond},
                text: char(10) & if(a!isNullOrEmpty({at}), "", text({at}, "hh:mm") & "  "),
                color: "#6E7885", size: "SMALL"
              ),
              a!richTextItem(showWhen: {cond}, text: {text}, color: "#1B2330", size: "STANDARD"),
"""


WHAT_BLOCK = """
          /* ---- WHAT HAPPENED (prompts/032) ----
             Directly under the card's first line: what happened on this case,
             oldest first, before what the agent proposes. The exchange with
             the seller opens in place under the reply's line. */
          a!richTextDisplayField(
            showWhen: local!whAny,
            labelPosition: "COLLAPSED",
            marginBelow: if(or(local!wh4 <> "", and(local!showExchange, length(local!exchange) > 0)), "NONE", "STANDARD"),
            value: {
              a!richTextItem(text: "WHAT HAPPENED", color: "#6E7885", size: "SMALL", style: "STRONG"),
""" + tline('local!wh1 <> ""', "local!openedAt", "local!wh1") \
    + tline('local!wh2 <> ""', "local!requestOn", "local!wh2") \
    + tline('local!wh3 <> ""', "local!replyOn", "local!wh3") + """              a!richTextItem(showWhen: local!wh3 <> "", text: "  → ", color: "#6E7885", size: "STANDARD"),
              a!richTextItem(
                showWhen: local!wh3 <> "",
                text: if(local!showExchange, "Hide the exchange", "Read the exchange"),
                link: a!dynamicLink(saveInto: a!save(local!showExchange, not(local!showExchange))),
                linkStyle: "STANDALONE",
                size: "STANDARD", style: "STRONG"
              )
            }
          ),
          /* The exchange: our request and the seller's reply, oldest first,
             each as "<from> → <to> · <time>", its subject and its body. */
          a!cardLayout(
            showWhen: and(local!showExchange, length(local!exchange) > 0),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            marginAbove: "LESS", marginBelow: if(local!wh4 <> "", "LESS", "STANDARD"),
            contents: a!forEach(
              items: local!exchange,
              expression: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: if(fv!isLast, "NONE", "STANDARD"),
                value: {
                  a!richTextItem(
                    text: a!defaultValue(index(fv!item, """ + M_FROM + """, ""), "")
                      & " → " & a!defaultValue(index(fv!item, """ + M_TO + """, ""), "")
                      & if(
                        a!isNullOrEmpty(index(fv!item, """ + M_ON + """, null)),
                        "",
                        " · " & text(index(fv!item, """ + M_ON + """, null), "hh:mm")
                      ),
                    color: "#6E7885", size: "SMALL"
                  ),
                  char(10),
                  a!richTextItem(text: index(fv!item, """ + M_SUBJ + """, ""), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: index(fv!item, """ + M_BODY + """, ""), color: "#1B2330", size: "STANDARD")
                }
              )
            )
          ),
          a!richTextDisplayField(
            showWhen: local!wh4 <> "",
            labelPosition: "COLLAPSED",
            marginBelow: "STANDARD",
            value: {
              a!richTextItem(
                text: if(a!isNullOrEmpty(local!assessmentAt), "", text(local!assessmentAt, "hh:mm") & "  "),
                color: "#6E7885", size: "SMALL"
              ),
              a!richTextItem(text: local!wh4, color: "#1B2330", size: "STANDARD")
            }
          ),
"""


def finding(question, none, fig, rest, detail):
    """A finding as the panes showed it: the question, then the headline with
    its figure, then the detail; "No answer at triage." when there is none."""
    if none is None:
        body = f"""                    a!richTextItem(showWhen: {fig} <> "", text: {fig}, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                    a!richTextItem(text: {rest}, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                    a!richTextItem(showWhen: {detail} <> "", text: char(10) & {detail}, color: "#454F5C", size: "STANDARD")"""
    else:
        body = f"""                    if(
                      {none},
                      a!richTextItem(text: "No answer at triage.", color: "#6E7885", size: "STANDARD"),
                      {{
                        a!richTextItem(showWhen: {fig} <> "", text: {fig}, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                        a!richTextItem(text: {rest}, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(showWhen: {detail} <> "", text: char(10) & {detail}, color: "#454F5C", size: "STANDARD")
                      }}
                    )"""
    return f"""                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginBelow: "NONE",
                  value: {{
                    a!richTextItem(text: "{question}", color: "#6E7885", size: "SMALL", style: "STRONG"),
                    char(10),
{body}
                  }}
                )"""


def where(words, link_text, link):
    """The lineage as one muted line: "Where from: <words> · → <link>"."""
    return f"""                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginAbove: "LESS",
                  value: {{
                    a!richTextItem(text: "Where from: " & {words} & " · → ", color: "#6E7885", size: "SMALL"),
                    a!richTextItem(
                      text: {link_text},
                      link: {link},
                      linkStyle: "STANDALONE",
                      size: "SMALL", style: "STRONG"
                    )
                  }}
                )"""


HIST = finding("How has this counterparty failed before?", "local!h_none", "local!h_fig", "local!h_rest", "local!h_detail") + ",\n" + where(
    "local!hLineage & \" · \" & local!hTable",
    "a!defaultValue(index(local!c, local!dr_case_counterparty_name, \"\"), \"Counterparty\")",
    "if(a!isNullOrEmpty(local!cptyId), null, a!recordLink(recordType: local!hRt, identifier: local!cptyId))")
DRIV = finding("Why did the model flag this trade?", "local!d_none", "local!d_fig", "local!d_rest", "local!d_detail") + ",\n" + where(
    "local!dLineage & \" · \" & local!dTable",
    "\"Prediction \" & local!tradeIdVal",
    "if(a!isNullOrEmpty(local!tradeIdVal), null, a!recordLink(recordType: local!dRt, identifier: local!tradeIdVal))")


def header(mark, name, sub):
    return f"""                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginBelow: "LESS",
                  value: {{
{mark}                    a!richTextItem(text: "{name}", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                    a!richTextItem(text: " · {sub}", color: "#6E7885", size: "STANDARD")
                  }}
                )"""


PAST_WHERE = where(
    "\"read live from this desk's closed cases · SO Past Case · \" & local!p_cpty & \" · \" & local!p_reason",
    "if(local!showPast, \"Hide the \", \"See the \") & local!pastCount & \" cases\"",
    "a!dynamicLink(saveInto: a!save(local!showPast, not(local!showPast)))")
SNOW_MARK = "                    rule!SO_snowflakeMark(showWhen: true),\n"
DB_MARK = "                    rule!SO_databricksMark(showWhen: true),\n"
OPEN = "and(local!scored, local!hasEvidence, local!showEvidence)"
CARD = 'style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "LESS"'
BAR = 'decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0"'

EVIDENCE = f"""          /* ---- 3 · what the agent checked (prompts/032) ----
             Stored with the decision; a later question never changes it, and
             it follows the STORED mode. ONE LINE until it is opened: the
             number of sources, the agent's run time and each source by name,
             in the order the panes had ("Seller's reply", "N past cases", the
             Snowflake logo and "Cortex Agent", the Databricks logo and "Genie"),
             then "Show". Opened, each source is one full-width card, stacked in
             that order, its top bar as before; a card with two findings shows
             them side by side. The lineage is one muted "Where from:" line.
             Closed when the page loads. */
          a!richTextDisplayField(
            showWhen: and(local!scored, local!hasEvidence),
            labelPosition: "COLLAPSED",
            marginBelow: "LESS",
            value: {{
              a!richTextItem(text: "What the agent checked", color: "#1B2330", size: "SMALL", style: "STRONG"),
              a!richTextItem(
                text: " · " & local!evidenceCount & if(local!evidenceCount = 1, " source", " sources")
                  & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                color: "#6E7885", size: "SMALL"
              ),
              a!richTextItem(showWhen: local!hasSeller, text: " · Seller's reply", color: "#6E7885", size: "SMALL"),
              a!richTextItem(showWhen: local!hasPast, text: " · " & local!pastCount & " past cases", color: "#6E7885", size: "SMALL"),
              a!richTextItem(showWhen: local!evSnow, text: " · ", color: "#6E7885", size: "SMALL"),
              rule!SO_snowflakeMark(showWhen: local!evSnow),
              a!richTextItem(showWhen: local!evSnow, text: " Cortex Agent", color: "#6E7885", size: "SMALL"),
              a!richTextItem(showWhen: local!evDb, text: " · ", color: "#6E7885", size: "SMALL"),
              rule!SO_databricksMark(showWhen: local!evDb),
              a!richTextItem(showWhen: local!evDb, text: " Genie", color: "#6E7885", size: "SMALL"),
              a!richTextItem(text: " · ", color: "#6E7885", size: "SMALL"),
              a!richTextItem(
                text: {{
                  if(local!showEvidence, "Hide ", "Show "),
                  a!richTextIcon(icon: if(local!showEvidence, "angle-up", "angle-down"))
                }},
                link: a!dynamicLink(saveInto: a!save(local!showEvidence, not(local!showEvidence))),
                linkStyle: "STANDALONE",
                size: "SMALL", style: "STRONG"
              )
            }}
          ),
          /* THE SELLER'S REPLY: what the Appian agent read in the seller's
             message, in the card's own bar colour and with no logo. */
          a!cardLayout(
            showWhen: and({OPEN}, local!hasSeller),
            {CARD},
            {BAR},
            contents: {{
{header("", "Appian", "Seller's reply")},
{finding("What did the seller say?", None, "local!s_fig", "local!s_rest", "local!s_detail")},
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginAbove: "LESS",
                  value: a!richTextItem(
                    text: "Where from: "
                      & if(
                        local!replyFrom = "",
                        "the seller's",
                        local!replyFrom & if(right(local!replyFrom, 1) = "s", "'", "'s")
                      )
                      & " reply"
                      & if(a!isNullOrEmpty(local!replyOn), "", " at " & text(local!replyOn, "hh:mm")),
                    color: "#6E7885", size: "SMALL"
                  )
                )
            }}
          ),
          /* PAST CASES (prompts/022): "See the N cases" opens the list under
             the cards. */
          a!cardLayout(
            showWhen: and({OPEN}, local!hasPast),
            {CARD},
            {BAR},
            contents: {{
{header("", "Appian", "Past cases")},
{finding("How did cases like this end before?", None, "local!p_fig", "local!p_rest", "local!p_detail")},
{PAST_WHERE}
            }}
          ),
          /* BOTH: a Snowflake card with the counterparty history, then a
             Databricks card with the risk drivers. */
          a!cardLayout(
            showWhen: and({OPEN}, local!triMode = "BOTH"),
            {CARD},
            contents: {{
{header(SNOW_MARK, " Snowflake", "Cortex Agent")},
{HIST}
            }}
          ),
          a!cardLayout(
            showWhen: and({OPEN}, local!triMode = "BOTH"),
            {CARD},
            contents: {{
{header(DB_MARK, " Databricks", "Genie")},
{DRIV}
            }}
          ),
          /* SNOWFLAKE or DATABRICKS: one card holding both findings side by
             side; the other platform is named nowhere. */
          a!cardLayout(
            showWhen: and({OPEN}, or(local!triMode = "SNOWFLAKE", local!triMode = "DATABRICKS")),
            {CARD},
            contents: {{
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginBelow: "LESS",
                  value: {{
                    rule!SO_snowflakeMark(showWhen: local!triMode = "SNOWFLAKE"),
                    rule!SO_databricksMark(showWhen: local!triMode = "DATABRICKS"),
                    a!richTextItem(text: if(local!triMode = "SNOWFLAKE", " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                    a!richTextItem(text: if(local!triMode = "SNOWFLAKE", " · Cortex Agent", " · Genie"), color: "#6E7885", size: "STANDARD")
                  }}
                ),
                a!columnsLayout(
                  alignVertical: "TOP", marginBelow: "NONE",
                  columns: {{
                    a!columnLayout(contents: {{
{HIST}
                    }}),
                    a!columnLayout(contents: {{
{DRIV}
                    }})
                  }}
                )
            }}
          ),
"""


def casedetail():
    s = rd("live_SO_caseDetail.sail")

    # the two show/hide locals of the seller boxes give way to the two new ones
    s = rep(s, """  local!showReply: false,
  local!showRequest: false,
""", "", "old seller toggles")
    # the two-row layout is gone with the row of panes
    s = rep(s, """  /* Four panes do not share a row: in BOTH with a seller's reply, the two
     Appian panes take a first row of their own. */
  local!twoRows: and(local!triMode = "BOTH", local!hasSeller, local!hasPast),
""", """  /* prompts/032: which platform cards the evidence shows, by the STORED mode. */
  local!evSnow: or(local!triMode = "SNOWFLAKE", local!triMode = "BOTH"),
  local!evDb: or(local!triMode = "DATABRICKS", local!triMode = "BOTH"),
""", "twoRows")
    anchor = """  local!replyOn: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
"""
    s = rep(s, anchor, anchor + WHAT_LOCALS, "what happened locals")

    # WHAT HAPPENED between the card's first line and the decision
    s = rep(s, """          /* ---- 2 · the decision ---- */
""", WHAT_BLOCK.lstrip("\n") + """
          /* ---- 2 · the decision ---- */
""", "what happened block")

    # the evidence: heading and three layouts become one line and a stack
    pre, _old, post = between(
        s,
        "          /* ---- 3 · evidence at triage ----",
        "          /* THE PAST CASES, opened in place by \"See the N cases\"",
        "evidence",
    )
    s = pre + EVIDENCE + post
    # the list of past cases closes with the evidence
    s = rep(s, """            showWhen: and(local!scored, local!hasPast, local!showPast),""",
            """            showWhen: and(local!scored, local!hasPast, local!showPast, local!showEvidence),""",
            "past list showWhen")

    s = rep(s, """ * case row and goes to SO_caseNextStep as facts.asOf.
 */""", """ * case row and goes to SO_caseNextStep as facts.asOf.
 *
 * WHAT HAPPENED, AND WHAT THE AGENT CHECKED IN ONE LINE (prompts/032,
 * 2026-12-18; no mockup, by ruling). Scott: the evidence area was "too much
 * information being presented at once", the exchange "kinda confusing", and
 * "it needs to be clear what happened when we open the case". Under the card's
 * first line, WHAT HAPPENED lists the steps oldest first, each with its time:
 * the case opened and the platform's score, our request to the seller, the
 * seller's reply (the first two sentences of the stored finding, and "Read the
 * exchange", which opens both messages in place), and the agent's proposal.
 * The evidence is one line, "What the agent checked · N sources · <time> ·
 * <the sources> · Show", which opens one full-width card per source in the
 * old order, each lineage box now one muted "Where from:" line. The seller's
 * two message boxes and the line "The Appian agent read the reply and built
 * the plan from it." are gone; the messages are in the exchange and Activity.
 */""", "case header")
    wr("SO_caseDetail.sail", s)


if __name__ == "__main__":
    watchlist()
    casedetail()
    print("wrote SO_analystWatchlist.sail and SO_caseDetail.sail in", os.path.normpath(P32))
