# prompts/043, proof 1: what a refresh of the case page can query

Written by `.work/gen/p43_queries.py` on 2026-12-30, from the sources as saved on NY that day
(`SO_caseDetail` version 46, `SO_caseScreenFacts` 9, `SO_planForCase` 12, `SO_caseMore` 5,
`SO_casePlatformFacts` 1). The script starts at `SO_caseDetail`, follows every `rule!` call
through every interface and rule it reaches, and lists each `a!queryRecordType` and
`a!queryRecordByIdentifier` it finds. The record type is read from the call. The last two
columns are a reading of the source, written in the script's `REFRESH` table: the script
stops with an error if a query is not classified, or if one it marks as run on a refresh is
on a platform record type. The ten platform record types are `SO Trade`,
`SO Trade Predictions`, `SO Counterparty`, `SO Instrument`, `SO Settlement History` and their
five Databricks twins; a query on `SO Settlement Case` that names a trade, instrument,
counterparty or prediction field through the case's relationships counts as one too.

"A refresh" is the page's re-evaluation after a record action, on its 30-second timer while a
plan waits for Stock Loan Desk, and when the chat adds or sends a note.

| object | line | in | record type | platform record type? | runs when the page refreshes? | why |
|---|---|---|---|---|---|---|
| SO_caseDetail | 92 | local!caseRow | SO Settlement Case | no | YES | the case re-read; names the case's own 21 fields |
| SO_caseDetail | 251 | local!events | SO Settlement Case Event History | no | YES | the events re-read (eventType is an Appian record type) |
| SO_caseDetail | 281 | local!notes | SO Case Comment | no | YES | the notes re-read |
| SO_caseDetail | 315 | local!messages | SO Case Message | no | YES | the messages re-read |
| SO_caseMore | 90 | local!recentFails | SO Settlement History / SO Databricks Settlement History (by data mode) | YES | no | a!refreshVariable, refreshOnReferencedVarChange false: runs once, when the page opens |
| SO_casePlatformFacts | 65 | local!row | SO Settlement Case with its trade, instrument, counterparty and prediction through the case's relationships | YES | no | called from the page variable local!platform only: once, when the page opens (it runs again only if the case's stored short quantity changes between none and some, which triage writes and no action on the page does); SO_caseScreenFacts calls it only when it is given no platform |
| SO_caseScreenFacts | 72 | local!caseRow | SO Settlement Case | no | no | skipped: the page passes rowsGiven true |
| SO_caseScreenFacts | 228 | local!assessment | SO Case Comment | no | YES | the agent's newest assessment comment |
| SO_caseScreenFacts | 275 | local!events | SO Settlement Case Event History | no | no | skipped: the page passes rowsGiven true |
| SO_caseScreenFacts | 285 | local!notes | SO Case Comment | no | no | skipped: the page passes rowsGiven true |
| SO_caseScreenFacts | 298 | local!messages | SO Case Message | no | no | skipped: the page passes rowsGiven true |
| SO_dataMode | 16 | local!row | SO Demo Run | no | no | the page's local!dataMode and SO_caseChat's local!chatMode name no variable, so each runs once; SO_caseScreenFacts takes the mode from platform; every other caller is passed the mode |
| SO_firstOnwardDelivery | 40 | local!rows | SO Trade / SO Databricks Trade (by data mode) | YES | no | called by SO_casePlatformFacts (once); SO_planForCase skips it: firstOnwardGiven is true whenever the case stores a short quantity |
| SO_onwardDeliveries | 45 | local!rows | SO Trade / SO Databricks Trade (by data mode) | YES | no | called by SO_casePlatformFacts (once); SO_remediationForCase, its other caller, is no longer called from the page |
| SO_usualDaysLate | 36 | local!pairRows | SO Settlement History / SO Databricks Settlement History (by data mode) | YES | no | called by SO_casePlatformFacts (once); SO_planForCase skips it: usual is passed |
| SO_usualDaysLate | 98 | local!q | SO Settlement History / SO Databricks Settlement History (by data mode) | YES | no | as the row above |
| SO_caseNextStep | 77 | local!c | SO Settlement Case with its trade, instrument, counterparty and prediction through the case's relationships | YES | no | skipped: SO_caseScreenFacts passes facts |
| SO_caseNextStep | 95 | local!evs | SO Settlement Case Event History | no | no | skipped: SO_caseScreenFacts passes facts |
| SO_caseNextStep | 121 | local!reply | SO Case Message | no | no | skipped: SO_caseScreenFacts passes facts |
| SO_pastCases | 49 | local!rows | SO Past Case | no | YES | on a case that stores a triage mode |
| SO_planForCase | 150 | local!c | SO Settlement Case with its trade, instrument, counterparty and prediction through the case's relationships | YES | no | skipped: SO_caseScreenFacts passes caseRow |
| SO_planForCase | 173 | local!reply | SO Case Message | no | YES | the seller's reply, on a case with a short quantity and a note |
| SO_planForCase | 330 | local!approvedAt | SO Settlement Case Event History | no | no | skipped: withCloseNote is not passed |
| SO_remediationForCase | 47 | local!c | SO Settlement Case with its trade, instrument, counterparty and prediction through the case's relationships | YES | no | reached only through SO_caseNextStep's own read, skipped because facts is passed |

