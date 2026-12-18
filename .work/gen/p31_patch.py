#!/usr/bin/env python3
"""prompts/031: a Snowflake logo above Needs your action in BOTH mode, the
runway by clock hour, the countdown on an exact minute, the demo escalation's
wait.

Reads the live sources saved at the start of the session (.work/p31/live_*.sail)
and writes the new ones beside them (.work/p31/SO_*.sail). Every edit is an
exact replacement of a text that must occur once, so a source that has moved
since the session read it stops the script instead of being patched blind.

  SO_cutoffDisplay       hourIndex (Part 2); round before the floor (Part 3)
  SO_analystWatchlist    the BOTH line above Needs your action (Part 1);
                         the strip reads hourIndex (Part 2)
  SO_supervisorCommand   the runway reads hourIndex (Part 2); an escalation
                         with no modifiedOn waits from its newest Escalated
                         event (Part 4)

usage: p31_patch.py [--probes]
  --probes also writes the throwaway "old" copies the checks render beside the
  new objects on one load: zz_p31cutoffOld (SO_cutoffDisplay version 4 under a
  new name) and zz_p31wlOld, zz_p31supOld, zz_p31caseOld (the three dependents
  as they are live, calling zz_p31cutoffOld).
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
P31 = os.path.join(HERE, "..", "p31")


def rd(name):
    return open(os.path.join(P31, name), encoding="utf-8").read()


def wr(name, text):
    open(os.path.join(P31, name), "w", encoding="utf-8").write(text)


def rep(src, old, new, label):
    n = src.count(old)
    if n != 1:
        sys.exit(f"{label}: expected 1 occurrence, found {n}:\n{old[:200]}")
    return src.replace(old, new)


EV = "'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History"
E_REC = EV + ".fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId'"
E_TS = EV + ".fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp'"
E_TYPE = EV + ".fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId'"
EV_RT = EV + "'"


# ---------------------------------------------------------------- SO_cutoffDisplay
def cutoff():
    s = rd("live_SO_cutoffDisplay.sail")
    s = rep(s, """ *  - floor(), not tointeger(): tointeger() ROUNDS, which would report 1h 59m
 *    remaining as 2h and move the row out of the breach band.""",
""" *  - floor(), not tointeger(): tointeger() ROUNDS, which would report 1h 59m
 *    remaining as 2h and move the row out of the breach band.
 *  - ROUND BEFORE THE FLOOR (prompts/031, 2026-12-18). A gap of exactly 2h 59m
 *    is 179 minutes, but hours x 60 came out a hair under 179 in floating
 *    point, so floor() gave 178 and the cell read "2h 58m": 301 of the gaps of
 *    1 to 600 whole minutes read one short (prompts/030 check 5). Rounding to
 *    six places first puts an exact minute back on itself and leaves anything
 *    a second or more short of the next minute where it was (2h 59m 59s still
 *    reads "2h 59m").""", "cutoff arithmetic note")
    s = rep(s, """ * A NULL cutoff is not urgent.""",
""" * THE CLOCK HOUR OF A CUTOFF (prompts/031, 2026-12-18): hourIndex is the whole
 * clock hours from the start of the clock's current hour to the cutoff, 0 for a
 * cutoff later in the current hour. It is worked out in whole seconds, from an
 * hour start built from the clock's UTC parts with datetime() (the docs: the
 * value is GMT, and hour() does no time shift, so it gives the UTC hour), so a
 * cutoff pinned to the hour falls in the hour it starts and not the one before.
 * It is null when there is no cutoff or the cutoff has passed. The watchlist's
 * cutoff strip and the Supervisor runway both bucket by it, so one case sits
 * under the same hour label on both pages. Their labels come from text() of the
 * clock, the local frame; the two frames agree on the hour while the user's
 * offset from UTC is a whole number of hours.
 *
 * A NULL cutoff is not urgent.""", "cutoff hour header")
    s = rep(s, "  local!absMinutes: floor(abs(local!hoursRaw) * 60),\n",
            "  local!absMinutes: floor(round(abs(local!hoursRaw) * 60, 6)),\n", "cutoff round")
    s = rep(s, """  local!m: local!absMinutes - (local!h * 60),
""", """  local!m: local!absMinutes - (local!h * 60),
  /* The start of the clock's current hour, from its UTC parts (see THE CLOCK
     HOUR OF A CUTOFF above). */
  local!hourStart: datetime(year(local!now), month(local!now), day(local!now), hour(local!now), 0, 0),
