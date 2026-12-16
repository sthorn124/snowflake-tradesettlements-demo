/*
 * SO_firstOnwardDelivery — our first onward delivery of the same line after this
 * trade settles: the earliest settlement date among the trades SO_onwardDeliveries
 * counts, and the quantity settling on that date (prompts/016, 2026-12-16).
 *
 * Same inputs and the same filters as SO_onwardDeliveries, which is not changed
 * and still gives the count: same instrument, direction SELL, settling after
 * settlementDate and within the two calendar days that follow it. Where more than
 * one of those sells settles on the earliest date, their quantities are added.
 *
 * Returns a!map(settlementDate, quantity, tradeCount) for the earliest date, or
 * null when there is no onward delivery (or no instrument or date to look from).
 * Read by SO_caseContext's SELLER REPLY line, which says when the shares we are
 * short are needed for our own delivery.
 *
 * SCOPE WARNING (§5), as SO_onwardDeliveries: this reads the trades the CALLING
 * ACCOUNT can see. dataMode is optional; empty reads SO_dataMode once.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!fTradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.tradeId"),
  local!fInstr: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.instrumentId"),
  local!fDir: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.direction"),
  local!fEsd: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.expectedSettlementDate"),
  local!fQty: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.quantity"),
  local!rt: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.trade"),
  local!rows: if(
    or(a!isNullOrEmpty(ri!instrumentId), a!isNullOrEmpty(ri!settlementDate)),
    {},
    a!queryRecordType(
      recordType: local!rt,
      fields: { local!fTradeId, local!fEsd, local!fQty },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: local!fInstr, operator: "=",  value: ri!instrumentId),
          a!queryFilter(field: local!fDir,   operator: "=",  value: "SELL"),
          a!queryFilter(field: local!fEsd,   operator: ">",  value: ri!settlementDate),
          a!queryFilter(field: local!fEsd,   operator: "<=", value: ri!settlementDate + 2)
        }
      ),
      pagingInfo: a!pagingInfo(
        startIndex: 1,
        batchSize: 500,
        sort: a!sortInfo(field: local!fEsd, ascending: true)
      )
    ).data
  ),
  if(
    a!isNullOrEmpty(local!rows),
    null,
    a!localVariables(
      /* The query sorts by settlement date, so the first row holds the earliest.
         (min() over a list of dates returns a number, not a date.) */
      local!first: todate(index(local!rows, 1, null)[local!fEsd]),
      local!onFirst: a!forEach(
        items: local!rows,
        expression: if(todate(fv!item[local!fEsd]) = local!first, fv!item, {})
      ),
      local!flat: a!flatten(local!onFirst),
      a!map(
        settlementDate: local!first,
        quantity: sum(a!forEach(items: local!flat, expression: todecimal_26r9(a!defaultValue(fv!item[local!fQty], 0)))),
        tradeCount: count(local!flat)
      )
    )
  )
)
