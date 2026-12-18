#!/usr/bin/env python3
"""prompts/030: the watchlist's sharper queue.

Reads the live sources saved at the start of the session (.work/p30/live_*.sail)
and writes the new ones beside them (.work/p30/SO_*.sail). Every edit is an
exact replacement of a text that must occur once, so a source that has moved
since the session read it stops the script instead of being patched blind.

  SO_cutoffDisplay       optional asOf (empty = now()); every now() reads it
  SO_caseNextStep        a `short` output, the next step in three words
  SO_railFact            optional mark (SNOWFLAKE / DATABRICKS / empty)
  SO_watchlistPreviewRail  Counterparty fail history carries the platform's
                         logo when it is not the heading's (BOTH mode only)
  SO_supervisorCommand   "flagged trades" -> "cases closed", nothing else
  SO_analystWatchlist    headline tiles, the cutoff strip, bars, tints,
                         Next step, the top row selected on load

usage: p30_patch.py [--probes]
  --probes also writes the two throwaway copies (probes() below).
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
P30 = os.path.join(HERE, "..", "p30")


def rd(name):
    return open(os.path.join(P30, name), encoding="utf-8").read()


def wr(name, text):
    open(os.path.join(P30, name), "w", encoding="utf-8").write(text)


def rep(src, old, new, label):
    n = src.count(old)
    if n != 1:
        sys.exit(f"{label}: expected 1 occurrence, found {n}:\n{old[:200]}")
    return src.replace(old, new)


CASE = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields."
F_ID = CASE + "{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'"
F_CUT = CASE + "{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs'"
F_SHORT = CASE + "{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'"
F_NOTE = CASE + "{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote'"
F_CONF = CASE + "{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore'"
MSG = "'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message"
M_CASE = MSG + ".fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId'"
M_KIND = MSG + ".fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind'"
M_SENT = MSG + ".fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn'"
EV = "'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History"
E_REC = EV + ".fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId'"
E_TS = EV + ".fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp'"
E_TYPE = EV + ".fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId'"


# ---------------------------------------------------------------- SO_cutoffDisplay
def cutoff():
    s = rd("live_SO_cutoffDisplay.sail")
    s = rep(s, """ * A NULL cutoff is not urgent.""",
""" * THE CLOCK IS AN INPUT FROM prompts/030 (2026-12-18). asOf is optional and
 * empty means now(), so every caller that passes only cutoffTs gets what it got
 * before. A page that refreshes passes its own refreshing clock: a rule called
 * from a page is evaluated again only when its inputs change, so a countdown
 * built on the rule's own now() stood still for as long as the page was open
 * (accepted 2026-11-13, fixed here for the watchlist).
 *
 * A NULL cutoff is not urgent.""", "cutoff header")
    s = rep(s, """  local!cutoff: ri!cutoffTs,
""", """  local!cutoff: ri!cutoffTs,
  local!now: a!defaultValue(ri!asOf, now()),
""", "cutoff now local")
    s = rep(s, "local!safeCutoff: a!defaultValue(local!cutoff, now()),",
            "local!safeCutoff: a!defaultValue(local!cutoff, local!now),", "cutoff safe")
    s = rep(s, "todecimal_26r9(local!safeCutoff - now()) * 24",
            "todecimal_26r9(local!safeCutoff - local!now) * 24", "cutoff hours")
    s = rep(s, """    tointeger(text(now(), "yyyy")),
    tointeger(text(now(), "mm")),
    tointeger(text(now(), "dd"))""", """    tointeger(text(local!now, "yyyy")),
    tointeger(text(local!now, "mm")),
    tointeger(text(local!now, "dd"))""", "cutoff nowLocalDate")
    assert "now()" not in s.split("a!localVariables(", 1)[1].replace("a!defaultValue(ri!asOf, now())", ""), "a now() is left"
    wr("SO_cutoffDisplay.sail", s)


# ---------------------------------------------------------------- SO_caseNextStep
def nextstep():
    s = rd("live_SO_caseNextStep.sail")
    s = rep(s, """ * Returns a!map(state, steps, active, tag, tagBg, tagColor, headline, detail,
 * action, waiting).""", """ * Returns a!map(state, steps, active, tag, tagBg, tagColor, headline, detail,
 * action, waiting, short). short (prompts/030) is the next step in a few
 * words, for the watchlist's Next step column: one per state, so the row and
 * the case screen's strip cannot name different states.""", "nextstep header")
    s = rep(s, """      action: local!r.action,
      waiting: local!r.waiting
    )""", """      action: local!r.action,
      waiting: local!r.waiting,
      short: a!match(
        value: local!r.state,
        equals: "ASSESSING", then: "Agent assessing",
        equals: "APPROVE_PLAN", then: "Approve the plan",
        equals: "WAITING_STOCK_LOAN", then: "Waiting on Stock Loan",
        equals: "CLOSING", then: "Closing",
        equals: "CONFIRMED_OPEN", then: "Record the disposition",
        equals: "IN_REMEDIATION", then: "Record the disposition",
        equals: "DECIDE", then: "Record how it settled",
        equals: "ESCALATED", then: "With the supervisor",
        equals: "RELEASED", then: "Closed",
        equals: "CLOSED_BY_STOCK_LOAN", then: "Closed",
        equals: "CLOSED_BY_PERSON", then: "Closed",
        default: ""
      )
    )""", "nextstep map")
    wr("SO_caseNextStep.sail", s)


