/*
 * SO_usualDaysLate — how many days a counterparty's failed settlements for a
 * fail reason have usually run late, and what those fails cost (prompts/020).
 *
 * Read live from settlement history through rule!SO_dataRef for the data mode.
 *
 * COUNTERPARTY: the counterparty has 5 or more FAILED settlements for this
 *   reason. days = their average days late; count = how many; totalUsd = what
 *   they accrued in penalties: each fail's value at its asset class's rate
 *   (rule!SO_penaltyRateBp) for its days late, converted with rule!SO_fxToUsd
 *   and summed. One grouped query: value summed by days late, currency and
 *   asset class, multiplied afterwards.
 * BOOK: fewer than 5 such fails. days = the average for this reason across
 *   every counterparty; count = the counterparty's own count; bookCount = the
 *   book's; no total.
 * null basis: no fail reason, or no failed settlement for it anywhere.
 *
 * stats (optional): the list rule!SO_failHistoryStats returns. When given, the
 *   rule reads days and counts from it, runs no query, and returns no total.
 *   A page that needs many cases' days reads SO_failHistoryStats once.
 *
 * days is unrounded; daysDisplay is one decimal; line is the sentence the case
 * screen puts under a figure built from it.
 */
a!localVariables(
  local!m: a!defaultValue(ri!dataMode, "SNOWFLAKE"),
  local!cp: a!defaultValue(ri!counterpartyId, ""),
  local!r: a!defaultValue(ri!failReason, ""),
  local!useStats: not(a!isNullOrEmpty(ri!stats)),
  local!minFails: 5,

  /* The counterparty's own fails for this reason, grouped for the total. */
  local!pairRows: if(
    or(local!useStats, local!cp = "", local!r = ""),
    {},
    a!queryRecordType(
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
      filters: {
        a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.status"), operator: "=", value: "FAILED"),
        a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.counterpartyId"), operator: "=", value: local!cp),
        a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.failReason"), operator: "=", value: local!r)
      },
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500)
    ).data
  ),
  local!statPair: if(
    local!useStats,
    index(ri!stats, wherecontains(true, a!forEach_26r10(ri!stats, and(fv!item.counterpartyId = local!cp, fv!item.failReason = local!r))), {}),
    {}
  ),
  local!count: if(
    local!useStats,
    sum(a!forEach_26r10(local!statPair, a!defaultValue(fv!item.count, 0))),
    sum(a!forEach_26r10(local!pairRows, a!defaultValue(tointeger(fv!item.n), 0)))
  ),
  local!daysSum: if(
    local!useStats,
    sum(a!forEach_26r10(local!statPair, a!defaultValue(fv!item.daysSum, 0))),
    sum(a!forEach_26r10(local!pairRows, a!defaultValue(tointeger(fv!item.d), 0) * a!defaultValue(tointeger(fv!item.n), 0)))
  ),
  local!own: local!count >= local!minFails,
  /* WHO CAN SEE THE VALUE. A fail's value is its trade's notional, read through
     the history's trade, and SO Trade is row-secured: an analyst sees only his
     desk's trades, so another desk's fail comes back in a group with no
     currency and no value. The count is read from the history itself and is
     whole. A total over part of the fails would be stated as the
     counterparty's, so it is withheld unless every fail's trade was read
     (measured 2026-12-17: alex.analyst read 1.5K USD eq. for Diamond Trust
     where the design account reads 23.1K). */
  local!visibleN: sum(a!forEach_26r10(local!pairRows, if(a!isNullOrEmpty(fv!item.c), 0, a!defaultValue(tointeger(fv!item.n), 0)))),
  local!allVisible: and(local!count > 0, local!visibleN = local!count),

  /* The book's fails for this reason, when the counterparty has too few. */
  local!book: if(
    or(local!own, local!r = ""),
    a!map(n: 0, ds: 0),
    if(
      local!useStats,
      a!localVariables(
        local!rr: index(ri!stats, wherecontains(true, a!forEach_26r10(ri!stats, fv!item.failReason = local!r)), {}),
        a!map(
          n: sum(a!forEach_26r10(local!rr, a!defaultValue(fv!item.count, 0))),
          ds: sum(a!forEach_26r10(local!rr, a!defaultValue(fv!item.daysSum, 0)))
        )
      ),
      a!localVariables(
        local!q: a!queryRecordType(
          recordType: rule!SO_dataRef(dataMode: local!m, key: "rt.history"),
          fields: a!aggregationFields(
            measures: {
              a!measure(function: "SUM", field: rule!SO_dataRef(dataMode: local!m, key: "history.daysLate"), alias: "ds"),
              a!measure(function: "COUNT", field: rule!SO_dataRef(dataMode: local!m, key: "history.tradeId"), alias: "n")
            }
          ),
          filters: {
            a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.status"), operator: "=", value: "FAILED"),
            a!queryFilter(field: rule!SO_dataRef(dataMode: local!m, key: "history.failReason"), operator: "=", value: local!r)
          },
          pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
        ).data,
        a!map(
          n: a!defaultValue(tointeger(index(local!q, "n", {})), 0),
          ds: a!defaultValue(tointeger(index(local!q, "ds", {})), 0)
        )
      )
    )
  ),
  local!bookN: a!defaultValue(tointeger(local!book.n), 0),
  local!basis: if(local!own, "COUNTERPARTY", if(local!bookN > 0, "BOOK", null)),
  local!days: if(
    local!own,
    local!daysSum / local!count,
    if(local!bookN > 0, a!defaultValue(tointeger(local!book.ds), 0) / local!bookN, null)
  ),
  local!totalUsd: if(
    and(local!own, not(local!useStats), local!allVisible),
    sum(
      a!forEach_26r10(
        local!pairRows,
        rule!SO_fxToUsd(
          amount: a!defaultValue(fv!item.v, 0) * a!defaultValue(tointeger(fv!item.d), 0)
            * rule!SO_penaltyRateBp(assetClass: fv!item.a) / 10000,
          currency: fv!item.c
        )
      )
    ),
    null
  ),
  local!daysDisplay: if(a!isNullOrEmpty(local!days), null, text(round_26r11(local!days, 1), "0.0")),

  a!map(
    counterpartyId: local!cp,
    failReason: local!r,
    basis: local!basis,
    days: local!days,
    daysDisplay: local!daysDisplay,
    count: local!count,
    bookCount: if(local!own, null, local!bookN),
    totalUsd: local!totalUsd,
    totalWithheld: and(local!own, not(local!useStats), not(local!allVisible)),
    line: a!match(
      value: local!basis,
      equals: "COUNTERPARTY", then: "at " & local!daysDisplay & " days late, this counterparty's average",
      equals: "BOOK", then: "at " & local!daysDisplay & " days late, the book's average for this reason",
      default: null
    )
  )
)
