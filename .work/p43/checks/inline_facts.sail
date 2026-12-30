index({"ok"}, joinarray(a!forEach(
  items: {a!map(tag: "SO-630", caseId: 630), a!map(tag: "SO-631", caseId: 631), a!map(tag: "SO-633", caseId: 633), a!map(tag: "SO-36", caseId: 36), a!map(tag: "SO-43", caseId: 43), a!map(tag: "control (old SO-43, new SO-630)", caseId: 630, oldCaseId: 43)},
  expression: a!localVariables(
    local!ri_caseId: tointeger(index(fv!item, "caseId", null)),
    local!ri_rowsGiven: toboolean(index(fv!item, "rowsGiven", null)),
    local!ri_caseRow: index(fv!item, "caseRow", null),
    local!ri_events: index(fv!item, "events", null),
    local!ri_notes: index(fv!item, "notes", null),
    local!ri_messages: index(fv!item, "messages", null),
    local!ri_clock: index(fv!item, "clock", null),
    local!ri_platform: index(fv!item, "platform", null),
    local!old: rule!SO_caseScreenFacts(caseId: tointeger(a!defaultValue(index(fv!item, "oldCaseId", null), local!ri_caseId)), rowsGiven: local!ri_rowsGiven, caseRow: local!ri_caseRow, events: local!ri_events, notes: local!ri_notes, messages: local!ri_messages, clock: local!ri_clock),
    local!new: a!localVariables(
local!dataMode: if(a!isNullOrEmpty(local!ri_platform), rule!SO_dataMode(), index(local!ri_platform, "dataMode", null)),
local!snowPred: local!dataMode = "SNOWFLAKE",
local!platPred: if(local!snowPred, "Snowflake", "Databricks"),
local!dr_case_trade_direction: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.direction"),
local!dr_case_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
local!dr_case_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
local!dr_case_trade_brokerConfirmationLagHrs: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.brokerConfirmationLagHrs"),
local!dr_case_trade_quantity: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
local!dr_case_trade_counterpartyId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.counterpartyId"),
local!dr_case_instrument_assetClass: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
local!dr_case_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.failProbability"),
local!hasId: not(a!isNullOrEmpty(local!ri_caseId)),
local!caseRow: if(
a!defaultValue(local!ri_rowsGiven, false),
local!ri_caseRow,
if(not(local!hasId), {}, a!queryRecordType(
recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
fields: {
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{7c14134d-7d76-470d-844a-b2f469172166}scoreReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1b2c8724-7a1b-4516-8cec-716baa88fdbd}historyFinding',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{af1587cb-ef3e-40a6-a1fb-be105c97900f}driversFinding',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'
},
filters: a!queryFilter(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', operator: "=", value: local!ri_caseId),
pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
).data)
),
local!own: index(local!caseRow, 1, null),
local!platform: if(
a!isNullOrEmpty(local!ri_platform),
rule!SO_casePlatformFacts(caseId: local!ri_caseId, dataMode: local!dataMode),
local!ri_platform
),
local!c: if(
or(a!isNullOrEmpty(local!own), a!isNullOrEmpty(index(local!platform, "row", null))),
null,
a!update(
index(local!platform, "row", null),
{
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{7c14134d-7d76-470d-844a-b2f469172166}scoreReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1b2c8724-7a1b-4516-8cec-716baa88fdbd}historyFinding',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{af1587cb-ef3e-40a6-a1fb-be105c97900f}driversFinding',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding',
'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'
},
{
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{7c14134d-7d76-470d-844a-b2f469172166}scoreReason', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1b2c8724-7a1b-4516-8cec-716baa88fdbd}historyFinding', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{af1587cb-ef3e-40a6-a1fb-be105c97900f}driversFinding', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding', null),
index(local!own, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity', null)
}
)
),
local!found: not(a!isNullOrEmpty(local!c)),
local!ac: index(local!c, local!dr_case_instrument_assetClass, ""),
local!prob: index(local!c, local!dr_case_prediction_failProbability, null),
local!cutoff: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', null),
local!status: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', ""),
local!clock: if(a!isNullOrEmpty(local!ri_clock), now(), local!ri_clock),
local!notional: todecimal_26r9(index(local!c, local!dr_case_trade_notional, 0)),
local!ccy: index(local!c, local!dr_case_trade_currency, ""),
local!co: rule!SO_cutoffDisplay(cutoffTs: local!cutoff),
local!st: rule!SO_statusDisplay(status: local!status),
local!fr: rule!SO_failReasonDisplay(failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', ""), short: false),
local!qty: rule!SO_quantityDisplay(quantity: index(local!c, local!dr_case_trade_quantity, null), assetClass: local!ac),
local!ar: rule!SO_autoReleaseDisplay(confidenceScore: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore', null), status: local!status),
local!pen: rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy, assetClass: local!ac),
local!usual: if(
not(local!found),
null,
index(local!platform, "usual", null)
),
local!usualDays: index(local!usual, "days", null),
local!expPen: if(
a!isNullOrEmpty(local!usualDays),
null,
rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy, assetClass: local!ac, days: local!usualDays)
),
local!expPenText: index(local!expPen, "totalDisplay", null),
local!expPenHasRate: a!defaultValue(index(local!expPen, "hasRate", false), false),
local!onward: a!defaultValue(index(local!platform, "onward", null), 0),
local!lag: todecimal_26r9(index(local!c, local!dr_case_trade_brokerConfirmationLagHrs, 0)),
local!hrsLeft: todecimal_26r9(a!defaultValue(index(local!co, "hoursRemaining", 0), 0)),
local!lagFits: if(or(a!isNullOrEmpty(local!lag), a!isNullOrEmpty(local!hrsLeft)), null, local!lag < local!hrsLeft),
local!lagMins: tointeger(round_26r11(local!lag * 60, 0)),
local!lagText: if(
a!isNullOrEmpty(index(local!c, local!dr_case_trade_brokerConfirmationLagHrs, null)),
"—",
floor(local!lagMins / 60) & "h " & text(mod(local!lagMins, 60), "00") & "m"
),
local!assessment: if(not(local!hasId), null, index(
a!queryRecordType(
recordType: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment',
fields: { 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author' },
filters: a!queryLogicalExpression(operator: "AND", filters: {
a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{387260a3-561d-4cd3-9df7-d65a5cc775b6}caseId', operator: "=", value: local!ri_caseId),
a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', operator: "is null")
}),
pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', ascending: false))
).data, 1, null
)),
local!assessmentText: if(a!isNullOrEmpty(local!assessment), null, index(local!assessment, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', null)),
local!assessmentAt: if(a!isNullOrEmpty(local!assessment), null, index(local!assessment, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', null)),
local!lane: a!defaultValue(index(local!ar, "lane", "UNSCORED"), "UNSCORED"),
local!scored: and(not(a!isNullOrEmpty(local!assessmentText)), local!lane <> "UNSCORED"),
local!arScore: tointeger(a!defaultValue(index(local!ar, "score", 0), 0)),
local!arGate: tointeger(a!defaultValue(index(local!ar, "gate", 80), 80)),
local!cptyId: if(local!found, index(local!c, local!dr_case_trade_counterpartyId, null), null),
local!events: if(
a!defaultValue(local!ri_rowsGiven, false),
local!ri_events,
if(not(local!hasId), {}, a!queryRecordType(
recordType: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
fields: { 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName' },
filters: a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "=", value: local!ri_caseId),
pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false))
).data)
),
local!notes: if(
a!defaultValue(local!ri_rowsGiven, false),
local!ri_notes,
if(not(local!hasId), {}, a!queryRecordType(
recordType: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment',
fields: { 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author' },
filters: a!queryLogicalExpression(operator: "AND", filters: {
a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{387260a3-561d-4cd3-9df7-d65a5cc775b6}caseId', operator: "=", value: local!ri_caseId),
a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', operator: "not null")
}),
pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: a!sortInfo(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', ascending: false))
).data)
),
local!messages: if(
a!defaultValue(local!ri_rowsGiven, false),
local!ri_messages,
if(not(local!hasId), {}, a!queryRecordType(
recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
fields: { 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{0e49b6d4-9544-4570-bd0b-d6dafdf1bba9}direction', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{a54ffed1-ddaf-4902-9acd-b6a48bffddcc}toName', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{8ea08e97-92f7-4e41-9eb4-a6506cee4cc9}sentBy' },
filters: a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "=", value: local!ri_caseId),
pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: {
a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', ascending: false),
a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', ascending: false)
})
).data)
),
local!shownEvents: if(
a!isNullOrEmpty(local!events),
{},
index(
local!events,
where(a!forEach_26r10(
items: local!events,
expression: tostring(index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName', "")) <> "Comment Added"
)),
{}
)
),
local!activity: todatasubset(
a!flatten({
a!forEach_26r10(items: local!shownEvents, expression: a!map(
title: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName', "Event"),
at: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', null),
user: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user', null),
detail: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment', ""),
tie: 0, seq: 0, msgId: 0, kind: "", direction: "", body: ""
)),
a!forEach_26r10(items: local!notes, expression: a!map(
title: "Note",
at: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', null),
user: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', null),
detail: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', ""),
tie: 1, seq: 0, msgId: 0, kind: "", direction: "", body: ""
)),
a!forEach_26r10(items: local!messages, expression: a!localVariables(
local!dir: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{0e49b6d4-9544-4570-bd0b-d6dafdf1bba9}direction', "")),
a!map(
title: if(local!dir = "RECEIVED", "Message received", "Message sent"),
at: index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
user: index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{8ea08e97-92f7-4e41-9eb4-a6506cee4cc9}sentBy', null),
detail: if(
local!dir = "RECEIVED",
"From " & index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName', "") & ": ",
"To " & index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{a54ffed1-ddaf-4902-9acd-b6a48bffddcc}toName', "") & ": "
) & index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""),
tie: 2,
seq: tointeger(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', 0)),
msgId: tointeger(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', 0)),
kind: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', "")),
direction: local!dir,
body: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""))
)
))
}),
a!pagingInfo(startIndex: 1, batchSize: 50, sort: { a!sortInfo(field: "at", ascending: false), a!sortInfo(field: "tie", ascending: true), a!sortInfo(field: "seq", ascending: false) })
).data,
local!isResolved: a!defaultValue(index(local!st, "isResolved", false), false),
local!resolvedOn: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
local!disposition: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition', null),
local!storedRemediation: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation', null),
local!dispIdx: if(
a!isNullOrEmpty(local!activity),
{},
where(a!forEach_26r10(
items: local!activity,
expression: and(
tostring(index(fv!item, "title", "")) = "Disposition Recorded",
not(a!isNullOrEmpty(index(fv!item, "user", null)))
)
))
),
local!dispEntry: if(a!isNullOrEmpty(local!dispIdx), null, index(local!activity, index(local!dispIdx, 1, null), null)),
local!dispUser: index(local!dispEntry, "user", null),
local!dispAt: index(local!dispEntry, "at", null),
local!resolverName: if(
a!isNullOrEmpty(local!dispUser),
"",
user(local!dispUser, "firstName") & " " & user(local!dispUser, "lastName")
),
local!hasScore: a!defaultValue(index(local!ar, "hasScore", false), false),
local!remForCase: if(
and(local!hasId, or(local!status = "Resolved - Analyst", local!status = "Pending Analyst", local!status = "In Remediation")),
rule!SO_remediationForReason(
failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
direction: index(local!c, local!dr_case_trade_direction, null),
onwardDeliveries: local!onward
),
null
),
local!stCode: index(local!remForCase, "stDisposition", null),
local!failSide: rule!SO_failSide(
failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
direction: index(local!c, local!dr_case_trade_direction, null)
),
local!penOurs: a!defaultValue(local!failSide, "") = "ours",
local!shortQty: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity', null),
local!plan: if(
and(local!found, a!defaultValue(local!shortQty, 0) > 0),
rule!SO_planForCase(
caseId: local!ri_caseId,
dataMode: local!dataMode,
usual: local!usual,
caseRow: local!c,
firstOnwardGiven: a!defaultValue(index(local!platform, "firstOnwardRead", null), false),
firstOnward: index(local!platform, "firstOnward", null),
borrowQuantity: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity', null),
changeReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason', null)
),
null
),
local!hasPlan: not(a!isNullOrEmpty(local!plan)),
local!planIdx: if(
a!isNullOrEmpty(local!activity),
{},
where(a!forEach_26r10(
items: local!activity,
expression: tostring(index(fv!item, "title", "")) = "Plan Approved"
))
),
local!planEntry: if(a!isNullOrEmpty(local!planIdx), null, index(local!activity, index(local!planIdx, 1, null), null)),
local!approved: not(a!isNullOrEmpty(local!planEntry)),
local!approverUser: index(local!planEntry, "user", null),
local!approverName: if(
a!isNullOrEmpty(local!approverUser),
"",
user(local!approverUser, "firstName") & " " & user(local!approverUser, "lastName")
),
local!approvedAt: index(local!planEntry, "at", null),
local!msgOfKind: a!forEach_26r10(
items: { "STOCK_LOAN_NOTE", "SELLER_REPLY", "STOCK_LOAN_REPLY", "DELIVERY_REQUEST" },
expression: a!localVariables(
local!wantKind: fv!item,
local!kindIdx: if(
a!isNullOrEmpty(local!messages),
{},
where(a!forEach_26r10(items: local!messages, expression: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', "")) = local!wantKind))
),
if(a!isNullOrEmpty(local!kindIdx), null, index(local!messages, index(local!kindIdx, 1, null), null))
)
),
local!sentNote: index(local!msgOfKind, 1, null),
local!reply: index(local!msgOfKind, 2, null),
local!slReply: index(local!msgOfKind, 3, null),
local!slConfirmed: not(a!isNullOrEmpty(local!slReply)),
local!slAt: if(local!slConfirmed, index(local!slReply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null), null),
local!request: index(local!msgOfKind, 4, null),
local!next: if(
not(local!found),
null,
rule!SO_caseNextStep(
caseId: local!ri_caseId,
facts: a!map(
status: local!status,
failProbability: local!prob,
scored: local!hasScore,
disposition: local!disposition,
resolvedOn: local!resolvedOn,
hasPlan: local!hasPlan,
deliverable: index(local!plan, "deliverable", null),
shortQuantity: local!shortQty,
approvedAt: local!approvedAt,
approverName: local!approverName,
replyAt: local!slAt,
dispositionAt: local!dispAt,
dispositionBy: local!resolverName,
penaltyText: local!expPenText,
prefilled: and(not(a!isNullOrEmpty(local!stCode)), not(a!isNullOrEmpty(local!storedRemediation))),
borrowCostText: index(local!plan, "borrowCostText", null),
onwardValueText: index(local!plan, "onwardValueText", null),
client: index(local!plan, "client", null),
asOf: local!clock
)
)
),
local!triMode: upper(trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode', ""), ""))),
local!hasEvidence: contains({ "SNOWFLAKE", "DATABRICKS", "BOTH" }, local!triMode),
local!decisionReason: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason', ""), "")),
local!s_raw: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding', ""), "")),
local!hasSeller: local!s_raw <> "",
local!replyFrom: a!defaultValue(index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName', ""), ""),
local!replyOn: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
local!past: if(
local!hasEvidence,
rule!SO_pastCases(
counterpartyId: local!cptyId,
failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
direction: index(local!c, local!dr_case_trade_direction, null)
),
null
),
local!p_raw: trim(a!defaultValue(index(local!past, "finding", ""), "")),
local!hasPast: and(local!hasEvidence, local!p_raw <> ""),
local!confIdx: if(
a!isNullOrEmpty(local!messages),
{},
where(a!forEach(items: local!messages, expression: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', "")) = "SELLER_CONFIRMATION"))
),
local!sentConf: if(a!isNullOrEmpty(local!confIdx), null, index(local!messages, index(local!confIdx, 1, null), null)),
local!scoreReason: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{7c14134d-7d76-470d-844a-b2f469172166}scoreReason', ""), "")),
a!map(
dataMode: local!dataMode,
platPred: local!platPred,
c: local!c,
found: local!found,
ac: local!ac,
prob: local!prob,
cutoff: local!cutoff,
status: local!status,
notional: local!notional,
ccy: local!ccy,
co: local!co,
st: local!st,
fr: local!fr,
qty: local!qty,
ar: local!ar,
pen: local!pen,
usual: local!usual,
expPenText: local!expPenText,
expPenHasRate: local!expPenHasRate,
onward: local!onward,
lagFits: local!lagFits,
lagText: local!lagText,
assessmentText: local!assessmentText,
assessmentAt: local!assessmentAt,
lane: local!lane,
scored: local!scored,
arScore: local!arScore,
arGate: local!arGate,
cptyId: local!cptyId,
events: local!events,
messages: local!messages,
activity: local!activity,
isResolved: local!isResolved,
resolvedOn: local!resolvedOn,
disposition: local!disposition,
storedRemediation: local!storedRemediation,
dispUser: local!dispUser,
dispAt: local!dispAt,
resolverName: local!resolverName,
hasScore: local!hasScore,
remForCase: local!remForCase,
stCode: local!stCode,
failSide: local!failSide,
penOurs: local!penOurs,
plan: local!plan,
hasPlan: local!hasPlan,
approved: local!approved,
approverName: local!approverName,
approvedAt: local!approvedAt,
sentNote: local!sentNote,
reply: local!reply,
slReply: local!slReply,
slConfirmed: local!slConfirmed,
slAt: local!slAt,
request: local!request,
next: local!next,
triMode: local!triMode,
hasEvidence: local!hasEvidence,
decisionReason: local!decisionReason,
s_raw: local!s_raw,
hasSeller: local!hasSeller,
replyFrom: local!replyFrom,
replyOn: local!replyOn,
past: local!past,
p_raw: local!p_raw,
hasPast: local!hasPast,
sentConf: local!sentConf,
scoreReason: local!scoreReason
)
),
    local!keys: a!keys(local!old),
    local!nkeys: a!keys(local!new),
    local!differ: a!flatten(a!forEach(
      items: local!keys,
      expression: if(a!toJson(a!map(v: index(local!old, fv!item, null))) = a!toJson(a!map(v: index(local!new, fv!item, null))), {}, fv!item)
    )),
    index(fv!item, "tag", "") & ": keys=" & length(local!keys) & "/" & length(local!nkeys)
      & " sameKeys=" & (joinarray(local!keys, ",") = joinarray(local!nkeys, ","))
      & " differ=[" & joinarray(local!differ, ",") & "]"
      & " cLen=" & len(a!toJson(a!map(v: index(local!old, "c", null)))) & "/" & len(a!toJson(a!map(v: index(local!new, "c", null))))
      & " rem=" & a!toJson(a!map(o: index(local!old, "remForCase", null), n: index(local!new, "remForCase", null)))
  )
), " || "))