/*
 * SO_firstOnwardDelivery — our first onward delivery of the same line after this
 * trade settles: the earliest settlement date among the trades SO_onwardDeliveries
 * counts, and the quantity settling on that date (prompts/016, 2026-12-16).
 *
 * Same inputs and the same filters as SO_onwardDeliveries, which gives the
 * count: same instrument, direction SELL, settling after settlementDate and no
 * later than the second SETTLEMENT day after it (SO_settlementDay applied twice;
 * prompts/046, 2026-12-30: two calendar days until then, which missed a Monday
 * delivery from a Friday). Where more than one of those sells settles on the
 * earliest date, their quantities are added.
 *
 * Returns a!map(settlementDate, quantity, tradeCount) for the earliest date, or
 * null when there is no onward delivery (or no instrument or date to look from).
 * Read by SO_caseContext's SELLER REPLY line, which says when the shares we are
 * short are needed for our own delivery.
 *
 * From prompts/020 (2026-12-17) the map also carries that day's value, currency
 * and client: value is the sum of those sells' notional, currency the first
 * one's (one instrument, one currency), clients their counterparties' names
 * once each, client the one name or null when there are several, and
 * clientDisplay the one name or "our clients". SO_planForCase reads them for
 * "What it protects". The keys SO_caseContext reads are unchanged.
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
  local!fVal: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.notional"),
  local!fCcy: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.currency"),
  local!fClient: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.counterparty.name"),
  local!rt: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.trade"),
  /* the second settlement day after settlementDate; null when it is empty */
  local!windowEnd: rule!SO_settlementDay(
    date: rule!SO_settlementDay(date: ri!settlementDate, step: 1),
    step: 1
  ),
  local!rows: if(
    or(a!isNullOrEmpty(ri!instrumentId), a!isNullOrEmpty(ri!settlementDate)),
    {},
    a!queryRecordType(
      recordType: local!rt,
      fields: { local!fTradeId, local!fEsd, local!fQty, local!fVal, local!fCcy, local!fClient },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: local!fInstr, operator: "=",  value: ri!instrumentId),
          a!queryFilter(field: local!fDir,   operator: "=",  value: "SELL"),
          a!queryFilter(field: local!fEsd,   operator: ">",  value: ri!settlementDate),
          a!queryFilter(field: local!fEsd,   operator: "<=", value: local!windowEnd)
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
      local!onFirst: a!forEach_26r10(
        items: local!rows,
        expression: if(todate(fv!item[local!fEsd]) = local!first, fv!item, {})
      ),
      local!flat: a!flatten(local!onFirst),
      local!clients: union(
        a!forEach_26r10(items: local!flat, expression: tostring(a!defaultValue(fv!item[local!fClient], ""))),
        touniformstring({})
      ),
      local!named: reject(fn!isnull, a!forEach_26r10(items: local!clients, expression: if(fv!item = "", null, fv!item))),
      a!map(
        settlementDate: local!first,
        quantity: sum(a!forEach_26r10(items: local!flat, expression: todecimal_26r9(a!defaultValue(fv!item[local!fQty], 0)))),
        tradeCount: count(local!flat),
        value: sum(a!forEach_26r10(items: local!flat, expression: todecimal_26r9(a!defaultValue(fv!item[local!fVal], 0)))),
        currency: index(local!flat, 1, null)[local!fCcy],
        clients: local!named,
        client: if(length(local!named) = 1, index(local!named, 1, null), null),
        clientDisplay: if(length(local!named) = 1, index(local!named, 1, null), "our clients")
      )
    )
  )
)
