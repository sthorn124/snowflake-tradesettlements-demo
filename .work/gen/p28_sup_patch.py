#!/usr/bin/env python3
"""prompts/028: write SO_supervisorCommand version 23 from version 22.

Source: .work/p24/SO_supervisorCommand.sail (version 22, equal to NY's live copy,
read 2026-12-18). Output: .work/p28/SO_supervisorCommand.sail.

  --probe-sla   write .work/p28/zz_p28supSla.sail instead: the same page with the
                "past SLA" test inverted, for check 4 (the escalations tile in
                the state NY's data does not show).

Every edit is an exact replacement of text that occurs once; the script stops
if an anchor is missing or repeated.
"""
import sys

SRC = ".work/p24/SO_supervisorCommand.sail"
OUT = ".work/p28/SO_supervisorCommand.sail"
PROBE = ".work/p28/zz_p28supSla.sail"

src = open(SRC).read()


def once(text, old, new):
    n = text.count(old)
    if n != 1:
        raise SystemExit(f"anchor found {n} times: {old[:80]!r}")
    return text.replace(old, new, 1)


def cut(text, start_marker, end_marker):
    """Return (before, block, after): block runs from start_marker up to,
    not including, end_marker. Both must occur once."""
    for m in (start_marker, end_marker):
        if text.count(m) != 1:
            raise SystemExit(f"marker found {text.count(m)} times: {m[:80]!r}")
    a = text.index(start_marker)
    b = text.index(end_marker)
    if b <= a:
        raise SystemExit("end marker before start marker")
    return text[:a], text[a:b], text[b:]


# ---------------------------------------------------------------- header
src = once(src, """ * SO_supervisorCommand — the house view. Structural authority:
 * mockups/supervisor_command.html.
""", """ * SO_supervisorCommand — the house view. Structural authority:
 * mockups/supervisor_command.html.
 *
 * FROM 2026-12-18 (prompts/028, version 23) THE TOP OF THE PAGE IS
 * mockups/supervisor_command_v2.html: two outcome cards (penalties avoided,
 * straight-through with its gauge and four weekly figures), then four tiles
 * through SO_kpiCard's headline tile, then the runway as twelve hour blocks,
 * with Analyst Queues under Exposure by desk and the rail holding Ask and the
 * reasons. Every figure, sub-line and tooltip is the one the page had: only
 * where each sits and how it is drawn changed. The straight-through trend card
 * is gone; its four points are in the straight-through card.
""")

src = once(src, """ * TYPE SCALE: SMALL muted labels, STANDARD semibold ink values everywhere this
 * screen composes text itself. THE ONE EXCEPTION IS THE KPI VALUE, which
 * SO_kpiCard renders at LARGE — verified by render, not assumed.""",
 """ * TYPE SCALE: SMALL muted labels, STANDARD semibold ink values everywhere this
 * screen composes text itself. THE EXCEPTIONS ARE THE HEADLINE NUMBERS: the
 * tiles' values, which SO_kpiCard's headline tile renders at LARGE_PLUS, the
 * penalties figure at EXTRA_LARGE and the straight-through count line at
 * MEDIUM_PLUS (prompts/028; until then SO_kpiCard rendered them at LARGE —
 * verified by render, not assumed).""")

# ---------------------------------------------------------------- locals
before, old_trend, after = cut(
    src,
    "  /* ---------------- STRAIGHT-THROUGH TREND ----------------",
    "  /* prompts/024: THE TREND IS BY WEEK OVER THE LAST 30 DAYS.",
)
assert "local!cycleRows: a!forEach(" in old_trend
src = before + """  /* ---------------- STRAIGHT-THROUGH, BY WEEK ----------------
     From prompts/028 the four weekly figures are drawn in the straight-through
     card and the trend card is gone. The by-day cycle rows that fed only that
     card's text when the rule returned no rows went with it. */
""" + after

src = once(src, """  local!weekLabels: { "4 wks ago", "3 wks ago", "2 wks ago", "Last 7 days" },""",
           """  local!weekLabels: { "4 wks", "3 wks", "2 wks", "last 7 days" },""")
