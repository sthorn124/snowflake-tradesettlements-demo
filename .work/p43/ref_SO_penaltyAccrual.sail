/*
 * SO_penaltyAccrual — daily CSDR-style cash penalty accrual estimate.
 *
 * CSDR settlement discipline charges a daily cash penalty on the value of a
 * failing delivery for every business day the fail persists. The rate is a
 * basis-point figure per day that follows the asset class (prompts/020):
 * rule!SO_penaltyRateBp holds the table (equity cons!SO_PENALTY_BP_PER_DAY,
 * ETF 0.5, bond 0.1, FX forward none). With no asset class this rule answers as
 * it did before 2026-12-17: the constant, for every trade.
 *
 * ESTIMATE, not a calculation of record. The real regime uses the reference
 * price rather than trade notional; this is the desk's back-of-envelope "what
 * does another day cost us".
 *
 * days (optional): a number of days, for instance the days this counterparty's
 * fails for this reason have usually run late (rule!SO_usualDaysLate). The rule
 * then also returns total = daily * days and totalDisplay. Without days, total
 * is null.
 *
 * Worked check: 18,700,500 EUR, equity, 1.0 bp/day, 8.114943 days
 *   daily   = 18,700,500 * 1.0 / 10,000 = 1,870.05  -> "~1.9K EUR / day"
 *   fiveDay = 1,870.05 * 5              = 9,350.25  -> "~9.4K EUR"
 *   total   = 1,870.05 * 8.114943       = 15,175.35 -> "~15.2K EUR"
 *
 * Amounts under 1,000 print as whole numbers ("~372 EUR"); from 1,000 they print
 * as K or M with one decimal. round() BEFORE text(): text() truncates to the
 * format's precision (measured 2026-09-02, text(1.87005, "0.0") returns "1.8").
 * abs() keeps a negative from printing as "13-0".
 *
 * A rate of 0 (an FX forward) has no penalty: the displays read "None".
 *
 * Null-safe: a null or empty value yields 0 rather than erroring, so the rule is
 * safe on a case whose trade could not be read.
 */
a!localVariables(
  local!v: a!defaultValue(todecimal_26r9(ri!value), 0),
  local!hasAc: not(a!isNullOrEmpty(ri!assetClass)),
  local!bp: if(
    local!hasAc,
    rule!SO_penaltyRateBp(assetClass: ri!assetClass),
    a!defaultValue(todecimal_26r9(cons!SO_PENALTY_BP_PER_DAY), f#1.0)
  ),
  local!ccy: a!defaultValue(ri!currency, ""),
  local!hasDays: not(a!isNullOrEmpty(ri!days)),

  local!daily: local!v * local!bp / 10000,
  local!fiveDay: local!daily * 5,
  local!total: if(local!hasDays, local!daily * ri!days, null),

  local!fmt: a!forEach_26r10(
    items: { local!daily, local!fiveDay, a!defaultValue(local!total, 0) },
    expression: a!localVariables(
      local!n: abs(todecimal_26r9(fv!item)),
      if(
        local!n >= 999950,
        text(round_26r11(local!n / 1000000, 1), "0.0") & "M",
        if(
          local!n >= 999.5,
          text(round_26r11(local!n / 1000, 1), "0.0") & "K",
          text(round_26r11(local!n, 0), "0")
        )
      )
    )
  ),
  local!unit: if(local!ccy = "", "", " " & local!ccy),
  local!none: local!bp = 0,

  a!map(
    daily: local!daily,
    fiveDay: local!fiveDay,
    total: local!total,
    currency: local!ccy,
    bpPerDay: local!bp,
    hasRate: not(local!none),
    dailyDisplay: if(local!none, "None", "~" & index(local!fmt, 1, "0") & local!unit & " / day"),
    fiveDayDisplay: if(local!none, "None", "~" & index(local!fmt, 2, "0") & local!unit),
    totalDisplay: if(
      local!none,
      "None",
      if(local!hasDays, "~" & index(local!fmt, 3, "0") & local!unit, null)
    )
  )
)
