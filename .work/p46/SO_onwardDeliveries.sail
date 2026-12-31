/*
 * SO_onwardDeliveries — how many of OUR sells in the same instrument settle in
 * the next two cycles after this trade's settlement date.
 *
 * Why it matters: an incoming delivery that fails can cascade. If we have sold
 * the same line onward and those sells settle immediately after, a shortfall
 * here becomes a shortfall there. Zero onward deliveries means a fail is
 * contained to one settlement; a non-zero count means it is not.
 *
 * "Two cycles" is the two SETTLEMENT days following settlementDate (prompts/046,
 * 2026-12-30): exclusive of the date itself (same-day sells are not onward) and
 * inclusive of the second one, which is SO_settlementDay applied twice. So a
 * trade settling on a Friday finds the sells of Monday and Tuesday, and weekends
 * and closing days do not use the window up. Until that day it was two calendar
 * days. The generated history carries weekend dates; those inside the window
 * still count. SO_firstOnwardDelivery uses the same window.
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

  /* the second settlement day after settlementDate; null when it is empty */
  local!windowEnd: rule!SO_settlementDay(
    date: rule!SO_settlementDay(date: ri!settlementDate, step: 1),
    step: 1
  ),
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
          a!queryFilter(field: local!fEsd,   operator: "<=", value: local!windowEnd)
        }
      ),
      /* batchSize 500, counted from .data — .totalCount returns -1 at small
         batch sizes and would silently answer a different question (§4). */
      pagingInfo: a!pagingInfo(1, 500)
    ).data
  ),

  if(a!isNullOrEmpty(local!rows), 0, count(local!rows))
)
