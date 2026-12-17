/*
 * SO_penaltyRateBp — the CSDR-style daily penalty rate for an asset class, in
 * basis points per day of the value that fails to settle (prompts/020).
 *
 *   equity      cons!SO_PENALTY_BP_PER_DAY (1.0)
 *   etf         0.5
 *   bond        0.1
 *   fx_forward  0     (no CSDR penalty: a forward does not settle at a CSD)
 *
 * No asset class, or one not in the table, answers with the constant, which is
 * what every caller got before the rate followed the asset class. This rule is
 * the one home of the rates: SO_penaltyAccrual, SO_usualDaysLate and
 * SO_failsCostPerYear all read it.
 */
a!localVariables(
  local!ac: lower(a!defaultValue(ri!assetClass, "")),
  local!equity: a!defaultValue(cons!SO_PENALTY_BP_PER_DAY, 1),
  a!match(
    value: local!ac,
    equals: "etf", then: 0.5,
    equals: "bond", then: 0.1,
    equals: "fx_forward", then: 0,
    default: local!equity
  )
)
