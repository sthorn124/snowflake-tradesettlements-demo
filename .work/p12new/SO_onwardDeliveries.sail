/*
 * SO_onwardDeliveries — how many of OUR sells in the same instrument settle in
 * the next two cycles after this trade's settlement date.
 *
 * Why it matters: an incoming delivery that fails can cascade. If we have sold
 * the same line onward and those sells settle immediately after, a shortfall
 * here becomes a shortfall there. Zero onward deliveries means a fail is
 * contained to one settlement; a non-zero count means it is not.
 *
 * "Two cycles" is modelled as the two calendar days following settlementDate —
 * exclusive of the date itself (same-day sells are not onward) and inclusive of
 * the second day. Calendar rather than business days is a deliberate demo
 * simplification: the dataset carries no settlement calendar, and over a two-day
 * window the difference only appears across a weekend.
 *
 * SELL side only, and same instrument only — a sell of a different line does not
 * depend on this delivery.
 *
 * SCOPE WARNING (§5): this counts trades the CALLING ACCOUNT can see. Under
 * desk-scoped row security an analyst's count is their desk's onward deliveries,
 * not the firm's. That is the right answer for an analyst screen and the wrong
 * one for a firm-wide risk number; do not reuse this rule for the latter.
 *
 * DATA MODE (prompts/011, 2026-12-12): the trades are counted on the platform of the
 * mode (SO_dataRef). dataMode is optional; empty reads SO_dataMode once.
 *
 * Null-safe: a missing instrument or date returns 0 rather than erroring, so it
 * is safe on a case whose trade could not be read.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!dr_trade_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.tradeId"),
  local!dr_trade_instrumentId: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.instrumentId"),
  local!dr_trade_direction: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.direction"),
  local!dr_trade_expectedSettlementDate: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.expectedSettlementDate"),
  local!dr_rt_trade: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.trade"),
  local!fTradeId: local!dr_trade_tradeId,
  local!fInstr:   local!dr_trade_instrumentId,
  local!fDir:     local!dr_trade_direction,
  local!fEsd:     local!dr_trade_expectedSettlementDate,

  local!rows: if(
    or(a!isNullOrEmpty(ri!instrumentId), a!isNullOrEmpty(ri!settlementDate)),
    {},
    a!queryRecordType(
      recordType: local!dr_rt_trade,
      fields: { local!fTradeId },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: local!fInstr, operator: "=",  value: ri!instrumentId),
          a!queryFilter(field: local!fDir,   operator: "=",  value: "SELL"),
          a!queryFilter(field: local!fEsd,   operator: ">",  value: ri!settlementDate),
          a!queryFilter(field: local!fEsd,   operator: "<=", value: ri!settlementDate + 2)
        }
      ),
      /* batchSize 500, counted from .data — .totalCount returns -1 at small
         batch sizes and would silently answer a different question (§4). */
      pagingInfo: a!pagingInfo(1, 500)
    ).data
  ),

  if(a!isNullOrEmpty(local!rows), 0, count(local!rows))
)