src = once(src, """  local!haveTrend: local!recentClosed > 0,
""", """  local!haveTrend: local!recentClosed > 0,
  /* The change over four weeks: the last week's figure less the first's. */
  local!wFirst: index(index(local!weekRows, 1, null), "pct", null),
  local!wLast: index(index(local!weekRows, 4, null), "pct", null),
  local!wDelta: if(or(a!isNullOrEmpty(local!wFirst), a!isNullOrEmpty(local!wLast)), null,
    tointeger(local!wLast) - tointeger(local!wFirst)),
""")

# Runway hours: the same two series, one block per hour.
src = once(src, """  local!outsideUsd: local!varUsd - (local!runwayTotal * 1000000),
""", """  local!outsideUsd: local!varUsd - (local!runwayTotal * 1000000),
  /* TWELVE BLOCKS FROM THE SAME TWO SERIES (prompts/028). An hour's value is
     its two series added. An hour whose in-remediation part is more than its
     unresolved part is amber; every other hour with value is red, in three
     steps by its share of the largest such hour: up to a third, up to two
     thirds, above. An empty hour is grey and shows a dot. */
  local!runwayHours: a!forEach(
    items: enumerate(12) + 1,
    expression: a!localVariables(
      local!u: todecimal_26r9(index(local!runwayUnresolved, fv!item, 0)),
      local!r: todecimal_26r9(index(local!runwayRemediation, fv!item, 0)),
      a!map(
        label: index(local!runwayCats, fv!item, ""),
        t: local!u + local!r,
        rem: local!r > local!u
      )
    )
  ),
  local!runwayRedMax: max({ 0, max(a!forEach(items: local!runwayHours,
    expression: if(and(index(fv!item, "t", 0) > 0, not(index(fv!item, "rem", false))), index(fv!item, "t", 0), 0))) }),
  /* The two sentences that sat under the old chart, word for word: they are
     now the heading's tooltip. */
  local!runwayNote: rule!SO_fmtMoney(amount: local!runwayTotal * 1000000, currency: "", compact: true) & " USD eq. settling in the next 12 hours"
    & if(
      local!outsideUsd <= 0,
      "  —  the whole open book settles inside twelve hours.",
      "  ·  " & rule!SO_fmtMoney(amount: local!outsideUsd, currency: "", compact: true)
        & " outside them (" & count(local!carried) & " past cutoff, "
        & count(local!beyond) & " settling later) — the two make up the "
        & rule!SO_fmtMoney(amount: local!varUsd, currency: "", compact: true) & " headline."
    )
    & char(10)
    & "At-risk value only — the book's total hourly settlement volume is not derivable (settlement dates carry no time of day).",
""")

# Outcome and escalation locals, after the escalation rows.
src = once(src, """      sort: a!sortInfo(field: "waitHrs", ascending: false))).data
  ),

  a!formLayout(""", """      sort: a!sortInfo(field: "waitHrs", ascending: false))).data
  ),

  /* ---------------- OUTCOMES (prompts/028) ----------------
     The penalties card's bar is the tile's value as a share of the monthly
     figure the tile's line already quoted, 100 at most. No yearly figure, no
     bar and no share. */
  local!monthUsd: if(a!isNullOrEmpty(index(local!failsYear, "perYearUsd", null)), null,
    todecimal_26r9(index(local!failsYear, "perYearUsd", 0)) / 12),
  local!avoidedPct: if(or(a!isNullOrEmpty(local!monthUsd), a!defaultValue(local!monthUsd, 0) <= 0), null,
    tointeger(round(100 * local!avoidedTotalUsd /_26r9 local!monthUsd, 0))),
  local!avoidedBarFill: if(a!isNullOrEmpty(local!avoidedPct), 0,
    tointeger(round(32 * min({ 100, local!avoidedPct }) /_26r9 100, 0))),
  /* The escalations tile turns solid while the oldest escalation has waited
     longer than the SLA of one hour that its sub-line states. */
  local!escPastSla: and(count(local!escalated) > 0, local!oldestEscHrs > 1),

  a!formLayout(""")

