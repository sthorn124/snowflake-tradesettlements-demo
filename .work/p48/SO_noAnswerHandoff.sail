/*
 * SO_noAnswerHandoff: what happens to a case the agent gave no answer on
 * (prompts/048, 2026-12-31). SO_triageWatch asks it once, after the second try,
 * and writes what it returns.
 *
 * Input: caseId. Returns null when the case cannot be read, otherwise
 *   lane            SO_triageLane's answer with no agent answer in it
 *   status          Escalated (lane ESCALATE) or Pending Analyst (any other)
 *   assignee        SO_assigneeForCase with that lane: a User, or null
 *   decisionReason  the sentence the case stores
 *   events          the audit entries, in order: eventTypeId and text
 *
 * THE FIXED RULES STILL DECIDE FIRST. The lane is asked with no score and no
 * escalate flag, so only a breached window or a counterparty default can
 * escalate the case, and nothing can release it. The window is worked out as
 * SO_triageCase nodes 11 and 13 work it out: the confirmation lag from the
 * trade in the data mode, the hours left from SO_cutoffDisplay, breached when
 * the lag is above 0 and the hours are at or below it.
 *
 * It returns no score, no remediation and no assessment, because the agent
 * gave none. It does not test the case's status: the process does, right
 * before it writes.
 */
a!localVariables(
  local!lagField: rule!SO_dataRef(dataMode: rule!SO_dataMode(), key: "case.trade.brokerConfirmationLagHrs"),
  local!row: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    index(
      a!queryRecordType(
        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
        fields: {
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs',
          local!lagField
        },
        filters: a!queryFilter(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', operator: "=", value: ri!caseId),
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
      ).data,
      1,
      null
    )
  ),
  if(
    a!isNullOrEmpty(local!row),
    null,
    a!localVariables(
      local!failReason: local!row['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason'],
      local!lag: todecimal_26r9(a!defaultValue(index(local!row, local!lagField, null), 0)),
      local!hours: todecimal_26r9(a!defaultValue(index(rule!SO_cutoffDisplay(cutoffTs: local!row['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs']), "hoursRemaining", 0), 0)),
      local!breached: and(local!lag > 0, local!hours <= local!lag),
      local!lane: rule!SO_triageLane(
        windowBreached: local!breached,
        failReason: local!failReason,
        agentEscalate: false,
        confidence: null,
        stDisposition: null,
        cutoffFuture: local!hours > 0
      ),
      local!escalated: local!lane = "ESCALATE",
      local!assignee: rule!SO_assigneeForCase(caseId: ri!caseId, lane: local!lane),
      local!name: if(
        a!isNullOrEmpty(local!assignee),
        "",
        a!localVariables(
          local!full: trim(user(local!assignee, "firstName") & " " & user(local!assignee, "lastName")),
          if(local!full = "", tostring(local!assignee), local!full)
        )
      ),
      local!noAnswer: "The agent gave no answer after two tries",
      local!reason: if(
        local!escalated,
        rule!SO_decisionReason(
          windowBreached: local!breached,
          failReason: local!failReason,
          agentEscalate: false,
          confidence: null,
          stDisposition: null,
          cutoffFuture: local!hours > 0,
          lagHrs: local!lag,
          hoursRemaining: local!hours,
          scoreReason: null
        ),
        local!noAnswer & ", so a person decides."
      ),
      a!map(
        lane: local!lane,
        status: if(local!escalated, "Escalated", "Pending Analyst"),
        assignee: local!assignee,
        decisionReason: local!reason,
        events: if(
          local!escalated,
          a!flatten({
            a!map(eventTypeId: 7, text: local!noAnswer & ". " & local!reason),
            if(local!name = "", {}, a!map(eventTypeId: 4, text: "Assigned to " & local!name))
          }),
          {
            a!map(
              eventTypeId: 4,
              text: local!noAnswer & ". " & if(local!name = "", "A person decides this case", "Assigned to " & local!name)
            )
          }
        )
      )
    )
  )
)