""", "cutoff hourStart")
    s = rep(s, """    dayOffset: if(local!hasCutoff, local!dayOffset, null)
  )""", """    dayOffset: if(local!hasCutoff, local!dayOffset, null),
    /* Whole clock hours from the start of the current hour to the cutoff, for
       the watchlist's cutoff strip and the Supervisor runway (prompts/031).
       Null with no cutoff or once the cutoff has passed. */
    hourIndex: if(
      and(local!hasCutoff, not(local!isPast)),
      tointeger(floor(round(todecimal_26r9(local!safeCutoff - local!hourStart) * 86400, 0) / 3600)),
      null
    )
  )""", "cutoff hourIndex output")
    return s


# ---------------------------------------------------------------- SO_analystWatchlist
def watchlist():
    s = rd("live_SO_analystWatchlist.sail")
    # the row carries hourIndex from SO_cutoffDisplay
    s = rep(s, """        isPast: local!isPast,
        hasCutoff: index(local!co, "hasCutoff", false),
        /* 99999 keeps""", """        isPast: local!isPast,
        hasCutoff: index(local!co, "hasCutoff", false),
        /* The cutoff's clock hour from the start of the current one, from
           SO_cutoffDisplay (prompts/031); null when past or with no cutoff. */
        hourIndex: index(local!co, "hourIndex", null),
        /* 99999 keeps""", "wl row hourIndex")
    # the strip reads it
    s = rep(s, """     passed. A row's hour is worked out in whole seconds from the start of the
     current hour, so a cutoff pinned to the hour (the standing cases') falls
     in the hour it starts, not the one before. The hour start is built from
     the clock's UTC parts with datetime(), which carries no milliseconds; the
     labels come from text(), the local frame, as the Supervisor page's do.""",
"""     passed. A row's hour is SO_cutoffDisplay's hourIndex (prompts/031): whole
     seconds from the start of the current hour, so a cutoff pinned to the hour
     (the standing cases') falls in the hour it starts, not the one before; null
     when the cutoff has passed or there is none. The Supervisor runway buckets
     by the same output, so a case sits under the same hour on both pages. The
     hour start here is kept for the pick's hour key; it is built from the
     clock's UTC parts with datetime(), as the rule builds its own; the labels
     come from text(), the local frame, as the Supervisor page's do.""", "wl strip comment")
    s = rep(s, """  local!needsHourIdx: tointeger(a!forEach(
    items: local!needsAll,
    expression: if(
      or(index(fv!item, "isPast", false), not(index(fv!item, "hasCutoff", false))),
      -1,
      tointeger(floor(round(todecimal_26r9(a!defaultValue(index(fv!item, "cutoffTs", null), local!hourStart) - local!hourStart) * 86400, 0) / 3600))
    )
  )),""", """  local!needsHourIdx: tointeger(a!forEach(
    items: local!needsAll,
    expression: index(fv!item, "hourIndex", null)
  )),""", "wl needsHourIdx")
    s = rep(s, """  local!stripBeyond: a!defaultValue(sum(a!forEach(items: local!needsHourIdx, expression: if(fv!item >= 12, 1, 0))), 0),""",
            """  local!stripBeyond: a!defaultValue(sum(a!forEach(items: local!needsHourIdx, expression: if(a!defaultValue(fv!item, -1) >= 12, 1, 0))), 0),""",
            "wl stripBeyond")
    # Part 1: the line above Needs your action, in BOTH mode
    s = rep(s, """                  a!cardLayout(
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: {
                        rule!SO_snowflakeMark(showWhen: local!snowPred),
                        rule!SO_databricksMark(showWhen: not(local!snowPred)),
                        a!richTextItem(text: "  " & "Fail reason", size: "SMALL", color: "#3E7396", style: "STRONG"),
                        a!richTextItem(text: " and ", size: "SMALL", color: "#6E7885"),
                        a!richTextItem(text: "Fail risk", size: "SMALL", color: "#3E7396", style: "STRONG"),
                        a!richTextItem(text: " are model output — computed in " & local!platPred & ", read live, never copied here.", size: "SMALL", color: "#6E7885")
                      },
                      tooltip: "Fail reason and fail risk are model output, computed in " & local!platPred & " and read live."
                    ),""",
"""                  /* IN BOTH MODE THE LINE ALSO NAMES SNOWFLAKE (Scott, 2026-12-18,
                     prompts/031: "shouldn't it also be on the "needs your
                     action" section?"). The grid's instrument, side,
                     counterparty and value are read through SO_dataRef keys
                     that return the Snowflake reference in BOTH mode (read in
                     the rule's source that day), while the two model-output
                     columns are Databricks'. So the line says both, each after
                     its own logo. In SNOWFLAKE and DATABRICKS mode the line and
                     its tooltip are what they were, word for word. */
                  a!cardLayout(
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: if(
                        local!dataMode = "BOTH",
                        {
                          rule!SO_databricksMark(showWhen: true),
                          a!richTextItem(text: "  " & "Fail reason", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " and ", size: "SMALL", color: "#6E7885"),
                          a!richTextItem(text: "Fail risk", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " are model output, computed in Databricks.", size: "SMALL", color: "#6E7885"),
                          a!richTextItem(text: "  ", size: "SMALL", color: "#6E7885"),
                          rule!SO_snowflakeMark(showWhen: true),
                          a!richTextItem(text: "  " & "Trades and counterparties are read from Snowflake. Both are read live, never copied here.", size: "SMALL", color: "#6E7885")
                        },
                        {
                          rule!SO_snowflakeMark(showWhen: local!snowPred),
                          rule!SO_databricksMark(showWhen: not(local!snowPred)),
                          a!richTextItem(text: "  " & "Fail reason", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " and ", size: "SMALL", color: "#6E7885"),
                          a!richTextItem(text: "Fail risk", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " are model output — computed in " & local!platPred & ", read live, never copied here.", size: "SMALL", color: "#6E7885")
                        }
                      ),
                      tooltip: if(
                        local!dataMode = "BOTH",
                        "Fail reason and fail risk are model output, computed in Databricks. Trades and counterparties are read from Snowflake. Both are read live.",
                        "Fail reason and fail risk are model output, computed in " & local!platPred & " and read live."
                      )
                    ),""", "wl BOTH line")
    return s


# ---------------------------------------------------------------- SO_supervisorCommand
def supervisor():
    s = rd("live_SO_supervisorCommand.sail")
    s = rep(s, """        displayHour: index(local!co, "displayHour", null),
