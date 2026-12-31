/* SO_demoFeedDatabricksRecords: the run's 15 trades and 15 predictions as Databricks record
   values, built from SO_demoFeedRows for SO_simulateFeedDatabricks (Phase 12, prompts/010).
   Values as SIMULATE_FEED writes them in Snowflake:
     run date       the UTC date of loadedAt (todate() of a Date and Time is the UTC date);
     trade date     the row's tradeDay and settleDay count SETTLEMENT days from the run date
     and settlement (prompts/046, 2026-12-30; SO_settlementDay, SIMULATE_FEED's SETTLEMENT_DAY):
     date           -1 is the last settlement day before it, 0 the run date itself, 1 the first
                    settlement day after it. Fourteen rows trade on the settlement day before and
                    settle on the run date; row 13 trades on the run date and settles on the
                    settlement day after it. Until that day they were plain days added to the run
                    date. A load on a weekend or a closing day still settles that same day;
     matched at     18:mm UTC on the trade date, mm from the row; a row that trades on the run
                    date (row 13) is matched mm minutes before loadedAt, never before the start
                    of the run date (SIMULATE_FEED's GREATEST);
     scored at      loadedAt, the time of the load;
     top risk factors  one line in the shape of the Databricks baseline,
       "Counterparty Risk=<2.5 x historical fail rate>; <factor>=<n>; <factor>=<n>",
       the rate read from SO Databricks Counterparty.
   Inputs: runCode (the code SO_demoRunIds returns), loadedAt. Returns trades and predictions,
   both empty when either input is empty. */
