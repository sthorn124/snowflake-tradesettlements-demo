/*
 * SO_intakePlan — which trades in a demo run get a case.
 *
 * CASE-CREATION CRITERION (ruled 2026-09-10, packet-spec §3): RISK_TIER is
 * High or Critical, READ FROM THE PREDICTION ROWS. There is no id list here;
 * that the five seeded stories qualify is a consequence of their tiers.
 *
 * SCOPE: only this run's fifteen packet ids, derived exactly as the Snowflake
 * procedures derive them — 'TRD9' || upper(run name without dashes) || 01..15 —
 * so another run's trades can never be picked up, at any code length.
 *
 * STORY ATTRIBUTES (packet-spec §4): the fail reason and the cutoff offset are
 * Appian-authored per story, keyed by the two-digit sequence. This table is
 * their ONE home. A High/Critical trade with no story row gets NO case and is
 * reported under noStory — a fail reason is never invented.
 *
 * THE SAME TABLE SAYS WHERE EACH STORY SHOULD END UP (added 2026-11-12):
 * `label` is what the Demo Admin console calls the story, and `scriptedStatus`
 * is the stored status its case holds when the demo is ready to present.
 * SO_demoRunState reads both through the `stories` output below, which also
 * carries each story's trade id for this run. The story list is written here
 * and nowhere else. Intake does not read either new key.
 *
 * TWO MORE STORIES THE AGENT IS EXPECTED TO RELEASE (prompts/025, 2026-12-17):
 * 11 "straight-through 2" (MSFT US, a BUY from Ivory Tower, funding_gap, cutoff
 * 480 minutes after the load) and 15 "straight-through 3" (6758 JT, a BUY from
 * Alpine Partners, operational_error, 600 minutes). Neither has a scripted
 * status: the Ready check waits for their triage and does not report them out of
 * place, whatever lane the agent puts them in (SO_demoRunState).
 *
 * DATA MODE (prompts/011, 2026-12-12): the predictions are read on the platform
 * of the mode (SO_dataRef's prediction keys: Databricks in DATABRICKS and BOTH)
 * and each at-risk trade's desk on the platform of the mode's trades (Snowflake
 * in BOTH). They are two queries joined by trade id, because in BOTH the
 * prediction and its trade are on different platforms. dataMode is optional;
 * empty reads SO_dataMode once.
 *
 * THE SELLER'S REPLY (prompts/016, 2026-12-16): story 01 carries `sellerReply`, the
 * free-text answer the short seller sends to Settlement Operations' delivery request;
 * stories 02 and 03 have none. Each toCreate row carries its story's. SO_intakeRun
 * writes it as an SO Case Message (SELLER_REPLY, RECEIVED) after the request it
 * answers, and only when a request was written. The text is ruled wording
 * (prompts/016): it is not composed from the row, because it is the counterparty's
 * own words, and it names the hero's figures (BAYN GY, 340k, 240k, 100k) as
 * packet-spec §5 story 1 sets them. A change to the hero's quantity or stock is a
 * change to this text. It names no day (prompts/046, 2026-12-30: "We've recalled
 * it", where it said "We recalled it yesterday", a Sunday on a Monday load).
 *
 * IDEMPOTENCY: a trade that already has a case in this run, in ANY status, is
 * reported under alreadyCased and left out of toCreate. (The create path's own
 * guard only sees OPEN cases, so a straight-through case resolved minutes ago
 * would otherwise be created again on a re-run.)
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!dr_rt_prediction: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.prediction"),
  local!dr_prediction_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.tradeId"),
  local!dr_prediction_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.riskTier"),
  local!dr_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.failProbability"),
  local!dr_rt_trade: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.trade"),
  local!dr_trade_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.tradeId"),
  local!dr_trade_desk: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.desk"),
  local!fTradeId: local!dr_prediction_tradeId,
  local!fTier: local!dr_prediction_riskTier,
  local!fProb: local!dr_prediction_failProbability,
  local!fTTradeId: local!dr_trade_tradeId,
  local!fDesk: local!dr_trade_desk,
  local!fCaseTrade: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
  local!fCaseSession: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1f2150e5-7908-447c-a9a7-0483983c6693}sessionID',

  local!name: a!defaultValue(ri!runName, ""),
  local!code: upper(substitute(local!name, "-", "")),
  local!packetIds: if(
    a!isNullOrEmpty(local!code),
    {},
    a!forEach_26r10(items: enumerate(15) + 1, expression: "TRD9" & local!code & text(fv!item, "00"))
  ),

  local!stories: {
    a!map(seq: "01", label: "hero", failReason: "insufficient_securities", cutoffMinutes: 185, scriptedStatus: "Pending Analyst",
      sellerReply: "Hi, on your BAYN GY purchase settling today: we can deliver 240k of the 340k. The other 100k is out on loan. We've recalled it and expect it back in 1 to 2 days, but I can't give you a firm date. Your instruction is NPAR, so as it stands nothing settles today. Can you switch it to PART so the 240k goes? We'll deliver the balance as soon as the recall lands. Thanks, Wei Ling, Diamond Trust Settlements"),
    a!map(seq: "02", label: "escalation", failReason: "funding_gap", cutoffMinutes: 150, scriptedStatus: "Escalated", sellerReply: null),
    a!map(seq: "03", label: "straight-through", failReason: "operational_error", cutoffMinutes: 540, scriptedStatus: "Resolved - Straight Through", sellerReply: null),
    a!map(seq: "11", label: "straight-through 2", failReason: "funding_gap", cutoffMinutes: 480, scriptedStatus: null, sellerReply: null),
    a!map(seq: "15", label: "straight-through 3", failReason: "operational_error", cutoffMinutes: 600, scriptedStatus: null, sellerReply: null)
  },
  local!storySeqs: a!forEach_26r10(items: local!stories, expression: fv!item.seq),

  local!atRisk: if(
    a!isNullOrEmpty(local!packetIds),
    {},
    a!queryRecordType(
      recordType: local!dr_rt_prediction,
      fields: { local!fTradeId, local!fTier, local!fProb },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: local!fTradeId, operator: "in", value: local!packetIds),
          a!queryFilter(field: local!fTier, operator: "in", value: { "High", "Critical" })
        },
        ignoreFiltersWithEmptyValues: false
      ),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 50)
    ).data
  ),

  local!atRiskIds: a!forEach_26r10(items: local!atRisk, expression: tostring(fv!item[local!fTradeId])),
  /* the desk is trade data: read on the mode's trade platform and joined by trade id */
  local!deskRows: if(
    a!isNullOrEmpty(local!atRiskIds),
    {},
    a!queryRecordType(
      recordType: local!dr_rt_trade,
      fields: { local!fTTradeId, local!fDesk },
      filters: a!queryFilter(field: local!fTTradeId, operator: "in", value: local!atRiskIds),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 50)
    ).data
  ),
  local!deskIds: a!forEach_26r10(items: local!deskRows, expression: tostring(fv!item[local!fTTradeId])),

  local!casedTradeIds: if(
    a!isNullOrEmpty(local!name),
    {},
    a!forEach_26r10(
      items: a!queryRecordType(
        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
        fields: { local!fCaseTrade },
        filters: a!queryFilter(field: local!fCaseSession, operator: "=", value: local!name),
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500)
      ).data,
      expression: tostring(fv!item[local!fCaseTrade])
    )
  ),

  local!rows: a!forEach_26r10(
    items: local!atRisk,
    expression: a!localVariables(
      local!id: tostring(fv!item[local!fTradeId]),
      local!pos: wherecontains(right(local!id, 2), local!storySeqs),
      local!story: if(a!isNullOrEmpty(local!pos), null, index(local!stories, index(local!pos, 1, 0), null)),
      a!map(
        tradeId: local!id,
        riskTier: fv!item[local!fTier],
        failProbability: fv!item[local!fProb],
        desk: a!localVariables(
          /* An empty desk list is not searched (2026-12-17, prompts/018): a record query
             that finds no rows returns a list that keeps its record type, and
             wherecontains() refuses Text against it. That happens in BOTH mode for a
             few seconds of a Prepare, when the predictions are in Databricks and the
             trades are not yet in Snowflake; the row then has no desk. */
          local!dp: if(a!isNullOrEmpty(local!deskIds), {}, wherecontains(local!id, local!deskIds)),
          if(a!isNullOrEmpty(local!dp), null, index(local!deskRows, index(local!dp, 1, 0), null)[local!fDesk])
        ),
        failReason: if(a!isNullOrEmpty(local!story), null, index(local!story, "failReason", null)),
        cutoffMinutes: if(a!isNullOrEmpty(local!story), null, index(local!story, "cutoffMinutes", null)),
        sellerReply: if(a!isNullOrEmpty(local!story), null, index(local!story, "sellerReply", null)),
        alreadyCased: if(a!isNullOrEmpty(local!casedTradeIds), false, contains(local!casedTradeIds, local!id))
      )
    )
  ),

  a!map(
    runName: local!name,
    stories: a!forEach_26r10(items: local!stories, expression: a!map(
      seq: fv!item.seq,
      label: fv!item.label,
      scriptedStatus: fv!item.scriptedStatus,
      tradeId: if(a!isNullOrEmpty(local!code), null, "TRD9" & local!code & fv!item.seq)
    )),
    atRiskTradeIds: a!forEach_26r10(items: local!rows, expression: fv!item.tradeId),
    alreadyCased: a!flatten(a!forEach_26r10(items: local!rows, expression: if(fv!item.alreadyCased, fv!item.tradeId, {}))),
    noStory: a!flatten(a!forEach_26r10(items: local!rows, expression: if(a!isNullOrEmpty(fv!item.failReason), fv!item.tradeId, {}))),
    toCreate: a!flatten(a!forEach_26r10(
      items: local!rows,
      expression: if(or(fv!item.alreadyCased, a!isNullOrEmpty(fv!item.failReason)), {}, fv!item)
    ))
  )
)