# Today's straight-through share fed only the trend card's text; with the
# card gone it is unused, and the validator refuses an unused local.
src = once(src, """  local!stPct: if(local!resolvedCount = 0, 0, tointeger(round(100 * local!stCount /_26r9 local!resolvedCount, 0))),
""", "")

# ---------------------------------------------------------------- KPI band
before, old_band, after = cut(
    src,
    "      /* ================= KPI BAND OF SIX ================= */",
    "      /* ============ WORK ZONE — wide left, rail right ============",
)

TILE5_TOOLTIP = '''"The share of cases closed in the last " & local!windowDays & " days that the agent released without a person. The gate has been " & local!gatePct & " throughout."'''
TILE6_TOOLTIP = '''"An estimate. " & local!avoidedCount & if(local!avoidedCount = 1, " case", " cases") & " closed on time in the last " & local!windowDays & " days, each at a CSDR-style daily accrual for its asset class times the days its counterparty's fails for that reason have usually run late. The monthly figure is the same sum over every failed settlement in the history, per month. "
              & local!fxBasisNote'''
assert TILE5_TOOLTIP in old_band and TILE6_TOOLTIP in old_band

new_band = '''      /* ================= OUTCOMES — TWO CARDS (prompts/028) =================
         They replace the last two tiles and the straight-through trend card.
         Each keeps its tile's tooltip, word for word. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        alignVertical: "TOP",
        columns: {
          a!columnLayout(contents: a!cardLayout(
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: false,
            style: "#0F5E4B",
            tooltip: ''' + TILE6_TOOLTIP + ''',
            contents: {
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: {
                  a!richTextItem(text: "PENALTIES AVOIDED · LAST " & local!windowDays & " DAYS", color: "#BFE5DA", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: rule!SO_fmtMoney(amount: local!avoidedTotalUsd, currency: "", compact: true), color: "#FFFFFF", size: "EXTRA_LARGE", style: "STRONG"),
                  a!richTextItem(text: " USD eq.", color: "#FFFFFF", size: "MEDIUM", style: "STRONG")
                }
              ),
              /* THE BAR IS GLYPHS, as every bar on this page is: 32 cells of
                 about 3 points each, white on a lighter green. A progress bar's
                 track colour cannot be set, and its light track would not read
                 on this fill. No preventWrapping: whether 32 cells sit on one
                 line at the presenter's width is a browser check. */
              a!richTextDisplayField(
                showWhen: a!isNotNullOrEmpty(local!avoidedPct),
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: a!forEach(items: enumerate(32) + 1, expression: a!richTextItem(
                  text: "▇",
                  color: if(fv!item <= local!avoidedBarFill, "#FFFFFF", "#448173")
                ))
              ),
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: if(
                  a!isNullOrEmpty(local!avoidedPct),
                  a!richTextItem(
                    text: local!avoidedCount & if(local!avoidedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.",
                    color: "#E4F4EF", size: "STANDARD"
                  ),
                  {
                    a!richTextItem(text: local!avoidedPct & "%", color: "#FFFFFF", size: "STANDARD", style: "STRONG"),
                    a!richTextItem(
                      text: " of the ~" & rule!SO_fmtMoney(amount: local!monthUsd, currency: "", compact: true)
                        & " this book loses to fails in a month · " & local!avoidedCount
                        & if(local!avoidedCount = 1, " case", " cases") & " closed on time",
                      color: "#E4F4EF", size: "STANDARD"
                    )
                  }
                )
              )
            }
          )),
          a!columnLayout(contents: a!cardLayout(
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: true,
            tooltip: ''' + TILE5_TOOLTIP + ''',
            contents: a!sideBySideLayout(
              alignVertical: "MIDDLE",
              marginBelow: "NONE",
              items: {
                a!sideBySideItem(width: "MINIMIZE", item: a!gaugeField(
                  label: "Straight-through, last " & local!windowDays & " days",
                  labelPosition: "COLLAPSED",
                  percentage: if(local!st30Total = 0, 0, local!st30Pct),
                  primaryText: if(local!st30Total = 0, "—", a!gaugePercentage()),
                  secondaryText: "target 60",
                  color: if(local!st30Total = 0, "#6E7885", if(local!st30Pct >= 60, "#17715B", "#96590A")),
                  size: "LARGE",
                  align: "CENTER",
                  marginBelow: "NONE"
                )),
                a!sideBySideItem(item: {
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "NONE",
                    value: a!richTextItem(text: "STRAIGHT-THROUGH · LAST " & local!windowDays & " DAYS", color: "#6E7885", size: "SMALL", style: "STRONG")
                  ),
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "LESS",
                    value: a!richTextItem(
                      text: if(local!st30Total = 0, "Nothing resolved yet",
                        local!st30Count & " of " & local!st30Total & " cases closed with no analyst"),
                      color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"
                    )
                  ),
                  /* FOUR WEEKLY FIGURES, oldest first, the last filled green.
                     Each is a tag over its label; the arrows are text. */
                  a!sideBySideLayout(
                    showWhen: local!haveTrend,
                    alignVertical: "TOP",
                    spacing: "DENSE",
                    marginBelow: "NONE",
                    items: a!flatten(a!forEach(
                      items: { 1, 2, 3, 4 },
                      expression: {
                        a!sideBySideItem(width: "MINIMIZE", item: {
                          a!tagField(
                            labelPosition: "COLLAPSED",
                            align: "CENTER",
                            size: "STANDARD",
                            marginBelow: "NONE",
                            tags: a!tagItem(
                              text: a!defaultValue(index(index(local!weekRows, fv!item, null), "pct", null), "—") & "",
                              backgroundColor: if(fv!item = 4, "#17715B", "#E3F3EE"),
                              textColor: if(fv!item = 4, "#FFFFFF", "#115C49")
                            )
                          ),
                          a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            align: "CENTER",
                            marginBelow: "NONE",
                            value: a!richTextItem(text: index(local!weekLabels, fv!item, ""), color: "#6E7885", size: "SMALL")
                          )
                        }),
                        a!sideBySideItem(width: "MINIMIZE", showWhen: fv!item < 4, item: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          marginBelow: "NONE",
                          value: a!richTextItem(text: "→", color: "#9AA3AF", size: "STANDARD")
                        ))
                      }
                    ))
                  ),
                  a!richTextDisplayField(
                    showWhen: local!haveTrend,
                    labelPosition: "COLLAPSED",
                    marginAbove: "LESS",
                    value: {
                      a!richTextItem(
                        showWhen: a!isNotNullOrEmpty(local!wDelta),
                        text: if(a!defaultValue(local!wDelta, 0) > 0,
                          "▲ " & local!wDelta & if(local!wDelta = 1, " point", " points") & " in four weeks",
                          if(a!defaultValue(local!wDelta, 0) < 0,
                            "▼ " & abs(local!wDelta) & if(abs(local!wDelta) = 1, " point", " points") & " in four weeks",
                            "No change in four weeks")),
                        color: if(a!defaultValue(local!wDelta, 0) > 0, "#17715B", if(a!defaultValue(local!wDelta, 0) < 0, "#96590A", "#454F5C")),
                        size: "SMALL", style: "STRONG"
                      ),
                      a!richTextItem(
                        text: if(a!isNullOrEmpty(local!wDelta), "Gate held at " & local!gatePct & " throughout",
                          " · gate held at " & local!gatePct & " throughout"),
                        color: "#454F5C", size: "SMALL"
                      )
                    }
                  )
                })
              }
            )
          ))
        }
      ),

      /* ================= FOUR TILES (prompts/028) =================
         SO_kpiCard's headline tile: the number first and larger, the card
         filled. Figures, sub-lines and tooltips are the ones the six-tile band
         had for these four. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        columns: {
'''