Queries a refresh runs: 7, on SO Case Comment, SO Case Message, SO Past Case, SO Settlement Case, SO Settlement Case Event History.
Queries on a platform record type that a refresh runs: 0.

Objects reached: 40. No query in: SO_assetClassDisplay, SO_autoReleaseDisplay, SO_caseChat, SO_caseEvidence, SO_casePlanCard, SO_casePriority, SO_caseStory, SO_chatNoteTexts, SO_cutoffDisplay, SO_dataRef, SO_databricksMark, SO_failReasonDisplay, SO_failSide, SO_fixReason, SO_fmtDayDate, SO_fmtMoney, SO_fxToUsd, SO_penaltyAccrual, SO_penaltyRateBp, SO_priorityBand, SO_quantityDisplay, SO_railFact, SO_regionDisplay, SO_remediationForReason, SO_snowflakeMark, SO_statusDisplay, SO_stockLoanNoteText, SO_triageAgentMode.

Where each source came from:
- SO_assetClassDisplay: repo copy .work/rule_SO_assetClassDisplay.sail
- SO_autoReleaseDisplay: repo copy .work/rule_SO_autoReleaseDisplay.sail
- SO_caseChat: prompts/043
- SO_caseDetail: prompts/043
- SO_caseEvidence: prompts/043
- SO_caseMore: prompts/043
- SO_caseNextStep: read from NY 2026-12-30
- SO_casePlanCard: prompts/043
- SO_casePlatformFacts: prompts/043
- SO_casePriority: repo copy .work/rule_SO_casePriority.sail
- SO_caseScreenFacts: prompts/043
- SO_caseStory: prompts/043
- SO_chatNoteTexts: read from NY 2026-12-30
- SO_cutoffDisplay: repo copy .work/p31/SO_cutoffDisplay.sail
- SO_dataMode: read from NY 2026-12-30
- SO_dataRef: repo copy .work/gen/rule_SO_dataRef.sail
- SO_databricksMark: repo copy .work/SO_databricksMark.sail
- SO_failReasonDisplay: repo copy .work/rule_SO_failReasonDisplay.sail
- SO_failSide: repo copy .work/rule_SO_failSide.sail
- SO_firstOnwardDelivery: read from NY 2026-12-30
- SO_fixReason: read from NY 2026-12-30
- SO_fmtDayDate: repo copy .work/rule_SO_fmtDayDate.sail
- SO_fmtMoney: repo copy .work/rule_SO_fmtMoney.sail
- SO_fxToUsd: repo copy .work/rule_SO_fxToUsd.sail
- SO_onwardDeliveries: read from NY 2026-12-30
- SO_pastCases: read from NY 2026-12-30
- SO_penaltyAccrual: read from NY 2026-12-30
- SO_penaltyRateBp: repo copy .work/p20/SO_penaltyRateBp.sail
- SO_planForCase: prompts/043
- SO_priorityBand: repo copy .work/rule_SO_priorityBand.sail
- SO_quantityDisplay: repo copy .work/rule_SO_quantityDisplay.sail
- SO_railFact: repo copy .work/p30/SO_railFact.sail
- SO_regionDisplay: repo copy .work/rule_SO_regionDisplay.sail
- SO_remediationForCase: read from NY 2026-12-30
- SO_remediationForReason: read from NY 2026-12-30
- SO_snowflakeMark: repo copy .work/SO_snowflakeMark.sail
- SO_statusDisplay: repo copy .work/rule_SO_statusDisplay.sail
- SO_stockLoanNoteText: read from NY 2026-12-30
- SO_triageAgentMode: read from NY 2026-12-30
- SO_usualDaysLate: read from NY 2026-12-30
