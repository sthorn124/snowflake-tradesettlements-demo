/*
 * SO_caseDetail — the settlement case record, in full.
 * Display target: mockups/case_detail.html, which is the STRUCTURAL authority
 * for this screen exactly as the watchlist mockup was for the queue.
 *
 * THIS IS A RECORD-TYPE VIEW, NOT A SITE PAGE. SO Settlement Case shipped with
 * one view — the default `summary` stub whose uiExpr was empty — and the
 * watchlist rail's "Open case →" is an a!recordLink that already routes there.
 * Populating that stub is therefore the whole wiring: no new page, no second
 * navigation path, and the one-door rule from the rail holds by construction.
 *
 * WHERE THIS SCREEN DIFFERS FROM THE RAIL, AND WHY.
 *  - The rail EXCERPTS the agent assessment and skips its identity opening,
 *    because the rail header just said the identity. THIS screen shows the
 *    assessment WHOLE, opening included: it is the standalone audit record and
 *    must identify its own subject. Same text, different obligation.
 *  - Trade id and case id BELONG here. They were removed from the rail because
 *    the trade id was already on the selected row beside it and the case id is
 *    plumbing; on the record screen the record IS the subject.
 *
 * TYPE SCALE, unchanged from the rail: SMALL muted labels, STANDARD semibold
 * ink values, and exactly two MEDIUM exceptions — the ticker, and the
 * probability and live-countdown values. Nothing exceeds STANDARD elsewhere and
 * there is no LARGE anywhere. Emphasis is weight and colour, never size.
 *
 * PROVENANCE, two tiers, via rule!SO_snowflakeMark and rule!SO_databricksMark
 * and nothing else (the mode decides which shows at each place, prompts/012):
 * FIELD-level marks on Snowflake INTELLIGENCE (fail probability, predicted
 * reason, the counterparty's 12-month fail rate); a CARD-level "live read" tag
 * on the wholly-Snowflake-served Trade & counterparty and Recent fails cards.
 * Penalty accrual and onward deliveries are APPIAN-computed and carry no mark —
 * marking them would claim Snowflake decided something it did not.
 *
 * DATA MODE (prompts/011, 2026-12-12): every trade, instrument, counterparty,
 * prediction and settlement-history reference, and the three record links, come
 * from rule!SO_dataRef for the mode read once from rule!SO_dataMode, and the mode
 * is passed to SO_onwardDeliveries and SO_remediationForCase. A mark shows only
 * where the value is read from Snowflake (local!snowPred, local!snowTrade); the
 * tooltips and the agent card's grounding line name the platform read.
 *
 * ONWARD DELIVERIES READS ZERO ON EVERY P4-VERIFY CASE, and that is the
 * mockup's own state ("None next 2 cycles — contained"), not an empty one. See
 * the build log: the fixtures point at baseline trades whose settlement dates
 * are historic and sparse, so no onward sell falls in the two-day window. The
 * non-zero "may cascade" branch is written and unexercised by fixtures.
 *
 * THE AGENT CARD (prompts/014, 2026-12-14; approved from mockups/case_ask_area.html).
 * One full-width card directly under the header row, and under the Resolution
 * card on a resolved case. It replaced rail card 7a (AGENT ASSESSMENT):
 *  1. who and when: "Appian agent", the AI chip, the agent and its run time,
 *     and the lane as a tag, from the stored status through SO_autoReleaseDisplay;
 *  2. the decision: the proposed remediation and the auto-release score (both
 *     MEDIUM_PLUS, the exception the approval made for this card), the bar with
 *     its mark at the gate, "Why this fix" (rule!SO_fixReason), the stored
 *     decisionReason under "Why released / Why escalated / Why held" by the
 *     stored status, and a link that opens the stored assessment in place;
 *  3. evidence at triage: the two findings triage stored, in panes chosen by
 *     the STORED triageDataMode, never the mode the page reads in: BOTH shows a
 *     Snowflake pane (counterparty history) and a Databricks pane (risk
 *     drivers); SNOWFLAKE or DATABRICKS shows one pane for that platform holding
 *     both. A case with none of the four stored fields (every standing case)
 *     shows parts 1 and 2 without the "Why" line, and no part 3.
 * PAST CASES (prompts/022, version 28). On a case triage has run on (it stores
 * a triage data mode) and for which SO_pastCases has a finding (three or more
 * of this desk's closed cases with the same counterparty, fail reason and
 * side, from SO Past Case), part 3 gains a pane "Appian · Past cases", built
 * as the seller's reply pane is: the finding's first sentence as the headline,
 * its "9 of 14" at MEDIUM_PLUS, the rest under it, and a lineage box with
 * "See the N cases", which opens the cases, newest first, in a card under the
 * panes. Where it sits: after the seller's reply pane, or first when there is
 * none. A row holds at most three panes: in BOTH with a seller's reply, the
 * two Appian panes take a first row and the two platform panes the second.
 * The finding is evidence and nothing else: it moves no score, lane or text.
 * There is no Appian logo: no such document is in SO Artifacts (read
 * 2026-12-14 and again 2026-12-15), so part 1 starts with the words. The header
 * row's values carry no platform mark; Activity sits in the rail under Timing.
 * PART 4 (prompts/015, version 22), at the foot of the card on every case: a
 * tray with the follow-up chat on the left and "Sources for the latest answer"
 * on the right. The chat agent follows SO_triageAgentMode: SO_AskAgentSnowflake,
 * SO_AskAgentDatabricks or SO_AskAgentBoth. Each hands back one Text output per
 * platform it asks (snowflakeFinding, databricksFinding): "none" when it did not
 * ask that platform, "unavailable" when the platform did not answer, otherwise
 * one line per question, "<Label>: <Headline>. <Detail>." The page saves them and
 * the time into page variables; they are gone on reload and never touch the
 * stored evidence of part 3. A source card carries no table and no record link:
 * for a free question the table would be the agent's guess. The Ask card left
 * the rail in this version; SO_askPanel stays for the Supervisor page.
 * THE SELLER'S REPLY AND THE PLAN (prompts/017, version 24). On a case that
 * stores a short quantity and a stock-loan note, SO_planForCase returns the
 * plan, and the decision part shows it under "Why held": "The plan", its two
 * lines, a link that opens the note to stock loan in place, and the Approve
 * Plan record action as a button. Once a Plan Approved event exists the
 * button's place reads "Approved by <name> · <time>" from that event, and the
 * link names the note that was sent. A case that stores sellerFinding has a
 * first evidence pane, "Appian · Seller's reply", with the card's bar colour and
 * no logo; its lineage opens the reply in place. The case's SO Case Message
 * rows are Activity entries (Message sent / Message received), each with a
 * "Read message" link. The case row, events, notes and messages are refresh
 * variables (refreshAfter RECORD_ACTION), so the page shows an approval
 * without a manual refresh. The "Predicted reason" tooltip names no platform:
 * the value is the case's own fail reason.
 *
 * WHAT A FAIL COSTS (prompts/020, 2026-12-17). The daily accrual follows the
 * asset class (SO_penaltyRateBp through SO_penaltyAccrual). "Expected penalty"
 * on the Exposure card is that accrual times the days this counterparty's fails
 * for this fail reason have usually run late (SO_usualDaysLate, live from
 * settlement history; the book's average for the reason under five fails), with
 * the counterparty's own past total at the card's foot. A resolved case shows
 * the same figure as "Penalties avoided (est.)". On a plan, "What it protects"
 * (SO_planForCase) and, once approved, "Awaiting Stock Loan Desk." until the
 * desk's reply (STOCK_LOAN_REPLY) arrives, then the confirmation and the cost
 * of the borrow. The Appian logo (cons!SO_APPIAN_LOGO) sits before "Appian
 * agent". Lag minutes are rounded, and a resolved case's lag is plain ink.
 *
 * WHAT EACH BOX IS (prompts/027, 2026-12-18; mockups/approve_plan_form.html,
 * frame A). The evidence heading reads "What the agent checked · N sources ·
 * <the agent's run time>", and each pane's small label is the question it
 * answers. The seller's pane is the exchange: "We asked" (our DELIVERY_REQUEST,
 * sent when the case opened) above "<seller> replied" (the finding, as before),
 * each opening its message in place, then one muted line saying the Appian
 * agent read the reply. The chat is SHORT_PLUS tall, its context names the fail
 * reason, and in BOTH mode its first question asks whether the counterparty's
 * record backs up the prediction. The score bar has 10 cells of 10 points with
 * the gate mark after the eighth. A page clock (local!clock) re-reads with the
 * case row and goes to SO_caseNextStep as facts.asOf.
 */