# The four old tile calls, kept whole, with the headline inputs added and the
# colours prompts/028 gives.
tiles_start = old_band.index("          a!columnLayout(contents: rule!SO_kpiCard(")
tiles = old_band[tiles_start:]
calls = tiles.split("          a!columnLayout(contents: rule!SO_kpiCard(")[1:]
assert len(calls) == 6, len(calls)
four = calls[:4]

def patch_tile(body, old_accent, new_accent, extra, value_color=None):
    body = once(body, f'accentColor: "{old_accent}",', f'accentColor: "{new_accent}",')
    if value_color:
        old_vc, new_vc = value_color
        body = once(body, old_vc, new_vc)
    # The call ends with "          ))" and, for the first three, ",\n".
    end = body.rindex("          ))")
    head = body[:end].rstrip()
    assert head.endswith(")") or head.endswith('"') or head.endswith("Note"), head[-40:]
    return head + ",\n" + extra + "\n          ))"

t1 = patch_tile(four[0], "#9AA6B3", "#8793A3",
                '''            headline: true,
            subColor: "#6E7885"''')
t2 = patch_tile(four[1], "#3E7396", "#3E6FA8",
                '''            headline: true,
            fillColor: "#E9F0F8",
            subColor: "#3D5876"''')
t3 = patch_tile(four[2], "#C98A2B", "#C07A12",
                '''            headline: true,
            fillColor: "#FBF0DC",
            subColor: "#7A5A1E"''',
                value_color=('valueColor: if(count(local!inside) > 0, "#96590A", "#17715B"),',
                             'valueColor: "#8A5200",'))
