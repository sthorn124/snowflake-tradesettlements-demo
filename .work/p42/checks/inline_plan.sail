index({"ok"}, joinarray(a!forEach(
  items: {a!map(tag: "a", caseId: 615), a!map(tag: "b", caseId: 615, borrowQuantity: 80000, changeReason: "We already hold 20,000 in inventory", approverName: "Alex Analyst"), a!map(tag: "c", caseId: 615, withCloseNote: true), a!map(tag: "d", caseId: 615, noteWhy: "Our onward delivery is at risk.", noteTerm: "Open term, recall at will.", changeReason: "Wording only", approverName: "Alex Analyst"), a!map(tag: "e light", caseId: 615, light: true), a!map(tag: "control (inlined side light)", caseId: 615, inlineLight: true)},
  expression: a!localVariables(
    local!ri_caseId: tointeger(index(fv!item, "caseId", null)),
    local!ri_dataMode: index(fv!item, "dataMode", null),
    local!ri_usual: index(fv!item, "usual", null),
    local!ri_withCloseNote: toboolean(index(fv!item, "withCloseNote", null)),
    local!ri_borrowQuantity: tointeger(index(fv!item, "borrowQuantity", null)),
    local!ri_noteWhy: index(fv!item, "noteWhy", null),
    local!ri_noteTerm: index(fv!item, "noteTerm", null),
    local!ri_changeReason: index(fv!item, "changeReason", null),
    local!ri_approverName: index(fv!item, "approverName", null),
    local!ri_light: toboolean(a!defaultValue(index(fv!item, "inlineLight", null), index(fv!item, "light", null))),
    local!ri_caseRow: index(fv!item, "caseRow", null),
    local!old: rule!SO_planForCase(caseId: tointeger(a!defaultValue(index(fv!item, "oldCaseId", null), local!ri_caseId)), dataMode: local!ri_dataMode, usual: local!ri_usual, withCloseNote: local!ri_withCloseNote, borrowQuantity: local!ri_borrowQuantity, noteWhy: local!ri_noteWhy, noteTerm: local!ri_noteTerm, changeReason: local!ri_changeReason, approverName: local!ri_approverName, light: toboolean(index(fv!item, "light", null)), caseRow: local!ri_caseRow),
    local!new: a!localVariables(
local!dataMode: if(a!isNullOrEmpty(local!ri_dataMode), rule!SO_dataMode(), local!ri_dataMode),
local!light: a!defaultValue(local!ri_light, false()),
local!fShort: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity',
local!fNote: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote',
local!fTradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.tradeId"),
local!fQty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
local!fEsd: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.expectedSettlementDate"),
local!fInstr: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.instrumentId"),
local!fTicker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
local!fAsset: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
local!fCpName: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
local!fOps: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.opsContactName"),
local!fCpId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.counterpartyId"),
local!fVal: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
local!fCcy: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
local!fFail: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
local!fApprovedQty: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity',
local!fApprovalReason: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason',
local!c: if(
a!isNullOrEmpty(local!ri_caseId),
null,
if(
not(a!isNullOrEmpty(local!ri_caseRow)),
local!ri_caseRow,
a!queryRecordByIdentifier(
recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
identifier: local!ri_caseId,
fields: {
local!fShort, local!fNote, local!fTradeId, local!fQty, local!fEsd,
local!fInstr, local!fTicker, local!fAsset, local!fCpName, local!fOps,
local!fCpId, local!fVal, local!fCcy, local!fFail,
local!fApprovedQty, local!fApprovalReason
}
))
),
local!short: if(a!isNullOrEmpty(local!c), null, local!c[local!fShort]),
local!note: if(a!isNullOrEmpty(local!c), "", trim(a!defaultValue(local!c[local!fNote], ""))),
local!stored: and(
not(a!isNullOrEmpty(local!short)),
a!defaultValue(local!short, 0) > 0,
local!note <> ""
),
local!reply: if(
not(local!stored),
null,
index(
a!queryRecordType(
recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
fields: {
'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject',
'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn'
},
filters: a!queryLogicalExpression(
operator: "AND",
filters: {
a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "=", value: local!ri_caseId),
a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', operator: "=", value: "SELLER_REPLY")
}
),
pagingInfo: a!pagingInfo(
startIndex: 1,
batchSize: 1,
sort: a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', ascending: false)
)
).data,
1,
null
)
),
if(
or(not(local!stored), a!isNullOrEmpty(local!reply)),
null,
a!localVariables(
local!tradeQtyNum: a!defaultValue(local!c[local!fQty], 0),
local!asset: local!c[local!fAsset],
local!tradeQty: rule!SO_quantityDisplay(quantity: local!tradeQtyNum, assetClass: local!asset),
local!delivQ: rule!SO_quantityDisplay(quantity: local!tradeQtyNum - local!short, assetClass: local!asset),
local!shortQ: rule!SO_quantityDisplay(quantity: local!short, assetClass: local!asset).display,
local!deliv: local!delivQ.display,
local!delivNum: if(
a!defaultValue(local!delivQ.unit, "") = "",
local!deliv,
left(local!deliv, len(local!deliv) - len(local!delivQ.unit) - 1)
),
local!esd: local!c[local!fEsd],
local!settles: if(a!isNullOrEmpty(local!esd), "date not available", text(local!esd, "d mmm yyyy")),
local!settlesShort: if(a!isNullOrEmpty(local!esd), "date not available", text(local!esd, "d mmm")),
local!onward: rule!SO_firstOnwardDelivery(
instrumentId: local!c[local!fInstr],
settlementDate: local!esd,
dataMode: local!dataMode
),
local!onwardDate: index(local!onward, "settlementDate", null),
local!onwardText: if(a!isNullOrEmpty(local!onwardDate), "date not available", text(local!onwardDate, "d mmm yyyy")),
local!ticker: a!defaultValue(local!c[local!fTicker], "not available"),
local!tradeId: a!defaultValue(local!c[local!fTradeId], "not available"),
local!ops: if(
a!isNullOrEmpty(local!c[local!fOps]),
a!defaultValue(local!c[local!fCpName], "Settlements team"),
local!c[local!fOps]
),
local!cpName: a!defaultValue(local!c[local!fCpName], "the counterparty"),
local!shortNumQ: rule!SO_quantityDisplay(quantity: local!short, assetClass: local!asset),
local!shortNum: if(
a!defaultValue(local!shortNumQ.unit, "") = "",
local!shortQ,
left(local!shortQ, len(local!shortQ) - len(local!shortNumQ.unit) - 1)
),
local!storedBorrow: local!c[local!fApprovedQty],
local!borrow: if(
not(a!isNullOrEmpty(local!ri_borrowQuantity)),
local!ri_borrowQuantity,
if(a!isNullOrEmpty(local!storedBorrow), local!short, local!storedBorrow)
),
local!quantityChanged: local!borrow <> local!short,
local!borrowQd: rule!SO_quantityDisplay(quantity: local!borrow, assetClass: local!asset),
local!borrowQ: local!borrowQd.display,
local!borrowNum: if(
a!defaultValue(local!borrowQd.unit, "") = "",
local!borrowQ,
left(local!borrowQ, len(local!borrowQ) - len(local!borrowQd.unit) - 1)
),
local!reason: if(
a!isNullOrEmpty(trim(a!defaultValue(local!ri_changeReason, ""))),
trim(a!defaultValue(local!c[local!fApprovalReason], "")),
trim(local!ri_changeReason)
),
local!noteText: rule!SO_stockLoanNoteText(
agentNote: local!note,
agentQuantity: local!short,
assetClass: local!asset,
borrowQuantity: local!borrow,
noteWhy: local!ri_noteWhy,
noteTerm: local!ri_noteTerm,
changeReason: local!reason,
approverName: local!ri_approverName
),
local!reasonCut: left(local!reason, 1000),
local!reasonPart: if(
local!reasonCut = "",
"",
" Reason: " & local!reasonCut
& if(find(right(local!reasonCut, 1), ".!?") > 0, "", ".")
),
local!usual: if(
local!light,
null,
if(
a!isNullOrEmpty(local!ri_usual),
rule!SO_usualDaysLate(
counterpartyId: local!c[local!fCpId],
failReason: local!c[local!fFail],
dataMode: local!dataMode
),
local!ri_usual
)
),
local!usualDays: index(local!usual, "days", null),
local!usualDaysText: index(local!usual, "daysDisplay", null),
local!hasUsual: not(a!isNullOrEmpty(local!usualDays)),
local!client: a!defaultValue(index(local!onward, "clientDisplay", null), "our clients"),
local!onwardValue: index(local!onward, "value", null),
local!onwardCcy: index(local!onward, "currency", null),
local!onwardPen: if(
or(local!light, a!isNullOrEmpty(local!onward), not(local!hasUsual)),
null,
rule!SO_penaltyAccrual(
value: local!onwardValue,
currency: local!onwardCcy,
assetClass: local!asset,
days: local!usualDays
)
),
local!fee: a!defaultValue(cons!SO_BORROW_FEE_BPS, 30),
local!tradeValue: a!defaultValue(local!c[local!fVal], 0),
local!price: if(local!tradeQtyNum > 0, local!tradeValue / local!tradeQtyNum, 0),
local!borrowCost: if(
local!hasUsual,
local!borrow * local!price * local!fee / 10000 * local!usualDays / 360,
null
),
local!noteSubject: "Borrow request: " & local!ticker & ", " & local!borrowQ & ", needed by " & local!onwardText,
local!securities: if(lower(a!defaultValue(local!asset, "")) = "bond", "bonds", "shares"),
local!approvedAt: if(
not(a!defaultValue(local!ri_withCloseNote, false())),
null,
index(
index(
a!queryRecordType(
recordType: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
fields: { 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp' },
filters: a!queryLogicalExpression(
operator: "AND",
filters: {
a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "=", value: local!ri_caseId),
a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId', operator: "=", value: 8)
}
),
pagingInfo: a!pagingInfo(
startIndex: 1,
batchSize: 1,
sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false)
)
).data,
1,
null
),
'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp',
null
)
),
local!hasOnward: not(a!isNullOrEmpty(local!onward)),
local!onwardQtyQ: rule!SO_quantityDisplay(quantity: index(local!onward, "quantity", 0), assetClass: local!asset),
local!onwardQtyNum: if(
a!defaultValue(local!onwardQtyQ.unit, "") = "",
local!onwardQtyQ.display,
left(local!onwardQtyQ.display, len(local!onwardQtyQ.display) - len(local!onwardQtyQ.unit) - 1)
),
local!onwardShort: if(a!isNullOrEmpty(local!onwardDate), "", text(local!onwardDate, "d mmm")),
local!ccy: a!defaultValue(local!c[local!fCcy], ""),
local!riskHas: and(not(a!isNullOrEmpty(local!onwardPen)), index(local!onwardPen, "hasRate", false)),
local!riskText: if(
local!riskHas,
rule!SO_fmtMoney(amount: index(local!onwardPen, "total", null), currency: local!onwardCcy, compact: true),
""
),
local!costText: if(
a!isNullOrEmpty(local!borrowCost),
"",
rule!SO_fmtMoney(amount: local!borrowCost, currency: local!ccy, compact: true)
),
local!protectText: if(
or(not(local!hasOnward), a!isNullOrEmpty(local!onwardValue)),
"",
rule!SO_fmtMoney(amount: local!onwardValue, currency: local!onwardCcy, compact: true)
),
local!usualTail: if(
index(local!usual, "basis", "") = "COUNTERPARTY",
"at " & local!cpName & if(right(local!cpName, 1) = "s", "'", "'s") & " usual " & local!usualDaysText & " days late",
"at the book's usual " & local!usualDaysText & " days late"
),
a!map(
planLine1: "Accept partial delivery: " & local!delivNum & " of " & local!tradeQty.display
& " settle on " & local!settles & ".",
planLine2: "Borrow " & local!borrowQ & " to cover the onward delivery on " & local!onwardText & ".",
note: a!map(
toName: "Stock Loan Desk",
subject: local!noteSubject,
body: local!noteText.body
),
confirmation: a!map(
toName: local!ops,
subject: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""),
body: local!ops & "," & char(10) & char(10)
& "Thank you. We have switched our instruction to allow partial settlement (PART), so the "
& local!deliv & " you can deliver will settle on " & local!settles & "." & char(10) & char(10)
& "Please deliver the remaining " & local!shortQ & " as soon as you can, and tell us when you have a firm date." & char(10) & char(10)
& "Our reference: " & local!tradeId & char(10) & char(10)
& "Settlement Operations"
),
eventText: if(
local!quantityChanged,
"Plan approved with a change: accept partial delivery of " & local!deliv & " and borrow " & local!borrowQ
& " (the agent proposed " & local!shortQ & ") for the onward delivery on " & local!onwardText & "."
& local!reasonPart & " Sent to Stock Loan Desk and " & local!ops & ".",
if(
or(local!noteText.wordingChanged, local!reason <> ""),
"Plan approved with the borrow request edited: accept partial delivery of " & local!deliv & " and borrow " & local!borrowQ
& " for the onward delivery on " & local!onwardText & "."
& local!reasonPart & " Sent to Stock Loan Desk and " & local!ops & ".",
"Plan approved: accept partial delivery of " & local!deliv & " and borrow " & local!shortQ
& " for the onward delivery on " & local!onwardText & ". Sent to Stock Loan Desk and " & local!ops & "."
)
),
protectLine1: if(
a!isNullOrEmpty(local!onward),
null,
"Our delivery to " & local!client & " on " & local!onwardText & ": "
& rule!SO_quantityDisplay(quantity: index(local!onward, "quantity", 0), assetClass: local!asset).display
& ", " & rule!SO_fmtMoney(amount: local!onwardValue, currency: local!onwardCcy, compact: true) & "."
),
protectLine2: if(
or(a!isNullOrEmpty(local!onwardPen), not(index(local!onwardPen, "hasRate", false))),
null,
"If it fails with this trade, the penalty is ours: about "
& rule!SO_fmtMoney(amount: index(local!onwardPen, "total", null), currency: local!onwardCcy, compact: true)
& if(
index(local!usual, "basis", "") = "COUNTERPARTY",
" at " & local!cpName & if(right(local!cpName, 1) = "s", "'", "'s") & " usual " & local!usualDaysText & " days late.",
" at the book's usual " & local!usualDaysText & " days late for this fail reason."
)
),
stockLoanReply: a!map(
kind: "STOCK_LOAN_REPLY",
fromName: "Stock Loan Desk",
toName: "Settlement Operations",
subject: "Re: " & local!noteSubject,
body: "Covered. " & local!borrowNum & " " & local!ticker & " borrowed for value " & local!onwardText
& ", open term, " & local!fee & " bps a year, against cash collateral. The " & local!securities
& " will be in the account before your delivery to " & local!client & ". Tell us when "
& local!cpName & " delivers the balance and we will return the loan." & char(10) & char(10)
& "Stock Loan Desk"
),
closeNote: if(
a!isNullOrEmpty(local!approvedAt),
null,
"Closed automatically when Stock Loan Desk confirmed the borrow of " & local!borrowQ
& ", under the plan approved at " & text(local!approvedAt, "hh:mm") & "."
),
borrowCost: local!borrowCost,
borrowCostLine: if(
a!isNullOrEmpty(local!borrowCost),
null,
"Cost of the borrow: about " & rule!SO_fmtMoney(amount: local!borrowCost, currency: local!c[local!fCcy], compact: true)
& " over the usual " & local!usualDaysText & " days, at " & local!fee & " bps a year."
),
lead: "The seller is " & local!shortQ & " short"
& if(
or(not(local!hasOnward), local!onwardShort = ""),
".",
", and we deliver "
& if(a!defaultValue(index(local!onward, "quantity", 0), 0) >= local!tradeQtyNum, "all ", "")
& local!onwardQtyNum & " onward on " & local!onwardShort & "."
),
step1Title: "Accept the partial delivery",
step1Line: local!delivNum & " of " & local!tradeQty.display & " settle on " & local!settlesShort & ".",
step1Sends: "Our acceptance to " & local!ops,
step2Title: if(
local!borrow < local!short,
"Borrow " & local!borrowNum & " of the " & local!shortNum & " short",
"Borrow the other " & local!borrowNum
),
step2Line: if(
local!hasOnward,
"Covers delivery to " & local!client & " on "
& if(local!onwardShort = "", "date not available", local!onwardShort) & ".",
"Covers what we deliver onward."
),
step2Sends: "A borrow request to Stock Loan Desk",
figRisk: if(
local!riskText = "",
null,
a!map(
label: "IF THE ONWARD DELIVERY FAILS",
labelResolved: "PENALTY AVOIDED",
amount: "~" & left(local!riskText, len(local!riskText) - len(a!defaultValue(local!onwardCcy, "")) - 1),
currency: a!defaultValue(local!onwardCcy, ""),
line: "penalty, paid by us, " & local!usualTail,
lineResolved: local!usualTail
)
),
figCost: if(
local!costText = "",
null,
a!map(
label: "THE BORROW COSTS",
labelResolved: "THE BORROW COST",
amount: "~" & left(local!costText, len(local!costText) - len(local!ccy) - 1),
currency: local!ccy,
line: local!borrowQ & " at " & local!fee & " bps a year," & char(10)
& "over those " & local!usualDaysText & " days",
lineResolved: local!borrowQ & " at " & local!fee & " bps a year," & char(10)
& "over those " & local!usualDaysText & " days"
)
),
figProtect: if(
local!protectText = "",
null,
a!map(
label: "IT PROTECTS",
labelResolved: "IT PROTECTED",
amount: left(local!protectText, len(local!protectText) - len(a!defaultValue(local!onwardCcy, "")) - 1),
currency: a!defaultValue(local!onwardCcy, ""),
line: local!onwardQtyQ.display & " to " & local!client & if(local!onwardShort = "", "", ", " & local!onwardShort),
lineResolved: local!onwardQtyQ.display & " to " & local!client & if(local!onwardShort = "", "", ", " & local!onwardShort)
)
),
borrowCostText: if(local!light, null, local!costText),
onwardValueText: local!protectText,
client: if(local!hasOnward, index(local!onward, "clientDisplay", null), null),
feeBps: local!fee,
usual: local!usual,
deliverable: local!deliv,
shortQuantity: local!shortQ,
settlementDate: local!esd,
onwardDate: local!onwardDate,
opsContact: local!ops,
tradeId: local!tradeId,
borrowQuantity: local!borrow,
agentQuantity: local!short,
quantityChanged: local!quantityChanged,
changeReason: local!reason,
noteLines: local!noteText.lines,
borrowQuantityText: local!borrowQ,
borrowQuantityNum: local!borrowNum,
agentQuantityNum: local!shortNum
)
)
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
  )
), " || "))