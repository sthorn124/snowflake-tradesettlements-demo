#!/usr/bin/env python3
"""prompts/023 Part 4: write SO_supervisorCommand from version 19.

  python3 p23_sup_patch.py <repo root>

Reads .work/p20/SO_supervisorCommand.sail (deployed version 19) and writes
.work/p23/SO_supervisorCommand.sail. Only the "Penalties avoided" tile and the
locals it reads change:
  - SO_failHistoryStats is read once whether or not a case is resolved;
  - SO_penaltiesAvoidedRecent adds the cases closed on time in the last 30 days;
  - label "Penalties avoided · 30 days", value the two sums added, the line
    under it "of ~<yearly / 12> a month lost to fails" (or "N fails prevented ·
    CSDR est." with N the two counts added, when the yearly figure is withheld),
    and the tooltip of the prompt, then the FX basis note as before.
Every replacement must match exactly once, or the script stops.
"""
import pathlib
import sys

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
src = (root / ".work/p20/SO_supervisorCommand.sail").read_text()


def sub(text, old, new):
    n = text.count(old)
    if n != 1:
        sys.exit(f"expected one match, found {n}: {old[:80]!r}")
    return text.replace(old, new)


s = src

# 1. The comment and the stats read: once, whatever is resolved.
s = sub(s, """  /* PENALTIES AVOIDED (prompts/020) — each resolved case's expected penalty,
     as the case screen gives it: the daily accrual at its asset class's rate
     (SO_penaltyAccrual) times the days its counterparty's fails for that reason
     have usually run late (SO_usualDaysLate), converted to USD eq. The averages
     for every case come from ONE grouped query (SO_failHistoryStats), read only
     when something is resolved. Appian-computed, no mark. */
  local!failStats: if(local!resolvedCount = 0, {}, rule!SO_failHistoryStats(dataMode: local!dataMode)),""",
"""  /* PENALTIES AVOIDED (prompts/020) — each resolved case's expected penalty,
     as the case screen gives it: the daily accrual at its asset class's rate
     (SO_penaltyAccrual) times the days its counterparty's fails for that reason
     have usually run late (SO_usualDaysLate), converted to USD eq. The averages
     for every case come from ONE grouped query (SO_failHistoryStats).
     FROM prompts/023 THE TILE READS THE LAST 30 DAYS: these resolved cases plus
     the cases the desk closed on time in that window (SO_penaltiesAvoidedRecent,
     rows of SO Past Case), priced the same way. So the stats are read once
     whether or not a case is resolved, and passed to both. Appian-computed,
     no mark. */
  local!failStats: rule!SO_failHistoryStats(dataMode: local!dataMode),""")

# 2. The recent cases and the tile's total, after the resolved sum.
s = sub(s, """  /* WHAT FAILS COST THE BOOK A YEAR (SO_failsCostPerYear): the same sum over""",
"""  local!recentAvoided: rule!SO_penaltiesAvoidedRecent(dataMode: local!dataMode, stats: local!failStats),
  local!recentCount: a!defaultValue(index(local!recentAvoided, "count", 0), 0),
  local!windowDays: a!defaultValue(index(local!recentAvoided, "windowDays", 30), 30),
  local!avoidedTotalUsd: local!avoidedUsd + a!defaultValue(index(local!recentAvoided, "totalUsd", 0), 0),
  local!avoidedCount: local!resolvedCount + local!recentCount,
  /* WHAT FAILS COST THE BOOK A YEAR (SO_failsCostPerYear): the same sum over""")

# 3. The tile.
s = sub(s, """          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Penalties avoided (est.)",
            value: rule!SO_fmtMoney(amount: local!avoidedUsd, currency: "", compact: true),
            valueColor: "#17715B",
            unit: "USD eq.",
            sub: if(a!isNullOrEmpty(index(local!failsYear, "perYearUsd", null)), local!resolvedCount & if(local!resolvedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.", "of ~" & rule!SO_fmtMoney(amount: index(local!failsYear, "perYearUsd", null), currency: "", compact: true) & " a year lost to fails"),
            accentColor: "#17715B",
            snowMarked: false,
            /* The prompt's words, then the conversion basis every USD eq. figure
               on this screen carries (Display vocabulary, FX). */
            tooltip: "CSDR-style daily accrual on each resolved case, at its asset class's rate, times the days its counterparty's fails for that reason have usually run late. The yearly figure is the same sum over every failed settlement in the history. "
              & local!fxBasisNote
          ))""",
"""          a!columnLayout(contents: rule!SO_kpiCard(
            /* prompts/023: the last 30 days (the window is the rule's one
               named value), today's resolved cases plus the cases closed on
               time in it, over what fails cost the book a month. */
            label: "Penalties avoided · " & local!windowDays & " days",
            value: rule!SO_fmtMoney(amount: local!avoidedTotalUsd, currency: "", compact: true),
            valueColor: "#17715B",
            unit: "USD eq.",
            sub: if(a!isNullOrEmpty(index(local!failsYear, "perYearUsd", null)), local!avoidedCount & if(local!avoidedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.", "of ~" & rule!SO_fmtMoney(amount: a!defaultValue(index(local!failsYear, "perYearUsd", null), 0) / 12, currency: "", compact: true) & " a month lost to fails"),
            accentColor: "#17715B",
            snowMarked: false,
            /* The prompt's words, then the conversion basis every USD eq. figure
               on this screen carries (Display vocabulary, FX). */
            tooltip: "An estimate. " & local!avoidedCount & if(local!avoidedCount = 1, " case", " cases") & " closed on time in the last " & local!windowDays & " days, each at a CSDR-style daily accrual for its asset class times the days its counterparty's fails for that reason have usually run late. The monthly figure is the same sum over every failed settlement in the history, per month. "
              & local!fxBasisNote
          ))""")

out = root / ".work/p23/SO_supervisorCommand.sail"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(s)
print("wrote", out, len(s), "chars")
