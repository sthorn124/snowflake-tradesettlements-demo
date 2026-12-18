/* SO_recordDispositionCaseForm — the start form of Record Disposition.
   From prompts/026 it opens filled in from the agent's proposal: the
   disposition SO_remediationForCase gives as the straight-through code, and
   the note "Carried out as the agent proposed: <stored proposed remediation>.",
   with one line under the title saying so. Where the rule has no code (a
   counterparty default), or the case stores no proposed remediation, the form
   opens empty as before. The analyst can change both; what is submitted is
   what the two fields hold, so a note cleared before submitting is no note.
   prompts/027: an Escalated case opens empty too. The agent's path was not
   taken there, so "Carried out as the agent proposed" is the wrong start. */
a!localVariables(
  local!case: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    index(
      a!queryRecordType(
        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
        fields: {
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status'
        },
        filters: a!queryFilter(
          field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
          operator: "=",
          value: ri!caseId
        ),
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
      ).data,
      1,
      null
    )
  ),
  local!storedRemediation: index(local!case, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation', null),
  local!stCode: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    index(rule!SO_remediationForCase(caseId: ri!caseId), "stDisposition", null)
  ),
  local!prefilled: and(
    index(local!case, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', "") <> "Escalated",
    not(a!isNullOrEmpty(local!stCode)),
    not(a!isNullOrEmpty(local!storedRemediation))
  ),
  local!disposition: if(
    a!isNullOrEmpty(ri!disposition),
    if(local!prefilled, local!stCode, null),
    ri!disposition
  ),
  local!note: if(
    a!isNullOrEmpty(ri!resolutionNote),
    if(local!prefilled, "Carried out as the agent proposed: " & local!storedRemediation & ".", null),
    ri!resolutionNote
  ),
  a!formLayout(
    titleBar: "Record Disposition",
    contents: {
      a!richTextDisplayField(
        showWhen: local!prefilled,
        labelPosition: "COLLAPSED",
        value: a!richTextItem(
          text: "Filled in from the agent's proposal. Change either if the outcome was different.",
          color: "#454F5C"
        )
      ),
      a!textField(label: "Case", value: "SO-" & ri!caseId, readOnly: true),
      a!dropdownField(
        label: "Disposition",
        instructions: "How the settlement risk cleared. Codes only.",
        placeholder: "Select a disposition",
        choiceLabels: cons!SO_DISPOSITION_CODES,
        choiceValues: cons!SO_DISPOSITION_CODES,
        required: true,
        value: local!disposition,
        saveInto: local!disposition
      ),
      a!paragraphField(
        label: "Resolution note (optional)",
        instructions: "Free text is recorded as a case comment, never on the case itself.",
        height: "SHORT",
        value: local!note,
        saveInto: local!note
      )
    },
    buttons: a!buttonLayout(
      primaryButtons: a!buttonWidget(
        label: "Record Disposition",
        submit: true,
        style: "SOLID",
        saveInto: {
          a!save(ri!disposition, local!disposition),
          a!save(ri!resolutionNote, local!note)
        }
      )
    )
  )
)
