/*
 * SO_penaltiesAvoidedRecent — the cases the desk closed in the last 30 days
 * (prompts/023; version 2, prompts/024; version 3, prompts/029).
 *
 * Reads, once, every row of SO Past Case whose closedDaysAgo is filled and no
 * more than local!windowDays. Rows 1 to 35 carry dates and no closedDaysAgo,
 * so they are never read here.
 *
 * What the on-time rows (daysLate 0) would have cost had they failed. Each is
 * priced as the Supervisor page prices a resolved case:
 *   its value in USD eq.            rule!SO_fxToUsd(notional, currency)
 *   at its asset class's daily rate rule!SO_penaltyRateBp (every row is an
 *                                   equity; SO Past Case has no asset class)
 *   times the usual days late       rule!SO_usualDaysLate for the row's
 *                                   counterparty and fail reason
 * A row whose usual days cannot be read adds nothing.
 *
 * And how many were closed, and how many of those the agent released without
 * a person (closedBy = local!agentName): in all, by week and by desk.
 *
 * dataMode (optional): SNOWFLAKE, DATABRICKS or BOTH; empty reads SO_dataMode.
 * stats (optional): the list SO_failHistoryStats returns. A page that already
 *   holds it passes it; empty, the rule reads it once itself.
 *
 * Returns a!map(
 *   totalUsd    — the on-time rows' penalties, USD eq.;
 *   count       — the on-time rows, whether or not their days could be read;
 *   windowDays  — 30;
 *   closedCount — every row in the window;
 *   agentCount  — those closed by the agent;
 *   byWeek      — four a!map(fromDay, toDay, closed, agent), oldest first:
 *                 days 22 to 28, 15 to 21, 8 to 14, 1 to 7 before today;
 *   byDesk      — one a!map(desk, closed, agent) per desk in the window;
 *   lateCount      — the rows whose daysLate is above 0 (version 3);
 *   lateDaysAvg    — their average daysLate; null when there are none;
 *   lateAccruedUsd — what they accrued: each one's value in USD eq.
 *                    (SO_fxToUsd), at the same daily rate, times its own
 *                    daysLate, added up; 0 when there are none.
 * )
 */
