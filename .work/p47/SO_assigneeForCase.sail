/*
 * SO_assigneeForCase: who owns a case that needs a person (prompts/047,
 * Scott's yes of 2026-12-31). SO_triageCase asks it once, before its first
 * write, and its case and event writes use the answer.
 *
 * Inputs: caseId; lane, as SO_triageLane returns it.
 * Returns a User, or null.
 *
 *   ESCALATE                      the supervisor on duty, whatever the desk
 *   ANALYST, desk EQ_FLOW         the EQ_FLOW desk's analyst
 *   ANALYST, any other desk       nobody: those desks have no analyst account
 *   STRAIGHT_THROUGH, or no lane  nobody: no person is needed
 *
 * A PERSON'S CHOICE IS NEVER REPLACED: a case that already has an assignee
 * gives null, whatever the lane. So does a case that cannot be read.
 *
 * The two people are the constants SO_EQ_FLOW_ANALYST and
 * SO_SUPERVISOR_ON_DUTY (usernames). Production would map a desk to its
 * analysts.
 */
a!localVariables(
  local!row: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    index(
      a!queryRecordType(
        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
        fields: {
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk',
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'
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
  if(
    a!isNullOrEmpty(local!row),
    null,
    if(
      not(a!isNullOrEmpty(local!row['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'])),
      null,
      if(
        a!defaultValue(ri!lane, "") = "ESCALATE",
        touser(cons!SO_SUPERVISOR_ON_DUTY),
        if(
          and(
            a!defaultValue(ri!lane, "") = "ANALYST",
            a!defaultValue(local!row['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk'], "") = "EQ_FLOW"
          ),
          touser(cons!SO_EQ_FLOW_ANALYST),
          null
        )
      )
    )
  )
)