t4 = patch_tile(four[3], "#B3261E", "#7C211B",
                '''            headline: true,
            /* Solid while the oldest escalation has waited past the SLA;
               otherwise white with the bar. */
            fillColor: if(local!escPastSla, "#A8322A", null),
            inkColor: if(local!escPastSla, "#FFFFFF", null),
            subColor: if(local!escPastSla, "#FBDAD7", "#6E7885"),
            tag: if(local!escPastSla, "PAST SLA", null)''',
                value_color=('valueColor: if(count(local!escalated) > 0, "#B3261E", "#17715B"),',
                             'valueColor: if(local!escPastSla, "#FFFFFF", if(count(local!escalated) > 0, "#B3261E", "#17715B")),'))

new_band += ",\n".join("          a!columnLayout(contents: rule!SO_kpiCard(" + t for t in (t1, t2, t3, t4))
new_band += '''
        }
      ),

'''
src = before + new_band + after

# ---------------------------------------------------------------- work zone
# Pieces of the old work zone, each cut whole.
RUNWAY_START = '''            a!cardLayout(
                        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                        contents: {
                          a!sideBySideLayout(
                            alignVertical: "MIDDLE", marginBelow: "STANDARD",
                            items: {
                              a!sideBySideItem(item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: a!richTextItem(text: "CUTOFF RUNWAY'''
EXPOSURE_START = '''            a!cardLayout(
                          padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                          contents: {
                            a!sideBySideLayout(
                              alignVertical: "MIDDLE", marginBelow: "STANDARD",
                              items: {
                                /* NO TAG FROM 2026-12-17'''
LEFT_END = '''          }),
          a!columnLayout(width: "MEDIUM_PLUS", contents: {'''
ST_START = '''            a!cardLayout(
                        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                        contents: {
                          a!richTextDisplayField(
                            labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                            value: a!richTextItem(text: "STRAIGHT-THROUGH RATE BY WEEK"'''
REASONS_START = '''            a!cardLayout(
                              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                              contents: {
                                a!sideBySideLayout(
                                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                                  items: {
                                    a!sideBySideItem(item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED",
                                      value: a!richTextItem(text: "OPEN FAILS BY PREDICTED REASON"'''
QUEUES_START = '''            a!cardLayout(
                              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true,
                              contents: {
                                a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                                  value: {
                                    a!richTextItem(text: "ANALYST QUEUES"'''
ZONE_END = '''
          })
        }
      ),

      /* ================= ESCALATIONS — FULL WIDTH ================= */'''

for m in (RUNWAY_START, EXPOSURE_START, LEFT_END, ST_START, REASONS_START, QUEUES_START, ZONE_END):
    assert src.count(m) == 1, m[-60:]