a!localVariables(
  local!windowDays: 30,
  local!assetClass: "equity",
  local!agentName: "SO Triage Agent",
  local!weeks: {
    a!map(fromDay: 22, toDay: 28),
    a!map(fromDay: 15, toDay: 21),
    a!map(fromDay: 8, toDay: 14),
    a!map(fromDay: 1, toDay: 7)
  },
  local!mode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!stats: if(a!isNullOrEmpty(ri!stats), rule!SO_failHistoryStats(dataMode: local!mode), ri!stats),
  local!rows: a!queryRecordType(
    recordType: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case',
    fields: {
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{d11f09ba-ffea-4818-ac22-13b12b9bb853}id',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{43d56bf1-211d-42ca-9122-c44c6bc9e7bf}counterpartyId',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{fe0bdba2-8985-4f34-8267-ff0747a7a129}failReason',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{dc7ec7bd-ab0e-4027-8a0d-ac7d5644d8af}closedBy',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{67e21305-357d-49ef-884d-ebad54305fd4}closedDaysAgo',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{db205c85-fcf8-4f43-a6ee-b39cf238d6eb}desk'
    },
    filters: {
      a!queryFilter(
        field: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{67e21305-357d-49ef-884d-ebad54305fd4}closedDaysAgo',
        operator: "not null"
      ),
      a!queryFilter(
        field: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{67e21305-357d-49ef-884d-ebad54305fd4}closedDaysAgo',
        operator: "<=",
        value: local!windowDays
      )
    },
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1000)
  ).data,
  local!n: count(local!rows),
  /* One value per row, in row order, so the counts below index by position. */
  local!ago: if(local!n = 0, tointeger({}), a!forEach(
    items: local!rows,
    expression: tointeger(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{67e21305-357d-49ef-884d-ebad54305fd4}closedDaysAgo'])
  )),
  local!isAgent: if(local!n = 0, {}, a!forEach(
    items: local!rows,
    expression: a!defaultValue(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{dc7ec7bd-ab0e-4027-8a0d-ac7d5644d8af}closedBy'], "") = local!agentName
  )),
  local!deskOf: if(local!n = 0, {}, a!forEach(
    items: local!rows,
    expression: a!defaultValue(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{db205c85-fcf8-4f43-a6ee-b39cf238d6eb}desk'], "")
  )),
  local!isOnTime: if(local!n = 0, {}, a!forEach(
    items: local!rows,
    expression: a!localVariables(
      local!late: fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate'],
      if(a!isNullOrEmpty(local!late), false, local!late = 0)
    )
  )),
  local!onTimeIdx: if(local!n = 0, {}, wherecontains(true, local!isOnTime)),
  /* THE ROWS THAT SETTLED LATE (version 3, prompts/029): daysLate above 0,
     from the same rows; a row with no daysLate is neither on time nor late. */
  local!lateDays: if(local!n = 0, {}, a!forEach(
    items: local!rows,
    expression: a!defaultValue(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate'], 0)
  )),
  local!lateIdx: if(local!n = 0, {}, wherecontains(true, a!forEach(items: local!lateDays, expression: fv!item > 0))),
  local!late: if(a!isNullOrEmpty(local!lateIdx), {}, index(local!rows, local!lateIdx, {})),
  local!onTime: if(a!isNullOrEmpty(local!onTimeIdx), {}, index(local!rows, local!onTimeIdx, {})),
  local!rate: rule!SO_penaltyRateBp(assetClass: local!assetClass),
  local!pens: if(a!isNullOrEmpty(local!onTime), {}, a!forEach(
    items: local!onTime,
    expression: a!localVariables(
      local!days: index(
        rule!SO_usualDaysLate(
          counterpartyId: fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{43d56bf1-211d-42ca-9122-c44c6bc9e7bf}counterpartyId'],
          failReason: fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{fe0bdba2-8985-4f34-8267-ff0747a7a129}failReason'],
          dataMode: local!mode,
          stats: local!stats
        ),
        "days",
        null
      ),
      if(
        a!isNullOrEmpty(local!days),
        0,
        rule!SO_fxToUsd(
          amount: todecimal_26r9(a!defaultValue(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional'], 0)),
          currency: fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency']
        ) * local!rate / 10000 * local!days
      )
    )
  )),
  /* What each late row accrued: its value in USD eq. at the rate above, times
     its own days late. */
  local!lateAccrued: if(a!isNullOrEmpty(local!late), {}, a!forEach(
    items: local!late,
    expression: rule!SO_fxToUsd(
      amount: todecimal_26r9(a!defaultValue(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional'], 0)),
      currency: fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency']
    ) * local!rate / 10000
      * fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate']
  )),
  local!byWeek: a!forEach(
    items: local!weeks,
    expression: a!localVariables(
      local!w: fv!item,
      local!inWeek: if(local!n = 0, {}, a!forEach(
        items: local!ago,
        expression: and(fv!item >= local!w.fromDay, fv!item <= local!w.toDay)
      )),
      a!map(
        fromDay: local!w.fromDay,
        toDay: local!w.toDay,
        closed: if(local!n = 0, 0, count(wherecontains(true, local!inWeek))),
        agent: if(local!n = 0, 0, count(wherecontains(true, a!forEach(
          items: local!inWeek,
          expression: and(fv!item, index(local!isAgent, fv!index, false))
        ))))
      )
    )
  ),
  /* Distinct desks via union(list, list); a row with no desk is left out. */
  local!desks: if(local!n = 0, {}, a!flatten(a!forEach(
    items: union(local!deskOf, local!deskOf),
    expression: if(fv!item = "", {}, { fv!item })
  ))),
  local!byDesk: if(a!isNullOrEmpty(local!desks), {}, a!forEach(
    items: local!desks,
    expression: a!localVariables(
      local!d: fv!item,
      local!inDesk: a!forEach(items: local!deskOf, expression: fv!item = local!d),
      a!map(
        desk: local!d,
        closed: count(wherecontains(true, local!inDesk)),
        agent: count(wherecontains(true, a!forEach(
          items: local!inDesk,
          expression: and(fv!item, index(local!isAgent, fv!index, false))
        )))
      )
    )
  )),
  a!map(
    totalUsd: if(a!isNullOrEmpty(local!pens), 0, sum(local!pens)),
    count: count(local!onTime),
    windowDays: local!windowDays,
    closedCount: local!n,
    agentCount: if(local!n = 0, 0, count(wherecontains(true, local!isAgent))),
    byWeek: local!byWeek,
    byDesk: local!byDesk,
    lateCount: count(local!late),
    lateDaysAvg: if(
      a!isNullOrEmpty(local!late),
      null,
      sum(a!forEach(
        items: local!late,
        expression: todecimal_26r9(fv!item['recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate'])
      )) /_26r9 count(local!late)
    ),
    lateAccruedUsd: if(a!isNullOrEmpty(local!lateAccrued), 0, sum(local!lateAccrued))
  )
)
