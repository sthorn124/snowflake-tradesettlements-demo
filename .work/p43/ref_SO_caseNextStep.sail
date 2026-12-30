/*
 * SO_caseNextStep — where a case is and what to do next (prompts/026,
 * 2026-12-18): the steps of the case screen's next-step strip, which one is
 * current, the tag, the one bold sentence, the line after it and the action.
 * The screen reads this rule and works nothing out itself.
 *
 * TWO WAYS TO CALL IT.
 *  - facts given (the case screen): the rule words its answer from the values
 *    passed in and runs NO query. The screen re-reads the case, its events and
 *    messages while a plan waits for Stock Loan Desk, and inside an interface a
 *    rule that queries keeps its page-load answer for the life of the page
 *    (appian-supplemental, sail/rule-query-stale-in-page). So the screen passes
 *    what it read, and the strip moves when the record does.
 *  - caseId alone (tests, any other caller): the rule reads the same facts
 *    itself, the way the screen reads them.
 *
 * facts keys: status, failProbability (0-1), scored (Boolean), disposition,
 * resolvedOn, hasPlan (Boolean), deliverable ("240,000 shares"), shortQuantity
 * (Integer), approvedAt and approverName (the newest Plan Approved event),
 * replyAt (Stock Loan Desk's reply, sentOn), dispositionAt and dispositionBy
 * (the newest Disposition Recorded event and its person's first and last
 * name), penaltyText (the Resolution card's "Penalties avoided (est.)"),
 * prefilled (Boolean: Record Disposition opens with the agent's proposal),
 * asOf (prompts/027: the page's clock, a refreshing now(); empty reads now()).
 *
 * THE CASE CLOSED BY STOCK LOAN DESK'S CONFIRMATION is told from one a person
 * closed by the record, not by a flag: Resolved - Analyst, a Plan Approved
 * event, Stock Loan Desk's reply, and the case's resolvedOn from one second
 * before the reply to two minutes after it (prompts/027; SO_approvePlanCase
 * closes it seconds after the reply). resolvedOn, not the Disposition
 * Recorded event: the close writes the case first and the event last, so a
 * read that lands between the two says the same.
 *
 * THE CLOSE IN PROGRESS (prompts/027): still In Remediation with Stock Loan
 * Desk's reply under two minutes old (against asOf) reads "Stock Loan Desk
 * confirmed the borrow. Closing the case.", the closed row's steps with
 * "Closed" current, and waiting true. Only once the reply is two minutes old
 * does an open case say "Record the disposition." (CONFIRMED_OPEN).
 *
 * Returns a!map(state, steps, active, tag, tagBg, tagColor, headline, detail,
 * action, waiting, short). short (prompts/030) is the next step in a few
 * words, for the watchlist's Next step column: one per state, so the row and
 * the case screen's strip cannot name different states. active is the current step's index, or -1 when every step
 * is done. action is "APPROVE_PLAN", "RECORD_DISPOSITION" or "". waiting is
 * true while a plan waits for Stock Loan Desk: the screen re-reads the record
 * then. Times are the stored ones, as hh:mm in the viewer's time zone.
 *
 * FROM prompts/033 (2026-12-28) the APPROVE_PLAN detail reads "About <borrow
 * cost> of borrow cost protects our <onward value> delivery to <client>." when
 * facts carries borrowCostText, onwardValueText and client (SO_planForCase's
 * outputs of those names); when one is missing it is the sentence of before.
 *
 * FROM prompts/042 (2026-12-30) AN ESCALATED CASE READ BY A MEMBER OF
 * SO Supervisors returns the action RECORD_DISPOSITION, so the case screen's
 * pane draws the Record Disposition button under "Decide this escalation.".
 * Anyone else gets no action on an escalated case. The record action's own
 * security says the same: on an Escalated case it is the supervisor's.
 */