i_run = src.index(RUNWAY_START)
i_exp = src.index(EXPOSURE_START)
i_left_end = src.index(LEFT_END)
i_st = src.index(ST_START)
i_rea = src.index(REASONS_START)
i_que = src.index(QUEUES_START)
i_zone_end = src.index(ZONE_END)
assert i_run < i_exp < i_left_end < i_st < i_rea < i_que < i_zone_end

head = src[:i_run]
exposure = src[i_exp:i_left_end].rstrip()          # ends with the card's ")"
right_open = src[i_left_end:i_st]                  # LEFT_END + the Ask panel + ",\n"
reasons = src[i_rea:i_que].rstrip()
assert reasons.endswith("),"), reasons[-20:]
reasons = reasons[:-1]                             # last in the rail: no comma
queues = src[i_que:i_zone_end]
tail = src[i_zone_end:]
assert exposure.endswith(")"), exposure[-20:]

# Analyst queues: the count moves up beside the heading, the footer goes.
queues = once(queues, '''                                a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                                  value: {
                                    a!richTextItem(text: "ANALYST QUEUES", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                    a!richTextItem(text: "   open work, by who holds it", color: "#6E7885", size: "SMALL")
                                  }
                                ),''', '''                                /* prompts/028: under Exposure by desk, with the
                                   count beside the heading where the footer was. */
                                a!sideBySideLayout(
                                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                                  items: {
                                    a!sideBySideItem(item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED",
                                      value: a!richTextItem(text: "ANALYST QUEUES", color: "#454F5C", size: "SMALL", style: "STRONG")
                                    )),
                                    a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED", align: "RIGHT",
                                      value: a!richTextItem(
                                        text: "open work, by who holds it"
                                          & if(count(local!queueRows) = 0, "",
                                            " · " & local!openCount & " in queue across " & count(local!queueRows)
                                              & if(count(local!queueRows) = 1, " holder", " holders")),
                                        color: "#6E7885", size: "SMALL"
                                      )
                                    ))
                                  }
                                ),''')
queues = once(queues, ''',
                                a!richTextDisplayField(
                                  showWhen: count(local!queueRows) > 0,
                                  labelPosition: "COLLAPSED",
                                  value: a!richTextItem(
                                    text: local!openCount & " in queue across " & count(local!queueRows)
                                      & if(count(local!queueRows) = 1, " holder", " holders"),
                                    color: "#6E7885", size: "SMALL"
                                  )
                                )
                              }''', '''
                              }''')