# ---------------------------------------------------------------- SO_railFact
def railfact():
    s = rd("live_SO_railFact.sail")
    s = rep(s, """ * Rich text sizes are the platform's own enumerated set""",
""" * mark (prompts/030, optional): "SNOWFLAKE" or "DATABRICKS" puts that
 * platform's logo after the label, through SO_snowflakeMark or
 * SO_databricksMark; empty leaves the fact as it was. The rail passes it only
 * where a figure is read from a platform other than its heading's.
 *
 * Rich text sizes are the platform's own enumerated set""", "railfact header")
    s = rep(s, """    a!richTextItem(
      text: a!defaultValue(ri!key, ""),
      color: "#6E7885",
      size: "SMALL"
    ),
    char(10),""", """    a!richTextItem(
      text: a!defaultValue(ri!key, ""),
      color: "#6E7885",
      size: "SMALL"
    ),
    a!richTextItem(
      showWhen: a!defaultValue(ri!mark, "") <> "",
      text: "  ",
      size: "SMALL"
    ),
    rule!SO_snowflakeMark(showWhen: a!defaultValue(ri!mark, "") = "SNOWFLAKE"),
    rule!SO_databricksMark(showWhen: a!defaultValue(ri!mark, "") = "DATABRICKS"),
    char(10),""", "railfact key")
    wr("SO_railFact.sail", s)


# ---------------------------------------------------------------- SO_watchlistPreviewRail
def rail():
    s = rd("live_SO_watchlistPreviewRail.sail")
    s = rep(s, """  local!riskAllSnow: not(or(local!railMode = "DATABRICKS", local!railMode = "BOTH")),
""", """  local!riskAllSnow: not(or(local!railMode = "DATABRICKS", local!railMode = "BOTH")),
  /* prompts/030: the counterparty's fail history is read with the trade, so
     from Databricks in DATABRICKS mode and from Snowflake otherwise. Where that
     is not the platform of the heading's logo (BOTH mode: heading Databricks,
     history Snowflake), the line carries its own platform's logo. */
  local!historyPlat: if(local!railMode = "DATABRICKS", "DATABRICKS", "SNOWFLAKE"),
  local!headingPlat: if(local!riskAllSnow, "SNOWFLAKE", "DATABRICKS"),
""", "rail locals")
    s = rep(s, """              "·  12 mo  ·  " & index(local!r, "cptyRiskTier", "") & " tier"
            ),
            warn: false,
            showWhen: true
          )""", """              "·  12 mo  ·  " & index(local!r, "cptyRiskTier", "") & " tier"
            ),
            warn: false,
            showWhen: true,
            mark: if(local!historyPlat = local!headingPlat, "", local!historyPlat)
          )""", "rail fact")
    wr("SO_watchlistPreviewRail.sail", s)


# ---------------------------------------------------------------- SO_supervisorCommand
def supervisor():
    s = rd("live_SO_supervisorCommand.sail")
    s = rep(s, '''text: "of " & local!st30Total & " flagged trades · "''',
            '''text: "of " & local!st30Total & " cases closed · "''', "supervisor line")
    wr("SO_supervisorCommand.sail", s)


