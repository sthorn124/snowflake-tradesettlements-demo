a!localVariables(
  local!tradeId: rv!record['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'],
  local!caseId: rv!record['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
  /* The record title from 2026-12-30, by Scott's ruling: the trade id and the case
     number, from the case's own fields. It runs no query. Until that day it also
     showed the instrument's ticker, read by a query of its own through SO_dataRef,
     and that query ran every time a record action's dialog opened (about 2.4 s of
     each open, measured by prompts/043). The trade strip under the title names
     the instrument. */
  a!defaultValue(local!tradeId, "Settlement case")
    & if(a!isNullOrEmpty(local!caseId), "", "  ·  Case SO-" & local!caseId)
)