""", """        displayHour: index(local!co, "displayHour", null),
        /* The cutoff's clock hour from the start of the current one, from
           SO_cutoffDisplay (prompts/031): the runway's block. Null when the
           cutoff has passed or there is none. */
        hourIndex: index(local!co, "hourIndex", null),
""", "sup row hourIndex")
    # Part 2: the runway by clock hour
    s = rep(s, """  /* ---------------- CUTOFF RUNWAY ----------------
     TWELVE HOURLY BUCKETS FROM NOW, in the LOCAL frame. The bucket index is
     whole hours remaining, and the label is built from text(now(),"HH") — the
     same local-frame route SO_cutoffDisplay uses for displayHour, so a bar and
     the wall clock under it cannot disagree (hour() would return UTC).""",
"""  /* ---------------- CUTOFF RUNWAY ----------------
     TWELVE CLOCK HOURS FROM THE CURRENT ONE (prompts/031, 2026-12-18; until
     then the blocks were filled by whole hours from now under the same clock
     labels, so at 12:15 the "13:00" block held cutoffs from 13:15 to 14:15).
     A row's block is SO_cutoffDisplay's hourIndex, the hour the watchlist's
     cutoff strip reads too, so a case sits under the same hour label on both
     pages: a cutoff at 14:00 is in the "14:00" block. The label is built from
     text(now(),"HH"), the local frame (hour() would return UTC). "Settling
     later" is the rows whose hourIndex is 12 or more.""", "sup runway comment")
    s = rep(s, """        if(and(index(fv!item, "hrsLeft", -1) > 0, tointeger(floor(index(fv!item, "hrsLeft", 0))) = local!h, not(index(fv!item, "inRemediation", false))),""",
            """        if(and(a!defaultValue(index(fv!item, "hourIndex", null), -1) = local!h, not(index(fv!item, "inRemediation", false))),""",
            "sup runway unresolved")
    s = rep(s, """        if(and(index(fv!item, "hrsLeft", -1) > 0, tointeger(floor(index(fv!item, "hrsLeft", 0))) = local!h, index(fv!item, "inRemediation", false)),""",
            """        if(and(a!defaultValue(index(fv!item, "hourIndex", null), -1) = local!h, index(fv!item, "inRemediation", false)),""",
            "sup runway remediation")
    s = rep(s, """  local!beyondIdx: wherecontains(true, a!forEach(items: local!open,
    expression: and(not(index(fv!item, "isPast", false)), index(fv!item, "hrsLeft", 0) >= 12))),""",
            """  local!beyondIdx: wherecontains(true, a!forEach(items: local!open,
    expression: a!defaultValue(index(fv!item, "hourIndex", null), -1) >= 12)),""",
            "sup beyond")
    # Part 4: the escalation wait, one value per escalated row
    s = rep(s, """  /* OLDEST ESCALATION, for the SLA sub-line. Waiting is measured from the write
     that escalated the case (modifiedOn), not from creation. */
  local!oldestEscHrs: if(count(local!escalated) = 0, f#0.0, max(a!forEach(
    items: local!escalated,
    expression: if(a!isNullOrEmpty(index(fv!item, "modifiedOn", null)), f#0.0,
      todecimal_26r9(index(fv!item, "modifiedOn", null) - now()) * -24)
  ))),""", """  /* HOW LONG EACH ESCALATION HAS WAITED, one value per escalated row, read by
     the escalations grid's Waiting column, its sort and the tile's oldest wait
     (prompts/031, 2026-12-18). Waiting is measured from the write that
     escalated the case (modifiedOn), not from creation. A case a process wrote
     has no modifiedOn, so the demo's own escalation read "0h 00m" until that
     day; such a case is measured from its newest "Escalated" event (event type
     7, read from SO Settlement Case Event Type that day: the type both
     SO_triageCase's escalate lane, node 23, and SO_escalateCase, node 4,
     write). One query for all such cases, by their ids; {-1} stands in for an
     empty id list, which a query filter refuses. A case with neither waits 0. */
  local!escNoModIdx: wherecontains(true, a!forEach(items: local!escalated,
    expression: a!isNullOrEmpty(index(fv!item, "modifiedOn", null)))),
  local!escNoModIds: tointeger(a!forEach(items: local!escNoModIdx,
    expression: index(index(local!escalated, fv!item, null), "caseId", null))),
  local!escEvents: if(
    a!isNullOrEmpty(local!escNoModIds),
    {},
    a!queryRecordType(
      recordType: """ + EV_RT + """,
      fields: {
        """ + E_REC + """,
        """ + E_TS + """
      },
      filters: {
        a!queryFilter(field: """ + E_REC + """, operator: "in", value: if(a!isNullOrEmpty(local!escNoModIds), { -1 }, local!escNoModIds)),
        a!queryFilter(field: """ + E_TYPE + """, operator: "=", value: 7)
      },
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500,
        sort: a!sortInfo(field: """ + E_TS + """, ascending: false))
    ).data
  ),
  local!escEventIds: tointeger(a!forEach(items: local!escEvents, expression: fv!item[""" + E_REC + """])),
  local!escEventTs: a!forEach(items: local!escEvents, expression: fv!item[""" + E_TS + """]),
  local!escWaitHrs: a!forEach(
    items: local!escalated,
    expression: a!localVariables(
      local!m: index(fv!item, "modifiedOn", null),
      /* newest first, so the first match is the newest Escalated event */
      local!pos: wherecontains(tointeger(index(fv!item, "caseId", null)), local!escEventIds),
      local!from: if(
        a!isNullOrEmpty(local!m),
        if(a!isNullOrEmpty(local!pos), null, index(local!escEventTs, index(local!pos, 1, 0), null)),
        local!m
      ),
      todecimal_26r9(if(a!isNullOrEmpty(local!from), 0,
        todecimal_26r9(a!defaultValue(local!from, now()) - now()) * -24))
    )
  ),
  /* OLDEST ESCALATION, for the SLA sub-line: the largest of those waits. */
  local!oldestEscHrs: if(count(local!escalated) = 0, f#0.0, max(local!escWaitHrs)),""", "sup oldest wait")
    s = rep(s, """      local!waitHrs: todecimal_26r9(if(a!isNullOrEmpty(index(local!e, "modifiedOn", null)), 0,
        todecimal_26r9(index(local!e, "modifiedOn", null) - now()) * -24)),""",
            """      /* the row's wait, as local!escWaitHrs worked it out (prompts/031) */
      local!waitHrs: todecimal_26r9(index(local!escWaitHrs, fv!index, 0)),""", "sup row wait")
    return s


def probes():
    """the throwaway old copies: the live sources calling zz_p31cutoffOld"""
    wr("zz_p31cutoffOld.sail", rd("live_SO_cutoffDisplay.sail"))
    for live, zz in (("live_SO_analystWatchlist.sail", "zz_p31wlOld.sail"),
                     ("live_SO_supervisorCommand.sail", "zz_p31supOld.sail"),
                     ("live_SO_caseDetail.sail", "zz_p31caseOld.sail")):
        src = rd(live)
        wr(zz, rep(src, "rule!SO_cutoffDisplay(", "rule!zz_p31cutoffOld(", zz))


if __name__ == "__main__":
    wr("SO_cutoffDisplay.sail", cutoff())
    wr("SO_analystWatchlist.sail", watchlist())
    wr("SO_supervisorCommand.sail", supervisor())
    if "--probes" in sys.argv:
        probes()
    print("written:", ", ".join(sorted(f for f in os.listdir(P31) if f.endswith(".sail") and not f.startswith("live_"))))