a!localVariables(
  local!given: not(a!isNullOrEmpty(ri!facts)),
  local!dataMode: if(local!given, null, rule!SO_dataMode()),
  local!EV: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
  /* ---- the facts: as passed, or read here ---- */
  local!f: if(
    local!given,
    ri!facts,
    if(
      a!isNullOrEmpty(ri!caseId),
      null,
      a!localVariables(
        local!fProb: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.failProbability"),
        local!fCpty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.counterpartyId"),
        local!fVal: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
        local!fCcy: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
        local!fAsset: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
        local!c: index(
          a!queryRecordType(
            recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
            fields: {
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn',
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity',
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
              'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
              local!fProb, local!fCpty, local!fVal, local!fCcy, local!fAsset
            },
            filters: a!queryFilter(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', operator: "=", value: ri!caseId),
            pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
          ).data,
          1,
          null
        ),
        local!evs: a!queryRecordType(
          recordType: local!EV,
          fields: {
            'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp',
            'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user',
            'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId'
          },
          filters: a!queryLogicalExpression(
            operator: "AND",
            filters: {
              a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "=", value: ri!caseId),
              a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId', operator: "in", value: { 6, 8 })
            }
          ),
          pagingInfo: a!pagingInfo(
            startIndex: 1,
            batchSize: 50,
            sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false)
          )
        ).data,
        local!evType: a!forEach_26r10(items: local!evs, expression: tointeger(index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId', 0))),
        local!plan8: if(a!isNullOrEmpty(local!evs), null, index(local!evs, index(where(local!evType = 8), 1, 0), null)),
        local!disp6: if(a!isNullOrEmpty(local!evs), null, index(local!evs, index(where(local!evType = 6), 1, 0), null)),
        local!approver: index(local!plan8, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user', null),
        local!dispUser: index(local!disp6, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user', null),
        local!reply: index(
          a!queryRecordType(
            recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
            fields: { 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn' },
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "=", value: ri!caseId),
                a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', operator: "=", value: "STOCK_LOAN_REPLY")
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
        ),
        local!short: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity', null),
        local!plan: if(a!defaultValue(local!short, 0) > 0, rule!SO_planForCase(caseId: ri!caseId, dataMode: local!dataMode), null),
        local!usual: if(
          a!isNullOrEmpty(local!c),
          null,
          rule!SO_usualDaysLate(
            counterpartyId: index(local!c, local!fCpty, null),
            failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
            dataMode: local!dataMode
          )
        ),
        local!pen: if(
          a!isNullOrEmpty(index(local!usual, "days", null)),
          null,
          rule!SO_penaltyAccrual(
            value: todecimal_26r9(index(local!c, local!fVal, 0)),
            currency: index(local!c, local!fCcy, ""),
            assetClass: index(local!c, local!fAsset, ""),
            days: index(local!usual, "days", null)
          )
        ),
        local!rem: rule!SO_remediationForCase(caseId: ri!caseId, dataMode: local!dataMode),
        a!map(
          status: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', ""),
          failProbability: index(local!c, local!fProb, null),
          scored: not(a!isNullOrEmpty(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore', null))),
          disposition: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition', null),
          resolvedOn: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
          hasPlan: not(a!isNullOrEmpty(local!plan)),
          deliverable: index(local!plan, "deliverable", null),
          shortQuantity: local!short,
          approvedAt: index(local!plan8, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', null),
          approverName: if(a!isNullOrEmpty(local!approver), "", user(local!approver, "firstName") & " " & user(local!approver, "lastName")),
          replyAt: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
          dispositionAt: index(local!disp6, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', null),
          dispositionBy: if(a!isNullOrEmpty(local!dispUser), "", user(local!dispUser, "firstName") & " " & user(local!dispUser, "lastName")),
          penaltyText: index(local!pen, "totalDisplay", null),
          prefilled: and(
            not(a!isNullOrEmpty(index(local!rem, "stDisposition", null))),
            not(a!isNullOrEmpty(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation', null)))
          )
        )
      )
    )
  ),
  /* ---- the reading ---- */
  local!status: a!defaultValue(index(local!f, "status", ""), ""),
  local!prob: index(local!f, "failProbability", null),
  local!flagged: "Flagged" & if(a!isNullOrEmpty(local!prob), "", " · " & tointeger(round_26r11(100 * local!prob, 0)) & "%"),
  local!scored: a!defaultValue(index(local!f, "scored", false), false),
  local!hasPlan: a!defaultValue(index(local!f, "hasPlan", false), false),
  local!disposition: a!defaultValue(index(local!f, "disposition", ""), ""),
  local!resolvedOn: index(local!f, "resolvedOn", null),
  local!approvedAt: index(local!f, "approvedAt", null),
  local!approved: not(a!isNullOrEmpty(local!approvedAt)),
  local!approverName: trim(a!defaultValue(index(local!f, "approverName", ""), "")),
  local!replyAt: index(local!f, "replyAt", null),
  local!replied: not(a!isNullOrEmpty(local!replyAt)),
  local!asOf: a!defaultValue(index(local!f, "asOf", null), now()),
  local!replyFresh: and(local!replied, local!asOf < local!replyAt + intervalds(0, 2, 0)),
  local!dispBy: trim(a!defaultValue(index(local!f, "dispositionBy", ""), "")),
  local!hm: a!forEach_26r10(items: { local!approvedAt, local!replyAt, local!resolvedOn }, expression: if(a!isNullOrEmpty(fv!item), "", text(fv!item, "hh:mm"))),
  local!closedAt: index(local!hm, 3, ""),
  local!closedStep: "Closed" & if(local!closedAt = "", "", " · " & local!closedAt),
  local!isSupervisor: a!isUserMemberOfGroup(username: loggedInUser(), groups: cons!SO_SUPERVISORS_GROUP),
  local!autoClosed: and(
    local!status = "Resolved - Analyst",
    local!approved,
    local!replied,
    not(a!isNullOrEmpty(local!resolvedOn)),
    local!resolvedOn >= local!replyAt - intervalds(0, 0, 1),
    local!resolvedOn <= local!replyAt + intervalds(0, 2, 0)
  ),
  local!confirmedStep: "Confirmed" & if(index(local!hm, 2, "") = "", "", " · " & index(local!hm, 2, "")),
  local!planSteps: { local!flagged, "Seller asked", "Seller replied", "Plan proposed" },
  local!approvedStep: "Approved" & if(index(local!hm, 1, "") = "", "", " · " & index(local!hm, 1, "")),
  local!shortNum: if(
    a!isNullOrEmpty(index(local!f, "shortQuantity", null)),
    "",
    text(index(local!f, "shortQuantity", 0), "#,##0")
  ),
  local!penalty: trim(substitute(a!defaultValue(index(local!f, "penaltyText", ""), ""), "~", "")),
  local!tone: a!map(
    you: a!map(bg: "#FBE7E5", color: "#8E1F18"),
    wait: a!map(bg: "#EEF1F5", color: "#454F5C"),
    ok: a!map(bg: "#E3F3EE", color: "#115C49")
  ),
  local!r: if(
    a!isNullOrEmpty(local!f),
    null,
    if(
      or(local!status = "New", local!status = "Agent Triage", and(not(local!scored), local!status = "")),
      a!map(state: "ASSESSING", steps: { local!flagged, "Agent assessing", "Decision", "Closed" }, active: 2,
        tag: "In progress", tone: "wait", headline: "The agent is assessing this case.", detail: "", action: "", waiting: false),
      if(
        local!status = "Resolved - Straight Through",
        a!map(state: "RELEASED", steps: { local!flagged, "Agent assessed", "Released by the agent", local!closedStep }, active: -1,
          tag: "Closed", tone: "ok",
          headline: "The agent released it" & if(local!closedAt = "", ".", " at " & local!closedAt & "."),
          detail: "No analyst touched it.", action: "", waiting: false),
        if(
          local!autoClosed,
          a!map(state: "CLOSED_BY_STOCK_LOAN",
            steps: a!flatten({ local!planSteps, local!approvedStep, local!confirmedStep, local!closedStep }),
            active: -1, tag: "Closed", tone: "ok",
            headline: "Stock Loan Desk confirmed the borrow, so the case closed itself as " & local!disposition & ".",
            detail: if(local!approverName = "", "", "Under " & local!approverName & if(right(local!approverName, 1) = "s", "'", "'s") & " approval.")
              & if(local!penalty = "", "", if(local!approverName = "", "", " ") & "Penalty avoided: about " & local!penalty & "."),
            action: "", waiting: false),
          if(
            or(local!status = "Resolved - Analyst", local!status = "Resolved"),
            a!map(state: "CLOSED_BY_PERSON",
              steps: if(
                local!hasPlan,
                a!flatten({ local!planSteps, if(local!approved, local!approvedStep, {}), "Analyst decided", local!closedStep }),
                { local!flagged, "Agent assessed", "Analyst decided", local!closedStep }
              ),
              active: -1, tag: "Closed", tone: "ok",
              headline: if(local!dispBy = "", "Recorded as " & local!disposition, local!dispBy & " recorded " & local!disposition)
                & if(local!closedAt = "", ".", " at " & local!closedAt & "."),
              detail: "", action: "", waiting: false),
            if(
              local!status = "Escalated",
              a!map(state: "ESCALATED",
                steps: a!flatten({ local!flagged, if(local!scored, "Agent assessed", {}), "With the supervisor", "Closed" }),
                active: if(local!scored, 3, 2),
                tag: if(local!isSupervisor, "Needs you", "Nothing needed from you"),
                tone: if(local!isSupervisor, "you", "wait"),
                headline: if(local!isSupervisor, "Decide this escalation.", "With the supervisor."),
                /* prompts/042: the supervisor's button; nobody else's. */
                detail: "", action: if(local!isSupervisor, "RECORD_DISPOSITION", ""), waiting: false),
              if(
                and(local!hasPlan, local!approved, not(local!replied)),
                a!map(state: "WAITING_STOCK_LOAN",
                  steps: a!flatten({ local!planSteps, local!approvedStep, "Stock loan confirms", "Closed" }),
                  active: 6, tag: "Nothing needed from you", tone: "wait",
                  headline: "Waiting for Stock Loan Desk to confirm the borrow.",
                  detail: "This page updates itself.", action: "", waiting: true),
                if(
                  and(local!hasPlan, local!approved, local!status = "In Remediation", local!replyFresh),
                  /* prompts/027: the reply is in and SO_approvePlanCase is
                     closing the case (seconds). Nothing to do but wait. */
                  a!map(state: "CLOSING",
                    steps: a!flatten({ local!planSteps, local!approvedStep, local!confirmedStep, "Closed" }),
                    active: 7, tag: "Nothing needed from you", tone: "wait",
                    headline: "Stock Loan Desk confirmed the borrow. Closing the case.",
                    detail: "", action: "", waiting: true),
                if(
                  and(local!hasPlan, local!approved),
                  /* Confirmed and still open two minutes after the reply: the
                     close did not happen. A person records the disposition. */
                  a!map(state: "CONFIRMED_OPEN",
                    steps: a!flatten({ local!planSteps, local!approvedStep, local!confirmedStep, "Closed" }),
                    active: 7, tag: "Needs you", tone: "you",
                    headline: "Record the disposition.",
                    detail: "Stock Loan Desk has confirmed the borrow.", action: "RECORD_DISPOSITION", waiting: false),
                  if(
                    and(local!hasPlan, local!status = "Pending Analyst"),
                    a!map(state: "APPROVE_PLAN",
                      steps: a!flatten({ local!planSteps, "Your approval", "Stock loan confirms", "Closed" }),
                      active: 5, tag: "Needs you", tone: "you",
                      headline: "Approve the plan.",
                      /* prompts/033: what the borrow costs against what it
                         protects, when the screen passes all three; today's
                         sentence otherwise. */
                      detail: if(
                        and(
                          a!defaultValue(index(local!f, "borrowCostText", ""), "") <> "",
                          a!defaultValue(index(local!f, "onwardValueText", ""), "") <> "",
                          a!defaultValue(index(local!f, "client", ""), "") <> ""
                        ),
                        "About " & index(local!f, "borrowCostText", "") & " of borrow cost protects our "
                          & index(local!f, "onwardValueText", "") & " delivery to " & index(local!f, "client", "") & ".",
                        if(
                          or(a!defaultValue(index(local!f, "deliverable", ""), "") = "", local!shortNum = ""),
                          "",
                          "It accepts the " & index(local!f, "deliverable", "") & " and borrows the other " & local!shortNum & "."
                        )
                      ),
                      action: "APPROVE_PLAN", waiting: false),
                    if(
                      local!status = "In Remediation",
                      a!map(state: "IN_REMEDIATION",
                        steps: a!flatten({ local!flagged, if(local!scored, "Agent assessed", {}), "In remediation", "Closed" }),
                        active: if(local!scored, 3, 2), tag: "Needs you", tone: "you",
                        headline: "Record the disposition when it settles.",
                        detail: "", action: "RECORD_DISPOSITION", waiting: false),
                      /* Pending Analyst with no plan, and any other open status. */
                      a!map(state: "DECIDE",
                        steps: a!flatten({ local!flagged, if(local!scored, "Agent assessed", {}), "Your decision", "Closed" }),
                        active: if(local!scored, 3, 2), tag: "Needs you", tone: "you",
                        headline: "Record how this was settled.",
                        detail: if(a!defaultValue(index(local!f, "prefilled", false), false), "The form opens with the agent's proposal filled in.", ""),
                        action: "RECORD_DISPOSITION", waiting: false)
                    )
                  )
                )
                )
              )
            )
          )
        )
      )
    )
  ),
  if(
    a!isNullOrEmpty(local!r),
    null,
    a!map(
      state: local!r.state,
      steps: touniformstring(local!r.steps),
      active: tointeger(local!r.active),
      tag: local!r.tag,
      tagBg: index(index(local!tone, local!r.tone, null), "bg", "#EEF1F5"),
      tagColor: index(index(local!tone, local!r.tone, null), "color", "#454F5C"),
      headline: local!r.headline,
      detail: local!r.detail,
      action: local!r.action,
      waiting: local!r.waiting,
      short: a!match(
        value: local!r.state,
        equals: "ASSESSING", then: "Agent assessing",
        equals: "APPROVE_PLAN", then: "Approve the plan",
        equals: "WAITING_STOCK_LOAN", then: "Waiting on Stock Loan",
        equals: "CLOSING", then: "Closing",
        equals: "CONFIRMED_OPEN", then: "Record the disposition",
        equals: "IN_REMEDIATION", then: "Record the disposition",
        equals: "DECIDE", then: "Record how it settled",
        equals: "ESCALATED", then: "With the supervisor",
        equals: "RELEASED", then: "Closed",
        equals: "CLOSED_BY_STOCK_LOAN", then: "Closed",
        equals: "CLOSED_BY_PERSON", then: "Closed",
        default: ""
      )
    )
  )
)
