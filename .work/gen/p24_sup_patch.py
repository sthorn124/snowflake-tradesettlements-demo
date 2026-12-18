#!/usr/bin/env python3
"""prompts/024 Part 3: write SO_supervisorCommand from version 20.

  python3 p24_sup_patch.py <repo root>

Reads .work/p23/SO_supervisorCommand.sail (deployed version 20) and writes
.work/p24/SO_supervisorCommand.sail. Every straight-through figure becomes the
page's resolved cases plus SO_penaltiesAvoidedRecent's rows (the desk's cases
closed in the last 30 days):
  - the tile: "Straight-through · 30 days", the agent-released share of all of
    them, "A of B resolved · gate at 80", the prompt's tooltip, colours as before;
  - the trend card: "STRAIGHT-THROUGH RATE BY WEEK", four points ("4 wks ago",
    "3 wks ago", "2 wks ago", "Last 7 days"), the page's resolved cases in the
    last; the "cycle on record" text only when the rule returns no rows;
  - the desk grid's STP column: each listed desk's resolved cases plus its
    byDesk rows, tooltip "in the last 30 days". No desk is added.
The Penalties tile already reads the rule.
Version 22 (Scott's ruling, 2026-12-17, "Make it 30 days"; prompts/025 Part 4's
first bullet): the House line under the desk grid ends with the tile's 30-day
percentage, the same words. Version 21 was this script without step 7.
Every replacement must match exactly once, or the script stops.
"""
import pathlib
import sys

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
src = (root / ".work/p23/SO_supervisorCommand.sail").read_text()


def sub(text, old, new):
    n = text.count(old)
    if n != 1:
        sys.exit(f"expected one match, found {n}: {old[:80]!r}")
    return text.replace(old, new)


s = src

# 1. The 30-day figures, after the penalties' locals.
s = sub(s, """  local!avoidedCount: local!resolvedCount + local!recentCount,
""",
"""  local!avoidedCount: local!resolvedCount + local!recentCount,
  /* STRAIGHT-THROUGH OVER THE LAST 30 DAYS (prompts/024). The same rule's rows:
     every case the desk closed in the window, how many the agent released
     (closed by "SO Triage Agent"), by week and by desk. The tile, the trend and
     the desk STP column are those plus the resolved cases on this page, which
     count in the last week. The rows are SO Past Case, Appian's own table, so
     no mark. */
  local!recentClosed: a!defaultValue(index(local!recentAvoided, "closedCount", 0), 0),
  local!recentAgent: a!defaultValue(index(local!recentAvoided, "agentCount", 0), 0),
  local!recentWeeks: a!defaultValue(index(local!recentAvoided, "byWeek", {}), {}),
  local!recentDesks: a!defaultValue(index(local!recentAvoided, "byDesk", {}), {}),
  local!st30Count: local!stCount + local!recentAgent,
  local!st30Total: local!resolvedCount + local!recentClosed,
  local!st30Pct: if(local!st30Total = 0, 0, tointeger(round(100 * local!st30Count /_26r9 local!st30Total, 0))),
  local!gatePct: tointeger(round(100 * cons!SO_CONFIDENCE_THRESHOLD, 0)),
""")

# 2. The desk rows: STP adds the desk's 30-day rows.
s = sub(s, """      local!dRes: if(a!isNullOrEmpty(local!dResIdx), {}, index(local!resolved, local!dResIdx, {})),
      a!map(""",
"""      local!dRes: if(a!isNullOrEmpty(local!dResIdx), {}, index(local!resolved, local!dResIdx, {})),
      /* prompts/024: the desk's cases closed in the last 30 days (byDesk). */
      local!dRecIdx: if(a!isNullOrEmpty(local!recentDesks), {},
        wherecontains(tostring(local!d), a!forEach(items: local!recentDesks, expression: tostring(index(fv!item, "desk", ""))))),
      local!dRec: if(a!isNullOrEmpty(local!dRecIdx), null, index(local!recentDesks, local!dRecIdx[1], null)),
      local!dSt: if(count(local!dRes) = 0, 0, sum(a!forEach(items: local!dRes, expression: if(index(fv!item, "straightThrough", false), 1, 0)))),
      local!dStAll: local!dSt + a!defaultValue(index(local!dRec, "agent", 0), 0),
      local!dAll: count(local!dRes) + a!defaultValue(index(local!dRec, "closed", 0), 0),
      a!map(""")
s = sub(s, """        stPct: if(count(local!dRes) = 0, null,
          tointeger(round(100 * sum(a!forEach(items: local!dRes, expression: if(index(fv!item, "straightThrough", false), 1, 0))) /_26r9 count(local!dRes), 0)))""",
"""        stPct: if(local!dAll = 0, null,
          tointeger(round(100 * local!dStAll /_26r9 local!dAll, 0)))""")

