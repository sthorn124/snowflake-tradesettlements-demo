/*
 * SO_penaltiesAvoidedRecent — what the cases the desk closed on time in the
 * last 30 days would have cost had they failed (prompts/023).
 *
 * Reads the rows of SO Past Case whose closedDaysAgo is filled and no more than
 * local!windowDays, and whose daysLate is 0. Rows 1 to 35 carry dates and no
 * closedDaysAgo, so they are never read here.
 *
 * Each row is priced as the Supervisor page prices a resolved case:
 *   its value in USD eq.            rule!SO_fxToUsd(notional, currency)
 *   at its asset class's daily rate rule!SO_penaltyRateBp (every row is an
 *                                   equity; SO Past Case has no asset class)
 *   times the usual days late       rule!SO_usualDaysLate for the row's
 *                                   counterparty and fail reason
 * A row whose usual days cannot be read adds nothing.
 *
 * dataMode (optional): SNOWFLAKE, DATABRICKS or BOTH; empty reads SO_dataMode.
 * stats (optional): the list SO_failHistoryStats returns. A page that already
 *   holds it passes it; empty, the rule reads it once itself.
 *
 * Returns a!map(totalUsd, count, windowDays). count is the rows read, whether
 * or not their days could be read.
 */
a!localVariables(
  local!windowDays: 30,
  local!assetClass: "equity",
  local!mode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!stats: if(a!isNullOrEmpty(ri!stats), rule!SO_failHistoryStats(dataMode: local!mode), ri!stats),
  local!rows: a!queryRecordType(
    recordType: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case',
    fields: {
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{d11f09ba-ffea-4818-ac22-13b12b9bb853}id',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{43d56bf1-211d-42ca-9122-c44c6bc9e7bf}counterpartyId',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{fe0bdba2-8985-4f34-8267-ff0747a7a129}failReason',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional',
      'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency'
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
      ),
      a!queryFilter(
        field: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate',
        operator: "=",
        value: 0
      )
    },
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500)
  ).data,
  local!rate: rule!SO_penaltyRateBp(assetClass: local!assetClass),
  local!pens: a!forEach(
    items: local!rows,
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
  ),
  a!map(
    totalUsd: if(a!isNullOrEmpty(local!pens), 0, sum(local!pens)),
    count: count(local!rows),
    windowDays: local!windowDays
  )
)
