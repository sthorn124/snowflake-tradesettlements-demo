/*
 * SO_failHistoryStats — the days late of every counterparty's failed
 * settlements, by fail reason, in ONE query (prompts/020).
 *
 * Settlement history (FAILED rows only), read live through rule!SO_dataRef for
 * the data mode, grouped by counterparty and fail reason: how many fails and the
 * sum of their days late. At most 50 counterparties x 4 reasons rows.
 *
 * Read by rule!SO_usualDaysLate when a caller passes it as `stats`, so a page
 * that needs the usual days for many cases (the Supervisor page) reads them all
 * in this one query instead of one query per case.
 *
 * Returns a list of a!map(counterpartyId, failReason, count, daysSum).
 */
a!localVariables(
  local!m: a!defaultValue(ri!dataMode, "SNOWFLAKE"),
  local!rows: a!queryRecordType(
    recordType: rule!SO_dataRef(dataMode: local!m, key: "rt.history"),
    fields: a!aggregationFields(
      groupings: {
        a!grouping(field: rule!SO_dataRef(dataMode: local!m, key: "history.counterpartyId"), alias: "cp"),
        a!grouping(field: rule!SO_dataRef(dataMode: local!m, key: "history.failReason"), alias: "r")
      },
      measures: {
        a!measure(function: "SUM", field: rule!SO_dataRef(dataMode: local!m, key: "history.daysLate"), alias: "ds"),
        a!measure(function: "COUNT", field: rule!SO_dataRef(dataMode: local!m, key: "history.tradeId"), alias: "n")
      }
    ),
    filters: a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.status"), operator: "=", value: "FAILED"),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500)
  ).data,
  a!forEach(
    items: local!rows,
    expression: a!map(
      counterpartyId: tostring(fv!item.cp),
      failReason: tostring(fv!item.r),
      count: a!defaultValue(tointeger(fv!item.n), 0),
      daysSum: a!defaultValue(tointeger(fv!item.ds), 0)
    )
  )
)
