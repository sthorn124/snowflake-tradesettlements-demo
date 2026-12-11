/* zz throwaway, Phase 12 session 2 (prompts/009 Part 2 and Part 4): the 17 standing
   cases, nine fields read through databricksTrade (Databricks). Delete in the same session. */
a!forEach(
  items: a!queryRecordType(
    recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
    fields: {
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.fields.{67e6203f-0c5e-4549-b857-8bd1a60f33c1}desk',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.fields.{33db16ca-30cf-4d61-9ab9-e1f001072d78}direction',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.fields.{0d703f35-cda1-4120-aec8-f5c768c2b4e5}notional',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{eea3c531-4ab0-49c4-a577-fb778d942674}instrument.fields.{98aa2731-af25-4783-9a69-8678fa548445}ticker',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{eea3c531-4ab0-49c4-a577-fb778d942674}instrument.fields.{1c822ec1-8418-46b4-b740-fd31e7361941}name',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{ff841e87-8be1-4152-80d2-ba5630df63a9}counterparty.fields.{058e3744-6cb0-40db-89e4-1a097afd2d42}name',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{ff841e87-8be1-4152-80d2-ba5630df63a9}counterparty.fields.{cb0c263c-5a1d-4576-bbad-9802c0dceea1}riskTier',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{24e7272c-d047-49c5-9439-50c2dc4acfd9}tradePredictions.fields.{56778571-1863-4777-b1e8-9b0950fb2581}failProbability',
    'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{24e7272c-d047-49c5-9439-50c2dc4acfd9}tradePredictions.fields.{3c588950-7f36-4322-8407-4719fb9fa2e5}riskTier'
    },
    filters: a!queryFilter(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1f2150e5-7908-447c-a9a7-0483983c6693}sessionID', operator: "=", value: "P4-VERIFY"),
    pagingInfo: a!pagingInfo(1, 50, a!sortInfo(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', ascending: true))
  ).data,
  expression: a!map(
    caseId: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
    tradeId: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'],
    desk: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.fields.{67e6203f-0c5e-4549-b857-8bd1a60f33c1}desk'],
    direction: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.fields.{33db16ca-30cf-4d61-9ab9-e1f001072d78}direction'],
    notional: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.fields.{0d703f35-cda1-4120-aec8-f5c768c2b4e5}notional'],
    ticker: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{eea3c531-4ab0-49c4-a577-fb778d942674}instrument.fields.{98aa2731-af25-4783-9a69-8678fa548445}ticker'],
    instrumentName: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{eea3c531-4ab0-49c4-a577-fb778d942674}instrument.fields.{1c822ec1-8418-46b4-b740-fd31e7361941}name'],
    counterpartyName: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{ff841e87-8be1-4152-80d2-ba5630df63a9}counterparty.fields.{058e3744-6cb0-40db-89e4-1a097afd2d42}name'],
    counterpartyRiskTier: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{ff841e87-8be1-4152-80d2-ba5630df63a9}counterparty.fields.{cb0c263c-5a1d-4576-bbad-9802c0dceea1}riskTier'],
    failProbability: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{24e7272c-d047-49c5-9439-50c2dc4acfd9}tradePredictions.fields.{56778571-1863-4777-b1e8-9b0950fb2581}failProbability'],
    riskTier: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.relationships.{22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade.relationships.{24e7272c-d047-49c5-9439-50c2dc4acfd9}tradePredictions.fields.{3c588950-7f36-4322-8407-4719fb9fa2e5}riskTier']
  )
)