# 3. The trend: four weeks when the rule has rows.
s = sub(s, """  local!haveTrend: count(local!cycleRows) >= 2,""",
"""  /* prompts/024: THE TREND IS BY WEEK OVER THE LAST 30 DAYS. Four points,
     oldest first, from the rule's byWeek; the resolved cases on this page count
     in the last. The cycle rows above feed only the text shown when the rule
     returns no rows. */
  local!weekLabels: { "4 wks ago", "3 wks ago", "2 wks ago", "Last 7 days" },
  local!weekRows: a!forEach(
    items: { 1, 2, 3, 4 },
    expression: a!localVariables(
      local!w: index(local!recentWeeks, fv!item, null),
      local!wClosed: a!defaultValue(index(local!w, "closed", 0), 0) + if(fv!item = 4, local!resolvedCount, 0),
      local!wAgent: a!defaultValue(index(local!w, "agent", 0), 0) + if(fv!item = 4, local!stCount, 0),
      a!map(
        label: index(local!weekLabels, fv!item, ""),
        closed: local!wClosed,
        agent: local!wAgent,
        pct: if(local!wClosed = 0, null, tointeger(round(100 * local!wAgent /_26r9 local!wClosed, 0)))
      )
    )
  ),
  local!haveTrend: local!recentClosed > 0,""")

# 4. The tile.
s = sub(s, """            label: "Straight-through today",
            value: if(local!resolvedCount = 0, "—", local!stPct & ""),
            valueColor: if(local!resolvedCount = 0, "#6E7885", if(local!stPct >= 60, "#17715B", "#96590A")),
            unit: if(local!resolvedCount = 0, "", "%"),
            sub: if(local!resolvedCount = 0, "nothing resolved yet today",
              local!stCount & " of " & local!resolvedCount & " resolved · gate at "
                & tointeger(round(100 * cons!SO_CONFIDENCE_THRESHOLD, 0))),
            accentColor: "#17715B",
            snowMarked: false,
            tooltip: ""
          )),""",
"""            /* prompts/024: the last 30 days, the resolved cases on this page
               plus the cases the desk closed in that window. */
            label: "Straight-through · " & local!windowDays & " days",
            value: if(local!st30Total = 0, "—", local!st30Pct & ""),
            valueColor: if(local!st30Total = 0, "#6E7885", if(local!st30Pct >= 60, "#17715B", "#96590A")),
            unit: if(local!st30Total = 0, "", "%"),
            sub: if(local!st30Total = 0, "nothing resolved yet",
              local!st30Count & " of " & local!st30Total & " resolved · gate at " & local!gatePct),
            accentColor: "#17715B",
            snowMarked: false,
            tooltip: "The share of cases closed in the last " & local!windowDays & " days that the agent released without a person. The gate has been " & local!gatePct & " throughout."
          )),""")

# 5. The STP column's tooltip.
s = sub(s, """                                  helpTooltip: "Straight-through — the share of this desk's resolved cases that cleared without a human touch.",""",
"""                                  helpTooltip: "Straight-through — the share of this desk's cases resolved in the last " & local!windowDays & " days that cleared without a human touch.",""")

# 6. The trend card: title and chart.
s = sub(s, """value: a!richTextItem(text: "STRAIGHT-THROUGH RATE BY CYCLE", color: "#454F5C", size: "SMALL", style: "STRONG")""",
"""value: a!richTextItem(text: "STRAIGHT-THROUGH RATE BY WEEK", color: "#454F5C", size: "SMALL", style: "STRONG")""")
s = sub(s, """                            categories: a!forEach(items: local!cycleRows, expression: index(fv!item, "cycle", "")),
                            series: a!chartSeries(label: "Straight-through %", data: a!forEach(items: local!cycleRows, expression: index(fv!item, "pct", 0))),""",
"""                            categories: a!forEach(items: local!weekRows, expression: index(fv!item, "label", "")),
                            series: a!chartSeries(label: "Straight-through %", data: a!forEach(items: local!weekRows, expression: index(fv!item, "pct", null))),""")

# 7. The House line: the tile's 30-day percentage (version 22).
s = sub(s, """                                    & if(local!resolvedCount = 0, "", "  ·  " & local!stPct & "% straight-through"),""",
"""                                    & if(local!st30Total = 0, "", "  ·  " & local!st30Pct & "% straight-through"),""")

out = root / ".work/p24/SO_supervisorCommand.sail"
out.write_text(s)
print("wrote", out, len(s))