# ---------------------------------------------------------------- SO_analystWatchlist
def watchlist():
    s = rd("live_SO_analystWatchlist.sail")

    # (1) the case query also reads the two plan fields
    s = rep(s, f"""      {F_CUT},
      local!dr_case_trade_notional,""", f"""      {F_CUT},
      {F_SHORT},
      {F_NOTE},
      local!dr_case_trade_notional,""", "caseRows fields")

    # (3) plan facts, read once for all rows, before the rows
    s = rep(s, """  /* ---------------------------------------------------------------------------
     ENRICHMENT.""", f"""  /* ---------------------------------------------------------------------------
     THE NEXT STEP'S FACTS (prompts/030). A case can have a plan only if it
     stores a short quantity and a stock-loan note (SO_planForCase's first two
     conditions); for those cases, and only those, the messages and the Plan
     Approved events are read here in one query each, never one per row. The
     id list is never empty in a filter: {{-1}} stands in for none, because a
     validator evaluates both branches of an if.
     --------------------------------------------------------------------------- */
  local!planCandIds: tointeger(a!flatten(a!forEach(
    items: local!caseRows,
    expression: if(
      and(
        a!defaultValue(fv!item[{F_SHORT}], 0) > 0,
        trim(a!defaultValue(fv!item[{F_NOTE}], "")) <> ""
      ),
      {{ fv!item[{F_ID}] }},
      {{}}
    )
  ))),
  local!planQueryIds: if(a!isNullOrEmpty(local!planCandIds), {{ -1 }}, local!planCandIds),
  local!planMsgs: a!refreshVariable(
    value: a!queryRecordType(
      recordType: {MSG}',
      fields: {{ {M_CASE}, {M_KIND}, {M_SENT} }},
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {{
          a!queryFilter(field: {M_CASE}, operator: "in", value: local!planQueryIds),
          a!queryFilter(field: {M_KIND}, operator: "in", value: {{ "SELLER_REPLY", "STOCK_LOAN_REPLY" }})
        }}
      ),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500, sort: a!sortInfo(field: {M_SENT}, ascending: false))
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),
  local!planEvents: a!refreshVariable(
    value: a!queryRecordType(
      recordType: {EV}',
      fields: {{ {E_REC}, {E_TS} }},
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {{
          a!queryFilter(field: {E_REC}, operator: "in", value: local!planQueryIds),
          a!queryFilter(field: {E_TYPE}, operator: "=", value: 8)
        }}
      ),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500, sort: a!sortInfo(field: {E_TS}, ascending: false))
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),

  /* ---------------------------------------------------------------------------
     ENRICHMENT.""", "plan facts")

    # (4) the countdown takes the page's clock
    s = rep(s, "      local!co: rule!SO_cutoffDisplay(cutoffTs: local!cutoff),\n",
            "      local!co: rule!SO_cutoffDisplay(cutoffTs: local!cutoff, asOf: local!lastRead),\n", "rows cutoff")

    # (5) per-row next step facts, after agentShape
    s = rep(s, """        if(local!status = "In Remediation", "PROPOSED", "HELD")
      ),
      a!map(""", f"""        if(local!status = "In Remediation", "PROPOSED", "HELD")
      ),
      /* The words under a held score, now the Agent cell's tooltip there. */
      local!heldWords: if(index(local!ar, "cleared", false), "at or above the " & local!gate & " release gate", "below the " & local!gate & " release gate"),
      /* NEXT STEP (prompts/030): SO_caseNextStep from the facts this row holds,
         so no query runs per row. The plan's messages and approval come from
         local!planMsgs and local!planEvents, read once above. Facts that only
         word the case screen's sentences (disposition, names, penalty) are not
         passed: they decide no state of an open case. Escalated rows keep their
         Status column and are not asked. */
      local!cid: fv!item[{F_ID}],
      local!shortQ: fv!item[{F_SHORT}],
      local!planCand: and(
        a!defaultValue(local!shortQ, 0) > 0,
        trim(a!defaultValue(fv!item[{F_NOTE}], "")) <> ""
      ),
      local!myMsgs: if(
        local!planCand,
        a!flatten(a!forEach(items: local!planMsgs, expression: if(fv!item[{M_CASE}] = local!cid, {{ fv!item }}, {{}}))),
        {{}}
      ),
      local!myReplies: a!flatten(a!forEach(items: local!myMsgs, expression: if(fv!item[{M_KIND}] = "STOCK_LOAN_REPLY", {{ fv!item }}, {{}}))),
      local!hasSellerReply: count(a!flatten(a!forEach(items: local!myMsgs, expression: if(fv!item[{M_KIND}] = "SELLER_REPLY", {{ 1 }}, {{}})))) > 0,
      local!myApprovals: if(
        local!planCand,
        a!flatten(a!forEach(items: local!planEvents, expression: if(fv!item[{E_REC}] = local!cid, {{ fv!item }}, {{}}))),
        {{}}
      ),
      local!ns: if(
        local!status = "Escalated",
        null,
        rule!SO_caseNextStep(
          caseId: null,
          facts: a!map(
            status: local!status,
            failProbability: local!prob,
            scored: not(a!isNullOrEmpty(fv!item[{F_CONF}])),
            hasPlan: and(local!planCand, local!hasSellerReply),
            shortQuantity: local!shortQ,
            approvedAt: index(index(local!myApprovals, 1, null), {E_TS}, null),
            replyAt: index(index(local!myReplies, 1, null), {M_SENT}, null),
            asOf: local!lastRead
          )
        )
      ),
      a!map(""", "rows locals")

    s = rep(s, """          equals: "HELD", then: if(index(local!ar, "cleared", false), "at or above the " & local!gate & " release gate", "below the " & local!gate & " release gate"),""",
            """          equals: "HELD", then: local!heldWords,""", "agentSub")

    s = rep(s, """        ownerUnassigned: a!isNullOrEmpty(""", """        /* prompts/030 */
        agentHeld: local!agentShape = "HELD",
        agentTip: if(local!agentShape = "HELD", local!heldWords, ""),
        cutoffTint: if(
          not(index(local!co, "hasCutoff", false)),
          "NONE",
          if(
            or(local!isPast, a!defaultValue(local!hrsLeft, 99) < 1),
            "#FBE7E5",
            if(index(local!co, "insideCriticalWindow", false), "#FBF0DC", "NONE")
          )
        ),
        nextState: index(local!ns, "state", ""),
        nextShort: index(local!ns, "short", ""),
        nextNeedsYou: index(local!ns, "tag", "") = "Needs you",
        ownerUnassigned: a!isNullOrEmpty(""", "rows map")

    # (6) the strip's locals, after the KPI locals
    s = rep(s, """  /* ---------------------------------------------------------------------------
     VIEW STATE.""", """  /* ---------------------------------------------------------------------------
     YOUR CUTOFFS — NEXT 12 HOURS (prompts/030). Twelve blocks, one per clock
     hour from the current one, counting the rows of NEEDS YOUR ACTION (all of
     them, not the six shown) whose cutoff falls in that hour and has not
     passed. A row's hour is worked out in whole seconds from the start of the
     current hour, so a cutoff pinned to the hour (the standing cases') falls
     in the hour it starts, not the one before. The hour start is built from
     the clock's UTC parts with datetime(), which carries no milliseconds; the
     labels come from text(), the local frame, as the Supervisor page's do.
     Past rows, rows beyond the twelve hours and the blocks add up to the
     queue's count.
     --------------------------------------------------------------------------- */
  local!hourStart: datetime(year(local!lastRead), month(local!lastRead), day(local!lastRead), hour(local!lastRead), 0, 0),
  local!hourKey0: tointeger(round(todecimal_26r9(local!hourStart - datetime(2000, 1, 1, 0, 0, 0)) * 24, 0)),
  local!nowHourLocal: tointeger(text(local!lastRead, "HH")),
  local!needsHourIdx: tointeger(a!forEach(
    items: local!needsAll,
    expression: if(
      or(index(fv!item, "isPast", false), not(index(fv!item, "hasCutoff", false))),
      -1,
      tointeger(floor(round(todecimal_26r9(a!defaultValue(index(fv!item, "cutoffTs", null), local!hourStart) - local!hourStart) * 86400, 0) / 3600))
    )
  )),
  local!strip: a!forEach(
    items: enumerate(12),
    expression: a!localVariables(
      local!i: fv!item,
      local!pos: wherecontains(local!i, local!needsHourIdx),
      local!in: if(a!isNullOrEmpty(local!pos), {}, index(local!needsAll, local!pos, {})),
      a!map(
        idx: local!i,
        key: local!hourKey0 + local!i,
        label: text(mod(local!nowHourLocal + local!i, 24), "00") & ":00",
        count: count(local!pos),
        usd: a!defaultValue(sum(a!forEach(items: local!in, expression: a!defaultValue(index(fv!item, "usd", 0), 0))), 0),
        minHrs: if(
          a!isNullOrEmpty(local!in),
          null,
          min(a!forEach(items: local!in, expression: todecimal_26r9(a!defaultValue(index(fv!item, "hoursRemaining", 99999), 99999))))
        )
      )
    )
  ),
  local!stripIn12: a!defaultValue(sum(a!forEach(items: local!strip, expression: index(fv!item, "count", 0))), 0),
  local!stripPast: a!defaultValue(sum(a!forEach(items: local!needsAll, expression: if(index(fv!item, "isPast", false), 1, 0))), 0),
  local!stripBeyond: a!defaultValue(sum(a!forEach(items: local!needsHourIdx, expression: if(fv!item >= 12, 1, 0))), 0),
  local!stripCounts: local!stripPast & " past cutoff · " & local!stripBeyond & " beyond twelve hours",
  local!stripLine: if(
    local!stripIn12 = 0,
    "Nothing cuts off in the next twelve hours." & if(local!stripPast + local!stripBeyond > 0, "  ·  " & local!stripCounts, ""),
    if(local!stripPast + local!stripBeyond > 0, local!stripCounts, "")
  ),

  /* ---------------------------------------------------------------------------
     VIEW STATE.""", "strip locals")

    # (7) view state: the top row selected once, the picked hour
    s = rep(s, """  local!selectedCaseId,
  local!showAllNeeds: false,""", """  /* THE TOP ROW IS SELECTED WHEN THE PAGE LOADS, AND ONLY THEN (prompts/030).
     refreshOnReferencedVarChange false: the queue re-reads every 30 seconds,
     and the reader's own pick must survive that, so the value is worked out
     once. It is still a save target (the docs' table: a variable that never
     refreshes can be saved into). An empty queue gives null: the rail's empty
     card. */
  local!selectedCaseId: a!refreshVariable(
    value: index(index(local!needsAll, 1, null), "caseId", null),
    refreshOnReferencedVarChange: false
  ),
  local!showAllNeeds: false,
  /* The picked hour of the cutoff strip, as an hour key (whole hours since
     2000-01-01 UTC), so the pick names the same hour after the clock moves.
     An hour that has left the twelve is no pick. */
  local!pickedKey,
  local!pickIdx: if(
    a!isNullOrEmpty(local!pickedKey),
    -1,
    if(
      and(local!pickedKey - local!hourKey0 >= 0, local!pickedKey - local!hourKey0 <= 11),
      tointeger(local!pickedKey - local!hourKey0),
      -1
    )
  ),
  local!picked: local!pickIdx >= 0,
  local!pickLabel: if(local!picked, index(index(local!strip, local!pickIdx + 1, null), "label", ""), ""),""", "view state")

    s = rep(s, """  local!needsVisible: if(
    or(local!showAllNeeds, local!needsCount <= local!nearest),
    local!needsAll,
    todatasubset(local!needsAll, a!pagingInfo(startIndex: 1, batchSize: local!nearest)).data
  ),""", """  local!needsVisible: if(
    local!picked,
    index(local!needsAll, wherecontains(local!pickIdx, local!needsHourIdx), {}),
    if(
      or(local!showAllNeeds, local!needsCount <= local!nearest),
      local!needsAll,
      todatasubset(local!needsAll, a!pagingInfo(startIndex: 1, batchSize: local!nearest)).data
    )
  ),""", "needsVisible")

    # (8) the four tiles
    old_band_start = s.index("      /* ===================== KPI BAND ===================== */")
    old_band_end = s.index("      /* ===================== LATEST SCORING BATCH BAND")
    old_band = s[old_band_start:old_band_end]
    assert old_band.count("rule!SO_kpiCard(") == 4
    tiles = """      /* ===================== KPI BAND ===================== */
      /* THE SUPERVISOR PAGE'S HEADLINE TILES (prompts/030): SO_kpiCard with
         headline true, each in a column of one row, as on that page. The
         figures, sub-lines and tooltips are the ones the plain tiles had. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        columns: {
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Predicted fails — open",
            value: local!openCount,
            valueColor: "#1B2330",
            unit: "",
            sub: local!needsCount & " need action · " & local!escalatedCount & " escalated",
            accentColor: "#8793A3",
            snowMarked: false,
            headline: true,
            subColor: "#6E7885"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Value at risk",
            value: rule!SO_fmtMoney(amount: local!varTotal, currency: "", compact: true),
            valueColor: "#1B2330",
            unit: "USD eq.",
            sub: "across " & local!openCount & " open item" & if(local!openCount = 1, "", "s"),
            accentColor: "#3E6FA8",
            snowMarked: false,
            /* NO LOGO ON THIS TILE FROM 2026-12-17 (prompts/021): a platform's
               logo sits only where its AI output is. The tooltip keeps, word for
               word, the note SO_kpiCard composed while the tile was marked:
               where the number came from, then the conversion basis. */
            tooltip: if(
              local!snowTrade,
              "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here.",
              "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here."
            ) & if(a!isNullOrEmpty(local!fxBasisNote), "", "  " & local!fxBasisNote),
            headline: true,
            fillColor: "#E9F0F8",
            subColor: "#3D5876"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Inside critical window",
            value: local!inWindowCount,
            valueColor: "#8A5200",
            unit: "",
            sub: "cutoff within 4h · " & rule!SO_fmtMoney(amount: local!inWindowValue, currency: "", compact: true) & " USD eq.",
            accentColor: "#C07A12",
            snowMarked: false,
            tooltip: local!fxBasisNote,
            headline: true,
            fillColor: "#FBF0DC",
            subColor: "#7A5A1E"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Straight-through today",
            value: if(local!hasBatch, local!noTouchCount, "—"),
            valueColor: if(local!hasBatch, "#115C49", "#6E7885"),
            unit: "",
            sub: if(
              local!hasBatch,
              local!noTouchCount & " of " & local!batchCount & " in latest batch · no analyst touch",
              "no scoring batch on your desk"
            ),
            accentColor: "#17715B",
            snowMarked: false,
            headline: true,
            fillColor: "#E3F3EE",
            subColor: "#2F6B5B"
          ))
        }
      ),

"""
    s = s[:old_band_start] + tiles + s[old_band_end:]

    # (9) the strip card, between the cleared list and the workbench
    s = rep(s, """      /* ===================== WORKBENCH ===================== */""", """      /* ===================== YOUR CUTOFFS — NEXT 12 HOURS (prompts/030) =====================
         Under the batch band and its list of cleared trades, above the two
         queues. The list stays directly under the band (prompts/025), so the
         strip comes after it. Each block with cases is a card with a link:
         picking it shows only that hour's rows in NEEDS YOUR ACTION, picking it
         again (or Clear) shows the queue as it was. An empty hour has no link.
         Colour by the hour's most urgent row: inside 1h red, inside 4h amber,
         later blue; an empty hour grey with a dot. Whether the twelve blocks
         sit on one row with every value whole is a browser check. */
      a!cardLayout(
        contents: {
          a!sideBySideLayout(
            alignVertical: "MIDDLE",
            marginBelow: "LESS",
            items: {
              a!sideBySideItem(
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(text: "YOUR CUTOFFS — NEXT 12 HOURS", size: "SMALL", color: "#454F5C", style: "STRONG")
                )
              ),
              a!sideBySideItem(
                width: "MINIMIZE",
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  align: "RIGHT",
                  value: a!richTextItem(text: "pick an hour to show only its cases · pick it again to clear", size: "SMALL", color: "#6E7885")
                )
              )
            }
          ),
          a!columnsLayout(
            spacing: "DENSE",
            marginBelow: "NONE",
            columns: a!forEach(
              items: local!strip,
              expression: a!localVariables(
                local!n: index(fv!item, "count", 0),
                local!h: todecimal_26r9(a!defaultValue(index(fv!item, "minHrs", null), 99999)),
                local!isPick: index(fv!item, "idx", -1) = local!pickIdx,
                local!bg: if(local!n = 0, "#EEF1F5", if(local!h < 1, "#A8322A", if(local!h < 4, "#F2C97D", "#DCE5F0"))),
                local!ink: if(local!n = 0, "#B4BCC8", if(local!h < 1, "#FFFFFF", if(local!h < 4, "#3D2A00", "#2A4468"))),
                a!columnLayout(contents: {
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED", align: "CENTER", marginBelow: "NONE",
                    value: a!richTextItem(
                      text: index(fv!item, "label", ""),
                      color: if(local!isPick, "#2322F0", if(fv!index = 1, "#1B2330", "#6E7885")),
                      size: "SMALL",
                      style: if(or(local!isPick, fv!index = 1), "STRONG", "PLAIN")
                    )
                  ),
                  a!cardLayout(
                    padding: "EVEN_LESS", shape: "SEMI_ROUNDED", showBorder: false,
                    style: local!bg,
                    link: if(
                      local!n = 0,
                      null,
                      a!dynamicLink(saveInto: a!save(local!pickedKey, if(local!isPick, null, index(fv!item, "key", null))))
                    ),
                    accessibilityText: index(fv!item, "label", "") & ": " & local!n & if(local!n = 1, " case", " cases"),
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "CENTER",
                      marginAbove: "LESS", marginBelow: "LESS",
                      value: {
                        a!richTextItem(text: if(local!n = 0, "·", local!n & ""), color: local!ink, size: "STANDARD", style: "STRONG"),
                        char(10),
                        a!richTextItem(
                          text: if(local!n = 0, char(160), rule!SO_fmtMoney(amount: index(fv!item, "usd", 0), currency: "", compact: true)),
                          color: local!ink, size: "SMALL"
                        )
                      }
                    )
                  )
                })
              )
            )
          ),
          a!richTextDisplayField(
            showWhen: local!stripLine <> "",
            labelPosition: "COLLAPSED",
            marginAbove: "LESS",
            value: a!richTextItem(text: local!stripLine, size: "SMALL", color: "#6E7885")
          )
        },
        marginBelow: "STANDARD",
        style: "NONE",
        showBorder: true,
        padding: "STANDARD",
        shape: "SEMI_ROUNDED"
      ),

      /* ===================== WORKBENCH ===================== */""", "strip card")

    # (10) the queue's heading names the picked hour
    s = rep(s, """                        a!richTextItem(text: "(" & local!needsCount & ")", size: "SMALL", color: "#6E7885", style: "STRONG"),
                        a!richTextItem(text: "  ·  sorted by priority", size: "SMALL", color: "#6E7885")
                      }""", """                        a!richTextItem(
                          text: "(" & if(local!picked, count(local!needsVisible) & " of " & local!needsCount, local!needsCount & "") & ")",
                          size: "SMALL", color: "#6E7885", style: "STRONG"
                        ),
                        a!richTextItem(
                          text: if(local!picked, "  ·  cutoff in the " & local!pickLabel & " hour", "  ·  sorted by priority"),
                          size: "SMALL", color: "#6E7885"
                        ),
                        a!richTextItem(showWhen: local!picked, text: "     ", size: "SMALL"),
                        a!richTextItem(
                          showWhen: local!picked,
                          text: "Clear",
                          link: a!dynamicLink(saveInto: a!save(local!pickedKey, null)),
                          size: "SMALL",
                          style: "STRONG"
                        )
                      }""", "needs heading")

    # (11) cells of NEEDS YOUR ACTION
    s = rep(s, """                          value: {
                            a!richTextItem(text: index(fv!row, "probDisplay", "—"), color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "riskTier", ""), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462"))
                          },
                          align: "RIGHT",
                          preventWrapping: true
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "NARROW"
                      ),""", """                          /* prompts/030: the percentage and the tier on one line,
                             and under them a bar of ten cells filled to the
                             percentage in its own colour. */
                          value: {
                            a!richTextItem(text: index(fv!row, "probDisplay", "—"), color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "riskTier", ""), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462")),
                            char(10),
                            a!forEach(
                              items: if(a!isNullOrEmpty(index(fv!row, "probPct", null)), tointeger({}), enumerate(10) + 1),
                              expression: a!richTextItem(
                                text: "▇",
                                size: "SMALL",
                                color: if(fv!item <= round(a!defaultValue(index(fv!row, "probPct", 0), 0) / 10, 0), index(fv!row, "tierColor", "#4A5462"), "#E9EDF2")
                              )
                            )
                          },
                          align: "RIGHT",
                          preventWrapping: true
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "NARROW_PLUS"
                      ),""", "needs fail risk")

    s = rep(s, """                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "agentLine", ""), size: "SMALL", color: index(fv!row, "agentColor", "#454F5C"), style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "agentSub", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),
                        sortField: "agentLine",""", """                        /* prompts/030: on a "Held · N" row the line under the
                           score is the score bar the case screen draws (ten
                           cells of ten points, the gate mark after the
                           eighth), and the words that sat there are the
                           cell's tooltip. Every other row is as it was. */
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          tooltip: if(index(fv!row, "agentHeld", false), index(fv!row, "agentTip", ""), null),
                          preventWrapping: index(fv!row, "agentHeld", false),
                          value: a!localVariables(
                            local!fill: tointeger(max({ 0, min({ 10, floor(a!defaultValue(index(fv!row, "arScore", 0), 0) / 10) }) })),
                            local!gateAfter: tointeger(max({ 0, min({ 10, floor(a!defaultValue(index(fv!row, "arGate", 80), 80) / 10) }) })),
                            {
                              a!richTextItem(text: index(fv!row, "agentLine", ""), size: "SMALL", color: index(fv!row, "agentColor", "#454F5C"), style: "STRONG"),
                              char(10),
                              if(
                                index(fv!row, "agentHeld", false),
                                a!forEach(
                                  items: enumerate(11) + 1,
                                  expression: a!richTextItem(
                                    text: if(fv!item = local!gateAfter + 1, "┃", "▇"),
                                    size: "SMALL",
                                    color: if(
                                      fv!item = local!gateAfter + 1,
                                      "#1B2330",
                                      if(if(fv!item <= local!gateAfter, fv!item, fv!item - 1) <= local!fill, index(fv!row, "agentColor", "#96590A"), "#E9EDF2")
                                    )
                                  )
                                ),
                                a!richTextItem(text: index(fv!row, "agentSub", ""), size: "SMALL", color: "#6E7885")
                              )
                            }
                          )
                        ),
                        sortField: "agentLine",""", "needs agent")

    s = rep(s, """                          preventWrapping: true
                        ),
                        sortField: "cutoffSortKey",
                        width: "NARROW"
                      ),""", """                          preventWrapping: true
                        ),
                        sortField: "cutoffSortKey",
                        /* prompts/030: red past cutoff or inside an hour, amber
                           inside four hours, none otherwise; the words stay. */
                        backgroundColor: index(fv!row, "cutoffTint", "NONE"),
                        width: "NARROW"
                      ),""", "needs cutoff")

    s = rep(s, """                      a!gridColumn(
                        label: "Status",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "statusLabel", ""), size: "SMALL", color: index(fv!row, "statusColor", "#454F5C"), style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "ownerLabel", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),
                        sortField: "statusLabel",
                        width: "NARROW"
                      )
                    },
                    pageSize: 50,""", """                      /* NEXT STEP replaces Status in this queue (prompts/030):
                         SO_caseNextStep's short words, a red dot when the case
                         needs the reader and a grey one when it does not, and
                         who holds it under them. */
                      a!gridColumn(
                        label: "Next step",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextIcon(icon: "circle", size: "SMALL", color: if(index(fv!row, "nextNeedsYou", false), "#A8322A", "#B4BCC8")),
                            a!richTextItem(text: " " & index(fv!row, "nextShort", ""), size: "SMALL", color: "#1B2330", style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "ownerLabel", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),
                        sortField: "nextShort",
                        width: "NARROW_PLUS"
                      )
                    },
                    pageSize: 50,""", "needs next step")

    # (12) the footer is hidden while an hour is picked
    s = rep(s, """                    showWhen: local!needsCount > local!nearest,""",
            """                    showWhen: and(not(local!picked), local!needsCount > local!nearest),""", "footer")

    # (13) the Escalated queue's Fail risk carries the same bar
    s = rep(s, """                          value: {
                            a!richTextItem(text: index(fv!row, "probDisplay", "—"), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "riskTier", ""), size: "SMALL", color: "#6E7885")
                          },""", """                          value: {
                            a!richTextItem(text: index(fv!row, "probDisplay", "—"), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "riskTier", ""), size: "SMALL", color: "#6E7885"),
                            char(10),
                            a!forEach(
                              items: if(a!isNullOrEmpty(index(fv!row, "probPct", null)), tointeger({}), enumerate(10) + 1),
                              expression: a!richTextItem(
                                text: "▇",
                                size: "SMALL",
                                color: if(fv!item <= round(a!defaultValue(index(fv!row, "probPct", 0), 0) / 10, 0), index(fv!row, "tierColor", "#4A5462"), "#E9EDF2")
                              )
                            )
                          },""", "escalated fail risk")

    return s


def probes():
    """Throwaway copies for checks 1 and 4 (deleted the same day):
    zz_p30wlOld  version 31 with the whole queue shown;
    zz_p30wlNew  version 32 with the whole queue shown and an optional
                 Date and Time input probeClock that replaces the page's clock."""
    old = rep(rd("live_SO_analystWatchlist.sail"), "  local!showAllNeeds: false,", "  local!showAllNeeds: true,", "probe old all")
    wr("zz_p30wlOld.sail", old)
    new = rep(watchlist(), "  local!showAllNeeds: false,", "  local!showAllNeeds: true,", "probe new all")
    new = rep(new, """  local!lastRead: a!refreshVariable(
    value: now(),""", """  local!lastRead: a!refreshVariable(
    value: a!defaultValue(ri!probeClock, now()),""", "probe clock")
    wr("zz_p30wlNew.sail", new)


if __name__ == "__main__":
    cutoff(); nextstep(); railfact(); rail(); supervisor()
    wr("SO_analystWatchlist.sail", watchlist())
    if "--probes" in sys.argv:
        probes()
    print("written")
