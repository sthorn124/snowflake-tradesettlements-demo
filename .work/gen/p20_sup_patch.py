#!/usr/bin/env python3
"""prompts/020 Part 4: write SO_supervisorCommand from version 17.

Reads .work/p21/SO_supervisorCommand.sail (version 17, as deployed) and writes
the patched source to the path given (default .work/p20/SO_supervisorCommand.sail).

  --no-year   leave the yearly figure off the tile (the prompt's fallback when
              it adds more than a second to the page)

Every replacement must match exactly once, or the script stops.
"""
import sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / ".work/p21/SO_supervisorCommand.sail"
args = [a for a in sys.argv[1:] if not a.startswith("--")]
NO_YEAR = "--no-year" in sys.argv
OUT = pathlib.Path(args[0]) if args else ROOT / ".work/p20/SO_supervisorCommand.sail"
s = SRC.read_text()


def rep(old, new):
    global s
    n = s.count(old)
    if n != 1:
        sys.exit(f"expected 1 match, found {n}: {old[:90]!r}")
    s = s.replace(old, new)


# 1. Two more references: the counterparty and the asset class of each case.
rep("""  local!dr_case_counterparty_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.riskTier"),
""", """  local!dr_case_counterparty_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.riskTier"),
  local!dr_case_trade_counterpartyId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.counterpartyId"),
  local!dr_case_instrument_assetClass: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
""")
rep("""      local!dr_case_prediction_riskTier
    },""", """      local!dr_case_prediction_riskTier,
      local!dr_case_trade_counterpartyId,
      local!dr_case_instrument_assetClass
    },""")

# 2. Each row carries them.
rep("""        usd: rule!SO_fxToUsd(amount: local!notional, currency: local!ccy),
""", """        usd: rule!SO_fxToUsd(amount: local!notional, currency: local!ccy),
        counterpartyId: index(fv!item, local!dr_case_trade_counterpartyId, null),
        assetClass: index(fv!item, local!dr_case_instrument_assetClass, null),
""")

# 3. Penalties avoided: each resolved case's expected penalty, as the case screen gives it.
YEAR = "" if NO_YEAR else """  /* WHAT FAILS COST THE BOOK A YEAR (SO_failsCostPerYear): the same sum over
     every failed settlement in the history, divided by the years it spans.
     One grouped query and two one-row reads. */
  local!failsYear: rule!SO_failsCostPerYear(dataMode: local!dataMode),
"""
rep("""  /* PENALTIES AVOIDED — one day of CSDR accrual on each resolved case, had it
     failed. SO_penaltyAccrual is the SAME rule the case screen uses, so the
     house figure and the case figure cannot disagree. Appian-computed, no mark. */
  local!avoidedUsd: if(local!resolvedCount = 0, 0, sum(a!forEach(
    items: local!resolved,
    expression: rule!SO_fxToUsd(
      amount: todecimal_26r9(a!defaultValue(index(rule!SO_penaltyAccrual(value: index(fv!item, "notional", 0), currency: index(fv!item, "ccy", "")), "daily", 0), 0)),
      currency: index(fv!item, "ccy", "")
    )
  ))),
""", """  /* PENALTIES AVOIDED (prompts/020) — each resolved case's expected penalty,
     as the case screen gives it: the daily accrual at its asset class's rate
     (SO_penaltyAccrual) times the days its counterparty's fails for that reason
     have usually run late (SO_usualDaysLate), converted to USD eq. The averages
     for every case come from ONE grouped query (SO_failHistoryStats), read only
     when something is resolved. Appian-computed, no mark. */
  local!failStats: if(local!resolvedCount = 0, {}, rule!SO_failHistoryStats(dataMode: local!dataMode)),
  local!avoidedUsd: if(local!resolvedCount = 0, 0, sum(a!forEach(
    items: local!resolved,
    expression: a!localVariables(
      local!u: rule!SO_usualDaysLate(
        counterpartyId: index(fv!item, "counterpartyId", null),
        failReason: index(fv!item, "failReason", null),
        dataMode: local!dataMode,
        stats: local!failStats
      ),
      local!days: index(local!u, "days", null),
      if(
        a!isNullOrEmpty(local!days),
        0,
        rule!SO_fxToUsd(
          amount: todecimal_26r9(a!defaultValue(index(rule!SO_penaltyAccrual(
            value: index(fv!item, "notional", 0),
            currency: index(fv!item, "ccy", ""),
            assetClass: index(fv!item, "assetClass", null),
            days: local!days
          ), "total", 0), 0)),
          currency: index(fv!item, "ccy", "")
        )
      )
    )
  ))),
""" + YEAR)

# 4. The tile.
SUB = ("""if(a!isNullOrEmpty(index(local!failsYear, "perYearUsd", null)), local!resolvedCount & if(local!resolvedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.", "of ~" & rule!SO_fmtMoney(amount: index(local!failsYear, "perYearUsd", null), currency: "", compact: true) & " a year lost to fails")"""
       if not NO_YEAR else
       """local!resolvedCount & if(local!resolvedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.\"""")
rep("""          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Penalties avoided (est.)",
            value: rule!SO_fmtMoney(amount: local!avoidedUsd, currency: "", compact: true),
            valueColor: "#17715B",
            unit: "USD eq. / day",
            sub: local!resolvedCount & if(local!resolvedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.",
            accentColor: "#17715B",
            snowMarked: false,
            tooltip: "One day of CSDR-style accrual on each resolved case, had it failed — the same SO_penaltyAccrual the case screen uses, so the house figure and the case figure cannot disagree."
          ))""", """          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Penalties avoided (est.)",
            value: rule!SO_fmtMoney(amount: local!avoidedUsd, currency: "", compact: true),
            valueColor: "#17715B",
            unit: "USD eq.",
            sub: """ + SUB + """,
            accentColor: "#17715B",
            snowMarked: false,
            /* The prompt's words, then the conversion basis every USD eq. figure
               on this screen carries (Display vocabulary, FX). */
            tooltip: "CSDR-style daily accrual on each resolved case, at its asset class's rate, times the days its counterparty's fails for that reason have usually run late. The yearly figure is the same sum over every failed settlement in the history. "
              & local!fxBasisNote
          ))""")

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(s)
print(f"wrote {OUT} ({len(s):,} bytes){' without the yearly figure' if NO_YEAR else ''}")