RUNWAY_NEW = '''            a!cardLayout(
                        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                        contents: {
                          a!sideBySideLayout(
                            alignVertical: "MIDDLE", marginBelow: "STANDARD",
                            items: {
                              a!sideBySideItem(item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                tooltip: if(local!runwayTotal > 0, local!runwayNote, null),
                                value: a!richTextItem(text: "CUTOFF RUNWAY — NEXT 12 HOURS", color: "#454F5C", size: "SMALL", style: "STRONG")
                              )),
                              a!sideBySideItem(width: "MINIMIZE", showWhen: local!runwayTotal > 0, item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED", align: "RIGHT",
                                value: {
                                  a!richTextItem(text: rule!SO_fmtMoney(amount: local!runwayTotal * 1000000, currency: "", compact: true) & " USD eq.",
                                    color: "#1B2330", size: "SMALL", style: "STRONG"),
                                  a!richTextItem(text: " at risk, settling by hour", color: "#6E7885", size: "SMALL")
                                }
                              ))
                            }
                          ),
                          a!richTextDisplayField(
                            showWhen: local!runwayTotal = 0,
                            labelPosition: "COLLAPSED",
                            value: a!richTextItem(
                              text: "Nothing at risk in the next twelve hours." & if(count(local!carried) = 0, "",
                                "  " & count(local!carried) & if(count(local!carried) = 1, " case is", " cases are") & " already past cutoff and shown as carryover."),
                              color: "#6E7885", size: "STANDARD"
                            )
                          ),
                          /* TWELVE HOUR BLOCKS (prompts/028), in place of the
                             column chart. The hour above each block, the first in
                             bold; in the block the hour's value at risk, or a dot.
                             Colours by local!runwayHours. Whether twelve blocks
                             sit on one row with each value whole is a browser
                             check: the render carries no geometry. */
                          a!columnsLayout(
                            showWhen: local!runwayTotal > 0,
                            spacing: "DENSE",
                            marginBelow: "LESS",
                            columns: a!forEach(
                              items: local!runwayHours,
                              expression: a!localVariables(
                                local!t: todecimal_26r9(index(fv!item, "t", 0)),
                                local!share: if(local!runwayRedMax <= 0, 0, local!t /_26r9 local!runwayRedMax),
                                local!bg: if(local!t <= 0, "#EEF1F5",
                                  if(index(fv!item, "rem", false), "#D9A441",
                                    if(local!share <= 1 / 3, "#F3C9C4",
                                      if(local!share <= 2 / 3, "#DE7D74", "#A8322A")))),
                                local!ink: if(local!t <= 0, "#B4BCC8",
                                  if(index(fv!item, "rem", false), "#3D2A00",
                                    if(local!share <= 1 / 3, "#6E1A14", "#FFFFFF"))),
                                a!columnLayout(contents: {
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED", align: "CENTER", marginBelow: "NONE",
                                    value: a!richTextItem(
                                      text: index(fv!item, "label", ""),
                                      color: if(fv!index = 1, "#1B2330", "#6E7885"),
                                      size: "SMALL",
                                      style: if(fv!index = 1, "STRONG", "PLAIN")
                                    )
                                  ),
                                  a!cardLayout(
                                    padding: "EVEN_LESS", shape: "SEMI_ROUNDED", showBorder: false,
                                    style: local!bg,
                                    contents: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED", align: "CENTER",
                                      marginAbove: "LESS", marginBelow: "LESS",
                                      value: a!richTextItem(
                                        text: if(local!t <= 0, "·", rule!SO_fmtMoney(amount: local!t * 1000000, currency: "", compact: true)),
                                        color: local!ink, size: "STANDARD", style: "STRONG"
                                      )
                                    )
                                  )
                                })
                              )
                            )
                          ),
                          a!richTextDisplayField(
                            showWhen: local!runwayTotal > 0,
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "■ ", color: "#A8322A", size: "SMALL"),
                              a!richTextItem(text: "Predicted fail, unresolved (darker = more)", color: "#454F5C", size: "SMALL"),
                              a!richTextItem(text: "     ■ ", color: "#D9A441", size: "SMALL"),
                              a!richTextItem(text: "In remediation", color: "#454F5C", size: "SMALL"),
                              a!richTextItem(
                                text: "     ·     " & if(
                                  local!outsideUsd <= 0,
                                  "The whole open book settles inside twelve hours.",
                                  rule!SO_fmtMoney(amount: local!outsideUsd, currency: "", compact: true)
                                    & " outside the window: " & count(local!carried) & " past cutoff, "
                                    & count(local!beyond) & " settling later"
                                ),
                                color: "#454F5C", size: "SMALL"
                              )
                            }
                          )
                        }
                      ),
'''

src = (head + RUNWAY_NEW + exposure + ",\n" + queues.rstrip() + "\n"
       + right_open + reasons + tail)

src = once(src, "      /* ============ WORK ZONE — wide left, rail right ============\n",
           "      /* ============ WORK ZONE — wide left, rail right ============\n"
           "         FROM prompts/028 (2026-12-18): the left column holds the runway (twelve\n"
           "         hour blocks, no chart), Exposure by desk and Analyst Queues; the rail\n"
           "         holds Ask across the book and Open fails by predicted reason. The\n"
           "         straight-through trend card is gone. What follows is the record of\n"
           "         the 2026-09-09 layout, and its notes on the chart's height are history.\n\n")

if "--probe-sla" in sys.argv:
    src = once(src, "  local!escPastSla: and(count(local!escalated) > 0, local!oldestEscHrs > 1),",
               "  local!escPastSla: not(and(count(local!escalated) > 0, local!oldestEscHrs > 1)),")
    open(PROBE, "w").write(src)
    print("wrote", PROBE)
else:
    open(OUT, "w").write(src)
    print("wrote", OUT)
