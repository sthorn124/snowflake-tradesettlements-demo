a!localVariables(
  local!tradeId: rv!record['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'],
  local!caseId: rv!record['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
  /* DATA MODE (prompts/011, 2026-12-12): the ticker is read on the platform of the
     mode, through SO_dataRef, by one query on this case. Not through rv!record,
     whose related fields are not known to load for a reference a rule returns. */
  local!fTicker: rule!SO_dataRef(dataMode: rule!SO_dataMode(), key: "case.instrument.ticker"),
  local!ticker: if(
    a!isNullOrEmpty(local!caseId),
    null,
    index(
      a!queryRecordByIdentifier(
        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
        identifier: local!caseId,
        fields: { local!fTicker }
      ),
      local!fTicker,
      null
    )
  ),
  a!defaultValue(local!tradeId, "Settlement case")
    & if(a!isNullOrEmpty(local!ticker), "", " — " & local!ticker)
    & if(a!isNullOrEmpty(local!caseId), "", "  ·  Case SO-" & local!caseId)
)