if(
  or(a!isNullOrEmpty(ri!runCode), a!isNullOrEmpty(ri!loadedAt)),
  a!map(trades: {}, predictions: {}),
a!localVariables(
  local!rows: rule!SO_demoFeedRows(),
  local!runDate: todate(ri!loadedAt),
  local!prevDay: rule!SO_settlementDay(date: local!runDate, step: -1),
  local!nextDay: rule!SO_settlementDay(date: local!runDate, step: 1),
  local!runStart: datetime(year(local!runDate), month(local!runDate), day(local!runDate), 0, 0, 0),
  local!rates: a!queryRecordType(
    recordType: 'recordType!{3880dd51-7c1f-4087-90fd-40624aa94bef}SO Databricks Counterparty',
    fields: {'recordType!{3880dd51-7c1f-4087-90fd-40624aa94bef}SO Databricks Counterparty.fields.{2a10f981-8074-4a60-bdd3-10da6a325352}counterpartyId', 'recordType!{3880dd51-7c1f-4087-90fd-40624aa94bef}SO Databricks Counterparty.fields.{fa9b21ef-a7af-4e27-a0b7-eff16bca1de8}historicalFailRate'},
    filters: a!queryFilter(
      field: 'recordType!{3880dd51-7c1f-4087-90fd-40624aa94bef}SO Databricks Counterparty.fields.{2a10f981-8074-4a60-bdd3-10da6a325352}counterpartyId',
      operator: "in",
      value: touniformstring(index(local!rows, "counterpartyId", {}))
    ),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 50)
  ).data,
  local!rateIds: touniformstring(
    a!forEach_26r10(items: local!rates, expression: fv!item['recordType!{3880dd51-7c1f-4087-90fd-40624aa94bef}SO Databricks Counterparty.fields.{2a10f981-8074-4a60-bdd3-10da6a325352}counterpartyId'])
  ),
  a!map(
    trades: a!forEach_26r10(
      items: local!rows,
      expression: a!localVariables(
        local!tradeDate: if(fv!item.tradeDay = 0, local!runDate, if(fv!item.tradeDay < 0, local!prevDay, local!nextDay)),
        local!matchedEarly: ri!loadedAt - intervalds(0, fv!item.matchedMinute, 0),
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade'(
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{a15c0e31-1e3b-4157-b1ae-eeaba6d12a3c}tradeId': "TRD9" & ri!runCode & fv!item.seq,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{36366fdc-c62b-485f-b469-e507ad737964}tradeDate': local!tradeDate,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{ad4a29d9-5aeb-4717-a011-474c6c0cc0f3}expectedSettlementDate': if(fv!item.settleDay = 0, local!runDate, if(fv!item.settleDay < 0, local!prevDay, local!nextDay)),
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{16ce1eea-78f5-4a61-ad97-bebba27c2736}instrumentId': fv!item.instrumentId,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{bbce21c7-acf8-4cfe-a8ed-209426e766b8}counterpartyId': fv!item.counterpartyId,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{33db16ca-30cf-4d61-9ab9-e1f001072d78}direction': fv!item.direction,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{0d703f35-cda1-4120-aec8-f5c768c2b4e5}notional': fv!item.notional,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{9e3bcfb2-f06b-400e-b050-ca1481efbab6}currency': fv!item.currency,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{9821aa17-52e7-40b1-bfe4-d6a7c581e48b}brokerConfirmationLagHrs': fv!item.lagHrs,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{9db69107-0f07-4b05-afdd-5a55feaf2220}traderId': fv!item.traderId,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{67e6203f-0c5e-4549-b857-8bd1a60f33c1}desk': fv!item.desk,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{cd3210de-7faa-4f92-88b2-b724d9fbd40f}quantity': fv!item.quantity,
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{0b08be9f-2f66-4545-93b6-5eed002908d2}isMatched': true(),
        'recordType!{48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a}SO Databricks Trade.fields.{0d4878e1-098b-4000-a4c8-38ebc25f2afb}matchedAt': if(
          fv!item.tradeDay = 0,
          if(local!matchedEarly > local!runStart, local!matchedEarly, local!runStart),
          datetime(
            year(local!tradeDate),
            month(local!tradeDate),
            day(local!tradeDate),
            18,
            fv!item.matchedMinute,
            0
          )
        )
      )
      )
    ),
    predictions: a!forEach_26r10(
      items: local!rows,
      expression: a!localVariables(
        local!hit: wherecontains(tostring(fv!item.counterpartyId), local!rateIds),
        local!rate: if(
          length(local!hit) = 0,
          null,
          index(local!rates, local!hit[1], null)['recordType!{3880dd51-7c1f-4087-90fd-40624aa94bef}SO Databricks Counterparty.fields.{fa9b21ef-a7af-4e27-a0b7-eff16bca1de8}historicalFailRate']
        ),
        'recordType!{28621f4b-00ec-47c8-ae83-eabd37396cca}SO Databricks Trade Prediction'(
          'recordType!{28621f4b-00ec-47c8-ae83-eabd37396cca}SO Databricks Trade Prediction.fields.{77c0ab75-0ed3-487b-be46-79dad1b6fc39}tradeId': "TRD9" & ri!runCode & fv!item.seq,
          'recordType!{28621f4b-00ec-47c8-ae83-eabd37396cca}SO Databricks Trade Prediction.fields.{56778571-1863-4777-b1e8-9b0950fb2581}failProbability': fv!item.failProbability,
          'recordType!{28621f4b-00ec-47c8-ae83-eabd37396cca}SO Databricks Trade Prediction.fields.{3c588950-7f36-4322-8407-4719fb9fa2e5}riskTier': fv!item.riskTier,
          'recordType!{28621f4b-00ec-47c8-ae83-eabd37396cca}SO Databricks Trade Prediction.fields.{ea7fe561-cc6a-42d0-bcdd-6678c028762b}topRiskFactors': if(
            a!isNullOrEmpty(local!rate),
            null,
            "Counterparty Risk=" & (2.5 * local!rate)
              & "; " & fv!item.factor1 & "=" & fv!item.contribution1
              & "; " & fv!item.factor2 & "=" & fv!item.contribution2
          ),
          'recordType!{28621f4b-00ec-47c8-ae83-eabd37396cca}SO Databricks Trade Prediction.fields.{95f05ed0-1f78-4e58-b7d3-67a67dfd673b}scoredAt': ri!loadedAt
        )
      )
    )
  )
)
)