a!localVariables(
  local!dataMode: rule!SO_dataMode(),
  /* PROVENANCE FOLLOWS THE DATA MODE (prompts/011): the Snowflake mark goes only on
     values read from Snowflake. Predictions are Snowflake in SNOWFLAKE mode only;
     trade, instrument, counterparty and settlement history in SNOWFLAKE and BOTH.
     From 2026-12-14 (prompts/012) a value read from Databricks carries the
     Databricks mark in the same place, so exactly one mark shows. */
  local!snowPred: local!dataMode = "SNOWFLAKE",
  local!snowTrade: local!dataMode <> "DATABRICKS",
  local!platPred: if(local!snowPred, "Snowflake", "Databricks"),
  local!platTrade: if(local!snowTrade, "Snowflake", "Databricks"),
  local!dr_case_trade_tradeDate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.tradeDate"),
  local!dr_case_trade_expectedSettlementDate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.expectedSettlementDate"),
  local!dr_case_trade_instrumentId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.instrumentId"),
  local!dr_case_trade_direction: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.direction"),
  local!dr_case_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
  local!dr_case_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
  local!dr_case_trade_brokerConfirmationLagHrs: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.brokerConfirmationLagHrs"),
  local!dr_case_trade_desk: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.desk"),
  local!dr_case_trade_quantity: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!dr_case_trade_isMatched: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.isMatched"),
  local!dr_case_trade_matchedAt: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.matchedAt"),
  local!dr_case_trade_counterpartyId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.counterpartyId"),
  local!dr_case_instrument_ticker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
  local!dr_case_instrument_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.name"),
  local!dr_case_instrument_assetClass: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
  local!dr_case_instrument_isin: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.isin"),
  local!dr_case_instrument_csd: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.csd"),
  local!dr_case_counterparty_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
  local!dr_case_counterparty_type: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.type"),
  local!dr_case_counterparty_region: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.region"),
  local!dr_case_counterparty_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.riskTier"),
  local!dr_case_counterparty_historicalFailRate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.historicalFailRate"),
  local!dr_case_counterparty_opsContactName: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.opsContactName"),
  local!dr_case_counterparty_opsContactPhone: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.opsContactPhone"),
  local!dr_case_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.failProbability"),
  local!dr_case_prediction_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.riskTier"),
  local!dr_case_prediction_scoredAt: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.scoredAt"),
  local!dr_rt_history: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.history"),
  local!dr_history_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "history.tradeId"),
  local!dr_history_actualSettlementDate: rule!SO_dataRef(dataMode: local!dataMode, key: "history.actualSettlementDate"),
  local!dr_history_failReason: rule!SO_dataRef(dataMode: local!dataMode, key: "history.failReason"),
  local!dr_history_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "history.trade.notional"),
  local!dr_history_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "history.trade.currency"),
  local!dr_history_trade_instrument_ticker: rule!SO_dataRef(dataMode: local!dataMode, key: "history.trade.instrument.ticker"),
  local!dr_history_counterpartyId: rule!SO_dataRef(dataMode: local!dataMode, key: "history.counterpartyId"),
  local!dr_history_status: rule!SO_dataRef(dataMode: local!dataMode, key: "history.status"),
  local!dr_rt_instrument: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.instrument"),
  local!dr_rt_counterparty: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.counterparty"),
  local!dr_rt_trade: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.trade"),
  /* EVERY QUERY ON THIS SCREEN IS GUARDED ON A NULL IDENTIFIER, and that is
     not defensive padding — THE RECORD-VIEW VALIDATOR EVALUATES THE VIEW WITH
     rv!record NULL. An unguarded a!queryFilter with operator "=" then fails
     with "value must not be null or empty" and the view will not save at all
     (MEASURED — this exact error blocked the first wiring attempt). CLAUDE.md
     records the sibling trap for a!queryRecordByIdentifier; it applies to any
     equality filter fed from the record. */
  local!hasId: not(a!isNullOrEmpty(ri!caseId)),
  local!caseRow: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    /* prompts/026: the page keeps up by itself. Every 30 seconds while an
       approved plan waits for Stock Loan Desk (the case In Remediation with a
       short quantity), and for two minutes after such a case is resolved, so
       a read that lands in the middle of the close is put right. Otherwise
       no timer. refreshInterval is worked out again at every evaluation
       (Appian docs, Local Variables, "Conditionally enabling an interval"),
       and fv!value is this variable's own current value. */
    refreshInterval: if(
      and(
        a!defaultValue(index(index(fv!value, 1, null), 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity', null), 0) > 0,
        or(
          index(index(fv!value, 1, null), 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', "") = "In Remediation",
          and(
            index(index(fv!value, 1, null), 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', "") = "Resolved - Analyst",
            a!defaultValue(index(index(fv!value, 1, null), 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null), now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    value: if(not(local!hasId), {}, a!queryRecordType(
    recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
    fields: {
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn',
      local!dr_case_trade_tradeDate, local!dr_case_trade_expectedSettlementDate, local!dr_case_trade_instrumentId,
      local!dr_case_trade_direction, local!dr_case_trade_notional, local!dr_case_trade_currency,
      local!dr_case_trade_brokerConfirmationLagHrs, local!dr_case_trade_desk, local!dr_case_trade_quantity,
      local!dr_case_trade_isMatched, local!dr_case_trade_matchedAt, local!dr_case_trade_counterpartyId,
      local!dr_case_instrument_ticker, local!dr_case_instrument_name, local!dr_case_instrument_assetClass, local!dr_case_instrument_isin, local!dr_case_instrument_csd,
      local!dr_case_counterparty_name, local!dr_case_counterparty_type, local!dr_case_counterparty_region, local!dr_case_counterparty_riskTier,
      local!dr_case_counterparty_historicalFailRate, local!dr_case_counterparty_opsContactName, local!dr_case_counterparty_opsContactPhone,
      local!dr_case_prediction_failProbability, local!dr_case_prediction_riskTier, local!dr_case_prediction_scoredAt,
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1b2c8724-7a1b-4516-8cec-716baa88fdbd}historyFinding',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{af1587cb-ef3e-40a6-a1fb-be105c97900f}driversFinding', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding', 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'
    },
    filters: a!queryFilter(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', operator: "=", value: ri!caseId),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
  ).data)
  ),
  local!c: index(local!caseRow, 1, null),
  local!found: not(a!isNullOrEmpty(local!c)),

  /* ---- the shared display rules, run ONCE each ---- */
  local!ac: index(local!c, local!dr_case_instrument_assetClass, ""),
  local!prob: index(local!c, local!dr_case_prediction_failProbability, null),
  local!cutoff: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', null),
  local!status: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', ""),
  /* prompts/026: what the events, notes and messages need to decide whether
     to re-read with the case row (its own test, above). */
  local!krShort: a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity', null), 0),
  local!krResolvedOn: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
  /* prompts/027: the page's clock for the next-step strip, re-read on the case
     row's test. SO_caseNextStep reads it as facts.asOf, so "Closing the case."
     turns into "Record the disposition." two minutes after Stock Loan Desk's
     reply without a reload, if the close has not happened by then. */
  local!clock: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    refreshInterval: if(
      and(
        local!krShort > 0,
        or(
          local!status = "In Remediation",
          and(
            local!status = "Resolved - Analyst",
            a!defaultValue(local!krResolvedOn, now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    value: now()
  ),
  local!notional: todecimal_26r9(index(local!c, local!dr_case_trade_notional, 0)),
  local!ccy: index(local!c, local!dr_case_trade_currency, ""),
  local!co: rule!zz_p30cutoffOld(cutoffTs: local!cutoff),
  local!st: rule!SO_statusDisplay(status: local!status),
  local!fr: rule!SO_failReasonDisplay(failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', ""), short: false),
  local!qty: rule!SO_quantityDisplay(quantity: index(local!c, local!dr_case_trade_quantity, null), assetClass: local!ac),
  local!pri: rule!SO_casePriority(failProbability: local!prob, cutoffTs: local!cutoff),
  local!band: rule!SO_priorityBand(priority: local!pri),
  local!ar: rule!SO_autoReleaseDisplay(confidenceScore: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore', null), status: local!status),
  local!pen: rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy, assetClass: local!ac),
  /* ---- what a fail costs (prompts/020) ----
     The days this counterparty's fails for this fail reason have usually run
     late, read live from settlement history (SO_usualDaysLate; the book's
     average for the reason when the counterparty has fewer than five), and the
     daily accrual over those days. The same figure is the Resolution card's
     "Penalties avoided (est.)". */
  local!usual: if(
    not(local!found),
    null,
    rule!SO_usualDaysLate(
      counterpartyId: index(local!c, local!dr_case_trade_counterpartyId, null),
      failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
      dataMode: local!dataMode
    )
  ),
  local!usualDays: index(local!usual, "days", null),
  local!expPen: if(
    a!isNullOrEmpty(local!usualDays),
    null,
    rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy, assetClass: local!ac, days: local!usualDays)
  ),
  local!expPenText: index(local!expPen, "totalDisplay", null),
  local!expPenHasRate: a!defaultValue(index(local!expPen, "hasRate", false), false),
  local!onward: rule!SO_onwardDeliveries(
    instrumentId: index(local!c, local!dr_case_trade_instrumentId, null),
    settlementDate: index(local!c, local!dr_case_trade_expectedSettlementDate, null),
    dataMode: local!dataMode
  ),
  local!lag: todecimal_26r9(index(local!c, local!dr_case_trade_brokerConfirmationLagHrs, 0)),
  local!hrsLeft: todecimal_26r9(a!defaultValue(index(local!co, "hoursRemaining", 0), 0)),
  local!isPast: a!defaultValue(index(local!co, "isPast", false), false),
  local!lagFits: if(or(a!isNullOrEmpty(local!lag), a!isNullOrEmpty(local!hrsLeft)), null, local!lag < local!hrsLeft),
  local!scaleMax: max({ f#0.1, local!hrsLeft, local!lag }),
  /* Minutes are ROUNDED from the whole lag, then split (TODO rider, prompts/020):
     floor((1.15 - 1) * 60) read 1h 08m, because 1.15 is not exact in binary. */
  local!lagMins: tointeger(round(local!lag * 60, 0)),
  local!lagText: if(
    a!isNullOrEmpty(index(local!c, local!dr_case_trade_brokerConfirmationLagHrs, null)),
    "—",
    floor(local!lagMins / 60) & "h " & text(mod(local!lagMins, 60), "00") & "m"
  ),
  local!tierColor: a!match(
    value: index(local!c, local!dr_case_prediction_riskTier, ""),
    equals: "Critical", then: "#B3261E",
    equals: "High", then: "#96590A",
    default: "#4A5462"
  ),
  /* SETTLES FROM THE CUTOFF, never the trade's stored expectedSettlementDate —
     the cutoff IS the settlement-date cutoff, so the two cannot contradict.
     Rebuilt from the LOCAL rendering because text() renders local while
     date-part functions return UTC (§4). */
  /* TRADE DATE IS DERIVED, for the same reason Settles is. The stored
     tradeDate is Snowflake baseline and never moves, so against a re-dated
     cutoff it rendered "Mon 30 Dec" beside "Settles Wed 9 Sep" — the identical
     contradiction the Settles ruling fixed. The settlement canon is T+1, and
     this screen asserts T+1 on the Settles line, so trade date IS settles
     minus one and the two cannot disagree. Appian-computed, unmarked. */
  local!settles: if(
    a!isNullOrEmpty(local!cutoff),
    null,
    date(tointeger(text(local!cutoff, "yyyy")), tointeger(text(local!cutoff, "mm")), tointeger(text(local!cutoff, "dd")))
  ),
  local!tradeDate: if(a!isNullOrEmpty(local!settles), null, local!settles - 1),

  /* ---- the agent's assessment: the newest comment THE AGENT wrote ----
     A case's comments hold two kinds of row. The triage lanes write the
     agent's assessment with NO author. Record Disposition, Add Comment and
     Escalate write a person's note with the author set (pp!initiator). Until
     2026-11-13 this took the newest comment whoever wrote it, so a disposition
     note replaced the agent's reasoning under "SO Triage Agent". The agent card
     reads only rows with no author. People's notes are local!notes, below,
     and render in Activity. */
  local!assessment: if(not(local!hasId), null, index(
    a!queryRecordType(
      recordType: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment',
      fields: { 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author' },
      filters: a!queryLogicalExpression(operator: "AND", filters: {
        a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{387260a3-561d-4cd3-9df7-d65a5cc775b6}caseId', operator: "=", value: ri!caseId),
        a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', operator: "is null")
      }),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', ascending: false))
    ).data, 1, null
  )),
  local!assessmentText: if(a!isNullOrEmpty(local!assessment), null, index(local!assessment, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', null)),
  local!assessmentAt: if(a!isNullOrEmpty(local!assessment), null, index(local!assessment, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', null)),
  local!regionDisplay: rule!SO_regionDisplay(region: index(local!c, local!dr_case_counterparty_region, "")),

  /* ---- THE ACTIONS ARE NOT ON THIS SCREEN AT ALL, and that is the point.
     Record Disposition, Assign, Escalate and Add Comment are RELATED-ACTION
     SHORTCUTS on the record header, beside the Summary tab — the standard
     Appian position — configured on the view (`relatedActionShortcuts`), not
     built here. The Related Actions tab is hidden, because the header now
     carries the same four and a second copy one tab away is just a second
     place to look. This card is pure identity again: ticker, name and side,
     ids, pills.

     THE VISIBILITY EXPRESSIONS ON THE RECORD TYPE ARE NOW THE ONLY GATE, and
     that is a real trade for a real gain. The in-card bar had duplicated the
     status logic here so a silently-failing visibility expression could not
     empty the toolbar unnoticed; with the bar gone that second, observable
     gate is gone too. Nothing in a session can see the header's action set —
     it is rendered outside this interface — so the status→action mapping is
     now a BROWSER check and nothing else. The sets, for that check:
       New / In triage / Awaiting review -> Assign, Record disposition, Escalate, Add comment
       In remediation                    -> Record disposition, Escalate, Add comment
       Escalated                         -> Record disposition, Add comment
       Resolved (either)                 -> Add comment only
     Two conveniences bought it: the actions sit where an Appian user already
     looks for them, and they follow the record rather than this one view. */
  local!lane: a!defaultValue(index(local!ar, "lane", "UNSCORED"), "UNSCORED"),
  local!scored: and(not(a!isNullOrEmpty(local!assessmentText)), local!lane <> "UNSCORED"),
  local!laneColor: a!defaultValue(index(local!ar, "pillColor", "#6E7885"), "#6E7885"),
  local!arScore: tointeger(a!defaultValue(index(local!ar, "score", 0), 0)),
  local!arGate: tointeger(a!defaultValue(index(local!ar, "gate", 80), 80)),
  /* prompts/027: 10 cells of 10 points, filled to the score divided by 10 and
     rounded down; the gate mark is drawn AFTER the cell the gate ends (the
     eighth at 80), so the bar is 11 glyphs and fits a 1,260 px window. */
  local!arCells: 10,
  local!arFill: tointeger(max({ 0, min({ local!arCells, floor(local!arScore / 10) }) })),
  local!arGateAfter: tointeger(max({ 0, min({ local!arCells, floor(local!arGate / 10) }) })),

  /* ---- recent settlement fails for THIS counterparty ----
     NO TIME WINDOW IS CLAIMED. SETTLEMENT_HISTORY spans 2023-01 to 2025-07
     against a 2026 system date, so the mockup's "last 30 days" would render
     empty for every counterparty. The card shows the N MOST RECENT with their
     real dates and says only "Recent settlement fails" (TODO, 2026-09-02). */
  local!cptyId: if(local!found, index(local!c, local!dr_case_trade_counterpartyId, null), null),
  local!recentFails: if(a!isNullOrEmpty(local!cptyId), {}, a!queryRecordType(
    recordType: local!dr_rt_history,
    fields: { local!dr_history_tradeId, local!dr_history_actualSettlementDate, local!dr_history_failReason, local!dr_history_trade_notional, local!dr_history_trade_currency, local!dr_history_trade_instrument_ticker },
    filters: a!queryLogicalExpression(operator: "AND", filters: {
      a!queryFilter(field: local!dr_history_counterpartyId, operator: "=", value: local!cptyId),
      a!queryFilter(field: local!dr_history_status, operator: "=", value: "FAILED")
    }),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5, sort: a!sortInfo(field: local!dr_history_actualSettlementDate, ascending: false))
  ).data),

  /* ---- activity: record events, newest first ---- */
  local!events: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    /* prompts/026: re-read with the case row while a plan waits for Stock
       Loan Desk, and at once when the case's status changes. */
    refreshInterval: if(
      and(
        local!krShort > 0,
        or(
          local!status = "In Remediation",
          and(
            local!status = "Resolved - Analyst",
            a!defaultValue(local!krResolvedOn, now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    refreshOnVarChange: local!status,
    value: if(not(local!hasId), {}, a!queryRecordType(
    recordType: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
    fields: { 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName' },
    filters: a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "=", value: ri!caseId),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false))
  ).data)
  ),

  /* ---- activity: the notes people wrote on this case ----
     SO Case Comment rows WITH an author: a disposition note, an added comment,
     an escalation reason. The agent's assessments have no author and stay out;
     they are the agent card. Newest first, 25 at most, like the events. */
  local!notes: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    /* prompts/026: re-read with the case row while a plan waits for Stock
       Loan Desk, and at once when the case's status changes. */
    refreshInterval: if(
      and(
        local!krShort > 0,
        or(
          local!status = "In Remediation",
          and(
            local!status = "Resolved - Analyst",
            a!defaultValue(local!krResolvedOn, now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    refreshOnVarChange: local!status,
    value: if(not(local!hasId), {}, a!queryRecordType(
    recordType: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment',
    fields: { 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author' },
    filters: a!queryLogicalExpression(operator: "AND", filters: {
      a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{387260a3-561d-4cd3-9df7-d65a5cc775b6}caseId', operator: "=", value: ri!caseId),
      a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', operator: "not null")
    }),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: a!sortInfo(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', ascending: false))
  ).data)
  ),

  /* ---- activity: the case's messages (prompts/017) ----
     SO Case Message rows: the delivery request and the seller's reply written
     at intake, and the two an approval sends. Newest first; two written in
     the same second keep the order they were written in (the higher id is
     newer). */
  local!messages: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    /* prompts/026: re-read with the case row while a plan waits for Stock
       Loan Desk, and at once when the case's status changes. */
    refreshInterval: if(
      and(
        local!krShort > 0,
        or(
          local!status = "In Remediation",
          and(
            local!status = "Resolved - Analyst",
            a!defaultValue(local!krResolvedOn, now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    refreshOnVarChange: local!status,
    value: if(not(local!hasId), {}, a!queryRecordType(
      recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
      fields: { 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{0e49b6d4-9544-4570-bd0b-d6dafdf1bba9}direction', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{a54ffed1-ddaf-4902-9acd-b6a48bffddcc}toName', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{8ea08e97-92f7-4e41-9eb4-a6506cee4cc9}sentBy' },
      filters: a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "=", value: ri!caseId),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: {
        a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', ascending: false),
        a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', ascending: false)
      })
    ).data)
  ),

  /* ---- activity: the Comment Added entry is not shown (ruled 2026-11-13) ----
     Add Comment writes a note and an event. The note is the entry; the event
     beside it says only that a comment was added. The event is still written
     and still stored: this is a choice of what the panel lists. */
  local!shownEvents: if(
    a!isNullOrEmpty(local!events),
    {},
    index(
      local!events,
      where(a!forEach(
        items: local!events,
        expression: tostring(index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName', "")) <> "Comment Added"
      )),
      {}
    )
  ),

  /* ---- activity: ONE LIST, events and notes together, newest first ----
     Every entry is a map with the same five keys, so the panel renders one
     loop and a note is built exactly the way an event is. `tie` settles two
     entries stamped in the same instant: the event sits above the note it
     was written with. */
  local!activity: todatasubset(
    a!flatten({
      a!forEach(items: local!shownEvents, expression: a!map(
        title: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.relationships.{b87d38c6-5839-454c-aafa-32fb0b88c887}eventType.fields.{fd5aa5de-b897-46db-97ba-1cb2e37370a3}eventName', "Event"),
        at: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', null),
        user: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{c4acbfe1-23ab-4f68-9874-464b794d360b}user', null),
        detail: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment', ""),
        tie: 0, seq: 0, msgId: 0, kind: "", direction: "", body: ""
      )),
      a!forEach(items: local!notes, expression: a!map(
        title: "Note",
        at: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', null),
        user: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', null),
        detail: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', ""),
        tie: 1, seq: 0, msgId: 0, kind: "", direction: "", body: ""
      )),
      /* A message: "Message sent" to its recipient, or "Message received"
         from its sender. tie 2 puts the Plan Approved event above the two
         messages it sent when they share a second; seq keeps two messages of
         one second newest first. */
      a!forEach(items: local!messages, expression: a!localVariables(
        local!dir: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{0e49b6d4-9544-4570-bd0b-d6dafdf1bba9}direction', "")),
        a!map(
          title: if(local!dir = "RECEIVED", "Message received", "Message sent"),
          at: index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
          user: index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{8ea08e97-92f7-4e41-9eb4-a6506cee4cc9}sentBy', null),
          detail: if(
            local!dir = "RECEIVED",
            "From " & index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName', "") & ": ",
            "To " & index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{a54ffed1-ddaf-4902-9acd-b6a48bffddcc}toName', "") & ": "
          ) & index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""),
          tie: 2,
          seq: tointeger(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', 0)),
          msgId: tointeger(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id', 0)),
          kind: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', "")),
          direction: local!dir,
          body: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""))
        )
      ))
    }),
    a!pagingInfo(startIndex: 1, batchSize: 50, sort: { a!sortInfo(field: "at", ascending: false), a!sortInfo(field: "tie", ascending: true), a!sortInfo(field: "seq", ascending: false) })
  ).data,

  /* ---- the resolved case (prompts/007) ----
     Everything below is read from the record: the stored status, the stored
     resolvedOn, the stored cutoff, the case's own events and notes. Nothing is
     computed from the clock, so a resolved case reads the same tomorrow. */
  local!isResolved: a!defaultValue(index(local!st, "isResolved", false), false),
  local!isStraightThrough: local!status = "Resolved - Straight Through",
  local!resolvedOn: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
  local!disposition: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition', null),
  local!storedRemediation: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation', null),
  local!cutoffStamp: if(a!isNullOrEmpty(local!cutoff), "", "cutoff " & text(local!cutoff, "d mmm hh:mm")),

  /* Against cutoff: resolvedOn and the cutoff, nothing else. Whole seconds
     first, then whole minutes rounded down, which is how the countdown counts. */
  local!hasResTiming: and(not(a!isNullOrEmpty(local!resolvedOn)), not(a!isNullOrEmpty(local!cutoff))),
  local!resSecs: if(local!hasResTiming, tointeger(round(86400 * todecimal_26r9(local!cutoff - local!resolvedOn), 0)), 0),
  local!resAbsMin: tointeger(floor(abs(local!resSecs) /_26r9 60)),
  local!resH: tointeger(floor(local!resAbsMin /_26r9 60)),
  local!resM: local!resAbsMin - (local!resH * 60),
  local!resTimingText: "Resolved " & local!resH & "h " & text(local!resM, "00") & "m "
    & if(local!resSecs >= 0, "before cutoff", "after cutoff"),

  /* Who resolved it: the newest Disposition Recorded entry that names a
     person. local!activity is newest first, so the first match is the one. */
  local!dispIdx: if(
    a!isNullOrEmpty(local!activity),
    {},
    where(a!forEach(
      items: local!activity,
      expression: and(
        tostring(index(fv!item, "title", "")) = "Disposition Recorded",
        not(a!isNullOrEmpty(index(fv!item, "user", null)))
      )
    ))
  ),
  local!dispEntry: if(a!isNullOrEmpty(local!dispIdx), null, index(local!activity, index(local!dispIdx, 1, null), null)),
  local!dispUser: index(local!dispEntry, "user", null),
  local!dispAt: index(local!dispEntry, "at", null),
  local!resolverName: if(
    a!isNullOrEmpty(local!dispUser),
    "",
    user(local!dispUser, "firstName") & " " & user(local!dispUser, "lastName")
  ),

  /* THE NOTE WRITTEN WITH THE DISPOSITION. SO Case Comment has no field that
     says which action wrote a row. SO_recordDispositionCase writes the note
     and then, in the same run, the Disposition Recorded event: both stamped
     now(), both as the person who submitted. So the note is the comment by
     that person stamped at, or up to ten seconds before, that event. A comment
     from Add Comment sits beside a Comment Added event of its own instead, and
     an escalation reason beside an Escalated event. local!notes is newest
     first, so the first match is the one nearest the event. */
  local!dispNoteIdx: if(
    or(a!isNullOrEmpty(local!dispAt), a!isNullOrEmpty(local!notes)),
    {},
    where(a!forEach(
      items: local!notes,
      expression: a!localVariables(
        local!nAt: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', null),
        local!gap: if(
          a!isNullOrEmpty(local!nAt),
          -1,
          tointeger(round(86400 * todecimal_26r9(local!dispAt - local!nAt), 0))
        ),
        and(
          tostring(index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', "")) = tostring(local!dispUser),
          local!gap >= 0,
          local!gap <= 10
        )
      )
    ))
  ),
  local!dispNote: if(a!isNullOrEmpty(local!dispNoteIdx), null, index(local!notes, index(local!dispNoteIdx, 1, null), null)),
  local!dispNoteText: if(
    a!isNullOrEmpty(local!dispNote),
    "",
    a!defaultValue(index(local!dispNote, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', ""), "")
  ),

  /* THE VERDICT ON THE AGENT'S PROPOSAL. Straight-through is read from the
     stored status. For a case a person resolved, the disposition is compared
     with the straight-through code SO_remediationForCase returns for the case.
     No verdict when the rule has no code for the case, when the text the rule
     returns is not the text the case stores (the rule has moved on since the
     case was triaged, so its code says nothing about this proposal), or when
     the case has no score. */
  local!hasScore: a!defaultValue(index(local!ar, "hasScore", false), false),
  local!remForCase: if(
    and(local!hasId, or(local!status = "Resolved - Analyst", local!status = "Pending Analyst", local!status = "In Remediation")),
    rule!SO_remediationForCase(caseId: ri!caseId, dataMode: local!dataMode),
    null
  ),
  local!stCode: index(local!remForCase, "stDisposition", null),
  local!resVerdict: if(
    not(local!hasScore),
    "",
    if(
      local!isStraightThrough,
      "Released by the agent without analyst review.",
      if(
        or(
          local!status <> "Resolved - Analyst",
          a!isNullOrEmpty(local!stCode),
          a!defaultValue(index(local!remForCase, "remediation", ""), "") <> a!defaultValue(local!storedRemediation, "")
        ),
        "",
        if(
          local!stCode = a!defaultValue(local!disposition, ""),
          "Accepted as proposed.",
          "Different outcome chosen."
        )
      )
    )
  ),

  /* ---- who pays the penalty (ruled 2026-11-13) ----
     SO_failSide answers "ours" or "theirs" from the fail reason and the
     trade's direction. The figure is a warning only when the fail is ours. */
  local!failSide: rule!SO_failSide(
    failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
    direction: index(local!c, local!dr_case_trade_direction, null)
  ),
  local!penOurs: a!defaultValue(local!failSide, "") = "ours",


  /* ---- the agent card (prompts/014) ----
     Everything here is read from the record: the stored status, score and
     remediation, the decisionReason, the two findings and the mode triage ran
     in. Nothing on the card is re-derived from the clock or the current mode. */
  local!showAssessment: false,
  /* ---- the plan and the seller's reply (prompts/017) ----
     SO_planForCase is the one home of the plan's words; it is asked only on a
     case that stores a short quantity. The approval is read from the case's
     own Plan Approved event, newest first. */
  local!showNote: false,
  local!showReply: false,
  local!showRequest: false,
  local!openMsgs: tointeger({}),
  local!shortQty: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity', null),
  local!plan: if(
    and(local!found, a!defaultValue(local!shortQty, 0) > 0),
    rule!SO_planForCase(caseId: ri!caseId, dataMode: local!dataMode, usual: local!usual),
    null
  ),
  local!hasPlan: not(a!isNullOrEmpty(local!plan)),
  local!planIdx: if(
    a!isNullOrEmpty(local!activity),
    {},
    where(a!forEach(
      items: local!activity,
      expression: tostring(index(fv!item, "title", "")) = "Plan Approved"
    ))
  ),
  local!planEntry: if(a!isNullOrEmpty(local!planIdx), null, index(local!activity, index(local!planIdx, 1, null), null)),
  local!approved: not(a!isNullOrEmpty(local!planEntry)),
  local!approverUser: index(local!planEntry, "user", null),
  local!approverName: if(
    a!isNullOrEmpty(local!approverUser),
    "",
    user(local!approverUser, "firstName") & " " & user(local!approverUser, "lastName")
  ),
  local!approvedAt: index(local!planEntry, "at", null),
  /* The note: once approved, the one that was sent; before, the draft. */
  local!msgOfKind: a!forEach(
    items: { "STOCK_LOAN_NOTE", "SELLER_REPLY", "STOCK_LOAN_REPLY", "DELIVERY_REQUEST" },
    expression: a!localVariables(
      /* the kind is held before the inner loop: there fv!item is the message */
      local!wantKind: fv!item,
      local!kindIdx: if(
        a!isNullOrEmpty(local!messages),
        {},
        where(a!forEach(items: local!messages, expression: tostring(index(fv!item, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', "")) = local!wantKind))
      ),
      if(a!isNullOrEmpty(local!kindIdx), null, index(local!messages, index(local!kindIdx, 1, null), null))
    )
  ),
  local!sentNote: index(local!msgOfKind, 1, null),
  local!reply: index(local!msgOfKind, 2, null),
  /* Stock Loan Desk's reply (prompts/020): SO_approvePlanCase writes it about a
     minute after the approval. Until it is there the plan reads "Awaiting
     Stock Loan Desk."; it is also an Activity entry, received, as the
     seller's is. */
  local!slReply: index(local!msgOfKind, 3, null),
  local!slConfirmed: not(a!isNullOrEmpty(local!slReply)),
  local!slAt: if(local!slConfirmed, index(local!slReply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null), null),
  /* prompts/027: our delivery request to the seller, which SO_intakeRun sends
     when the case opens: the first box of the seller's pane. */
  local!request: index(local!msgOfKind, 4, null),
  local!requestOn: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
  /* ---- the next-step strip (prompts/026) ----
     SO_caseNextStep words the strip from the values this page has read: the
     page re-reads them while a plan waits for Stock Loan Desk, and a rule that
     queried for itself would keep its page-load answer (appian-supplemental,
     sail/rule-query-stale-in-page). Given facts, the rule runs no query. */
  local!next: if(
    not(local!found),
    null,
    rule!zz_p30nextOld(
      caseId: ri!caseId,
      facts: a!map(
        status: local!status,
        failProbability: local!prob,
        scored: local!hasScore,
        disposition: local!disposition,
        resolvedOn: local!resolvedOn,
        hasPlan: local!hasPlan,
        deliverable: index(local!plan, "deliverable", null),
        shortQuantity: local!shortQty,
        approvedAt: local!approvedAt,
        approverName: local!approverName,
        replyAt: local!slAt,
        dispositionAt: local!dispAt,
        dispositionBy: local!resolverName,
        penaltyText: local!expPenText,
        prefilled: and(not(a!isNullOrEmpty(local!stCode)), not(a!isNullOrEmpty(local!storedRemediation))),
        asOf: local!clock
      )
    )
  ),
  /* prompts/026 Part 4: once a person has acted on the hold (approved the
     plan, or closed the case), the lane reads as history. */
  local!heldDone: or(local!approved, local!status = "Resolved - Analyst"),
  local!noteTo: if(
    and(local!approved, not(a!isNullOrEmpty(local!sentNote))),
    index(local!sentNote, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{a54ffed1-ddaf-4902-9acd-b6a48bffddcc}toName', ""),
    index(index(local!plan, "note", null), "toName", "")
  ),
  local!noteSubject: if(
    and(local!approved, not(a!isNullOrEmpty(local!sentNote))),
    index(local!sentNote, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""),
    index(index(local!plan, "note", null), "subject", "")
  ),
  local!noteBody: if(
    and(local!approved, not(a!isNullOrEmpty(local!sentNote))),
    index(local!sentNote, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""),
    index(index(local!plan, "note", null), "body", "")
  ),
  local!tradeIdVal: a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID', ""), ""),
  local!triMode: upper(trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode', ""), ""))),
  local!hasEvidence: contains({ "SNOWFLAKE", "DATABRICKS", "BOTH" }, local!triMode),
  local!decisionReason: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason', ""), "")),
  /* The label follows the stored status: a released case says why it was
     released, an escalated one why it was escalated, every other case why it
     was held, including one a person has since resolved. */
  local!whyLabel: a!match(
    value: local!status,
    equals: "Resolved - Straight Through", then: "Why released",
    equals: "Escalated", then: "Why escalated",
    default: "Why held"
  ),
  /* "Why this fix": no line when the remediation rule no longer returns the
     text the case stores (SO_fixReason checks it). */
  local!fixReason: if(
    not(local!found),
    null,
    rule!SO_fixReason(
      failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
      direction: index(local!c, local!dr_case_trade_direction, null),
      onwardDeliveries: local!onward,
      proposedRemediation: local!storedRemediation
    )
  ),
  /* WHICH PANE HOLDS WHICH FINDING, from the stored mode: in BOTH the history
     finding is Snowflake's and the drivers finding Databricks'; otherwise the
     one platform triage ran on holds both. The record links follow the same
     mode through SO_dataRef, which splits BOTH the same way. */
  local!hPlat: if(local!triMode = "DATABRICKS", "DATABRICKS", "SNOWFLAKE"),
  local!dPlat: if(local!triMode = "SNOWFLAKE", "SNOWFLAKE", "DATABRICKS"),
  local!hLineage: if(local!hPlat = "DATABRICKS", "asked of Genie", "asked of the Cortex agent"),
  local!dLineage: a!match(
    value: local!triMode,
    equals: "SNOWFLAKE", then: "asked of the Cortex agent",
    equals: "DATABRICKS", then: "read live",
    default: "asked of Genie"
  ),
  local!hTable: if(local!hPlat = "DATABRICKS", "settlement_history", "SETTLEMENT_HISTORY"),
  local!dTable: if(local!dPlat = "DATABRICKS", "trade_predictions", "TRADE_PREDICTIONS"),
  local!hRt: if(local!hasEvidence, rule!SO_dataRef(dataMode: local!triMode, key: "rt.counterparty"), null),
  local!dRt: if(local!hasEvidence, rule!SO_dataRef(dataMode: local!triMode, key: "rt.prediction"), null),
  local!h_raw: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1b2c8724-7a1b-4516-8cec-716baa88fdbd}historyFinding', ""), "")),
  local!h_none: or(
    a!isNullOrEmpty(local!h_raw),
    lower(trim(stripwith(local!h_raw, "."))) = "unavailable"
  ),
  local!h_cut: find(". ", local!h_raw),
  local!h_head: if(
    local!h_cut > 0,
    left(local!h_raw, local!h_cut - 1),
    if(right(local!h_raw, 1) = ".", left(local!h_raw, len(local!h_raw) - 1), local!h_raw)
  ),
  local!h_detail: if(local!h_cut > 0, trim(mid(local!h_raw, local!h_cut + 2, len(local!h_raw))), ""),
  local!h_top: find(" is the top driver", local!h_head),
  local!h_first: index(split(local!h_head, " "), 1, ""),
  local!h_isNum: and(
    len(local!h_first) > 0,
    len(stripwith(local!h_first, "0123456789,.%")) = 0
  ),
  local!h_fig: if(
    local!h_top > 0,
    left(local!h_head, local!h_top - 1),
    if(local!h_isNum, local!h_first, "")
  ),
  local!h_rest: if(
    local!h_fig = "",
    local!h_head,
    right(local!h_head, len(local!h_head) - len(local!h_fig))
  ),
  local!d_raw: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{af1587cb-ef3e-40a6-a1fb-be105c97900f}driversFinding', ""), "")),
  local!d_none: or(
    a!isNullOrEmpty(local!d_raw),
    lower(trim(stripwith(local!d_raw, "."))) = "unavailable"
  ),
  local!d_cut: find(". ", local!d_raw),
  local!d_head: if(
    local!d_cut > 0,
    left(local!d_raw, local!d_cut - 1),
    if(right(local!d_raw, 1) = ".", left(local!d_raw, len(local!d_raw) - 1), local!d_raw)
  ),
  local!d_detail: if(local!d_cut > 0, trim(mid(local!d_raw, local!d_cut + 2, len(local!d_raw))), ""),
  local!d_top: find(" is the top driver", local!d_head),
  local!d_first: index(split(local!d_head, " "), 1, ""),
  local!d_isNum: and(
    len(local!d_first) > 0,
    len(stripwith(local!d_first, "0123456789,.%")) = 0
  ),
  local!d_fig: if(
    local!d_top > 0,
    left(local!d_head, local!d_top - 1),
    if(local!d_isNum, local!d_first, "")
  ),
  local!d_rest: if(
    local!d_fig = "",
    local!d_head,
    right(local!d_head, len(local!d_head) - len(local!d_fig))
  ),
  local!s_raw: trim(a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding', ""), "")),
  local!hasSeller: local!s_raw <> "",
  local!s_cut: find(". ", local!s_raw),
  local!s_head: if(
    local!s_cut > 0,
    left(local!s_raw, local!s_cut - 1),
    if(right(local!s_raw, 1) = ".", left(local!s_raw, len(local!s_raw) - 1), local!s_raw)
  ),
  local!s_detail: if(local!s_cut > 0, trim(mid(local!s_raw, local!s_cut + 2, len(local!s_raw))), ""),
  local!s_first: index(split(local!s_head, " "), 1, ""),
  local!s_isNum: and(
    len(local!s_first) > 0,
    len(stripwith(local!s_first, "0123456789,.%")) = 0
  ),
  local!s_fig: if(local!s_isNum, local!s_first, ""),
  local!s_rest: if(
    local!s_fig = "",
    local!s_head,
    right(local!s_head, len(local!s_head) - len(local!s_fig))
  ),
  local!replyFrom: a!defaultValue(index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{435119be-9af6-4966-908a-9472258fd8ce}fromName', ""), ""),
  local!replyOn: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),

  /* ---- the past cases (prompts/022) ----
     This desk's closed cases with this counterparty, for this fail reason, on
     this side, read live from SO Past Case by SO_pastCases, which holds the
     finding's words. Asked only on a case triage has run on: a standing case
     stores no triage mode and shows no pane. The headline is the finding's
     first sentence WITH its full stop, so it reads as the finding does; its
     "9 of 14" is the large figure. */
  local!past: if(
    local!hasEvidence,
    rule!SO_pastCases(
      counterpartyId: local!cptyId,
      failReason: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', null),
      direction: index(local!c, local!dr_case_trade_direction, null)
    ),
    null
  ),
  local!p_raw: trim(a!defaultValue(index(local!past, "finding", ""), "")),
  local!hasPast: and(local!hasEvidence, local!p_raw <> ""),
  local!pastCount: a!defaultValue(index(local!past, "count", 0), 0),
  local!pastRows: if(local!hasPast, index(local!past, "rows", {}), {}),
  local!p_cut: find(". ", local!p_raw),
  local!p_head: if(local!p_cut > 0, left(local!p_raw, local!p_cut), local!p_raw),
  local!p_detail: if(local!p_cut > 0, trim(mid(local!p_raw, local!p_cut + 2, len(local!p_raw))), ""),
  local!p_words: split(local!p_head, " "),
  local!p_fig: if(
    index(local!p_words, 2, "") = "of",
    index(local!p_words, 1, "") & " of " & index(local!p_words, 3, ""),
    ""
  ),
  local!p_rest: if(
    local!p_fig = "",
    local!p_head,
    right(local!p_head, len(local!p_head) - len(local!p_fig))
  ),
  local!p_cpty: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), ""),
  local!p_reason: index(local!fr, "label", ""),
  local!p_side: if(index(local!c, local!dr_case_trade_direction, "") = "SELL", "sale", "purchase"),
  local!showPast: false,
  /* Four panes do not share a row: in BOTH with a seller's reply, the two
     Appian panes take a first row of their own. */
  local!twoRows: and(local!triMode = "BOTH", local!hasSeller, local!hasPast),
  /* prompts/027: the panes the evidence block shows, for its heading. */
  local!evidenceCount: if(local!hasSeller, 1, 0) + if(local!hasPast, 1, 0) + if(local!triMode = "BOTH", 2, 1),

  /* ---- the agent card, part 4: the follow-up chat (prompts/015) ----
     The chat agent follows SO_triageAgentMode: the platform whose triage agent
     runs now, so the chat and the next triage ask the same platforms. The
     outputs and the time they arrived are page variables: a reload clears
     them, and they never touch the evidence stored at triage. */
  local!chatMode: upper(trim(a!defaultValue(rule!SO_triageAgentMode(), "SNOWFLAKE"))),
  local!chatPlatforms: a!match(
    value: local!chatMode,
    equals: "BOTH", then: { "SNOWFLAKE", "DATABRICKS" },
    equals: "DATABRICKS", then: { "DATABRICKS" },
    default: { "SNOWFLAKE" }
  ),
  local!chatSf: null,
  local!chatDb: null,
  local!chatAt: null,
  local!chatCpty: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), ""),
  /* The context is the line the Ask card composed, ending with the
     prediction's risk tier and fail probability. */
  local!chatContext: "For context, the case in front of me is trade "
    & a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID', ""), "")
    & " (" & a!defaultValue(index(local!c, local!dr_case_instrument_ticker, ""), "") & "), asset class "
    & rule!SO_assetClassDisplay(assetClass: local!ac)
    & ", notional " & rule!SO_fmtMoney(amount: local!notional, currency: local!ccy, compact: true)
    & ", counterparty " & if(local!chatCpty = "", "unknown", local!chatCpty)
    & ", desk " & a!defaultValue(index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', ""), "")
    & ", fail reason " & lower(index(local!fr, "label", ""))
    & ", risk tier " & a!defaultValue(index(local!c, local!dr_case_prediction_riskTier, ""), "unknown")
    & ", fail probability " & if(a!isNullOrEmpty(local!prob), "unknown", tointeger(round(100 * local!prob, 0)) & "%") & ".",
  /* The welcome: the scripted question, then the Ask card's first two
     questions as it composed them. */
  local!chatWelcome: "Ask your own question, or try one of these:"
    /* prompts/027: in BOTH mode the first question asks for the two platforms
       side by side, the prediction (Databricks) against the record
       (Snowflake). The other two modes keep their lists. */
    & if(
      local!chatMode = "BOTH",
      char(10) & "Does " & if(
        local!chatCpty = "",
        "this counterparty's",
        local!chatCpty & if(right(local!chatCpty, 1) = "s", "'", "'s")
      ) & " record back up this prediction?",
      ""
    )
    & if(
      local!hasSeller,
      char(10) & "How late has " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & " delivered when it was short of shares?",
      ""
    )
    & char(10) & "How unusual is this trade?"
    & char(10) & "How does " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & "'s settlement fail rate compare with the rest of the book?"
    & if(
      local!hasSeller,
      "",
      char(10) & "What are the most common fail reasons for " & rule!SO_assetClassDisplay(assetClass: local!ac) & " trades?"
    ),

  a!formLayout(
    backgroundColor: "#F3F5F8",
    contentsWidth: "FULL",
    focusOnFirstInput: false,
    contents: {
      /* ================= NOT FOUND / NO ACCESS =================
         A record view is evaluated with a null identifier by the view
         validator, and RLS can legitimately hide a case from this analyst.
         Both land here rather than on an error. */
      a!cardLayout(
        showWhen: not(local!found),
        padding: "MORE",
        shape: "SEMI_ROUNDED",
        contents: a!richTextDisplayField(
          labelPosition: "COLLAPSED",
          value: {
            a!richTextItem(text: "This case is not available to you.", style: "STRONG", size: "STANDARD", color: "#454F5C"),
            char(10),
            a!richTextItem(
              text: "It may have been closed, or it may sit on a desk outside your book. Settlement cases are scoped by desk.",
              size: "SMALL", color: "#6E7885"
            )
          }
        )
      ),

      /* ============ 1 · HEADER ROW — identity AND risk, ONE card ============
         The identity card and the risk banner were two stacked cards, which
         left a full-width strip carrying four short strings and then a second
         strip carrying five. Merged: identity in a fixed MEDIUM column on the
         left, the five risk cells filling everything to its right. ONE flat
         six-column layout rather than a column containing a nested layout —
         nesting would let the inner group size itself independently of the
         identity block and reintroduce the gap this removes.

         NO TRADE ID AND NO CASE ID HERE. The record header title now composes
         both from metadata ("TRD001089 — CHFJPY 1M FWD · Case SO-39"), and a
         record screen that prints its own identifiers twice is answering a
         question nobody asked twice.

         THE INSTRUMENT RECORD LINK MOVED WITH THE TICKER. The ticker line is
         gone from this card because the title owns it, so the link to
         SO Instrument now sits on the instrument NAME — same destination, and
         the requirement is that the link exists, not which word carries it.

         DECORATIVE BAR: kept from the risk banner, at START, in the cutoff
         band colour. It now reads as the urgency of the whole header rather
         than of one of two cards, which is what it always meant.

         THE TWO MEDIUM EXCEPTIONS still live here and nowhere else: the
         probability value in its tier colour, and the live countdown in its
         band colour. The identity title is STANDARD semibold — the ticker was
         the other MEDIUM exception and it is no longer on this screen. */
      a!cardLayout(
        showWhen: local!found,
        padding: "LESS",
        shape: "SEMI_ROUNDED",
        showBorder: true,
        marginBelow: "STANDARD",
        decorativeBarPosition: "START",
        /* On a resolved case the bar is the status colour: the cutoff band
           is the urgency of open work, and there is none left. */
        decorativeBarColor: if(local!isResolved, index(local!st, "color", "#17715B"), index(local!co, "color", "#3E7396")),
        contents: a!columnsLayout(
          alignVertical: "TOP",
          columns: {
            /* ---- identity ---- */
            a!columnLayout(width: "MEDIUM", contents: {
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(
                    text: if(index(local!c, local!dr_case_trade_direction, "") = "BUY", "B", "S"),
                    color: if(index(local!c, local!dr_case_trade_direction, "") = "BUY", "#17715B", "#4A5462"),
                    style: "STRONG", size: "SMALL"
                  ),
                  a!richTextItem(
                    text: "  " & index(local!c, local!dr_case_instrument_name, ""),
                    link: if(
                      a!isNullOrEmpty(index(local!c, local!dr_case_trade_instrumentId, null)),
                      null,
                      a!recordLink(recordType: local!dr_rt_instrument, identifier: index(local!c, local!dr_case_trade_instrumentId, null))
                    ),
                    linkStyle: "STANDALONE",
                    color: "#1B2330", style: "STRONG", size: "STANDARD"
                  ),
                  /* An FX forward has no unit count, so the quantity clause
                     disappears entirely rather than printing "0 shares"
                     (CLAUDE.md quantity canon). */
                  a!richTextItem(
                    text: if(
                        index(local!qty, "hasQuantity", false),
                        "  ·  " & index(local!c, local!dr_case_trade_direction, "") & " " & index(local!qty, "display", ""),
                        "  ·  " & index(local!c, local!dr_case_trade_direction, "")
                      )
                      & "  ·  " & rule!SO_fmtMoney(amount: local!notional, currency: local!ccy, compact: true),
                    color: "#1B2330", style: "STRONG", size: "STANDARD"
                  )
                }
              ),
              a!tagField(
                labelPosition: "COLLAPSED",
                tags: {
                  /* No priority on a resolved case: there is nothing left to rank. */
                  a!tagItem(showWhen: not(local!isResolved), text: index(local!band, "label", ""), backgroundColor: index(local!band, "color", "#4A5462")),
                  a!tagItem(text: index(local!st, "label", ""), backgroundColor: index(local!st, "color", "#454F5C"))
                }
              )
            }),

            /* ---- the five risk cells ---- */
            a!columnLayout(contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              tooltip: "Live from " & local!platPred & " — the model's fail probability for this trade.",
              value: {
                a!richTextItem(text: "Fail probability", color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(
                  text: if(a!isNullOrEmpty(local!prob), "—", tointeger(round(100 * local!prob, 0)) & "%"),
                  color: local!tierColor, style: "STRONG", size: "MEDIUM"
                ),
                char(10),
                a!richTextItem(text: index(local!c, local!dr_case_prediction_riskTier, "") & " tier", color: local!tierColor, size: "SMALL", style: "STRONG")
              }
            )),
            a!columnLayout(contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              tooltip: "The fail reason this case was opened with.",
              value: {
                a!richTextItem(text: "Predicted reason", color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(text: index(local!fr, "label", "—"), color: "#1B2330", style: "STRONG", size: "STANDARD"),
                char(10),
                a!richTextItem(text: index(local!fr, "note", ""), color: "#6E7885", size: "SMALL")
              }
            )),
            /* THE CUTOFF CELL CARRIES NO preventWrapping, AND THAT IS THE WHOLE
               FIX. It was the only one of the five that did, and the parameter
               does exactly what the docs say: "each PARAGRAPH or list item will
               truncate to a single line". A char(10) inside a rich text value
               IS a paragraph break, so the three stacked lines were collapsed
               and truncated into one — label, value and sub run together —
               while every neighbour stacked normally.

               HOW IT SURVIVED A RENDER CHECK, which is the more useful half:
               the component tree shows the three text items separately whether
               they stack or not, because the tree carries STRUCTURE and this is
               GEOMETRY. Reading three items and reporting "stacked" was reading
               the wrong evidence. The tree DOES expose preventWrapping as an
               attribute — it was checkable and was not checked. Check the
               attribute, never the item count. */
            a!columnLayout(contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: "Cutoff", color: "#6E7885", size: "SMALL"),
                char(10),
                /* A RESOLVED CASE HAS NO COUNTDOWN. The cell says "Resolved" in
                   the status colour with the cutoff's own date and time under
                   it: no countdown, no "Past cutoff", no red or amber, whatever
                   the clock says. How the resolution stood against the cutoff
                   is in the RESOLUTION card, from the two stored times. */
                a!richTextItem(
                  text: if(local!isResolved, "Resolved", if(local!isPast, "Past cutoff", index(local!co, "countdown", "—"))),
                  color: if(local!isResolved, index(local!st, "color", "#17715B"), index(local!co, "color", "#1B2330")), style: "STRONG",
                  size: if(or(local!isResolved, local!isPast), "STANDARD", "MEDIUM")
                ),
                char(10),
                a!richTextItem(
                  text: if(
                    local!isResolved,
                    local!cutoffStamp,
                    if(local!isPast, "missed " & index(local!co, "atText", ""), "·  " & index(local!co, "atText", ""))
                  ),
                  color: "#6E7885", size: "SMALL"
                )
              }
            )),
            a!columnLayout(contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: "Value at stake", color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(text: rule!SO_fmtMoney(amount: local!notional, currency: local!ccy, compact: true), color: "#1B2330", style: "STRONG", size: "STANDARD"),
                char(10),
                a!richTextItem(
                  text: if(index(local!qty, "hasQuantity", false), index(local!qty, "display", ""), "notional"),
                  color: "#6E7885", size: "SMALL"
                )
              }
            )),
            a!columnLayout(contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: "Auto-release", color: "#6E7885", size: "SMALL"),
                char(10),
                /* On a resolved case a hold is history: the person's
                   disposition superseded it. "Held for review" keeps its
                   words and its weight and takes the muted colour in place
                   of amber (ruled by Scott 2026-12-07); from prompts/026
                   also once a plan is approved, and on every case a person
                   resolved. A release is the
                   resolution itself and keeps its green. The agent card
                   below is the agent's dated record and is not changed. */
                a!richTextItem(
                  text: index(local!ar, "pill", ""),
                  color: if(or(and(local!isResolved, local!lane = "HELD"), local!heldDone), "#6E7885", local!laneColor),
                  style: "STRONG", size: "STANDARD"
                ),
                char(10),
                a!richTextItem(
                  text: if(index(local!ar, "hasScore", false), "score " & local!arScore & " · releases at " & local!arGate, "not yet scored"),
                  color: "#6E7885", size: "SMALL"
                )
              }
            ))
          }
        )
      ),

      /* ============ 1b · NEXT STEP (prompts/026) ============
         Where the case is and what to do now, on every case: the steps as
         chevrons, then one line, the tag, one bold sentence, and the action
         when there is one. All of it from SO_caseNextStep; nothing here is
         worked out on the page. The Approve Plan button is here and nowhere
         else on the page; the header's shortcuts are unchanged. */
      a!cardLayout(
        showWhen: and(local!found, not(a!isNullOrEmpty(local!next))),
        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
        contents: {
          a!milestoneField(
            label: "Where this case is",
            labelPosition: "COLLAPSED",
            steps: index(local!next, "steps", {}),
            active: index(local!next, "active", null),
            stepStyle: "CHEVRON",
            orientation: "HORIZONTAL",
            color: "#2322F0",
            marginBelow: "STANDARD"
          ),
          a!sideBySideLayout(
            alignVertical: "MIDDLE",
            items: {
              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                labelPosition: "COLLAPSED", marginBelow: "NONE",
                tags: a!tagItem(
                  text: index(local!next, "tag", ""),
                  backgroundColor: index(local!next, "tagBg", "#EEF1F5"),
                  textColor: index(local!next, "tagColor", "#454F5C")
                )
              )),
              a!sideBySideItem(item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: index(local!next, "headline", ""), color: "#1B2330", style: "STRONG", size: "STANDARD"),
                  a!richTextItem(
                    showWhen: a!defaultValue(index(local!next, "detail", ""), "") <> "",
                    text: " " & index(local!next, "detail", ""),
                    color: "#454F5C", size: "STANDARD"
                  )
                }
              )),
              a!sideBySideItem(
                width: "MINIMIZE",
                showWhen: index(local!next, "action", "") = "APPROVE_PLAN",
                item: a!recordActionField(
                  actions: {
                    a!recordActionItem(
                      action: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.actions.{eaa1f446-5db9-4d24-9199-a0bb713629f2}approvePlanCase',
                      identifier: ri!caseId
                    )
                  },
                  style: "TOOLBAR_PRIMARY",
                  display: "LABEL",
                  openActionsIn: "DIALOG",
                  align: "END"
                )
              ),
              a!sideBySideItem(
                width: "MINIMIZE",
                showWhen: index(local!next, "action", "") = "RECORD_DISPOSITION",
                item: a!recordActionField(
                  actions: {
                    a!recordActionItem(
                      action: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.actions.{9201002c-3c53-4792-bda6-cba2fbf77975}recordDispositionCase',
                      identifier: ri!caseId
                    )
                  },
                  style: "TOOLBAR_PRIMARY",
                  display: "LABEL",
                  openActionsIn: "DIALOG",
                  align: "END"
                )
              )
            }
          )
        }
      ),

      /* ============ 2 · RESOLUTION — a resolved case only (prompts/007) ============
         What was done, by whom, when, how it stood against the cutoff, what
         the agent had proposed, and the note written with the disposition.
         Label and value pairs in the screen's own style. A line with no data
         is left off, and its column with it, so no gap is left in the row.
         On a resolved case this card carries the timing, and the Timing card
         in the rail is not shown. */
      a!cardLayout(
        showWhen: and(local!found, local!isResolved),
        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
        contents: {
          a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
            value: a!richTextItem(text: "RESOLUTION", color: "#454F5C", size: "SMALL", style: "STRONG")),
          a!columnsLayout(
            showWhen: or(
              not(a!isNullOrEmpty(local!disposition)),
              local!isStraightThrough,
              not(a!isNullOrEmpty(local!dispUser)),
              not(a!isNullOrEmpty(local!resolvedOn))
            ),
            columns: {
              a!columnLayout(
                showWhen: not(a!isNullOrEmpty(local!disposition)),
                contents: rule!zz_p30railOld(key: "Disposition", val: local!disposition, warn: false, sub: "", showWhen: true)
              ),
              /* Straight-through: the agent resolved it, and the chip says so,
                 as it does on the agent card. A tag cannot sit inside rich
                 text, so the label is one field and the chip and name a row. */
              a!columnLayout(
                showWhen: local!isStraightThrough,
                contents: {
                  a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "NONE",
                    value: a!richTextItem(text: "Resolved by", color: "#6E7885", size: "SMALL")),
                  a!sideBySideLayout(
                    alignVertical: "MIDDLE", spacing: "DENSE", marginBelow: "STANDARD",
                    items: {
                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                        labelPosition: "COLLAPSED",
                        tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
                      )),
                      a!sideBySideItem(item: a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        value: a!richTextItem(text: "SO Triage Agent", color: "#1B2330", style: "STRONG", size: "STANDARD")
                      ))
                    }
                  )
                }
              ),
              a!columnLayout(
                showWhen: and(not(local!isStraightThrough), not(a!isNullOrEmpty(local!dispUser))),
                contents: rule!zz_p30railOld(key: "Resolved by", val: local!resolverName, warn: false, sub: "", showWhen: true)
              ),
              a!columnLayout(
                showWhen: not(a!isNullOrEmpty(local!resolvedOn)),
                contents: rule!zz_p30railOld(key: "Resolved", val: text(local!resolvedOn, "d mmm hh:mm"), warn: false, sub: "", showWhen: true)
              ),
              a!columnLayout(
                showWhen: local!hasResTiming,
                contents: a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: {
                    a!richTextItem(text: "Against cutoff", color: "#6E7885", size: "SMALL"),
                    char(10),
                    a!richTextItem(
                      text: local!resTimingText,
                      color: if(local!resSecs >= 0, "#17715B", "#B3261E"),
                      style: "STRONG", size: "STANDARD"
                    )
                  }
                )
              ),
              /* PENALTIES AVOIDED (prompts/020): the case's expected penalty,
                 as the Exposure card computes it. Left out when there is none. */
              a!columnLayout(
                showWhen: and(local!expPenHasRate, not(a!isNullOrEmpty(local!expPenText))),
                contents: a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: {
                    a!richTextItem(text: "Penalties avoided (est.)", color: "#6E7885", size: "SMALL"),
                    char(10),
                    a!richTextItem(text: local!expPenText, color: "#1B2330", style: "STRONG", size: "STANDARD"),
                    a!richTextItem(
                      showWhen: not(a!isNullOrEmpty(index(local!usual, "line", null))),
                      text: char(10) & index(local!usual, "line", ""),
                      color: "#6E7885", size: "SMALL"
                    )
                  }
                )
              )
            }
          ),
          /* One sentence, then the verdict. The verdict is the bold phrase;
             the sentence around it is plain ink (Working style, Prose). */
          a!richTextDisplayField(
            showWhen: not(a!isNullOrEmpty(local!storedRemediation)),
            labelPosition: "COLLAPSED", marginBelow: "STANDARD",
            value: {
              a!richTextItem(text: "Agent's proposal", color: "#6E7885", size: "SMALL"),
              char(10),
              a!richTextItem(
                text: "Agent proposed " & local!storedRemediation
                  & if(local!hasScore, " at auto-release score " & local!arScore & ", releases at " & local!arGate, "")
                  & ".",
                color: "#1B2330", size: "STANDARD"
              ),
              a!richTextItem(
                showWhen: not(a!isNullOrEmpty(local!resVerdict)),
                text: " " & local!resVerdict,
                color: "#1B2330", style: "STRONG", size: "STANDARD"
              )
            }
          ),
          /* The note is by the person on the Disposition Recorded entry, by
             the match above, so the name over it is that person's. The note
             also stays in Activity. */
          a!richTextDisplayField(
            showWhen: and(not(local!isStraightThrough), not(a!isNullOrEmpty(local!dispNoteText))),
            labelPosition: "COLLAPSED", marginBelow: "STANDARD",
            value: {
              a!richTextItem(text: "Note", color: "#6E7885", size: "SMALL"),
              char(10),
              a!richTextItem(text: local!resolverName, color: "#1B2330", style: "STRONG", size: "STANDARD"),
              char(10),
              a!richTextItem(text: local!dispNoteText, color: "#1B2330", size: "STANDARD")
            }
          )
        }
      ),

      /* ============ AGENT CARD — the triage agent's decision (prompts/014) ============
         Under the header row; on a resolved case under the Resolution card,
         because that card comes first in this list and shows only then.
         THE LANE TAG, THE SCORE AND THE "WHY" LABEL COME FROM THE STORED
         STATUS AND SCORE, never re-derived. The figures and the proposal are
         MEDIUM_PLUS, the exception the approval made for this card. */
      a!cardLayout(
        showWhen: local!found,
        padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
        decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
        contents: {
          /* ---- 1 · who and when ----
             No agent is named and no time stamped on an untriaged case: that
             would claim provenance for reasoning that does not exist. */
          a!richTextDisplayField(
            showWhen: not(local!scored),
            labelPosition: "COLLAPSED",
            value: {
              a!richTextImage(
                showWhen: a!defaultValue(cons!SO_MARK_USE_LOGO, false),
                image: a!documentImage(document: cons!SO_APPIAN_LOGO, altText: "Appian", caption: "Appian")
              ),
              a!richTextItem(showWhen: a!defaultValue(cons!SO_MARK_USE_LOGO, false), text: " "),
              a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG"),
              a!richTextItem(text: "   Not yet scored", color: "#6E7885", size: "STANDARD", style: "STRONG"),
              char(10),
              a!richTextItem(text: "Triage has not run on this case yet.", color: "#6E7885", size: "SMALL")
            }
          ),
          a!sideBySideLayout(
            showWhen: local!scored,
            alignVertical: "MIDDLE", marginBelow: "STANDARD",
            items: {
              a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextImage(
                    showWhen: a!defaultValue(cons!SO_MARK_USE_LOGO, false),
                    image: a!documentImage(document: cons!SO_APPIAN_LOGO, altText: "Appian", caption: "Appian")
                  ),
                  a!richTextItem(showWhen: a!defaultValue(cons!SO_MARK_USE_LOGO, false), text: " "),
                  a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG")
                }
              )),
              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                labelPosition: "COLLAPSED", marginBelow: "NONE",
                tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
              )),
              a!sideBySideItem(item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: a!richTextItem(
                  text: "SO Triage Agent"
                    & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                  color: "#6E7885", size: "SMALL"
                )
              )),
              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                labelPosition: "COLLAPSED", align: "END", marginBelow: "NONE",
                tags: a!tagItem(text: index(local!ar, "pill", ""), backgroundColor: if(local!heldDone, "#6E7885", local!laneColor))
              ))
            }
          ),

          /* ---- 2 · the decision ---- */
          a!columnsLayout(
            showWhen: local!scored,
            alignVertical: "TOP", marginBelow: "STANDARD",
            columns: {
              a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: "Proposed remediation", color: "#6E7885", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: a!defaultValue(local!storedRemediation, "—"), color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG")
                }
              )),
              a!columnLayout(width: "2X", contents: {
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  marginBelow: "NONE",
                  value: {
                    a!richTextItem(text: "Auto-release score", color: "#6E7885", size: "SMALL", style: "STRONG"),
                    char(10),
                    a!richTextItem(text: local!arScore, color: local!laneColor, size: "MEDIUM_PLUS", style: "STRONG"),
                    a!richTextItem(text: "  releases at " & local!arGate, color: "#454F5C", size: "STANDARD")
                  }
                ),
                /* THE GLYPH BAR, with the gate drawn on the track: a native
                   progress bar cannot mark the gate. 10 cells and the gate
                   mark between the eighth and the ninth (prompts/027; 20 cells
                   were cut off with "…" at 1,260 px); preventWrapping so it
                   cannot break across lines. Position p is the gate mark when
                   p = gate + 1, otherwise a cell. */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  preventWrapping: true,
                  value: a!forEach(
                    items: enumerate(local!arCells + 1) + 1,
                    expression: a!localVariables(
                      local!cell: if(fv!item <= local!arGateAfter, fv!item, fv!item - 1),
                      a!richTextItem(
                        text: if(fv!item = local!arGateAfter + 1, "┃", "▇"),
                        color: if(fv!item = local!arGateAfter + 1, "#1B2330",
                          if(local!cell <= local!arFill, local!laneColor, "#E9EDF2"))
                      )
                    )
                  )
                ),
                /* WHERE THE SCORE AND THE LANE DIVERGE, THE SCREEN SAYS SO: a
                   fail reason escalated a case whose score cleared the gate.
                   A case that stores its decisionReason says why in the "Why"
                   line, so the note shows only on a case that does not. */
                a!richTextDisplayField(
                  showWhen: and(local!decisionReason = "", a!defaultValue(index(local!ar, "laneNote", ""), "") <> ""),
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(text: index(local!ar, "laneNote", ""), color: "#454F5C", size: "SMALL")
                )
              }),
              a!columnLayout(width: "5X", contents: {
                a!sideBySideLayout(
                  showWhen: not(a!isNullOrEmpty(local!fixReason)),
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "Why this fix", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!fixReason, color: "#1B2330", size: "STANDARD")))
                  }
                ),
                a!sideBySideLayout(
                  showWhen: local!decisionReason <> "",
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!whyLabel, color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!decisionReason, color: "#1B2330", size: "STANDARD")))
                  }
                ),
                /* THE PLAN (prompts/017): its two lines from SO_planForCase,
                   then the note to stock loan, opened in place. */
                a!sideBySideLayout(
                  showWhen: local!hasPlan,
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "The plan", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(text: index(local!plan, "planLine1", ""), color: "#1B2330", size: "STANDARD"),
                        char(10),
                        a!richTextItem(text: index(local!plan, "planLine2", ""), color: "#1B2330", size: "STANDARD"),
                        char(10),
                        a!richTextItem(
                          text: {
                            if(local!showNote, "Hide the ", "Read the ")
                              & if(local!approved, "note sent to stock loan ", "draft note to stock loan "),
                            a!richTextIcon(icon: if(local!showNote, "angle-up", "angle-down"))
                          },
                          link: a!dynamicLink(saveInto: a!save(local!showNote, not(local!showNote))),
                          linkStyle: "STANDALONE",
                          size: "STANDARD", style: "STRONG"
                        )
                      }))
                  }
                ),
                /* WHAT IT PROTECTS (prompts/020): our first onward delivery and
                   the penalty that would be ours, in SO_planForCase's words. */
                a!sideBySideLayout(
                  showWhen: and(local!hasPlan, not(a!isNullOrEmpty(index(local!plan, "protectLine1", null)))),
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "What it protects", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(text: index(local!plan, "protectLine1", ""), color: "#1B2330", size: "STANDARD"),
                        a!richTextItem(
                          showWhen: not(a!isNullOrEmpty(index(local!plan, "protectLine2", null))),
                          text: char(10) & index(local!plan, "protectLine2", ""),
                          color: "#1B2330", size: "STANDARD"
                        )
                      }))
                  }
                ),
                /* Once approved: who approved it and when, from the Plan
                   Approved event, then Stock Loan Desk's answer. The Approve
                   Plan button is on the next-step strip from prompts/026, so
                   the page has one place to approve. */
                a!sideBySideLayout(
                  showWhen: and(local!hasPlan, local!approved),
                  alignVertical: "MIDDLE", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: "")),
                    a!sideBySideItem(width: "4X", showWhen: local!approved, item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: {
                        a!richTextIcon(icon: "check-circle", color: "#17715B"),
                        a!richTextItem(text: " Approved by " & local!approverName, color: "#17715B", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(
                          showWhen: not(a!isNullOrEmpty(local!approvedAt)),
                          text: " · " & text(local!approvedAt, "d mmm hh:mm"),
                          color: "#6E7885", size: "STANDARD"
                        ),
                        a!richTextItem(
                          showWhen: not(local!slConfirmed),
                          text: char(10) & "Awaiting Stock Loan Desk.",
                          color: "#6E7885", size: "STANDARD"
                        ),
                        a!richTextItem(showWhen: local!slConfirmed, text: char(10)),
                        a!richTextIcon(showWhen: local!slConfirmed, icon: "check-circle", color: "#17715B"),
                        a!richTextItem(
                          showWhen: local!slConfirmed,
                          text: " Stock Loan Desk confirmed the borrow",
                          color: "#17715B", size: "STANDARD", style: "STRONG"
                        ),
                        a!richTextItem(
                          showWhen: and(local!slConfirmed, not(a!isNullOrEmpty(local!slAt))),
                          text: " · " & text(local!slAt, "d mmm hh:mm"),
                          color: "#6E7885", size: "STANDARD"
                        ),
                        a!richTextItem(
                          showWhen: and(local!slConfirmed, not(a!isNullOrEmpty(index(local!plan, "borrowCostLine", null)))),
                          text: char(10) & index(local!plan, "borrowCostLine", ""),
                          color: "#1B2330", size: "STANDARD"
                        )
                      }))
                  }
                ),
                /* THE STORED ASSESSMENT, opened in place: the whole record,
                   identity opening included, exactly as triage wrote it. */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(
                    text: {
                      if(local!showAssessment, "Hide the full assessment ", "Read the full assessment "),
                      a!richTextIcon(icon: if(local!showAssessment, "angle-up", "angle-down"))
                    },
                    link: a!dynamicLink(saveInto: a!save(local!showAssessment, not(local!showAssessment))),
                    linkStyle: "STANDALONE",
                    size: "STANDARD", style: "STRONG"
                  )
                )
              })
            }
          ),
          a!cardLayout(
            showWhen: and(local!scored, local!showAssessment),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "STANDARD",
            contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(text: local!assessmentText, color: "#1B2330", size: "STANDARD")
            )
          ),
          /* THE NOTE TO STOCK LOAN, opened in place: the agent drafted it at
             triage, so it carries the AI chip and the run time. */
          a!cardLayout(
            showWhen: and(local!hasPlan, local!showNote),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "STANDARD",
            contents: {
              a!sideBySideLayout(
                alignVertical: "MIDDLE", marginBelow: "LESS",
                items: {
                  a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                    labelPosition: "COLLAPSED", marginBelow: "NONE",
                    tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
                  )),
                  a!sideBySideItem(item: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(
                      text: "Drafted by SO Triage Agent"
                        & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                      color: "#6E7885", size: "SMALL"
                    )
                  ))
                }
              ),
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: "To " & local!noteTo, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: "Subject: " & local!noteSubject, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  char(10),
                  char(10),
                  a!richTextItem(text: local!noteBody, color: "#1B2330", size: "STANDARD")
                }
              )
            }
          ),

          /* ---- 3 · evidence at triage ----
             Stored with the decision; a later question never changes it. The
             panes follow the STORED mode, so a case triaged on one platform
             reads the same whatever the demo is set up with now. */
          a!richTextDisplayField(
            showWhen: and(local!scored, local!hasEvidence),
            labelPosition: "COLLAPSED",
            marginBelow: "LESS",
            value: {
              a!richTextItem(text: "What the agent checked", color: "#1B2330", size: "SMALL", style: "STRONG"),
              a!richTextItem(
                text: " · " & local!evidenceCount & if(local!evidenceCount = 1, " source", " sources")
                  & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                color: "#6E7885", size: "SMALL"
              )
            }
          ),
          /* BOTH WITH FOUR PANES (prompts/022): a row holds at most three, so
             the two Appian panes take this row and the two platform panes
             the next. */
          a!columnsLayout(
            showWhen: and(local!scored, local!twoRows),
            alignVertical: "TOP", marginBelow: "STANDARD",
            columns: {
              /* THE SELLER'S REPLY (prompts/017): what the Appian agent read
                 in the seller's message, first in the row, in the card's own
                 bar colour and with no logo. */
              a!columnLayout(
                showWhen: true,
                contents: a!cardLayout(
                            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                            decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                            contents: {
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginBelow: "STANDARD",
                                value: {
                                  a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(text: " · Delivery check with the seller", color: "#6E7885", size: "STANDARD")
                                }
                              ),
                              /* prompts/027, frame A: the exchange. First our request, which intake
                                 sent when the case opened; its body opens in place. */
                              a!cardLayout(
                                showWhen: not(a!isNullOrEmpty(local!request)),
                                style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "LESS",
                                contents: {
                                  a!sideBySideLayout(
                                    alignVertical: "MIDDLE", marginBelow: "NONE",
                                    items: {
                                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                        labelPosition: "COLLAPSED", marginBelow: "NONE",
                                        tags: a!tagItem(text: "SYS", backgroundColor: "#ECEFF3", textColor: "#4A5462")
                                      )),
                                      a!sideBySideItem(item: a!richTextDisplayField(
                                        labelPosition: "COLLAPSED",
                                        value: {
                                          a!richTextItem(text: "We asked", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                          a!richTextItem(
                                            text: if(a!isNullOrEmpty(local!requestOn), "", " · " & text(local!requestOn, "d mmm hh:mm"))
                                              & " · sent automatically when the case opened",
                                            color: "#6E7885", size: "SMALL"
                                          )
                                        }
                                      ))
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(text: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""), color: "#1B2330", size: "STANDARD"),
                                      char(10),
                                      a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                      a!richTextItem(
                                        text: if(local!showRequest, "Hide our request", "Read our request"),
                                        link: a!dynamicLink(saveInto: a!save(local!showRequest, not(local!showRequest))),
                                        linkStyle: "STANDALONE",
                                        size: "SMALL", style: "STRONG"
                                      )
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    showWhen: local!showRequest,
                                    labelPosition: "COLLAPSED",
                                    marginAbove: "LESS",
                                    value: a!richTextItem(text: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""), color: "#1B2330", size: "SMALL")
                                  )
                                }
                              ),
                              /* Then the seller's reply: who replied and when, the finding the Appian
                                 agent read from it (headline and detail as before), and the message. */
                              a!cardLayout(
                                style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "NONE",
                                contents: {
                                  a!sideBySideLayout(
                                    alignVertical: "MIDDLE", marginBelow: "NONE",
                                    items: {
                                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                        labelPosition: "COLLAPSED", marginBelow: "NONE",
                                        tags: a!tagItem(text: "EXT", backgroundColor: "#F2EEE6", textColor: "#5F5647")
                                      )),
                                      a!sideBySideItem(item: a!richTextDisplayField(
                                        labelPosition: "COLLAPSED",
                                        value: {
                                          a!richTextItem(text: if(local!replyFrom = "", "The seller", local!replyFrom) & " replied", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                          a!richTextItem(
                                            showWhen: not(a!isNullOrEmpty(local!replyOn)),
                                            text: " · " & text(local!replyOn, "d mmm hh:mm"),
                                            color: "#6E7885", size: "SMALL"
                                          )
                                        }
                                      ))
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(showWhen: local!s_fig <> "", text: local!s_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                      a!richTextItem(text: local!s_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                      a!richTextItem(showWhen: local!s_detail <> "", text: char(10) & local!s_detail, color: "#454F5C", size: "STANDARD"),
                                      a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: char(10) & "→ ", color: "#6E7885", size: "SMALL"),
                                      a!richTextItem(
                                        showWhen: not(a!isNullOrEmpty(local!reply)),
                                        text: if(local!showReply, "Hide the reply", "Read the reply"),
                                        link: a!dynamicLink(saveInto: a!save(local!showReply, not(local!showReply))),
                                        linkStyle: "STANDALONE",
                                        size: "SMALL", style: "STRONG"
                                      )
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    showWhen: and(local!showReply, not(a!isNullOrEmpty(local!reply))),
                                    labelPosition: "COLLAPSED",
                                    marginAbove: "LESS",
                                    value: {
                                      a!richTextItem(text: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""), color: "#1B2330", size: "SMALL", style: "STRONG"),
                                      char(10),
                                      a!richTextItem(text: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""), color: "#1B2330", size: "SMALL")
                                    }
                                  )
                                }
                              ),
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginAbove: "LESS",
                                value: a!richTextItem(
                                  text: if(local!hasPlan, "The Appian agent read the reply and built the plan from it.", "The Appian agent read the reply."),
                                  color: "#6E7885", size: "SMALL"
                                )
                              )
                            }
                          )
              ),
              a!columnLayout(
                showWhen: true,
                contents: a!cardLayout(
                  style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                  decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                  contents: {
                    a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      marginBelow: "STANDARD",
                      value: {
                        a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(text: " · Past cases", color: "#6E7885", size: "STANDARD")
                      }
                    ),
                    a!columnsLayout(
                      alignVertical: "TOP",
                      marginBelow: "NONE",
                      columns: {
                        a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: "How did cases like this end before?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                            char(10),
                            a!richTextItem(showWhen: local!p_fig <> "", text: local!p_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                            a!richTextItem(text: local!p_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                            a!richTextItem(showWhen: local!p_detail <> "", text: char(10) & local!p_detail, color: "#454F5C", size: "STANDARD")
                          }
                        )),
                        /* LINEAGE: where the cases were read, which of them, and the
                           link that opens them under the panes. */
                        a!columnLayout(width: "2X", contents: a!cardLayout(
                          style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                          contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · read live from this desk's closed cases", color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(text: "SO Past Case", color: "#1B2330", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · " & local!p_cpty & " · " & local!p_reason, color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                              a!richTextItem(
                                text: if(local!showPast, "Hide the ", "See the ") & local!pastCount & " cases",
                                link: a!dynamicLink(saveInto: a!save(local!showPast, not(local!showPast))),
                                linkStyle: "STANDALONE",
                                size: "SMALL", style: "STRONG"
                              )
                            }
                          )
                        ))
                      }
                    )
                  }
                )
              )
            }
          ),
          /* BOTH: two panes side by side, Snowflake then Databricks. */
          a!columnsLayout(
            showWhen: and(local!scored, local!triMode = "BOTH"),
            alignVertical: "TOP", marginBelow: "NONE",
            columns: {
              /* THE SELLER'S REPLY (prompts/017): what the Appian agent read
                 in the seller's message, first in the row, in the card's own
                 bar colour and with no logo. */
              a!columnLayout(
                showWhen: and(local!hasSeller, not(local!twoRows)),
                contents: a!cardLayout(
                            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                            decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                            contents: {
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginBelow: "STANDARD",
                                value: {
                                  a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(text: " · Delivery check with the seller", color: "#6E7885", size: "STANDARD")
                                }
                              ),
                              /* prompts/027, frame A: the exchange. First our request, which intake
                                 sent when the case opened; its body opens in place. */
                              a!cardLayout(
                                showWhen: not(a!isNullOrEmpty(local!request)),
                                style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "LESS",
                                contents: {
                                  a!sideBySideLayout(
                                    alignVertical: "MIDDLE", marginBelow: "NONE",
                                    items: {
                                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                        labelPosition: "COLLAPSED", marginBelow: "NONE",
                                        tags: a!tagItem(text: "SYS", backgroundColor: "#ECEFF3", textColor: "#4A5462")
                                      )),
                                      a!sideBySideItem(item: a!richTextDisplayField(
                                        labelPosition: "COLLAPSED",
                                        value: {
                                          a!richTextItem(text: "We asked", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                          a!richTextItem(
                                            text: if(a!isNullOrEmpty(local!requestOn), "", " · " & text(local!requestOn, "d mmm hh:mm"))
                                              & " · sent automatically when the case opened",
                                            color: "#6E7885", size: "SMALL"
                                          )
                                        }
                                      ))
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(text: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""), color: "#1B2330", size: "STANDARD"),
                                      char(10),
                                      a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                      a!richTextItem(
                                        text: if(local!showRequest, "Hide our request", "Read our request"),
                                        link: a!dynamicLink(saveInto: a!save(local!showRequest, not(local!showRequest))),
                                        linkStyle: "STANDALONE",
                                        size: "SMALL", style: "STRONG"
                                      )
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    showWhen: local!showRequest,
                                    labelPosition: "COLLAPSED",
                                    marginAbove: "LESS",
                                    value: a!richTextItem(text: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""), color: "#1B2330", size: "SMALL")
                                  )
                                }
                              ),
                              /* Then the seller's reply: who replied and when, the finding the Appian
                                 agent read from it (headline and detail as before), and the message. */
                              a!cardLayout(
                                style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "NONE",
                                contents: {
                                  a!sideBySideLayout(
                                    alignVertical: "MIDDLE", marginBelow: "NONE",
                                    items: {
                                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                        labelPosition: "COLLAPSED", marginBelow: "NONE",
                                        tags: a!tagItem(text: "EXT", backgroundColor: "#F2EEE6", textColor: "#5F5647")
                                      )),
                                      a!sideBySideItem(item: a!richTextDisplayField(
                                        labelPosition: "COLLAPSED",
                                        value: {
                                          a!richTextItem(text: if(local!replyFrom = "", "The seller", local!replyFrom) & " replied", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                          a!richTextItem(
                                            showWhen: not(a!isNullOrEmpty(local!replyOn)),
                                            text: " · " & text(local!replyOn, "d mmm hh:mm"),
                                            color: "#6E7885", size: "SMALL"
                                          )
                                        }
                                      ))
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(showWhen: local!s_fig <> "", text: local!s_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                      a!richTextItem(text: local!s_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                      a!richTextItem(showWhen: local!s_detail <> "", text: char(10) & local!s_detail, color: "#454F5C", size: "STANDARD"),
                                      a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: char(10) & "→ ", color: "#6E7885", size: "SMALL"),
                                      a!richTextItem(
                                        showWhen: not(a!isNullOrEmpty(local!reply)),
                                        text: if(local!showReply, "Hide the reply", "Read the reply"),
                                        link: a!dynamicLink(saveInto: a!save(local!showReply, not(local!showReply))),
                                        linkStyle: "STANDALONE",
                                        size: "SMALL", style: "STRONG"
                                      )
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    showWhen: and(local!showReply, not(a!isNullOrEmpty(local!reply))),
                                    labelPosition: "COLLAPSED",
                                    marginAbove: "LESS",
                                    value: {
                                      a!richTextItem(text: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""), color: "#1B2330", size: "SMALL", style: "STRONG"),
                                      char(10),
                                      a!richTextItem(text: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""), color: "#1B2330", size: "SMALL")
                                    }
                                  )
                                }
                              ),
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginAbove: "LESS",
                                value: a!richTextItem(
                                  text: if(local!hasPlan, "The Appian agent read the reply and built the plan from it.", "The Appian agent read the reply."),
                                  color: "#6E7885", size: "SMALL"
                                )
                              )
                            }
                          )
              ),
              /* PAST CASES (prompts/022): after the seller's reply, or first. */
              a!columnLayout(
                showWhen: and(local!hasPast, not(local!twoRows)),
                contents: a!cardLayout(
                  style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                  decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                  contents: {
                    a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      marginBelow: "STANDARD",
                      value: {
                        a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(text: " · Past cases", color: "#6E7885", size: "STANDARD")
                      }
                    ),
                    a!columnsLayout(
                      alignVertical: "TOP",
                      marginBelow: "NONE",
                      columns: {
                        a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: "How did cases like this end before?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                            char(10),
                            a!richTextItem(showWhen: local!p_fig <> "", text: local!p_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                            a!richTextItem(text: local!p_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                            a!richTextItem(showWhen: local!p_detail <> "", text: char(10) & local!p_detail, color: "#454F5C", size: "STANDARD")
                          }
                        )),
                        /* LINEAGE: where the cases were read, which of them, and the
                           link that opens them under the panes. */
                        a!columnLayout(width: "2X", contents: a!cardLayout(
                          style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                          contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · read live from this desk's closed cases", color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(text: "SO Past Case", color: "#1B2330", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · " & local!p_cpty & " · " & local!p_reason, color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                              a!richTextItem(
                                text: if(local!showPast, "Hide the ", "See the ") & local!pastCount & " cases",
                                link: a!dynamicLink(saveInto: a!save(local!showPast, not(local!showPast))),
                                linkStyle: "STANDALONE",
                                size: "SMALL", style: "STRONG"
                              )
                            }
                          )
                        ))
                      }
                    )
                  }
                )
              ),
              a!columnLayout(contents: a!cardLayout(
                style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                contents: {
                  a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        marginBelow: "STANDARD",
                        value: {
                          rule!SO_snowflakeMark(showWhen: local!hPlat = "SNOWFLAKE"),
                          rule!SO_databricksMark(showWhen: local!hPlat = "DATABRICKS"),
                          a!richTextItem(text: if(local!hPlat = "SNOWFLAKE", " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                          a!richTextItem(text: if(local!hPlat = "SNOWFLAKE", " · Cortex Agent", " · Genie"), color: "#6E7885", size: "STANDARD")
                        }
                      ),
                  a!columnsLayout(
                        alignVertical: "TOP",
                        marginBelow: "NONE",
                        columns: {
                          a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "How has this counterparty failed before?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              char(10),
                              if(
                                local!h_none,
                                a!richTextItem(text: "No answer at triage.", color: "#6E7885", size: "STANDARD"),
                                {
                                  a!richTextItem(showWhen: local!h_fig <> "", text: local!h_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(text: local!h_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: local!h_detail <> "", text: char(10) & local!h_detail, color: "#454F5C", size: "STANDARD")
                                }
                              )
                            }
                          )),
                          /* LINEAGE: the platform's table, an arrow, then the
                             record link to the Appian record. */
                          a!columnLayout(width: "2X", contents: a!cardLayout(
                            style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                            contents: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {
                                a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " · " & local!hLineage, color: "#6E7885", size: "SMALL"),
                                char(10),
                                rule!SO_snowflakeMark(showWhen: local!hPlat = "SNOWFLAKE"),
                                rule!SO_databricksMark(showWhen: local!hPlat = "DATABRICKS"),
                                a!richTextItem(text: " " & local!hTable, color: "#1B2330", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " table", color: "#6E7885", size: "SMALL"),
                                char(10),
                                a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                a!richTextItem(
                                  text: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), "Counterparty"),
                                  link: if(a!isNullOrEmpty(local!cptyId), null, a!recordLink(recordType: local!hRt, identifier: local!cptyId)),
                                  linkStyle: "STANDALONE",
                                  size: "SMALL", style: "STRONG"
                                )
                              }
                            )
                          ))
                        }
                      )
                }
              )),
              a!columnLayout(contents: a!cardLayout(
                style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                contents: {
                  a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        marginBelow: "STANDARD",
                        value: {
                          rule!SO_snowflakeMark(showWhen: local!dPlat = "SNOWFLAKE"),
                          rule!SO_databricksMark(showWhen: local!dPlat = "DATABRICKS"),
                          a!richTextItem(text: if(local!dPlat = "SNOWFLAKE", " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                          a!richTextItem(text: if(local!dPlat = "SNOWFLAKE", " · Cortex Agent", " · Genie"), color: "#6E7885", size: "STANDARD")
                        }
                      ),
                  a!columnsLayout(
                        alignVertical: "TOP",
                        marginBelow: "NONE",
                        columns: {
                          a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "Why did the model flag this trade?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              char(10),
                              if(
                                local!d_none,
                                a!richTextItem(text: "No answer at triage.", color: "#6E7885", size: "STANDARD"),
                                {
                                  a!richTextItem(showWhen: local!d_fig <> "", text: local!d_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(text: local!d_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: local!d_detail <> "", text: char(10) & local!d_detail, color: "#454F5C", size: "STANDARD")
                                }
                              )
                            }
                          )),
                          /* LINEAGE: the platform's table, an arrow, then the
                             record link to the Appian record. */
                          a!columnLayout(width: "2X", contents: a!cardLayout(
                            style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                            contents: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {
                                a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " · " & local!dLineage, color: "#6E7885", size: "SMALL"),
                                char(10),
                                rule!SO_snowflakeMark(showWhen: local!dPlat = "SNOWFLAKE"),
                                rule!SO_databricksMark(showWhen: local!dPlat = "DATABRICKS"),
                                a!richTextItem(text: " " & local!dTable, color: "#1B2330", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " table", color: "#6E7885", size: "SMALL"),
                                char(10),
                                a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                a!richTextItem(
                                  text: "Prediction " & local!tradeIdVal,
                                  link: if(a!isNullOrEmpty(local!tradeIdVal), null, a!recordLink(recordType: local!dRt, identifier: local!tradeIdVal)),
                                  linkStyle: "STANDALONE",
                                  size: "SMALL", style: "STRONG"
                                )
                              }
                            )
                          ))
                        }
                      )
                }
              ))
            }
          ),
          /* SNOWFLAKE or DATABRICKS: one full-width pane holding both
             findings; the other platform is named nowhere. */
          a!columnsLayout(
            showWhen: and(local!scored, or(local!triMode = "SNOWFLAKE", local!triMode = "DATABRICKS")),
            alignVertical: "TOP", marginBelow: "NONE",
            columns: {
              /* THE SELLER'S REPLY (prompts/017): what the Appian agent read
                 in the seller's message, first in the row, in the card's own
                 bar colour and with no logo. */
              a!columnLayout(
                showWhen: local!hasSeller,
              width: "1X",
                contents: a!cardLayout(
                            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                            decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                            contents: {
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginBelow: "STANDARD",
                                value: {
                                  a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(text: " · Delivery check with the seller", color: "#6E7885", size: "STANDARD")
                                }
                              ),
                              /* prompts/027, frame A: the exchange. First our request, which intake
                                 sent when the case opened; its body opens in place. */
                              a!cardLayout(
                                showWhen: not(a!isNullOrEmpty(local!request)),
                                style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "LESS",
                                contents: {
                                  a!sideBySideLayout(
                                    alignVertical: "MIDDLE", marginBelow: "NONE",
                                    items: {
                                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                        labelPosition: "COLLAPSED", marginBelow: "NONE",
                                        tags: a!tagItem(text: "SYS", backgroundColor: "#ECEFF3", textColor: "#4A5462")
                                      )),
                                      a!sideBySideItem(item: a!richTextDisplayField(
                                        labelPosition: "COLLAPSED",
                                        value: {
                                          a!richTextItem(text: "We asked", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                          a!richTextItem(
                                            text: if(a!isNullOrEmpty(local!requestOn), "", " · " & text(local!requestOn, "d mmm hh:mm"))
                                              & " · sent automatically when the case opened",
                                            color: "#6E7885", size: "SMALL"
                                          )
                                        }
                                      ))
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(text: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""), color: "#1B2330", size: "STANDARD"),
                                      char(10),
                                      a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                      a!richTextItem(
                                        text: if(local!showRequest, "Hide our request", "Read our request"),
                                        link: a!dynamicLink(saveInto: a!save(local!showRequest, not(local!showRequest))),
                                        linkStyle: "STANDALONE",
                                        size: "SMALL", style: "STRONG"
                                      )
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    showWhen: local!showRequest,
                                    labelPosition: "COLLAPSED",
                                    marginAbove: "LESS",
                                    value: a!richTextItem(text: index(local!request, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""), color: "#1B2330", size: "SMALL")
                                  )
                                }
                              ),
                              /* Then the seller's reply: who replied and when, the finding the Appian
                                 agent read from it (headline and detail as before), and the message. */
                              a!cardLayout(
                                style: "#FFFFFF", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "NONE",
                                contents: {
                                  a!sideBySideLayout(
                                    alignVertical: "MIDDLE", marginBelow: "NONE",
                                    items: {
                                      a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                        labelPosition: "COLLAPSED", marginBelow: "NONE",
                                        tags: a!tagItem(text: "EXT", backgroundColor: "#F2EEE6", textColor: "#5F5647")
                                      )),
                                      a!sideBySideItem(item: a!richTextDisplayField(
                                        labelPosition: "COLLAPSED",
                                        value: {
                                          a!richTextItem(text: if(local!replyFrom = "", "The seller", local!replyFrom) & " replied", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                          a!richTextItem(
                                            showWhen: not(a!isNullOrEmpty(local!replyOn)),
                                            text: " · " & text(local!replyOn, "d mmm hh:mm"),
                                            color: "#6E7885", size: "SMALL"
                                          )
                                        }
                                      ))
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(showWhen: local!s_fig <> "", text: local!s_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                      a!richTextItem(text: local!s_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                      a!richTextItem(showWhen: local!s_detail <> "", text: char(10) & local!s_detail, color: "#454F5C", size: "STANDARD"),
                                      a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: char(10) & "→ ", color: "#6E7885", size: "SMALL"),
                                      a!richTextItem(
                                        showWhen: not(a!isNullOrEmpty(local!reply)),
                                        text: if(local!showReply, "Hide the reply", "Read the reply"),
                                        link: a!dynamicLink(saveInto: a!save(local!showReply, not(local!showReply))),
                                        linkStyle: "STANDALONE",
                                        size: "SMALL", style: "STRONG"
                                      )
                                    }
                                  ),
                                  a!richTextDisplayField(
                                    showWhen: and(local!showReply, not(a!isNullOrEmpty(local!reply))),
                                    labelPosition: "COLLAPSED",
                                    marginAbove: "LESS",
                                    value: {
                                      a!richTextItem(text: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""), color: "#1B2330", size: "SMALL", style: "STRONG"),
                                      char(10),
                                      a!richTextItem(text: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{de6c4c58-e67d-4f16-93ed-2ba73d5eee34}body', ""), color: "#1B2330", size: "SMALL")
                                    }
                                  )
                                }
                              ),
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginAbove: "LESS",
                                value: a!richTextItem(
                                  text: if(local!hasPlan, "The Appian agent read the reply and built the plan from it.", "The Appian agent read the reply."),
                                  color: "#6E7885", size: "SMALL"
                                )
                              )
                            }
                          )
              ),
              /* PAST CASES (prompts/022): after the seller's reply, or first. */
              a!columnLayout(
                showWhen: local!hasPast,
                width: "1X",
                contents: a!cardLayout(
                  style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                  decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                  contents: {
                    a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      marginBelow: "STANDARD",
                      value: {
                        a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(text: " · Past cases", color: "#6E7885", size: "STANDARD")
                      }
                    ),
                    a!columnsLayout(
                      alignVertical: "TOP",
                      marginBelow: "NONE",
                      columns: {
                        a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: "How did cases like this end before?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                            char(10),
                            a!richTextItem(showWhen: local!p_fig <> "", text: local!p_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                            a!richTextItem(text: local!p_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                            a!richTextItem(showWhen: local!p_detail <> "", text: char(10) & local!p_detail, color: "#454F5C", size: "STANDARD")
                          }
                        )),
                        /* LINEAGE: where the cases were read, which of them, and the
                           link that opens them under the panes. */
                        a!columnLayout(width: "2X", contents: a!cardLayout(
                          style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                          contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · read live from this desk's closed cases", color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(text: "SO Past Case", color: "#1B2330", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · " & local!p_cpty & " · " & local!p_reason, color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                              a!richTextItem(
                                text: if(local!showPast, "Hide the ", "See the ") & local!pastCount & " cases",
                                link: a!dynamicLink(saveInto: a!save(local!showPast, not(local!showPast))),
                                linkStyle: "STANDALONE",
                                size: "SMALL", style: "STRONG"
                              )
                            }
                          )
                        ))
                      }
                    )
                  }
                )
              ),
              a!columnLayout(width: if(or(local!hasSeller, local!hasPast), "2X", "AUTO"), contents: a!cardLayout(
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            contents: {
              a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        marginBelow: "STANDARD",
                        value: {
                          rule!SO_snowflakeMark(showWhen: local!triMode = "SNOWFLAKE"),
                          rule!SO_databricksMark(showWhen: local!triMode = "DATABRICKS"),
                          a!richTextItem(text: if(local!triMode = "SNOWFLAKE", " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                          a!richTextItem(text: if(local!triMode = "SNOWFLAKE", " · Cortex Agent", " · Genie"), color: "#6E7885", size: "STANDARD")
                        }
                      ),
              a!columnsLayout(
                alignVertical: "TOP", marginBelow: "NONE",
                columns: {
                  a!columnLayout(contents: a!columnsLayout(
                        alignVertical: "TOP",
                        marginBelow: "NONE",
                        columns: {
                          a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "How has this counterparty failed before?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              char(10),
                              if(
                                local!h_none,
                                a!richTextItem(text: "No answer at triage.", color: "#6E7885", size: "STANDARD"),
                                {
                                  a!richTextItem(showWhen: local!h_fig <> "", text: local!h_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(text: local!h_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: local!h_detail <> "", text: char(10) & local!h_detail, color: "#454F5C", size: "STANDARD")
                                }
                              )
                            }
                          )),
                          /* LINEAGE: the platform's table, an arrow, then the
                             record link to the Appian record. */
                          a!columnLayout(width: "2X", contents: a!cardLayout(
                            style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                            contents: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {
                                a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " · " & local!hLineage, color: "#6E7885", size: "SMALL"),
                                char(10),
                                rule!SO_snowflakeMark(showWhen: local!hPlat = "SNOWFLAKE"),
                                rule!SO_databricksMark(showWhen: local!hPlat = "DATABRICKS"),
                                a!richTextItem(text: " " & local!hTable, color: "#1B2330", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " table", color: "#6E7885", size: "SMALL"),
                                char(10),
                                a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                a!richTextItem(
                                  text: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), "Counterparty"),
                                  link: if(a!isNullOrEmpty(local!cptyId), null, a!recordLink(recordType: local!hRt, identifier: local!cptyId)),
                                  linkStyle: "STANDALONE",
                                  size: "SMALL", style: "STRONG"
                                )
                              }
                            )
                          ))
                        }
                      )),
                  a!columnLayout(contents: a!columnsLayout(
                        alignVertical: "TOP",
                        marginBelow: "NONE",
                        columns: {
                          a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "Why did the model flag this trade?", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              char(10),
                              if(
                                local!d_none,
                                a!richTextItem(text: "No answer at triage.", color: "#6E7885", size: "STANDARD"),
                                {
                                  a!richTextItem(showWhen: local!d_fig <> "", text: local!d_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(text: local!d_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: local!d_detail <> "", text: char(10) & local!d_detail, color: "#454F5C", size: "STANDARD")
                                }
                              )
                            }
                          )),
                          /* LINEAGE: the platform's table, an arrow, then the
                             record link to the Appian record. */
                          a!columnLayout(width: "2X", contents: a!cardLayout(
                            style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                            contents: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {
                                a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " · " & local!dLineage, color: "#6E7885", size: "SMALL"),
                                char(10),
                                rule!SO_snowflakeMark(showWhen: local!dPlat = "SNOWFLAKE"),
                                rule!SO_databricksMark(showWhen: local!dPlat = "DATABRICKS"),
                                a!richTextItem(text: " " & local!dTable, color: "#1B2330", size: "SMALL", style: "STRONG"),
                                a!richTextItem(text: " table", color: "#6E7885", size: "SMALL"),
                                char(10),
                                a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                                a!richTextItem(
                                  text: "Prediction " & local!tradeIdVal,
                                  link: if(a!isNullOrEmpty(local!tradeIdVal), null, a!recordLink(recordType: local!dRt, identifier: local!tradeIdVal)),
                                  linkStyle: "STANDALONE",
                                  size: "SMALL", style: "STRONG"
                                )
                              }
                            )
                          ))
                        }
                      ))
                }
              )
            }
          ))
            }
          ),
          /* THE PAST CASES, opened in place by "See the N cases" (prompts/022),
             full width under the panes, newest first. COLUMN WIDTHS: all
             relative, never AUTO beside weighted widths (the recent-fails
             grid's rule, below), budgeted from the longest unbroken token
             each column must seat, header included: Closed "12 Nov 2025" on
             one line (2X) · Instrument header (10, 3X) · Value "12.5M EUR"
             on one line (2X) · Resolution "Executed" / header (3X) · Days
             late "On time" (2X) · Closed by a first and last name (2X) ·
             Note, which wraps (6X). One line per short column at the
             presenter's width is a browser check. */
          a!cardLayout(
            showWhen: and(local!scored, local!hasPast, local!showPast),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            marginAbove: "STANDARD",
            contents: {
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "LESS",
                value: {
                  a!richTextItem(text: "Past cases", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  a!richTextItem(
                    text: " · this desk's " & local!pastCount & " closed cases with " & local!p_cpty
                      & " for " & lower(local!p_reason) & " on a " & local!p_side & ", newest first",
                    color: "#6E7885", size: "STANDARD"
                  )
                }
              ),
              a!gridField(
                labelPosition: "COLLAPSED",
                data: local!pastRows,
                pageSize: 50,
                spacing: "DENSE",
                borderStyle: "LIGHT",
                shadeAlternateRows: false,
                columns: {
                  a!gridColumn(label: "Closed", width: "2X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", preventWrapping: true,
                    value: a!richTextItem(
                      text: if(a!isNullOrEmpty(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{03898c56-92ec-4971-8304-7677b21780ee}closedOn', null)), "—", text(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{03898c56-92ec-4971-8304-7677b21780ee}closedOn', null), "d mmm yyyy")),
                      size: "STANDARD", color: "#1B2330"))),
                  a!gridColumn(label: "Instrument", width: "3X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: {
                      a!richTextItem(text: a!defaultValue(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{719f44ba-e6b2-48e1-b717-df63a1389299}ticker', ""), "—"), size: "STANDARD", color: "#1B2330", style: "STRONG"),
                      a!richTextItem(
                        showWhen: a!defaultValue(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{bd2c266f-d619-4a6d-9d4b-e16b05fc0d02}instrumentName', ""), "") <> "",
                        text: char(10) & index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{bd2c266f-d619-4a6d-9d4b-e16b05fc0d02}instrumentName', ""),
                        size: "SMALL", color: "#6E7885")
                    })),
                  a!gridColumn(label: "Value", width: "2X", align: "END", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                    value: if(
                      a!isNullOrEmpty(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional', null)),
                      a!richTextItem(text: "—", size: "STANDARD", color: "#6E7885"),
                      a!richTextItem(
                        text: rule!SO_fmtMoney(amount: index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional', 0), currency: index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency', ""), compact: true),
                        size: "STANDARD", color: "#1B2330")
                    ))),
                  a!gridColumn(label: "Resolution", width: "3X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: a!defaultValue(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{f521a81a-4226-49f4-889e-aec196c6fb74}resolution', ""), "—"), size: "STANDARD", color: "#1B2330"))),
                  a!gridColumn(label: "Days late", width: "2X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", preventWrapping: true,
                    value: a!localVariables(
                      local!dl: a!defaultValue(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate', null), 0),
                      if(
                        local!dl = 0,
                        a!richTextItem(text: "On time", size: "STANDARD", color: "#6E7885"),
                        a!richTextItem(text: local!dl & if(local!dl = 1, " day", " days"), size: "STANDARD", color: "#1B2330", style: "STRONG")
                      )
                    ))),
                  a!gridColumn(label: "Closed by", width: "2X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: a!defaultValue(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{dc7ec7bd-ab0e-4027-8a0d-ac7d5644d8af}closedBy', ""), "—"), size: "STANDARD", color: "#1B2330"))),
                  a!gridColumn(label: "Note", width: "6X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: a!defaultValue(index(fv!row, 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{26b30bb4-1c29-4f4d-b3c5-e5f3ad37adf3}note', ""), ""), size: "STANDARD", color: "#454F5C")))
                }
              )
            }
          ),
          /* ---- 4 · the follow-up chat and the sources of its latest answer ----
             On every case, scored or not. The chat on the left (3X), the
             source cards on the right (2X): the chat field is allowed in a
             column, not in a side-by-side layout. ONE chat field shows, the
             one for SO_triageAgentMode; the other two are hidden and so not
             evaluated. Each saves only the outputs its agent has.
             A CARD CANNOT SHOW "ASKING": the page hears nothing until the run
             ends, so while the agent works the cards still show the last
             answer, or "Standing by". */
          a!cardLayout(
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            marginAbove: "STANDARD",
            contents: a!columnsLayout(
              alignVertical: "TOP", marginBelow: "NONE",
              columns: {
                a!columnLayout(width: "3X", contents: {
                  a!agentChatField(
                    showWhen: local!chatMode = "SNOWFLAKE",
                    agent: 'agent!{45136da2-b5cc-4d46-9ca4-011899849ad9}SO_AskAgentSnowflake',
                    inputs: { context: local!chatContext },
                    title: "Ask a follow-up",
                    placeholder: "Your question",
                    welcomeMessage: local!chatWelcome,
                    showSessionPicker: false,
                    height: "SHORT_PLUS",
                    shape: "SEMI_ROUNDED",
                    showBorder: true,
                    outputsSaveInto: {
                      a!save(local!chatSf, index(save!value, "snowflakeFinding", null)),
                      a!save(local!chatAt, now())
                    }
                  ),
                  a!agentChatField(
                    showWhen: local!chatMode = "DATABRICKS",
                    agent: 'agent!{be5142b0-da31-4e46-a242-d707d320d0e3}SO_AskAgentDatabricks',
                    inputs: { context: local!chatContext },
                    title: "Ask a follow-up",
                    placeholder: "Your question",
                    welcomeMessage: local!chatWelcome,
                    showSessionPicker: false,
                    height: "SHORT_PLUS",
                    shape: "SEMI_ROUNDED",
                    showBorder: true,
                    outputsSaveInto: {
                      a!save(local!chatDb, index(save!value, "databricksFinding", null)),
                      a!save(local!chatAt, now())
                    }
                  ),
                  a!agentChatField(
                    showWhen: local!chatMode = "BOTH",
                    agent: 'agent!{23fc8111-f54c-493b-9641-c112a0c945d6}SO_AskAgentBoth',
                    inputs: { context: local!chatContext },
                    title: "Ask a follow-up",
                    placeholder: "Your question",
                    welcomeMessage: local!chatWelcome,
                    showSessionPicker: false,
                    height: "SHORT_PLUS",
                    shape: "SEMI_ROUNDED",
                    showBorder: true,
                    outputsSaveInto: {
                      a!save(local!chatSf, index(save!value, "snowflakeFinding", null)),
                      a!save(local!chatDb, index(save!value, "databricksFinding", null)),
                      a!save(local!chatAt, now())
                    }
                  )
                }),
                a!columnLayout(width: "2X", contents: {
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "LESS",
                    value: a!richTextItem(text: "Sources for the latest answer", color: "#6E7885", size: "SMALL", style: "STRONG")
                  ),
                  /* One card per platform the mode uses, Snowflake first. The
                     saved output decides the state: empty or "none" is Standing
                     by, "unavailable" is No answer, anything else is Live, one
                     finding per line, "<Label>: <Headline>. <Detail>." The
                     finding is drawn as the evidence panes draw one: the label
                     small, the headline with its leading figure large, the
                     detail under it. A line with no label or no leading figure
                     shows whole. No table and no record link: for a free
                     question the table would be the agent's guess. */
                  a!forEach(
                    items: local!chatPlatforms,
                    expression: a!localVariables(
                      local!sc_isSf: fv!item = "SNOWFLAKE",
                      local!sc_raw: trim(a!defaultValue(if(local!sc_isSf, local!chatSf, local!chatDb), "")),
                      local!sc_norm: lower(trim(stripwith(local!sc_raw, "."))),
                      local!sc_state: if(
                        or(local!sc_raw = "", local!sc_norm = "none"), "STANDBY",
                        if(local!sc_norm = "unavailable", "NOANSWER", "LIVE")
                      ),
                      local!sc_time: if(a!isNullOrEmpty(local!chatAt), "", " · " & text(local!chatAt, "hh:mm")),
                      local!sc_split: if(
                        local!sc_state <> "LIVE",
                        {},
                        a!forEach(
                          items: split(substitute(local!sc_raw, char(13), ""), char(10)),
                          expression: trim(fv!item)
                        )
                      ),
                      local!sc_lines: if(
                        a!isNullOrEmpty(local!sc_split),
                        {},
                        index(local!sc_split, where(len(local!sc_split) > 0), {})
                      ),
                      a!cardLayout(
                        style: "#FFFFFF", showBorder: true, padding: "STANDARD", shape: "SEMI_ROUNDED",
                        marginBelow: "STANDARD",
                        decorativeBarPosition: "TOP",
                        decorativeBarColor: if(local!sc_isSf, "#29B5E8", "#FF3621"),
                        contents: {
                          a!sideBySideLayout(
                            alignVertical: "MIDDLE", marginBelow: "STANDARD",
                            items: {
                              a!sideBySideItem(item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: {
                                  rule!SO_snowflakeMark(showWhen: local!sc_isSf),
                                  rule!SO_databricksMark(showWhen: not(local!sc_isSf)),
                                  a!richTextItem(text: if(local!sc_isSf, " Snowflake", " Databricks"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(text: if(local!sc_isSf, " · Cortex Agent", " · Genie"), color: "#6E7885", size: "STANDARD")
                                }
                              )),
                              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                                labelPosition: "COLLAPSED", align: "END", marginBelow: "NONE",
                                tags: a!match(
                                  value: local!sc_state,
                                  equals: "LIVE", then: a!tagItem(text: "Live" & local!sc_time, backgroundColor: "#E9F5F1", textColor: "#17715B"),
                                  equals: "NOANSWER", then: a!tagItem(text: "No answer" & local!sc_time, backgroundColor: "#FCF3E3", textColor: "#96590A"),
                                  default: a!tagItem(text: "Standing by", backgroundColor: "#EEF1F5", textColor: "#4A5462")
                                )
                              ))
                            }
                          ),
                          a!richTextDisplayField(
                            showWhen: local!sc_state = "STANDBY",
                            labelPosition: "COLLAPSED",
                            value: a!richTextItem(
                              text: if(
                                local!chatMode = "BOTH",
                                if(local!sc_isSf, "Answers on trades and settlement history.", "Answers on fail predictions."),
                                "Answers on trades, settlement history and fail predictions."
                              ),
                              color: "#454F5C", size: "STANDARD"
                            )
                          ),
                          a!richTextDisplayField(
                            showWhen: local!sc_state = "NOANSWER",
                            labelPosition: "COLLAPSED",
                            value: a!richTextItem(
                              text: if(local!sc_isSf, "Snowflake", "Databricks") & " did not return an answer to this question.",
                              color: "#454F5C", size: "STANDARD"
                            )
                          ),
                          a!forEach(
                            items: local!sc_lines,
                            expression: a!localVariables(
                              local!f_line: fv!item,
                              local!f_colon: find(": ", local!f_line),
                              local!f_hasLabel: and(local!f_colon > 1, local!f_colon <= 41),
                              local!f_label: if(local!f_hasLabel, left(local!f_line, local!f_colon - 1), ""),
                              local!f_body: if(local!f_hasLabel, trim(mid(local!f_line, local!f_colon + 2, len(local!f_line))), local!f_line),
                              local!f_cut: find(". ", local!f_body),
                              local!f_head: if(
                                local!f_cut > 0,
                                left(local!f_body, local!f_cut - 1),
                                if(right(local!f_body, 1) = ".", left(local!f_body, len(local!f_body) - 1), local!f_body)
                              ),
                              local!f_detail: if(local!f_cut > 0, trim(mid(local!f_body, local!f_cut + 2, len(local!f_body))), ""),
                              local!f_top: find(" is the top driver", local!f_head),
                              local!f_first: index(split(local!f_head, " "), 1, ""),
                              local!f_isNum: and(
                                len(local!f_first) > 0,
                                len(stripwith(local!f_first, "0123456789,.%")) = 0
                              ),
                              local!f_fig: if(
                                local!f_top > 0,
                                left(local!f_head, local!f_top - 1),
                                if(local!f_isNum, local!f_first, "")
                              ),
                              local!f_rest: if(
                                local!f_fig = "",
                                local!f_head,
                                right(local!f_head, len(local!f_head) - len(local!f_fig))
                              ),
                              /* A line with no label or no figure shows whole, as written. */
                              local!f_whole: or(not(local!f_hasLabel), local!f_fig = ""),
                              a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                marginBelow: "STANDARD",
                                value: {
                                  a!richTextItem(showWhen: local!f_whole, text: local!f_line, color: "#1B2330", size: "STANDARD"),
                                  a!richTextItem(showWhen: not(local!f_whole), text: local!f_label & char(10), color: "#6E7885", size: "SMALL", style: "STRONG"),
                                  a!richTextItem(showWhen: not(local!f_whole), text: local!f_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                                  a!richTextItem(showWhen: not(local!f_whole), text: local!f_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                  a!richTextItem(showWhen: and(not(local!f_whole), local!f_detail <> ""), text: char(10) & local!f_detail, color: "#454F5C", size: "STANDARD")
                                }
                              )
                            )
                          ),
                          a!richTextDisplayField(
                            showWhen: local!sc_state = "LIVE",
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: if(local!sc_isSf, " · asked of the Cortex agent", " · asked of Genie"), color: "#6E7885", size: "SMALL")
                            }
                          )
                        }
                      )
                    )
                  )
                })
              }
            )
          )
        }
      ),

      /* ================= COLUMNS: main + rail ================= */
      a!columnsLayout(
        showWhen: local!found,
        alignVertical: "TOP",
        columns: {
          a!columnLayout(width: "AUTO", contents: {
            /* ---- 3 · TRADE & COUNTERPARTY — wholly Snowflake-served ----
               CARD-level live-read tag: every figure in this card is read live
               from Snowflake. The counterparty's 12-month fail rate additionally
               carries a FIELD-level mark because it is the one figure here the
               model reasons over. ISIN, venue and matched state come from the
               columns Scott re-synced in Designer. */
            a!cardLayout(
              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
              contents: {
                a!sideBySideLayout(
                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "TRADE & COUNTERPARTY", color: "#454F5C", size: "SMALL", style: "STRONG")
                    )),
                    a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "RIGHT",
                      tooltip: "Every figure in this card is read live from " & local!platTrade & " — trade, instrument and counterparty.",
                      value: {
                        rule!SO_snowflakeMark(showWhen: local!snowTrade),
                        rule!SO_databricksMark(showWhen: not(local!snowTrade)),
                        a!richTextItem(text: " live read", color: "#3E7396", size: "SMALL", style: "STRONG")
                      }
                    ))
                  }
                ),
                a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: "TRADE", color: "#9AA6B3", size: "SMALL", style: "STRONG")),
                a!columnsLayout(columns: {
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Trade date", val: rule!SO_fmtDayDate(value: local!tradeDate), warn: false, sub: "", showWhen: true)),
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Settles", val: rule!SO_fmtDayDate(value: local!settles), sub: "T+1", warn: false, showWhen: true)),
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Desk", val: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', "—"), warn: false, sub: "", showWhen: true)),
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Broker confirmation lag", val: local!lagText, warn: and(not(local!isResolved), not(a!defaultValue(local!lagFits, true))), sub: "", showWhen: true))
                }),
                a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: "SETTLEMENT", color: "#9AA6B3", size: "SMALL", style: "STRONG")),
                a!columnsLayout(columns: {
                  a!columnLayout(contents: rule!zz_p30railOld(key: "ISIN", val: a!defaultValue(index(local!c, local!dr_case_instrument_isin, ""), "—"), warn: false, sub: "", showWhen: true)),
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Settles at", val: a!defaultValue(index(local!c, local!dr_case_instrument_csd, ""), "—"), warn: false, sub: "", showWhen: true)),
                  a!columnLayout(contents: a!localVariables(
                    local!isMatched: index(local!c, local!dr_case_trade_isMatched, false),
                    local!matchedAt: index(local!c, local!dr_case_trade_matchedAt, null),
                    /* ============ THE MATCHED-TIME GATE — OPENED 2026-09-24 ============
                       The 2026-09-09 ruling withheld this stamp because matchedAt is
                       Snowflake BASELINE: never re-dated by a demo run, so beside a
                       cutoff-derived settlement date it renders a year-old timestamp and
                       asserts a contradiction the screen cannot resolve. The ruling also
                       named the condition that would open the gate, and it is NOT "the
                       field is populated" — it is "a stamp exists that was AUTHORED ON
                       THIS CLOCK". Phase 5 packet trades author MATCHED_AT on their
                       relative-to-now trade date, so that condition is now satisfiable.
                       WHY A RECENCY TEST AND NOT A NULL TEST: measured 2026-09-24, every
                       row on this instance has isMatched = Y, so PRESENCE DISCRIMINATES
                       NOTHING. The seventeen fixture cases carry baseline stamps spanning
                       2023-01-10 to 2025-05-02; the three packet cases carry 2026-09-23.
                       Recency is the only signal that separates them, and the margin is
                       enormous in both directions — ~16 months to the nearest baseline
                       stamp, ~1 day to the packet ones — so a 7-day window cannot be
                       tripped by baseline data and cannot miss a packet, including a
                       packet left loaded for several days. */
                    local!stampOnThisClock: and(
                      not(a!isNullOrEmpty(local!matchedAt)),
                      todate(local!matchedAt) >= today() - 7,
                      todate(local!matchedAt) <= today()
                    ),
                    a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    value: {
                      a!richTextItem(text: "Matched", color: "#6E7885", size: "SMALL"),
                      char(10),
                      /* Matched is a FACT WITH A CONSEQUENCE, so it is coloured:
                         an unmatched trade this close to cutoff is a second
                         problem on top of the predicted fail. */
                      a!richTextItem(
                        text: if(local!isMatched, "Yes", "No"),
                        color: if(local!isMatched, "#17715B", "#B3261E"),
                        style: "STRONG", size: "STANDARD"
                      ),
                      /* THE STAMP CARRIES ITS DAY WHENEVER IT IS NOT TODAY'S, and that
                         is the whole point rather than a detail. A packet trade matches
                         on its TRADE date and settles on the NEXT one, so the honest
                         stamp is usually yesterday's; rendering a bare "14:12" beside a
                         cutoff of today would assert that it matched this morning — a
                         fresh instance of exactly the contradiction the 2026-09-09
                         ruling removed. "d mmm hh:mm" is the mask already in service
                         elsewhere in this build, so it is known to render here. */
                      a!richTextItem(
                        showWhen: and(local!isMatched, local!stampOnThisClock),
                        text: "  ·  " & if(
                          todate(local!matchedAt) = today(),
                          text(local!matchedAt, "hh:mm"),
                          text(local!matchedAt, "d mmm hh:mm")
                        ),
                        color: "#454F5C", size: "SMALL"
                      ),
                      /* STILL WITHHELD on baseline and fixture rows. The state is the
                         decision-relevant half and is always shown; the stamp appears
                         only where it can be supported. */
                      a!richTextItem(
                        showWhen: not(local!isMatched),
                        text: "  ·  unmatched this close to cutoff",
                        color: "#B3261E", size: "SMALL"
                      )
                    }
                  ))),
                  /* THE INSTRUMENT NAME/TICKER LINE IS GONE FROM HERE — the
                     title row owns identity and repeating it inside a
                     settlement panel is noise. ASSET CLASS STAYS, because it is
                     a settlement fact rather than an identity one (it is what
                     decides the convention), and it now goes through
                     SO_assetClassDisplay: the inline title-casing this replaces
                     rendered "Fx_forward" and would have rendered "Etf". */
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Asset class", val: rule!SO_assetClassDisplay(assetClass: local!ac), warn: false, sub: "", showWhen: true))
                }),
                a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: "COUNTERPARTY", color: "#9AA6B3", size: "SMALL", style: "STRONG")),
                a!columnsLayout(columns: {
                  /* NAME AND REGION ARE SEPARATE LABELLED FACTS. Region was
                     riding as the Name fact's sub-line, which reads as a
                     qualifier on the name rather than as its own column. The
                     name is also the record link to SO Counterparty — accent
                     coloured, because unlike the ticker it is not the page's
                     identity and the link is the interesting thing about it. */
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    value: {
                      a!richTextItem(text: "Name", color: "#6E7885", size: "SMALL"),
                      char(10),
                      a!richTextItem(
                        text: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), "—"),
                        link: if(
                          a!isNullOrEmpty(local!cptyId),
                          null,
                          a!recordLink(recordType: local!dr_rt_counterparty, identifier: local!cptyId)
                        ),
                        linkStyle: "STANDALONE",
                        color: "#2E5A88", style: "STRONG", size: "STANDARD"
                      )
                    }
                  )),
                  a!columnLayout(contents: rule!zz_p30railOld(key: "Region", val: local!regionDisplay, warn: false, sub: "", showWhen: true)),
                  a!columnLayout(contents: rule!zz_p30railOld(
                    key: "Risk tier",
                    val: if(a!isNullOrEmpty(index(local!c, local!dr_case_counterparty_riskTier, "")), "—",
                      upper(left(index(local!c, local!dr_case_counterparty_riskTier, ""), 1)) & lower(mid(index(local!c, local!dr_case_counterparty_riskTier, ""), 2, 20))),
                    warn: index(local!c, local!dr_case_counterparty_riskTier, "") = "high", sub: "", showWhen: true)),
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    tooltip: "Live from " & local!platTrade & " — twelve-month settlement history for this counterparty.",
                    value: {
                      a!richTextItem(text: "12-mo fail rate ", color: "#6E7885", size: "SMALL"),
                      rule!SO_snowflakeMark(showWhen: local!snowTrade),
                      rule!SO_databricksMark(showWhen: not(local!snowTrade)),
                      char(10),
                      a!richTextItem(
                        text: if(a!isNullOrEmpty(index(local!c, local!dr_case_counterparty_historicalFailRate, null)), "—",
                          text(round(100 * todecimal_26r9(index(local!c, local!dr_case_counterparty_historicalFailRate, 0)), 1), "0.0") & "%"),
                        color: "#1B2330", style: "STRONG", size: "STANDARD"
                      )
                    }
                  )),
                  /* OPS CONTACT IS TWO LINES, not a name with a phone number
                     trailing it. SO_railFact renders `sub` inline after the
                     value, which is right for "Wed 9 Sep  T+1" and wrong for a
                     name followed by a full international number: the pair is
                     the longest text in the row and ran on. Built inline here
                     so the phone gets its own line at label weight — you read
                     the name, then you dial. */
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    value: {
                      a!richTextItem(text: "Ops contact", color: "#6E7885", size: "SMALL"),
                      char(10),
                      a!richTextItem(
                        text: a!defaultValue(index(local!c, local!dr_case_counterparty_opsContactName, ""), "—"),
                        color: "#1B2330", style: "STRONG", size: "STANDARD"
                      ),
                      a!richTextItem(
                        showWhen: not(a!isNullOrEmpty(index(local!c, local!dr_case_counterparty_opsContactPhone, ""))),
                        text: char(10) & index(local!c, local!dr_case_counterparty_opsContactPhone, ""),
                        color: "#454F5C", size: "SMALL"
                      )
                    }
                  ))
                })
              }
            ),

            /* ---- 4 · EXPOSURE IF FAIL — APPIAN-COMPUTED, NOT MARKED ----
               Penalty accrual and onward deliveries are computed here from
               values that happen to live in Snowflake. Marking them would claim
               Snowflake decided something it did not; the mark means
               intelligence, not residence (CLAUDE.md provenance principle). */
            a!cardLayout(
              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
              contents: {
                a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: "EXPOSURE IF FAIL", color: "#454F5C", size: "SMALL", style: "STRONG")),
                a!columnsLayout(columns: {
                  /* WHO PAYS, on a line of its own, as the ops contact's phone
                     is: SO_railFact puts `sub` after the value on the same
                     line, and "Paid by the counterparty" does not fit there.
                     Warning colour only when the fail is ours. */
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    value: {
                      a!richTextItem(text: "Penalty accrual (CSDR)", color: "#6E7885", size: "SMALL"),
                      char(10),
                      a!richTextItem(
                        text: index(local!pen, "dailyDisplay", "—"),
                        color: if(local!penOurs, "#96590A", "#1B2330"),
                        style: "STRONG", size: "STANDARD"
                      ),
                      a!richTextItem(
                        showWhen: not(a!isNullOrEmpty(local!failSide)),
                        text: char(10) & if(local!penOurs, "Paid by us", "Paid by the counterparty"),
                        color: if(local!penOurs, "#96590A", "#454F5C"), size: "SMALL"
                      )
                    }
                  )),
                  /* EXPECTED PENALTY (prompts/020): the daily accrual times the
                     days this counterparty's fails for this reason have usually
                     run late, in the daily figure's colour; the basis under it. */
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    tooltip: "Daily accrual times the days this counterparty's fails for this reason have run late, read live from "
                      & local!platTrade & "'s settlement history. An estimate; funding cost is not included.",
                    value: {
                      a!richTextItem(text: "Expected penalty", color: "#6E7885", size: "SMALL"),
                      char(10),
                      a!richTextItem(
                        text: a!defaultValue(local!expPenText, "—"),
                        color: if(local!penOurs, "#96590A", "#1B2330"),
                        style: "STRONG", size: "STANDARD"
                      ),
                      a!richTextItem(
                        showWhen: and(local!expPenHasRate, not(a!isNullOrEmpty(index(local!usual, "line", null)))),
                        text: char(10) & index(local!usual, "line", ""),
                        color: "#6E7885", size: "SMALL"
                      )
                    }
                  )),
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    value: {
                      a!richTextItem(text: "Onward deliveries", color: "#6E7885", size: "SMALL"),
                      char(10),
                      /* A PLAIN STATEMENT, not a number to re-derive — the same
                         shape SO_caseContext gives the agent. Zero is an answer
                         ("contained"), not an empty state. */
                      a!richTextItem(
                        text: if(local!onward = 0, "None next 2 cycles — contained",
                          local!onward & if(local!onward = 1, " onward sell", " onward sells") & " next 2 cycles — may cascade"),
                        color: if(local!onward = 0, "#17715B", "#B3261E"),
                        style: "STRONG", size: "STANDARD"
                      )
                    }
                  ))
                }),
                /* What this counterparty's past fails for this reason cost
                   (prompts/020), only when the figure is its own. */
                a!richTextDisplayField(
                  showWhen: and(
                    index(local!usual, "basis", "") = "COUNTERPARTY",
                    not(a!isNullOrEmpty(index(local!usual, "totalUsd", null)))
                  ),
                  labelPosition: "COLLAPSED", marginBelow: "NONE",
                  value: a!localVariables(
                    /* a name ending in s takes the apostrophe alone: "Delta Securities'" */
                    local!who: a!defaultValue(index(local!c, local!dr_case_counterparty_name, null), "This counterparty"),
                    a!richTextItem(
                      text: local!who & if(right(local!who, 1) = "s", "' ", "'s ")
                        & text(index(local!usual, "count", 0), "#,##0") & " past fails for this reason accrued about "
                        & rule!SO_fmtMoney(amount: index(local!usual, "totalUsd", null), currency: "USD eq.", compact: true)
                        & " in penalties.",
                      color: "#454F5C", size: "SMALL"
                    )
                  )
                )
              }
            ),

            /* ---- 5 · RECENT SETTLEMENT FAILS — NO TIME-WINDOW CLAIM ----
               The mockup says "last 30 days · settlement history". That window
               renders EMPTY for every counterparty: SETTLEMENT_HISTORY spans
               2023-01 to 2025-07 against a 2026 system date. The card therefore
               shows the five MOST RECENT with their real dates and claims no
               window at all (TODO decision, 2026-09-02). */
            a!cardLayout(
              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
              contents: {
                a!sideBySideLayout(
                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: a!richTextItem(
                        text: upper(index(local!c, local!dr_case_counterparty_name, "")) & " — RECENT SETTLEMENT FAILS",
                        color: "#454F5C", size: "SMALL", style: "STRONG")
                    )),
                    a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "RIGHT",
                      tooltip: "Live from " & local!platTrade & " — this counterparty's settlement history.",
                      value: {
                        rule!SO_snowflakeMark(showWhen: local!snowTrade),
                        rule!SO_databricksMark(showWhen: not(local!snowTrade)),
                        a!richTextItem(text: " live read", color: "#3E7396", size: "SMALL", style: "STRONG")
                      }
                    ))
                  }
                ),
                a!richTextDisplayField(
                  showWhen: a!isNullOrEmpty(local!recentFails),
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(
                    text: "No settled fails on record for this counterparty.",
                    color: "#6E7885", size: "STANDARD"
                  )
                ),
                a!gridField(
                  showWhen: not(a!isNullOrEmpty(local!recentFails)),
                  labelPosition: "COLLAPSED",
                  data: local!recentFails,
                  spacing: "DENSE",
                  borderStyle: "LIGHT",
                  shadeAlternateRows: false,
                  /* ============ COLUMN WIDTHS — REBALANCED 2026-09-24 ============
                     Scott's browser finding: the out-of-desk label wrapped to three
                     lines, the Instrument HEADER itself wrapped, and Value hoarded
                     width. All five columns are now RELATIVE, for two documented
                     reasons. (1) "AUTO" on a grid column does NOT absorb slack — it
                     sizes to "the length of the longest unbroken value in that
                     column", so Reason at AUTO was sized by "Insufficient" while the
                     NARROW columns beside it were free to starve. (2) The docs say
                     to AVOID mixing AUTO with weighted widths, so going relative
                     means going relative everywhere. NARROW was the other half of
                     the fault: it has NO minimum width, and a fixed column is only
                     ever "at least as wide as the longest word" — and in the
                     Instrument column the longest word was the HEADER, at ten
                     unbroken characters.
                     Budget, from the longest unbroken token each column must seat:
                     Date "Sat 5 Jul" (3) · Trade "TRD026800" (9) · Instrument header
                     "Instrument" (10) · Reason "Insufficient" (12) · Value "8.3M"
                     (4). 2X/2X/3X/4X/2X of 13X gives Reason the most and no column
                     less than ~15%.
                     GEOMETRY IS NOT VERIFIABLE FROM A SESSION (CLAUDE.md §4): what
                     is verified here is the width VALUES in the render tree. One
                     line per column at laptop width is a browser check. */
                  columns: {
                    /* "Date", not "Settled". The card is headed RECENT
                       SETTLEMENT FAILS and every row in it is a fail, so a
                       column called Settled invites the reading that these
                       ones settled. */
                    a!gridColumn(label: "Date", width: "2X", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(text: rule!SO_fmtDayDate(value: index(fv!row, local!dr_history_actualSettlementDate, null)), size: "STANDARD", color: "#1B2330"))),
                    /* EACH TRADE REF IS A RECORD LINK to SO Trade. NOTE THE
                       ACCESS CONSEQUENCE, which is real and not a defect here:
                       SO Trade carries desk row-security, so a fail on this
                       counterparty booked on another desk opens as "no access"
                       for alex.analyst. That is row security working, and the
                       link existing is what was asked for. */
                    a!gridColumn(label: "Trade", width: "2X", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(
                        text: index(fv!row, local!dr_history_tradeId, ""),
                        link: if(
                          a!isNullOrEmpty(index(fv!row, local!dr_history_tradeId, "")),
                          null,
                          a!recordLink(recordType: local!dr_rt_trade, identifier: index(fv!row, local!dr_history_tradeId, ""))
                        ),
                        linkStyle: "STANDALONE",
                        size: "STANDARD", color: "#2E5A88"))),
                    /* THE CARD SAYS WHAT IT CANNOT SEE, RATHER THAN SHOWING A
                       BLANK AND A ZERO — fixed 2026-09-24, cause measured.
                       Date, trade id and fail reason come from SO Settlement
                       History, which is NOT desk-secured, so every viewer sees
                       them. Instrument and value come through the TRADE, which
                       IS desk-secured — and a counterparty's fails are spread
                       across desks by nature. So an analyst reading a broker's
                       history legitimately cannot read most of these trades.
                       MEASURED on the same case, same five rows, two identities:
                       sam.supervisor saw "ALV GY / 2.7M EUR" where alex.analyst
                       saw "— / 0". The dash was survivable; the ZERO was not —
                       it is a fabricated number in a value column, and a reader
                       has no way to tell it from a real zero. Nothing
                       distinguishes absent from invisible unless the screen says
                       so (CLAUDE.md §4), so now it says so.
                       FORM CHOSEN, and why it is this one rather than a count
                       line: for an analyst EVERY row here is usually
                       out-of-desk, so collapsing them into "5 fails you cannot
                       see" would throw away the dates and reasons she CAN see —
                       and the reason mix is the card's entire argument, the
                       thing the summary line beneath it computes. Per-row
                       labelling keeps the argument intact and hides only the two
                       cells that are genuinely unreadable.
                       preventWrapping stays OFF on this cell. The phrase is short
                       now, so it no longer needs the room — but truncation hides
                       content where wrapping only reflows it, and this is the one
                       cell whose whole job is to say something the reader cannot
                       otherwise know.
                       LABEL SHORTENED to "Other desk" 2026-09-24 (Scott, browser):
                       "outside your desk view" wrapped to THREE lines in a NARROW
                       column. The explanation it carried did not just disappear with
                       it — it moved into the card's summary line below, which now
                       names the hidden rows explicitly when there are any. A terse
                       in-cell label is only honest while something else carries the
                       full framing. */
                    a!gridColumn(label: "Instrument", width: "3X", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: if(
                        and(a!isNullOrEmpty(index(fv!row, local!dr_history_trade_instrument_ticker, null)), a!isNullOrEmpty(index(fv!row, local!dr_history_trade_notional, null))),
                        a!richTextItem(text: "Other desk", size: "SMALL", color: "#6E7885"),
                        a!richTextItem(text: a!defaultValue(index(fv!row, local!dr_history_trade_instrument_ticker, ""), "—"), size: "STANDARD", color: "#1B2330", style: "STRONG")
                      ))),
                    a!gridColumn(label: "Reason", width: "4X", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: a!richTextItem(
                        text: index(rule!SO_failReasonDisplay(failReason: index(fv!row, local!dr_history_failReason, ""), short: false), "label", "—"),
                        size: "STANDARD", color: "#454F5C"))),
                    /* NEVER A FABRICATED ZERO. The old form defaulted a null
                       notional to 0 and then FORMATTED it, so an unreadable
                       trade rendered as a real-looking "0" in a money column.
                       A value the viewer cannot read is an em dash — the null
                       convention already used across these screens — and the
                       instrument cell beside it says why. */
                    a!gridColumn(label: "Value", width: "2X", align: "END", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                      value: if(
                        a!isNullOrEmpty(index(fv!row, local!dr_history_trade_notional, null)),
                        a!richTextItem(text: "—", size: "STANDARD", color: "#6E7885"),
                        a!richTextItem(
                          text: rule!SO_fmtMoney(amount: index(fv!row, local!dr_history_trade_notional, 0), currency: index(fv!row, local!dr_history_trade_currency, ""), compact: true),
                          size: "STANDARD", color: "#1B2330")
                      )))
                  }
                ),
                /* The line that makes the table an ARGUMENT rather than a list:
                   how many of these fails share this case's predicted reason. */
                a!richTextDisplayField(
                  showWhen: not(a!isNullOrEmpty(local!recentFails)),
                  labelPosition: "COLLAPSED",
                  value: a!localVariables(
                    local!same: sum(a!forEach(
                      items: local!recentFails,
                      expression: if(index(fv!item, local!dr_history_failReason, "") = index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', ""), 1, 0)
                    )),
                    /* THE HIDDEN-ROW COUNT, added 2026-09-24 with the "Other desk"
                       label. The in-cell phrase used to be self-explanatory
                       ("outside your desk view"); shortening it for width would have
                       left the card terse ABOUT THE ONE THING IT EXISTS TO BE EXPLICIT
                       ABOUT — that nothing distinguishes absent from invisible unless
                       the screen says so (CLAUDE.md §4). The framing moved here rather
                       than disappearing. Counted with the SAME test the Instrument cell
                       uses, so the number always equals the number of "Other desk"
                       labels the reader can see. */
                    local!hidden: sum(a!forEach(
                      items: local!recentFails,
                      expression: if(and(a!isNullOrEmpty(index(fv!item, local!dr_history_trade_instrument_ticker, null)), a!isNullOrEmpty(index(fv!item, local!dr_history_trade_notional, null))), 1, 0)
                    )),
                    {
                      a!richTextItem(text: count(local!recentFails) & " most recent · ", color: "#6E7885", size: "SMALL"),
                      a!richTextItem(
                        text: local!same & " of " & count(local!recentFails) & " on " & lower(index(local!fr, "label", "")),
                        color: if(local!same > 0, "#B3261E", "#6E7885"), size: "SMALL", style: "STRONG"),
                      a!richTextItem(
                        text: if(local!same > 0, " — consistent with the predicted reason on this case", " — a different pattern from this case"),
                        color: "#6E7885", size: "SMALL"),
                      /* char(10) rides INSIDE the conditional item's text, so a case
                         with nothing hidden gets no stray blank line. */
                      a!richTextItem(
                        showWhen: local!hidden > 0,
                        text: char(10) & local!hidden & " of " & count(local!recentFails)
                          & " are booked on other desks — their dates and reasons are shown, their instrument and value are not yours to read.",
                        color: "#6E7885", size: "SMALL")
                    }
                  )
                )
              }
            )
          }),
          a!columnLayout(width: "MEDIUM_PLUS", contents: {
            /* ---- 7b · TIMING — two native bars on one shared scale ----
               Not shown on a resolved case: the RESOLUTION card carries the
               timing there, from the stored times and not from the clock. */
            a!cardLayout(
              showWhen: not(local!isResolved),
              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
              contents: {
                a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: "TIMING", color: "#454F5C", size: "SMALL", style: "STRONG")),
                a!richTextDisplayField(
                  showWhen: local!isPast,
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: {
                    a!richTextItem(text: "Past cutoff", color: "#B3261E", style: "STRONG", size: "STANDARD"),
                    a!richTextItem(text: " — fail management, not remediation.", color: "#1B2330", size: "STANDARD")
                  }
                ),
                rule!zz_p30railOld(showWhen: local!isPast, key: "Broker confirmation lag", val: local!lagText, warn: false, sub: ""),
                a!progressBarField(
                  showWhen: not(local!isPast),
                  label: "Remaining to cutoff   " & index(local!co, "countdown", ""),
                  labelPosition: "ABOVE",
                  percentage: tointeger(max({ 0, min({ 100, tointeger(round(100 * local!hrsLeft /_26r9 local!scaleMax, 0)) }) })),
                  color: index(local!co, "color", "#2E5A88"), style: "THIN", showPercentage: false, marginBelow: "STANDARD"
                ),
                a!progressBarField(
                  showWhen: not(local!isPast),
                  label: "Broker confirmation lag   " & local!lagText,
                  labelPosition: "ABOVE",
                  percentage: tointeger(max({ 0, min({ 100, tointeger(round(100 * local!lag /_26r9 local!scaleMax, 0)) }) })),
                  color: "#96590A", style: "THIN", showPercentage: false, marginBelow: "STANDARD"
                ),
                a!richTextDisplayField(
                  showWhen: not(local!isPast),
                  labelPosition: "COLLAPSED",
                  value: if(
                    a!isNullOrEmpty(local!lagFits),
                    a!richTextItem(text: "Timing cannot be assessed — the trade has no confirmation lag or no cutoff recorded.", color: "#6E7885", size: "STANDARD"),
                    if(
                      local!lagFits,
                      {
                        a!richTextItem(text: "Fits the window", color: "#17715B", style: "STRONG", size: "STANDARD"),
                        a!richTextItem(
                          text: " — confirmation takes " & text(round(local!lag, 1), "0.0") & "h against "
                            & text(round(local!hrsLeft, 1), "0.0") & "h remaining, completing about "
                            & text(round(local!hrsLeft - local!lag, 1), "0.0") & "h before cutoff.",
                          color: "#1B2330", size: "STANDARD")
                      },
                      {
                        a!richTextItem(text: "Does not fit the window", color: "#B3261E", style: "STRONG", size: "STANDARD"),
                        a!richTextItem(
                          text: " — confirmation takes " & text(round(local!lag, 1), "0.0") & "h against only "
                            & text(round(local!hrsLeft, 1), "0.0") & "h remaining, so the remediation cannot complete before cutoff.",
                          color: "#1B2330", size: "STANDARD")
                      }
                    )
                  )
                )
              }
            ),

            /* ---- 6 · ACTIVITY — the audit trail: events, and the notes people wrote ----
               In the rail under Timing from prompts/014 (it was at the foot of the
               main column); each entry is a chip beside wrapping text, so it
               reflows in the narrower column. */
            a!cardLayout(
              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
              contents: {
                a!richTextDisplayField(labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: "ACTIVITY", color: "#454F5C", size: "SMALL", style: "STRONG")),
                a!richTextDisplayField(
                  showWhen: a!isNullOrEmpty(local!activity),
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(text: "No activity recorded on this case yet.", color: "#6E7885", size: "STANDARD")
                ),
                a!forEach(
                  items: local!activity,
                  expression: a!localVariables(
                    /* WHO acted. An event with no user is the platform acting —
                       the triage lane runs unattended — so it is attributed to
                       the system or the agent rather than silently to nobody.
                       The AI chip is the same governance mark the assessment
                       card carries: machine-authored entries say so. */
                    /* ATTRIBUTION IS BY EVENT TYPE, not by keyword search on
                       the event name. The substring version got two of the
                       seven types wrong: "Straight-Through Resolution" and
                       "Escalated" are AGENT DECISIONS and were being chipped
                       SYS, which credits the machine's judgement to plumbing.
                       The rule, in one line: anything a person did is USR;
                       otherwise the three decision types are AI and the
                       mechanical writes (Case Created) are SYS. A note is
                       always a person's, so it is USR under the writer's name. */
                    local!noUser: a!isNullOrEmpty(index(fv!item, "user", null)),
                    /* A MESSAGE (prompts/017): sent by a process SYS, sent by a
                       person USR under the name, received EXT, a neutral chip of
                       its own. "Read message" opens its body under the entry. */
                    local!msgId: tointeger(a!defaultValue(index(fv!item, "msgId", 0), 0)),
                    local!isMsg: local!msgId > 0,
                    local!isExt: and(local!isMsg, tostring(index(fv!item, "direction", "")) = "RECEIVED"),
                    local!isOpen: and(local!isMsg, contains(local!openMsgs, local!msgId)),
                    local!isAgent: and(
                      local!noUser,
                      contains(
                        { "Agent Triage Complete", "Straight-Through Resolution", "Escalated" },
                        index(fv!item, "title", "")
                      )
                    ),
                    a!sideBySideLayout(
                      alignVertical: "TOP",
                      marginBelow: "STANDARD",
                      items: {
                        a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                          labelPosition: "COLLAPSED",
                          tags: a!tagItem(
                            text: if(local!isAgent, "AI", if(local!isExt, "EXT", if(local!noUser, "SYS", "USR"))),
                            backgroundColor: if(local!isAgent, "#E7F0F6", if(local!isExt, "#F2EEE6", if(local!noUser, "#ECEFF3", "#E4EDE6"))),
                            textColor: if(local!isAgent, "#3E7396", if(local!isExt, "#5F5647", if(local!noUser, "#4A5462", "#17715B")))
                          )
                        )),
                        a!sideBySideItem(item: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!item, "title", "Event"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                            a!richTextItem(
                              text: "   " & text(index(fv!item, "at", null), "d mmm hh:mm")
                                & if(local!noUser, "", "  ·  " & user(index(fv!item, "user", null), "firstName") & " " & user(index(fv!item, "user", null), "lastName")),
                              color: "#6E7885", size: "SMALL"),
                            a!richTextItem(
                              showWhen: not(a!isNullOrEmpty(index(fv!item, "detail", ""))),
                              text: char(10) & index(fv!item, "detail", ""),
                              color: "#454F5C", size: "SMALL"),
                            a!richTextItem(showWhen: local!isMsg, text: char(10)),
                            a!richTextItem(
                              showWhen: local!isMsg,
                              text: {
                                if(local!isOpen, "Hide message ", "Read message "),
                                a!richTextIcon(icon: if(local!isOpen, "angle-up", "angle-down"))
                              },
                              link: a!dynamicLink(saveInto: a!save(
                                local!openMsgs,
                                if(
                                  local!isOpen,
                                  difference(local!openMsgs, tointeger({ local!msgId })),
                                  append(local!openMsgs, local!msgId)
                                )
                              )),
                              linkStyle: "STANDALONE",
                              size: "SMALL", style: "STRONG"),
                            a!richTextItem(
                              showWhen: and(local!isOpen, tostring(index(fv!item, "kind", "")) = "STOCK_LOAN_NOTE"),
                              text: char(10) & "Drafted by SO Triage Agent",
                              color: "#3E7396", size: "SMALL", style: "STRONG"),
                            a!richTextItem(
                              showWhen: local!isOpen,
                              text: char(10) & index(fv!item, "body", ""),
                              color: "#1B2330", size: "SMALL")
                          }
                        ))
                      }
                    )
                  )
                )
              }
            )
          })
        }
      )
    }
  )
)
