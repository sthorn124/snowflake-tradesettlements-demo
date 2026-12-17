/*
 * SO_failsCostPerYear — what the book's settlement fails cost in penalties a
 * year (prompts/020).
 *
 * Every FAILED settlement in the history, read live through rule!SO_dataRef for
 * the data mode: its value at its asset class's rate (rule!SO_penaltyRateBp) for
 * its days late, converted with rule!SO_fxToUsd and summed, then divided by the
 * years the history spans (its first to its last actual settlement date, in days
 * / 365.25). One grouped query does the sum: value summed by days late, currency
 * and asset class, multiplied afterwards. Two one-row queries read the first and
 * last dates.
 *
 * The same arithmetic as SO_usualDaysLate's total, over every counterparty and
 * reason.
 *
 * Returns a!map(totalUsd, failCount, firstDate, lastDate, years, perYearUsd).
 */
a!localVariables(
  local!m: a!defaultValue(ri!dataMode, "SNOWFLAKE"),
  local!rows: a!queryRecordType(
    recordType: rule!SO_dataRef(dataMode: local!m, key: "rt.history"),
    fields: a!aggregationFields(
      groupings: {
        a!grouping(field: rule!SO_dataRef(dataMode: local!m, key: "history.daysLate"), alias: "d"),
        a!grouping(field: rule!SO_dataRef(dataMode: local!m, key: "history.trade.currency"), alias: "c"),
        a!grouping(field: rule!SO_dataRef(dataMode: local!m, key: "history.trade.instrument.assetClass"), alias: "a")
      },
      measures: {
        a!measure(function: "SUM", field: rule!SO_dataRef(dataMode: local!m, key: "history.trade.notional"), alias: "v"),
        a!measure(function: "COUNT", field: rule!SO_dataRef(dataMode: local!m, key: "history.tradeId"), alias: "n")
      }
    ),
    filters: a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.status"), operator: "=", value: "FAILED"),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1000)
  ).data,
  local!dateField: rule!SO_dataRef(dataMode: local!m, key: "history.actualSettlementDate"),
  local!ends: a!forEach(
    items: { true, false },
    expression: index(
      a!queryRecordType(
        recordType: rule!SO_dataRef(dataMode: local!m, key: "rt.history"),
        fields: local!dateField,
        filters: a!queryFilter(field: local!dateField, operator: "not null"),
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: local!dateField, ascending: fv!item))
      ).data,
      1,
      null
    )
  ),
  local!first: todate(index(index(local!ends, 1, null), local!dateField, null)),
  local!last: todate(index(index(local!ends, 2, null), local!dateField, null)),
  local!years: if(
    or(a!isNullOrEmpty(local!first), a!isNullOrEmpty(local!last)),
    null,
    (tointeger(local!last) - tointeger(local!first)) / 365.25
  ),
  /* A fail whose trade the reader cannot see (SO Trade is row-secured) comes
     back in a group with no currency and no value. The figure is a total over
     every failed settlement, so it is given only when every one was read. */
  local!failCount: sum(a!forEach(local!rows, a!defaultValue(tointeger(fv!item.n), 0))),
  local!hiddenCount: sum(a!forEach(local!rows, if(a!isNullOrEmpty(fv!item.c), a!defaultValue(tointeger(fv!item.n), 0), 0))),
  local!complete: and(local!failCount > 0, local!hiddenCount = 0),
  local!totalUsd: sum(
    a!forEach(
      local!rows,
      rule!SO_fxToUsd(
        amount: a!defaultValue(fv!item.v, 0) * a!defaultValue(tointeger(fv!item.d), 0)
          * rule!SO_penaltyRateBp(assetClass: fv!item.a) / 10000,
        currency: fv!item.c
      )
    )
  ),
  a!map(
    totalUsd: local!totalUsd,
    failCount: local!failCount,
    hiddenCount: local!hiddenCount,
    complete: local!complete,
    groups: length(local!rows),
    firstDate: local!first,
    lastDate: local!last,
    years: local!years,
    perYearUsd: if(or(not(local!complete), a!isNullOrEmpty(local!years), local!years <= 0), null, local!totalUsd / local!years)
  )
)
