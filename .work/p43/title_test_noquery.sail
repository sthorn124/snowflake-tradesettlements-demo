a!localVariables(
  local!tradeId: rv!record['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'],
  local!caseId: rv!record['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
  /* prompts/043 Part 2, a test: the title from the case's own fields, no query. Put back the same day. */
  a!defaultValue(local!tradeId, "Settlement case")
    & if(a!isNullOrEmpty(local!caseId), "", "  ·  Case SO-" & local!caseId)
)