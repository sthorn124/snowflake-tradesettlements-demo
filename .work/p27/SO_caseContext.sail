/*
 * SO_caseContext — assembles the complete triage context for one case as a labeled
 * plain-text block, for the SO Triage Agent's caseContext input.
 *
 * Why process-side: an Agent Studio record-data tool returns its record type's OWN
 * fields only and does not traverse relationships (measured 2026-08-31). Assembling
 * here gives one query instead of four tool calls, deterministic field order and
 * wording, and keeps the read in the process's security context.
 *
 * DATA MODE (prompts/011, 2026-12-12): every trade, instrument, prediction and
 * counterparty reference comes from SO_dataRef for the mode, so the agent's view of a case
 * follows the platform the demo was prepared on. dataMode is optional: a caller that has
 * read SO_dataMode passes it; otherwise this rule reads it once itself. The text is the same
 * in every mode; only where it is read from changes.
 *
 * RISK FACTORS (prompts/014, 2026-12-14): in DATABRICKS mode only, the PREDICTION line ends
 * " | risk factors <topRiskFactors>", read from the Databricks prediction record through
 * SO_dataRef's case.prediction.topRiskFactors. Genie's API takes about five questions a minute
 * for the whole workspace and three cases triage at once, so in that mode the agent asks Genie
 * one question (the counterparty's history) and reads the drivers from this line. Snowflake
 * has no mapped twin field, and in BOTH mode the agent asks Genie for the drivers instead, so
 * no other mode carries the segment.
 *
 * SELLER REPLY (prompts/016, 2026-12-16): a case with a SELLER_REPLY SO Case Message gets one
 * more line, last: who replied, the trade's quantity and settlement date, our first onward
 * delivery of the same line (SO_firstOnwardDelivery: its quantity and date), and the message
 * with its line breaks as spaces. With no onward delivery the clause from the semicolon to
 * the full stop is left out. Every other case's text is unchanged, character for character.
 * The agent reads the line for its sellerFinding, shortQuantity and stockLoanNote outputs.
 *
 * PAST CASES (prompts/022, 2026-12-17): when SO_pastCases returns a finding for the trade's
 * counterparty, the case's fail reason and our side of the trade, one more line after ONWARD
 * DELIVERIES and before SELLER REPLY: "PAST CASES: this desk's closed cases with <counterparty
 * name> for <fail reason in plain words> on a <purchase | sale>: <the finding>". The finding is
 * counted from SO Past Case (Appian's own database), never by the agent; it is evidence and
 * changes no score, lane or remediation. With fewer than three matching cases the rule returns
 * no finding and the case's text is what it was before, character for character.
 *
 * DATES ON THE SELLER REPLY LINE (prompts/027, 2026-12-18): the settlement date and the onward
 * date read "19 Dec 2026", because the agents copy the line's dates into the stock-loan note and
 * the note's subject already says "needed by 19 Dec 2026". The other lines keep yyyy-mm-dd.
 *
 * Every field is null-safe (§4). A missing counterparty renders "not found" rather
 * than erroring; the agent's grounding rule handles the gap from there.
 * fields: is passed explicitly and completely (§4) — omit it and every related field
 * returns null with no error, which is precisely the failure this rule replaces.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!dr_case_trade_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.tradeId"),
  local!dr_case_trade_instrumentId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.instrumentId"),
  local!dr_case_trade_direction: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.direction"),
  local!dr_case_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
  local!dr_case_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
  local!dr_case_trade_expectedSettlementDate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.expectedSettlementDate"),
  local!dr_case_trade_desk: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.desk"),
  local!dr_case_trade_brokerConfirmationLagHrs: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.brokerConfirmationLagHrs"),
  local!dr_case_instrument_ticker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
  local!dr_case_instrument_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.name"),
  local!dr_case_instrument_isin: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.isin"),
  local!dr_case_instrument_csd: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.csd"),
  local!dr_case_trade_isMatched: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.isMatched"),
  local!dr_case_trade_matchedAt: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.matchedAt"),
  local!dr_case_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.failProbability"),
  local!dr_case_prediction_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.riskTier"),
  local!dr_case_prediction_scoredAt: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.scoredAt"),
  local!dr_case_prediction_topRiskFactors: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.topRiskFactors"),
  local!withFactors: and(
    upper(trim(tostring(a!defaultValue(local!dataMode, "")))) = "DATABRICKS",
    a!isNotNullOrEmpty(local!dr_case_prediction_topRiskFactors)
  ),
  local!dr_case_counterparty_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
  local!dr_case_counterparty_type: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.type"),
  local!dr_case_counterparty_region: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.region"),
  local!dr_case_counterparty_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.riskTier"),
  local!dr_case_counterparty_historicalFailRate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.historicalFailRate"),
  local!dr_case_trade_quantity: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!dr_case_trade_counterpartyId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.counterpartyId"),
  local!fCaseId: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
  local!fStatus: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
  local!fDesk: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk',
  local!fReason: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
  local!fCutoff: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs',
  local!fTradeId: local!dr_case_trade_tradeId,
  local!fInstr: local!dr_case_trade_instrumentId,
  local!fDir: local!dr_case_trade_direction,
  local!fNotional: local!dr_case_trade_notional,
  local!fCcy: local!dr_case_trade_currency,
  local!fEsd: local!dr_case_trade_expectedSettlementDate,
  local!fTdesk: local!dr_case_trade_desk,
  local!fLag: local!dr_case_trade_brokerConfirmationLagHrs,
  local!fTicker: local!dr_case_instrument_ticker,
  local!fIName:  local!dr_case_instrument_name,
  local!fIsin:   local!dr_case_instrument_isin,
  local!fCsd:    local!dr_case_instrument_csd,
  local!fMatched:  local!dr_case_trade_isMatched,
  local!fMatchedAt:local!dr_case_trade_matchedAt,
  local!fProb: local!dr_case_prediction_failProbability,
  local!fTier: local!dr_case_prediction_riskTier,
  local!fScored: local!dr_case_prediction_scoredAt,
  local!fFactors: local!dr_case_prediction_topRiskFactors,
  local!fCpName: local!dr_case_counterparty_name,
  local!fCpType: local!dr_case_counterparty_type,
  local!fCpRegion: local!dr_case_counterparty_region,
  local!fCpTier: local!dr_case_counterparty_riskTier,
  local!fCpRate: local!dr_case_counterparty_historicalFailRate,
  local!fQty: local!dr_case_trade_quantity,
  local!fCpId: local!dr_case_trade_counterpartyId,

  local!baseFields: {
    local!fCaseId, local!fStatus, local!fDesk, local!fReason, local!fCutoff,
    local!fTradeId, local!fInstr, local!fDir, local!fNotional, local!fCcy,
    local!fEsd, local!fTdesk, local!fLag,
    local!fTicker, local!fIName, local!fIsin, local!fCsd,
    local!fMatched, local!fMatchedAt,
    local!fProb, local!fTier, local!fScored,
    local!fCpName, local!fCpType, local!fCpRegion, local!fCpTier, local!fCpRate,
    local!fQty, local!fCpId
  },
  local!c: a!queryRecordByIdentifier(
    recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
    identifier: ri!caseId,
    fields: if(local!withFactors, append(local!baseFields, local!fFactors), local!baseFields)
  ),

  local!cutoff: local!c[local!fCutoff],
  local!hrs: floor(todecimal_26r9(a!defaultValue(local!cutoff, now()) - now()) * 24),
  local!cpName: local!c[local!fCpName],

  local!caseLine: "CASE: SO-" & a!defaultValue(local!c[local!fCaseId], 0)
    & " | status " & a!defaultValue(local!c[local!fStatus], "not available")
    & " | desk " & a!defaultValue(local!c[local!fDesk], "not available")
    & " | fail reason " & a!defaultValue(local!c[local!fReason], "not available")
    & " | cutoff " & if(
        a!isNullOrEmpty(local!cutoff),
        "not available",
        text(a!defaultValue(local!cutoff, now()), "yyyy-mm-dd hh:mm") & " (" & local!hrs & " hours from now)"
      ),

  local!tradeLine: "TRADE: " & a!defaultValue(local!c[local!fTradeId], "not found")
    & " | instrument " & a!defaultValue(local!c[local!fInstr], "not available")
    & " | " & a!defaultValue(local!c[local!fDir], "not available")
    /* MEASURED 2026-09-02: text() applies only as many thousands groups as are
       LITERALLY written in the format, and returns "N/A" once the number
       outgrows them. "#,##0.00" rendered 18700500 as "18700,500.00"; three
       groups cover to billions and are harmless below. */
    & " | notional " & text(a!defaultValue(local!c[local!fNotional], 0), "#,###,###,##0.00") & " " & a!defaultValue(local!c[local!fCcy], "")
    & " | expected settlement " & if(
        a!isNullOrEmpty(local!c[local!fEsd]),
        "not available",
        text(a!defaultValue(local!c[local!fEsd], today()), "yyyy-mm-dd")
      )
    & " | desk " & a!defaultValue(local!c[local!fTdesk], "not available")
    & " | broker confirmation lag " & a!defaultValue(local!c[local!fLag], 0) & "h",

  /* INSTRUMENT — so the agent names the line the way a desk does ("SAP GY /
     SAP SE") instead of reciting an internal id, and knows where it settles.
     ISIN is legitimately null on an FX forward (not a securities issue), so it
     renders "no ISIN (not a securities issue)" rather than "not available" —
     the agent must not read a structural absence as missing data. */
  local!instrLine: "INSTRUMENT: " & a!defaultValue(local!c[local!fTicker], "not available")
    & if(
        a!isNullOrEmpty(local!c[local!fIName]),
        "",
        " — " & local!c[local!fIName]
      )
    & " | instrument id " & a!defaultValue(local!c[local!fInstr], "not available")
    & " | ISIN " & if(
        a!isNullOrEmpty(local!c[local!fIsin]),
        "no ISIN (not a securities issue, e.g. an FX forward)",
        local!c[local!fIsin]
      )
    & " | settles at " & a!defaultValue(local!c[local!fCsd], "not available"),

  /* MATCHING — an unmatched trade at T+1 is a fail precursor in its own right,
     and the agent should weigh it separately from the model's probability. */
  local!matchLine: "MATCHING: " & if(
    a!isNullOrEmpty(local!c[local!fMatched]),
    "matched status not available",
    if(
      local!c[local!fMatched],
      "matched" & if(
        a!isNullOrEmpty(local!c[local!fMatchedAt]),
        "",
        " at " & text(local!c[local!fMatchedAt], "yyyy-mm-dd hh:mm")
      ),
      "NOT MATCHED — the trade is still unmatched, which is itself a fail precursor"
    )
  ),

  /* ONWARD DELIVERIES — whether a fail here stops at this settlement or cascades
     into our own sells of the same line. Rendered as a plain statement because
     the agent should reason about the consequence, not re-derive the count.
     THE LINE ALWAYS BEGINS WITH THE COUNT AS A NUMBER, 0 included (2026-11-13:
     it read "no onward deliveries" until then). The agent copies that number
     into its propose_remediation call, and "no" is not a number to copy. */
  local!onward: rule!SO_onwardDeliveries(
    instrumentId: local!c[local!fInstr],
    settlementDate: local!c[local!fEsd],
    dataMode: local!dataMode
  ),
  local!onwardLine: "ONWARD DELIVERIES: " & if(
    a!defaultValue(local!onward, 0) = 0,
    "0 onward deliveries of this instrument in the next 2 settlement cycles — a fail here would be contained to this settlement",
    local!onward & " onward deliver" & if(local!onward = 1, "y", "ies")
      & " of this instrument settle in the next 2 settlement cycles — a fail may cascade"
  ),

  local!predLine: "PREDICTION: fail probability " & a!defaultValue(local!c[local!fProb], "not available")
    & " | risk tier " & a!defaultValue(local!c[local!fTier], "not available")
    & " | scored " & if(
        a!isNullOrEmpty(local!c[local!fScored]),
        "not available",
        text(a!defaultValue(local!c[local!fScored], now()), "yyyy-mm-dd hh:mm")
      )
    & " | predicted reason " & a!defaultValue(local!c[local!fReason], "not available") & " (from the case record; TRADE_PREDICTIONS carries no reason field)"
    & if(
        local!withFactors,
        " | risk factors " & a!defaultValue(local!c[local!fFactors], "not available"),
        ""
      ),

  local!cptyLine: if(
    a!isNullOrEmpty(local!cpName),
    "COUNTERPARTY: not found",
    "COUNTERPARTY: " & a!defaultValue(local!cpName, "")
      & " | type " & a!defaultValue(local!c[local!fCpType], "not available")
      & " | region " & a!defaultValue(local!c[local!fCpRegion], "not available")
      & " | counterparty risk tier " & a!defaultValue(local!c[local!fCpTier], "not available")
      & " | historical fail rate " & a!defaultValue(local!c[local!fCpRate], "not available")
  ),

  /* PAST CASES (prompts/022) — how this desk's closed cases with the same counterparty, fail
     reason and side ended, as SO_pastCases counts them. No finding, no line. */
  local!past: if(
    a!isNullOrEmpty(local!c),
    null,
    rule!SO_pastCases(
      counterpartyId: local!c[local!fCpId],
      failReason: local!c[local!fReason],
      direction: local!c[local!fDir]
    )
  ),
  local!pastLine: if(
    a!isNullOrEmpty(index(local!past, "finding", null)),
    null,
    "PAST CASES: this desk's closed cases with " & a!defaultValue(local!cpName, "this counterparty")
      & " for " & lower(index(rule!SO_failReasonDisplay(failReason: local!c[local!fReason], short: false), "label", ""))
      & " on a " & if(upper(a!defaultValue(local!c[local!fDir], "")) = "SELL", "sale", "purchase")
      & ": " & index(local!past, "finding", "")
  ),

  /* SELLER REPLY (prompts/016) — the newest SELLER_REPLY message on the case, if any.
     A case with none adds no line, so its text is what it was before. */
  local!mFrom: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName',
  local!mBody: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body',
  local!reply: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    index(
      a!queryRecordType(
        recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
        fields: { local!mFrom, local!mBody },
        filters: a!queryLogicalExpression(
          operator: "AND",
          filters: {
            a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "=", value: ri!caseId),
            a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', operator: "=", value: "SELLER_REPLY")
          }
        ),
        pagingInfo: a!pagingInfo(
          startIndex: 1,
          batchSize: 1,
          sort: {
            a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', ascending: false),
            a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', ascending: false)
          }
        )
      ).data,
      1,
      null
    )
  ),
  local!firstOnward: if(
    a!isNullOrEmpty(local!reply),
    null,
    rule!SO_firstOnwardDelivery(
      instrumentId: local!c[local!fInstr],
      settlementDate: local!c[local!fEsd],
      dataMode: local!dataMode
    )
  ),
  local!replyLine: if(
    a!isNullOrEmpty(local!reply),
    null,
    "SELLER REPLY: from " & a!defaultValue(local!reply[local!mFrom], "not available")
      & " on our purchase of " & text(a!defaultValue(local!c[local!fQty], 0), "#,###,###,##0") & " shares settling "
      & if(
          a!isNullOrEmpty(local!c[local!fEsd]),
          "not available",
          text(a!defaultValue(local!c[local!fEsd], today()), "d mmm yyyy")
        )
      & if(
          a!isNullOrEmpty(local!firstOnward),
          "",
          "; we deliver " & text(a!defaultValue(index(local!firstOnward, "quantity", null), 0), "#,###,###,##0")
            & " of these shares onward on " & text(index(local!firstOnward, "settlementDate", null), "d mmm yyyy")
        )
      & ". The message: " & char(34)
      & trim(substitute(substitute(a!defaultValue(local!reply[local!mBody], ""), char(13), " "), char(10), " "))
      & char(34)
  ),

  local!caseLine & char(10) & local!tradeLine & char(10) & local!instrLine & char(10)
    & local!matchLine & char(10) & local!predLine & char(10) & local!cptyLine
    & char(10) & local!onwardLine
    & if(a!isNullOrEmpty(local!pastLine), "", char(10) & local!pastLine)
    & if(a!isNullOrEmpty(local!replyLine), "", char(10) & local!replyLine)
)
