/*
 * SO_analystWatchlist — the settlement analyst's pre-settlement queue.
 * Display target: mockups/analyst_watchlist.html (v5, banked 2026-09-23).
 * Data: live record reads only; every figure on this screen is computed.
 *
 * WHAT v5 CHANGED. The flat open-queue grid became THREE stacked queues —
 * NEEDS YOUR ACTION, ESCALATED, CLEARED THIS BATCH — with a Latest scoring
 * batch band between the KPI strip and the queues. The rail is unchanged.
 * TWO QUEUES SHOW. The third, CLEARED THIS BATCH, was hidden by hand on
 * 2026-10-23 and ruled hidden on 2026-11-12. FROM 2026-12-17 (prompts/025) ITS
 * LIST OPENS UNDER THE BAND instead (Scott: "we want the card back but maybe it
 * should be expandable or collapsible underneath the cleared trades banner").
 * The band ends with "Show the N cleared trades"; the list opens directly under
 * the band and above the two queues, closed when the page loads. Its line says
 * how many the model scored low (no case opened), how many the agent released,
 * how many an analyst closed and how many went through with no analyst. The
 * band's words keep the two apart: "N scored low by <platform>" and "N released
 * by the agent". The old card at the foot of the queues is gone.
 *
 * THE GRID FITS ITS WIDTH (prompts/032, 2026-12-18). Scott: the grid scrolled
 * sideways. The Fail risk and Agent cells had preventWrapping with their bar
 * after a line break, which pulls the bar onto the number's line and makes the
 * cell one long unbroken line; without it each bar sits on its own line. Every
 * column of both queues is on a relative width, budgeted from the longest word
 * it must seat (the note at the Needs your action grid).
 *
 * NEEDS YOUR ACTION IS ORDERED BY PRIORITY (2026-11-13). Rows still inside
 * their window come first, highest SO_casePriority first, ties by the earliest
 * cutoff. Rows already past cutoff come after them: SO_casePriority gives a
 * past row the highest urgency, so a plain priority sort would put realized
 * fails above the work that can still be prevented. The Escalated queue keeps
 * its cutoff order.
 *
 * DESK SCOPING IS NOT IMPLEMENTED HERE AND MUST NOT BE. Record-level security
 * on SO Trade and SO Settlement Case already restricts SO Analysts to their
 * desk and lets SO Supervisors see every row, so this interface contains no
 * desk filter, no desk condition and no mention of a desk in any query. What
 * each persona sees is a property of the record type, inherited
 * (appian-supplemental §12). THE BATCH QUERY READS SO TRADE, NOT SO TRADE
 * PREDICTIONS, FOR EXACTLY THIS REASON: security is defined on the Trade, so
 * anchoring the batch there makes the band desk-scoped by construction rather
 * than by a filter this screen would have to be trusted to keep correct.
 *
 * ONE DEFINITION OF "OPEN", SHARED BY THE KPI AND THE QUEUES. local!openStatuses
 * is the five open statuses; local!caseRows is that query and nothing else.
 * The open-fails KPI counts it; the two case queues PARTITION it (escalated /
 * not escalated). They therefore agree by construction — the KPI cannot drift
 * from the rows beneath it, because it is not computed separately.
 *
 * ONE DEFINITION OF "THE BATCH". local!batchTrades is SO Trade filtered to the
 * reserved TRD9 packet range — the same predicate the demo console uses for its
 * "demo trades" count, so console and watchlist cannot disagree about what is
 * loaded. local!hasBatch governs three things at once: the band, the cleared
 * queue, and the straight-through KPI. With no run loaded all three say nothing
 * rather than saying zero (see the no-run note on the band).
 *
 * THE REFRESH BEAT. local!caseRows and local!batchTrades carry refreshInterval
 * 0.5 (30 seconds, the platform's shortest permitted interval) with
 * refreshAlways, so the queues pick up feed-created cases with no user
 * interaction and no browser reload — the Act 1 moment. local!lastRead watches
 * caseRows and carries the interval too, because a refresh returning identical
 * data would otherwise leave the timestamp stale.
 * NOTE: a variable with refreshInterval CANNOT be saved into, which is why the
 * selection and the view-all toggle live in separate plain locals.
 *
 * PROVENANCE. The marks are rendered by rule!SO_snowflakeMark and
 * rule!SO_databricksMark and by nothing else on this screen; at each place the
 * mode decides which one shows (prompts/012). They mark INTELLIGENCE only — the model's predicted
 * reason and fail probability, the value-at-risk aggregate, the scoring batch
 * itself, and the "cleared by Snowflake scoring" disposition. Trade id,
 * counterparty and notional are Snowflake-RESIDENT and carry no mark.
 * FROM 2026-12-17 (prompts/021) THE LOGO SHOWS IN TWO PLACES ONLY, where the
 * platform's AI output is: the legend above the first grid and the preview
 * rail's Risk profile heading. The top line, the value-at-risk tile, the
 * scoring batch band and the cleared rows keep their words and their tooltips
 * and lose the logo (Scott: "one or two logos for snowflake/databricks where
 * appropriate...likely where their AI output is").
 *
 * THE TWO VERBS IN THE CLEARED LIST STAY DISTINCT, AND THAT IS THE POINT OF
 * THE LIST. "Scored low risk, no case" means the model scored the trade below
 * the case threshold and NOTHING ELSE HAPPENED — no case, no agent, no analyst.
 * "<disposition> · agent" means a case existed and the agent released it
 * straight through; "<disposition> · analyst" means a person closed it.
 * Rendering scored-low trades as agent activity would inflate the agent's
 * apparent work by the whole background packet, which is the opposite of the
 * governance argument (prompts/025 keeps the band's words apart the same way).
 *
 * DATA MODE (prompts/011, 2026-12-12): every trade, instrument, counterparty and
 * prediction reference comes from rule!SO_dataRef for the mode read once from
 * rule!SO_dataMode, and the mode goes to SO_watchlistPreviewRail. The batch reads
 * its trades and their predictions in two queries joined by trade id, because in
 * BOTH mode they are on different platforms. A mark shows only where the value is
 * read from Snowflake (local!snowPred, local!snowTrade); labels and tooltips name
 * the platform read.
 */
a!localVariables(
  local!dataMode: rule!SO_dataMode(),
  /* PROVENANCE FOLLOWS THE DATA MODE (prompts/011): the Snowflake mark goes only on
     values read from Snowflake. Predictions and the scoring that clears a trade are
     Snowflake in SNOWFLAKE mode only; notional (value at risk) in SNOWFLAKE and BOTH.
     From 2026-12-14 (prompts/012) a value read from Databricks carries the
     Databricks mark in the same place, so exactly one mark shows. */
  local!snowPred: local!dataMode = "SNOWFLAKE",
  local!snowTrade: local!dataMode <> "DATABRICKS",
  local!platPred: if(local!snowPred, "Snowflake", "Databricks"),
  local!dr_case_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
  local!dr_case_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
  local!dr_case_trade_direction: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.direction"),
  local!dr_case_trade_quantity: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!dr_case_trade_expectedSettlementDate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.expectedSettlementDate"),
  local!dr_case_trade_brokerConfirmationLagHrs: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.brokerConfirmationLagHrs"),
  local!dr_case_instrument_ticker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
  local!dr_case_instrument_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.name"),
  local!dr_case_instrument_assetClass: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
  local!dr_case_counterparty_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
  local!dr_case_counterparty_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.riskTier"),
  local!dr_case_counterparty_historicalFailRate: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.historicalFailRate"),
  local!dr_case_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.failProbability"),
  local!dr_case_prediction_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.riskTier"),
  local!dr_case_prediction_scoredAt: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.scoredAt"),
  local!dr_rt_trade: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.trade"),
  local!dr_trade_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.tradeId"),
  local!dr_trade_direction: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.direction"),
  local!dr_trade_quantity: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.quantity"),
  local!dr_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.notional"),
  local!dr_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.currency"),
  local!dr_trade_instrument_ticker: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.instrument.ticker"),
  local!dr_trade_instrument_assetClass: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.instrument.assetClass"),
  local!dr_trade_counterparty_name: rule!SO_dataRef(dataMode: local!dataMode, key: "trade.counterparty.name"),
  local!dr_rt_prediction: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.prediction"),
  local!dr_prediction_tradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.tradeId"),
  local!dr_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.failProbability"),
  local!dr_prediction_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.riskTier"),
  local!dr_prediction_scoredAt: rule!SO_dataRef(dataMode: local!dataMode, key: "prediction.scoredAt"),
  /* The five open statuses. isOpen in SO_statusDisplay is the same definition;
     this list exists because a query filter needs literals, not a rule call. */
  local!openStatuses: {"New", "Agent Triage", "Pending Analyst", "In Remediation", "Escalated"},
  /* NEEDS YOUR ACTION is this set MINUS Escalated, expressed as the isEscalated
     partition below rather than as a second literal list, so the two queues
     cannot drift apart or double-count a status. */
  local!resolvedStatuses: {"Resolved - Straight Through", "Resolved - Analyst"},
  /* How many rows NEEDS YOUR ACTION shows before the view-all footer: the
     first rows of the queue's order, which from 2026-11-13 is priority, not
     nearest cutoff (the local keeps its name from the cutoff order). The
     mockup showed four nearest cutoffs of twelve; SIX was ruled on 2026-09-24
     after the persona pass measured the demo hero landing 4th of 9 by cutoff —
     visible, but the last row before the footer, with three standing fixtures
     ahead of it and no headroom if a fourth is ever added nearer. Six restores
     two rows of margin without turning the queue back into the flat list the
     v5 mockup replaced. The footer copy reads this local, so the number and the
     words it prints cannot drift apart. */
  local!nearest: 6,

  local!caseRows: a!refreshVariable(
    value: a!queryRecordType(
      recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
      fields: {
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote',
      /* prompts/040: the preview panel's two lines, read with the row. */
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason',
      local!dr_case_trade_notional,
      local!dr_case_trade_currency,
      local!dr_case_trade_direction,
      local!dr_case_trade_quantity,
      local!dr_case_trade_expectedSettlementDate,
      local!dr_case_trade_brokerConfirmationLagHrs,
      local!dr_case_instrument_ticker,
      local!dr_case_instrument_name,
      local!dr_case_instrument_assetClass,
      local!dr_case_counterparty_name,
      local!dr_case_counterparty_riskTier,
      local!dr_case_counterparty_historicalFailRate,
      local!dr_case_prediction_failProbability,
      local!dr_case_prediction_riskTier,
      local!dr_case_prediction_scoredAt
      },
      filters: a!queryFilter(
        field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
        operator: "in",
        value: local!openStatuses
      ),
      pagingInfo: a!pagingInfo(
        startIndex: 1,
        batchSize: 500,
        sort: a!sortInfo(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', ascending: true)
      )
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),

  local!lastRead: a!refreshVariable(
    value: now(),
    refreshOnVarChange: local!caseRows,
    refreshInterval: f#0.5
  ),

  /* THE BATCH. Anchored on SO Trade so desk security applies (header note), and
     filtered on the reserved TRD9 packet range — the same predicate the demo
     console uses to count demo trades. A run that is loaded is in this range by
     construction; a baseline trade never is (every baseline id is TRD0*). */
  local!batchTrades: a!refreshVariable(
    value: a!queryRecordType(
      recordType: local!dr_rt_trade,
      fields: {
        local!dr_trade_tradeId,
        local!dr_trade_direction,
        local!dr_trade_quantity,
        local!dr_trade_notional,
        local!dr_trade_currency,
        local!dr_trade_instrument_ticker,
        local!dr_trade_instrument_assetClass,
        local!dr_trade_counterparty_name
      },
      filters: a!queryFilter(
        field: local!dr_trade_tradeId,
        operator: "starts with",
        value: "TRD9"
      ),
      pagingInfo: a!pagingInfo(
        startIndex: 1,
        batchSize: 100,
        sort: a!sortInfo(field: local!dr_trade_tradeId, ascending: true)
      )
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),
  /* THE BATCH'S PREDICTIONS, on the platform the data mode reads predictions from
     (prompts/011). A separate query joined by trade id, because in BOTH mode the
     trade is read from Snowflake and its prediction from Databricks, and no one
     relationship crosses the two. Only predictions of trades in local!batchTrades
     are used, so desk security still comes from the trade query. */
  local!batchPreds: a!refreshVariable(
    value: a!queryRecordType(
      recordType: local!dr_rt_prediction,
      fields: {
        local!dr_prediction_tradeId,
        local!dr_prediction_failProbability,
        local!dr_prediction_riskTier,
        local!dr_prediction_scoredAt
      },
      filters: a!queryFilter(
        field: local!dr_prediction_tradeId,
        operator: "starts with",
        value: "TRD9"
      ),
      pagingInfo: a!pagingInfo(
        startIndex: 1,
        batchSize: 100,
        sort: a!sortInfo(field: local!dr_prediction_tradeId, ascending: true)
      )
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),
  local!batchPredIds: a!forEach_26r10(items: local!batchPreds, expression: tostring(fv!item[local!dr_prediction_tradeId])),

  /* The batch's RESOLVED cases. Scoped by trade id rather than by a date, so it
     cannot include a standing resolved case and cannot miss a batch case that
     resolved either side of midnight. */
  local!batchResolved: a!refreshVariable(
    value: a!queryRecordType(
      recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
      fields: {
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn'
      },
      filters: {
        a!queryFilter(
          field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
          operator: "starts with",
          value: "TRD9"
        ),
        a!queryFilter(
          field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
          operator: "in",
          value: local!resolvedStatuses
        )
      },
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 100)
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),

  /* ---------------------------------------------------------------------------
     THE NEXT STEP'S FACTS (prompts/030). A case can have a plan only if it
     stores a short quantity and a stock-loan note (SO_planForCase's first two
     conditions); for those cases, and only those, the messages and the Plan
     Approved events are read here in one query each, never one per row. The
     id list is never empty in a filter: {-1} stands in for none, because a
     validator evaluates both branches of an if.
     --------------------------------------------------------------------------- */
  local!planCandIds: tointeger(a!flatten(a!forEach_26r10(
    items: local!caseRows,
    expression: if(
      and(
        a!defaultValue(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'], 0) > 0,
        trim(a!defaultValue(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote'], "")) <> ""
      ),
      { fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'] },
      {}
    )
  ))),
  local!planQueryIds: if(a!isNullOrEmpty(local!planCandIds), { -1 }, local!planCandIds),
  local!planMsgs: a!refreshVariable(
    value: a!queryRecordType(
      recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
      fields: { 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn' },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "in", value: local!planQueryIds),
          a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', operator: "in", value: { "SELLER_REPLY", "STOCK_LOAN_REPLY" })
        }
      ),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500, sort: a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', ascending: false))
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),
  local!planEvents: a!refreshVariable(
    value: a!queryRecordType(
      recordType: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
      fields: { 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp' },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "in", value: local!planQueryIds),
          a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId', operator: "=", value: 8)
        }
      ),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500, sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false))
    ).data,
    refreshInterval: f#0.5,
    refreshAlways: true
  ),

  /* ---------------------------------------------------------------------------
     ENRICHMENT. One map per case carrying everything the queues, the KPIs and
     the preview rail need, so each display rule runs ONCE per row rather than
     once per consumer. Record rows are NOT keyed by plain field name —
     index(row, "tradeId", ...) silently returns the default (MEASURED) — so
     every read below is a fully qualified bracket reference.
     --------------------------------------------------------------------------- */
  local!rows: a!forEach_26r10(
    items: local!caseRows,
    expression: a!localVariables(
      local!ac: fv!item[local!dr_case_instrument_assetClass],
      local!prob: fv!item[local!dr_case_prediction_failProbability],
      local!cutoff: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs'],
      local!tid: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'],
      local!status: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status'],
      local!reason: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason'],
      local!remed: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation'],
      local!scored: fv!item[local!dr_case_prediction_scoredAt],
      local!co: rule!SO_cutoffDisplay(cutoffTs: local!cutoff, asOf: local!lastRead),
      local!st: rule!SO_statusDisplay(status: local!status),
      local!fr: rule!SO_failReasonDisplay(failReason: local!reason, short: false),
      local!qty: rule!SO_quantityDisplay(quantity: fv!item[local!dr_case_trade_quantity], assetClass: local!ac),
      local!pri: rule!SO_casePriority(failProbability: local!prob, cutoffTs: local!cutoff),
      local!band: rule!SO_priorityBand(priority: local!pri),
      /* status goes in because the LANE is a stored decision, not a
         re-derivation from the score: a counterparty-default case can score
         high and still be escalated by reason override. */
      local!ar: rule!SO_autoReleaseDisplay(confidenceScore: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore'], status: local!status),
      local!lag: todecimal_26r9(fv!item[local!dr_case_trade_brokerConfirmationLagHrs]),
      local!hrsLeft: index(local!co, "hoursRemaining", null),
      local!isPast: index(local!co, "isPast", false),
      local!hasScore: index(local!ar, "hasScore", false),
      local!score: index(local!ar, "score", 0),
      local!gate: index(local!ar, "gate", 80),
      /* A row belongs to the loaded packet if its trade sits in the reserved
         TRD9 range — the same test the batch query uses. Until 2026-11-13 the
         Trade column showed the packet's scoring time beside these rows' trade
         ids. It had no label and appeared on those rows only, so it read as a
         mistake, and it was removed. The Latest scoring batch band still shows
         that time, once, with its label. */
      local!isBatch: and(not(a!isNullOrEmpty(local!tid)), left(local!tid, 4) = "TRD9"),
      /* The agent cell. Three shapes, keyed to what the record actually holds:
         a score with the case still in the analyst's hands (HELD), a
         remediation already in flight (PROPOSED), or a case triage has not
         reached yet (no score at all). prompts/048: a fourth, NO_ANSWER: no
         score on a case that is past triage, because the agent gave no answer
         on either try and the case went to a person. */
      local!agentShape: if(
        not(local!hasScore),
        if(contains({ "New", "Agent Triage", "" }, tostring(local!status)), "UNSCORED", "NO_ANSWER"),
        if(local!status = "In Remediation", "PROPOSED", "HELD")
      ),
      /* The words under a held score, now the Agent cell's tooltip there. */
      local!heldWords: if(index(local!ar, "cleared", false), "at or above the " & local!gate & " release gate", "below the " & local!gate & " release gate"),
      /* NEXT STEP (prompts/030): SO_caseNextStep from the facts this row holds,
         so no query runs per row. The plan's messages and approval come from
         local!planMsgs and local!planEvents, read once above. Facts that only
         word the case screen's sentences (disposition, names, penalty) are not
         passed: they decide no state of an open case. Escalated rows keep their
         Status column and are not asked. */
      local!cid: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
      local!shortQ: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'],
      local!planCand: and(
        a!defaultValue(local!shortQ, 0) > 0,
        trim(a!defaultValue(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote'], "")) <> ""
      ),
      local!myMsgs: if(
        local!planCand,
        a!flatten(a!forEach_26r10(items: local!planMsgs, expression: if(fv!item['recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId'] = local!cid, { fv!item }, {}))),
        {}
      ),
      local!myReplies: a!flatten(a!forEach_26r10(items: local!myMsgs, expression: if(fv!item['recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind'] = "STOCK_LOAN_REPLY", { fv!item }, {}))),
      local!hasSellerReply: count(a!flatten(a!forEach_26r10(items: local!myMsgs, expression: if(fv!item['recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind'] = "SELLER_REPLY", { 1 }, {})))) > 0,
      local!myApprovals: if(
        local!planCand,
        a!flatten(a!forEach_26r10(items: local!planEvents, expression: if(fv!item['recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId'] = local!cid, { fv!item }, {}))),
        {}
      ),
      local!ns: if(
        local!status = "Escalated",
        null,
        rule!SO_caseNextStep(
          caseId: null,
          facts: a!map(
            status: local!status,
            failProbability: local!prob,
            scored: not(a!isNullOrEmpty(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore'])),
            hasPlan: and(local!planCand, local!hasSellerReply),
            shortQuantity: local!shortQ,
            approvedAt: index(index(local!myApprovals, 1, null), 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', null),
            replyAt: index(index(local!myReplies, 1, null), 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null),
            asOf: local!lastRead
          )
        )
      ),
      a!map(
        caseId: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
        caseRef: "SO-" & fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'],
        tradeId: local!tid,
        desk: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk'],
        direction: fv!item[local!dr_case_trade_direction],
        sideLabel: if(fv!item[local!dr_case_trade_direction] = "BUY", "B", "S"),
        sideColor: if(fv!item[local!dr_case_trade_direction] = "BUY", "#17715B", "#4A5462"),
        ticker: fv!item[local!dr_case_instrument_ticker],
        instrumentName: fv!item[local!dr_case_instrument_name],
        assetClass: local!ac,
        counterparty: fv!item[local!dr_case_counterparty_name],
        /* COUNTERPARTIES.RISK_TIER is stored lower-case while
           TRADE_PREDICTIONS.RISK_TIER is capitalised (MEASURED). One mapping
           rule, so one screen never shows both casings. */
        cptyRiskTier: rule!SO_riskTierDisplay(riskTier: fv!item[local!dr_case_counterparty_riskTier]),
        cptyFailRate: fv!item[local!dr_case_counterparty_historicalFailRate],
        notional: todecimal_26r9(fv!item[local!dr_case_trade_notional]),
        currency: fv!item[local!dr_case_trade_currency],
        /* The amount in USD, for totals only. Every total that adds amounts across
           currencies adds THIS, never notional (project rule: cross-currency totals
           go through SO_fxToUsd). The row's own display stays in its own currency. */
        usd: rule!SO_fxToUsd(amount: fv!item[local!dr_case_trade_notional], currency: fv!item[local!dr_case_trade_currency]),
        valueDisplay: rule!SO_fmtMoney(amount: fv!item[local!dr_case_trade_notional], currency: fv!item[local!dr_case_trade_currency], compact: true),
        valueFull: rule!SO_fmtMoney(amount: fv!item[local!dr_case_trade_notional], currency: fv!item[local!dr_case_trade_currency], compact: false),
        quantityDisplay: index(local!qty, "display", ""),
        hasQuantity: index(local!qty, "hasQuantity", false),
        /* Probability as a percentage, never the stored 0-1 decimal. */
        probPct: if(a!isNullOrEmpty(local!prob), null, tointeger(round_26r11(100 * local!prob, 0))),
        probDisplay: if(a!isNullOrEmpty(local!prob), "—", tointeger(round_26r11(100 * local!prob, 0)) & "%"),
        riskTier: fv!item[local!dr_case_prediction_riskTier],
        tierColor: a!match(
          value: fv!item[local!dr_case_prediction_riskTier],
          equals: "Critical", then: "#B3261E",
          equals: "High", then: "#96590A",
          default: "#4A5462"
        ),
        scoredAt: local!scored,
        isBatch: local!isBatch,
        failReason: local!reason,
        failReasonLabel: index(local!fr, "label", ""),
        failReasonNote: index(local!fr, "note", ""),
        remediation: local!remed,
        /* prompts/040: what the preview panel's "Why" and "Appian's rule"
           lines show, as triage stored them. */
        sellerFinding: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding'],
        decisionReason: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason'],
        status: local!status,
        statusLabel: index(local!st, "label", ""),
        statusColor: index(local!st, "color", "#454F5C"),
        isEscalated: local!status = "Escalated",
        settles: fv!item[local!dr_case_trade_expectedSettlementDate],
        cutoffTs: local!cutoff,
        countdown: index(local!co, "countdown", ""),
        cutoffAt: index(local!co, "atText", ""),
        cutoffSeverity: index(local!co, "severity", "NONE"),
        cutoffColor: index(local!co, "color", "#1B2330"),
        hoursRemaining: local!hrsLeft,
        inWindow: index(local!co, "insideCriticalWindow", false),
        /* isPast is carried, not re-derived downstream: the rail branches on it
           to keep a NEGATIVE number away from text(), which mangles the sign. */
        isPast: local!isPast,
        hasCutoff: index(local!co, "hasCutoff", false),
        /* The cutoff's clock hour from the start of the current one, from
           SO_cutoffDisplay (prompts/031); null when past or with no cutoff. */
        hourIndex: index(local!co, "hourIndex", null),
        /* 99999 keeps a null cutoff at the BOTTOM of a cutoff-ascending sort
           instead of the top, where a null would read as most urgent. */
        cutoffSortKey: todecimal_26r9(a!defaultValue(local!hrsLeft, 99999)),
        /* 0 inside the window, 1 past cutoff. NEEDS YOUR ACTION sorts on this
           first, so a past row never outranks one that can still be worked. */
        pastSortKey: if(a!defaultValue(local!isPast, false), 1, 0),
        priority: local!pri,
        priorityLabel: index(local!band, "label", ""),
        priorityColor: index(local!band, "color", "#4A5462"),
        lagHrs: local!lag,
        lagFits: if(or(a!isNullOrEmpty(local!lag), a!isNullOrEmpty(local!hrsLeft)), null, local!lag < local!hrsLeft),
        lagSlackHrs: if(or(a!isNullOrEmpty(local!lag), a!isNullOrEmpty(local!hrsLeft)), null, local!hrsLeft - local!lag),
        confidenceScore: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore'],
        arLine: index(local!ar, "line", ""),
        arPill: index(local!ar, "pill", ""),
        arPillColor: index(local!ar, "pillColor", "#6E7885"),
        arScore: local!score,
        arGate: local!gate,
        arHasScore: local!hasScore,
        arCleared: index(local!ar, "cleared", false),
        lane: index(local!ar, "lane", "UNSCORED"),
        arLaneNote: index(local!ar, "laneNote", ""),
        /* AGENT COLUMN (needs-action queue). Score on the 0-100 scale per the
           display canon — "confidence" is governance vocabulary and the stored
           decimal never reaches an analyst screen. */
        agentLine: a!match(
          value: local!agentShape,
          equals: "HELD", then: "Held · " & local!score,
          equals: "PROPOSED", then: "Proposed",
          equals: "NO_ANSWER", then: "No answer",
          default: "Not yet scored"
        ),
        agentSub: a!match(
          value: local!agentShape,
          equals: "HELD", then: local!heldWords,
          equals: "PROPOSED", then: a!defaultValue(local!remed, ""),
          equals: "NO_ANSWER", then: "a person decides",
          default: "awaiting triage"
        ),
        agentColor: a!match(
          value: local!agentShape,
          equals: "HELD", then: "#96590A",
          equals: "PROPOSED", then: "#1B2330",
          default: "#6E7885"
        ),
        /* ESCALATION COLUMN (escalated queue). The CONDITION that holds, never
           an actor: "By policy" would name an attributor this screen cannot
           read, since the escalating event's text lives in the audit trail and
           reading it per row would be a query per grid row. Both branches below
           are checked against the same two inputs the escalation policy itself
           uses (CLAUDE.md, escalation policy), so the line is an explanation of
           the stored Escalated status, not a re-decision of it. */
        escLine: if(
          a!defaultValue(local!reason, "") = "counterparty_default",
          "Reason override",
          if(
            and(not(a!isNullOrEmpty(local!lag)), local!lag > 0, not(a!isNullOrEmpty(local!hrsLeft)), local!lag >= local!hrsLeft),
            "Window breached",
            "Agent escalated"
          )
        ),
        escSub: if(
          a!defaultValue(local!reason, "") = "counterparty_default",
          "counterparty default — credit decision required",
          if(
            and(not(a!isNullOrEmpty(local!lag)), local!lag > 0, not(a!isNullOrEmpty(local!hrsLeft)), local!lag >= local!hrsLeft),
            "confirm lag " & text(local!lag, "0.0") & "h · " & if(local!isPast, "past cutoff", text(local!hrsLeft, "0.0") & "h to cutoff"),
            if(local!hasScore, "score " & local!score & " · referred to supervisor", "referred to supervisor")
          )
        ),
        /* Assign is offered only where assigning is a real move. */
        canAssign: not(or(
          local!status = "Escalated",
          local!status = "Resolved - Straight Through",
          local!status = "Resolved - Analyst"
        )),
        /* SETTLES IS THE CUTOFF'S OWN CALENDAR DATE, not the trade's stored
           expectedSettlementDate: the cutoff IS the settlement-date cutoff, so
           deriving it here makes the two incapable of contradicting each other.
           text() renders LOCAL while date-part functions return UTC, so the
           calendar date is rebuilt from the LOCAL rendering. */
        settlesDisplay: if(
          a!isNullOrEmpty(local!cutoff),
          "—",
          rule!SO_fmtDayDate(value: date(
            tointeger(text(local!cutoff, "yyyy")),
            tointeger(text(local!cutoff, "mm")),
            tointeger(text(local!cutoff, "dd"))
          ))
        ),
        assignee: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'],
        ownerLabel: if(
          a!isNullOrEmpty(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee']),
          "Unassigned",
          user(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'], "firstName") & " " & user(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'], "lastName")
        ),
        ownerIsMe: fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'] = loggedInUser(),
        /* prompts/030 */
        agentHeld: local!agentShape = "HELD",
        agentTip: if(local!agentShape = "HELD", local!heldWords, ""),
        cutoffTint: if(
          not(index(local!co, "hasCutoff", false)),
          "NONE",
          if(
            or(local!isPast, a!defaultValue(local!hrsLeft, 99) < 1),
            "#FBE7E5",
            if(index(local!co, "insideCriticalWindow", false), "#FBF0DC", "NONE")
          )
        ),
        nextState: index(local!ns, "state", ""),
        nextShort: index(local!ns, "short", ""),
        nextNeedsYou: index(local!ns, "tag", "") = "Needs you",
        ownerUnassigned: a!isNullOrEmpty(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'])
      )
    )
  ),

  /* ---------------------------------------------------------------------------
     THE BATCH, CLASSIFIED. Every packet trade on this desk lands in exactly one
     bucket, so the band's chips sum to the batch's trade count by construction.
     A trade with no case and a tier below the High floor is the scored-clear
     case — Snowflake decided nothing needed opening. A trade with no case and a
     tier AT or above the floor is intake in flight (or intake failed), and it
     gets its own chip rather than being quietly absorbed into another.
     --------------------------------------------------------------------------- */
  local!batch: a!forEach_26r10(
    items: local!batchTrades,
    expression: a!localVariables(
      local!tid: fv!item[local!dr_trade_tradeId],
      local!predPos: wherecontains(tostring(local!tid), local!batchPredIds),
      local!pred: if(a!isNullOrEmpty(local!predPos), null, index(local!batchPreds, index(local!predPos, 1, 0), null)),
      local!tier: if(a!isNullOrEmpty(local!pred), null, local!pred[local!dr_prediction_riskTier]),
      local!prob: if(a!isNullOrEmpty(local!pred), null, local!pred[local!dr_prediction_failProbability]),
      local!scored: if(a!isNullOrEmpty(local!pred), null, local!pred[local!dr_prediction_scoredAt]),
      local!ac: fv!item[local!dr_trade_instrument_assetClass],
      /* The open case for this trade, if any — read from the SAME assembled row
         set the queues render, so a trade and its queue row cannot disagree. */
      local!openMatch: index(
        a!flatten(a!forEach_26r10(items: local!rows, expression: if(index(fv!item, "tradeId", "") = local!tid, { fv!item }, {}))),
        1, null
      ),
      local!resMatch: index(
        a!flatten(a!forEach_26r10(
          items: local!batchResolved,
          expression: if(fv!item['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'] = local!tid, { fv!item }, {})
        )),
        1, null
      ),
      local!caseStatus: if(
        not(a!isNullOrEmpty(local!openMatch)),
        index(local!openMatch, "status", ""),
        if(a!isNullOrEmpty(local!resMatch), "", local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status'])
      ),
      local!klass: if(
        local!caseStatus = "",
        if(or(local!tier = "High", local!tier = "Critical"), "UNCASED", "SCORED_CLEAR"),
        a!match(
          value: local!caseStatus,
          equals: "Resolved - Straight Through", then: "AGENT",
          equals: "Resolved - Analyst", then: "ANALYST",
          equals: "Escalated", then: "ESCALATED",
          default: "NEEDS"
        )
      ),
      local!qty: rule!SO_quantityDisplay(quantity: fv!item[local!dr_trade_quantity], assetClass: local!ac),
      a!map(
        tradeId: local!tid,
        klass: local!klass,
        direction: fv!item[local!dr_trade_direction],
        sideLabel: if(fv!item[local!dr_trade_direction] = "BUY", "B", "S"),
        sideColor: if(fv!item[local!dr_trade_direction] = "BUY", "#17715B", "#4A5462"),
        ticker: fv!item[local!dr_trade_instrument_ticker],
        assetClass: local!ac,
        quantityDisplay: index(local!qty, "display", ""),
        counterparty: fv!item[local!dr_trade_counterparty_name],
        valueDisplay: rule!SO_fmtMoney(amount: fv!item[local!dr_trade_notional], currency: fv!item[local!dr_trade_currency], compact: true),
        riskTier: local!tier,
        tierColor: a!match(value: local!tier, equals: "Critical", then: "#B3261E", equals: "High", then: "#96590A", default: "#4A5462"),
        /* Numeric sort keys beside their formatted twins: a column that sorts
           on "634,800 EUR" or "18%" sorts lexically, which is a silently wrong
           order rather than an error. */
        notional: todecimal_26r9(fv!item[local!dr_trade_notional]),
        probPct: if(a!isNullOrEmpty(local!prob), null, tointeger(round_26r11(100 * local!prob, 0))),
        probDisplay: if(a!isNullOrEmpty(local!prob), "—", tointeger(round_26r11(100 * local!prob, 0)) & "%"),
        scoredAt: local!scored,
        scoredSortKey: if(a!isNullOrEmpty(local!scored), "", text(local!scored, "yyyymmddhhmmss")),
        timeDisplay: a!match(
          value: local!klass,
          equals: "AGENT", then: if(
            or(a!isNullOrEmpty(local!resMatch), a!isNullOrEmpty(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn'])),
            "",
            text(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn'], "hh:mm")
          ),
          equals: "ANALYST", then: if(
            or(a!isNullOrEmpty(local!resMatch), a!isNullOrEmpty(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn'])),
            "",
            text(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn'], "hh:mm")
          ),
          default: if(a!isNullOrEmpty(local!scored), "", text(local!scored, "hh:mm"))
        ),
        /* THE TWO VERBS. Never interchangeable: one is the model declining to
           open a case, the other is the agent closing one it was given
           (prompts/025: "How it cleared"). The disposition is a stored CODE from
           the canon and is rendered exactly as stored; who closed it follows. */
        howCleared: a!match(
          value: local!klass,
          equals: "AGENT", then: if(
            a!isNullOrEmpty(local!resMatch),
            "",
            a!defaultValue(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition'], "")
          ),
          equals: "ANALYST", then: if(
            a!isNullOrEmpty(local!resMatch),
            "",
            a!defaultValue(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition'], "")
          ),
          default: "Scored low risk, no case"
        ),
        howClearedBy: a!match(value: local!klass, equals: "AGENT", then: " · agent", equals: "ANALYST", then: " · analyst", default: ""),
        /* the list's order: the agent's releases, then an analyst's, then the rest */
        clearedOrder: a!match(value: local!klass, equals: "AGENT", then: 1, equals: "ANALYST", then: 2, default: 3),
        dispColor: a!match(value: local!klass, equals: "AGENT", then: "#17715B", equals: "ANALYST", then: "#454F5C", default: "#3E7396"),
        clearedCaseId: if(a!isNullOrEmpty(local!resMatch), null, local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'])
      )
    )
  ),

  /* ---------------------------------------------------------------------------
     THE THREE QUEUE POPULATIONS. Queues 1 and 2 PARTITION the open case set, so
     their counts sum to the open-fails KPI by construction. Queue 3 is the
     batch's cleared trades and belongs to a different universe entirely — it
     counts TRADES, not cases, which is why it never joins that sum.
     --------------------------------------------------------------------------- */
  local!needsAll: todatasubset(
    a!flatten(a!forEach_26r10(items: local!rows, expression: if(index(fv!item, "isEscalated", false), {}, { fv!item }))),
    a!pagingInfo(startIndex: 1, batchSize: 500, sort: {
      a!sortInfo(field: "pastSortKey", ascending: true),
      a!sortInfo(field: "priority", ascending: false),
      a!sortInfo(field: "cutoffSortKey", ascending: true)
    })
  ).data,
  local!escalated: todatasubset(
    a!flatten(a!forEach_26r10(items: local!rows, expression: if(index(fv!item, "isEscalated", false), { fv!item }, {}))),
    a!pagingInfo(startIndex: 1, batchSize: 500, sort: a!sortInfo(field: "cutoffSortKey", ascending: true))
  ).data,
  local!cleared: todatasubset(
    a!flatten(a!forEach_26r10(
      items: local!batch,
      expression: if(
        or(index(fv!item, "klass", "") = "SCORED_CLEAR", index(fv!item, "klass", "") = "AGENT", index(fv!item, "klass", "") = "ANALYST"),
        { fv!item },
        {}
      )
    )),
    /* The agent's releases first, then an analyst's, then the trades scored low,
       each by fail risk, highest first (prompts/025). */
    a!pagingInfo(startIndex: 1, batchSize: 500, sort: { a!sortInfo(field: "clearedOrder", ascending: true), a!sortInfo(field: "probPct", ascending: false) })
  ).data,

  local!needsCount: count(local!needsAll),
  local!escalatedCount: count(local!escalated),
  local!batchCount: count(local!batch),
  local!hasBatch: local!batchCount > 0,
  local!snowClearedCount: a!defaultValue(sum(a!forEach_26r10(items: local!batch, expression: if(index(fv!item, "klass", "") = "SCORED_CLEAR", 1, 0))), 0),
  local!agentResolvedCount: a!defaultValue(sum(a!forEach_26r10(items: local!batch, expression: if(index(fv!item, "klass", "") = "AGENT", 1, 0))), 0),
  local!analystResolvedCount: a!defaultValue(sum(a!forEach_26r10(items: local!batch, expression: if(index(fv!item, "klass", "") = "ANALYST", 1, 0))), 0),
  local!batchNeedsCount: a!defaultValue(sum(a!forEach_26r10(items: local!batch, expression: if(index(fv!item, "klass", "") = "NEEDS", 1, 0))), 0),
  local!batchEscalatedCount: a!defaultValue(sum(a!forEach_26r10(items: local!batch, expression: if(index(fv!item, "klass", "") = "ESCALATED", 1, 0))), 0),
  local!uncasedCount: a!defaultValue(sum(a!forEach_26r10(items: local!batch, expression: if(index(fv!item, "klass", "") = "UNCASED", 1, 0))), 0),
  /* No analyst touched these: the model declined to open a case, or the agent
     closed one without referral. An analyst-resolved case is NOT in this number
     — that is the whole point of stating the split honestly. */
  local!noTouchCount: local!snowClearedCount + local!agentResolvedCount,
  /* THE BATCH STAMP. Taken from the batch's own latest scoring time by sorting
     the assembled rows, never by max() over a date list — min()/max() over
     Dates return a Decimal (MEASURED), which then cannot be rendered as a time. */
  local!batchStamp: if(
    local!hasBatch,
    index(
      index(
        todatasubset(local!batch, a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: "scoredSortKey", ascending: false))).data,
        1, null
      ),
      "scoredAt", null
    ),
    null
  ),

  /* ---------------------------------------------------------------------------
     KPIs. The first three read the SAME assembled open-case set the queues
     render. The fourth is BATCH-scoped by the prompt's definition — the latest
     batch's no-analyst-touch outcomes — so with no batch loaded it says so
     rather than reporting a number from a different question.
     --------------------------------------------------------------------------- */
  local!openCount: count(local!rows),
  /* BOTH MONEY TOTALS ADD THE CONVERTED AMOUNT. Until 2026-11-12 they added
     each row's notional as stored, across currencies, and labelled the result
     "USD eq."; the supervisor screen converted first, so the two screens
     disagreed on the same open items (662.5M here against 698.4M there). */
  local!varTotal: a!defaultValue(sum(a!forEach_26r10(items: local!rows, expression: a!defaultValue(index(fv!item, "usd", 0), 0))), 0),
  local!inWindowCount: a!defaultValue(sum(a!forEach_26r10(items: local!rows, expression: if(index(fv!item, "inWindow", false), 1, 0))), 0),
  local!inWindowValue: a!defaultValue(
    sum(a!forEach_26r10(items: local!rows, expression: if(index(fv!item, "inWindow", false), a!defaultValue(index(fv!item, "usd", 0), 0), 0))),
    0
  ),

  /* The conversion basis, carried in the tooltip of every tile that shows a
     "USD eq." figure. It names no currencies: the rule holds the list. */
  local!fxBasisNote: "Cross-currency total: nothing in the source data carries an FX rate. Converted at indicative static rates (SO_fxToUsd) for aggregation only — not a market feed, not a rate of record.",

  /* ---------------------------------------------------------------------------
     YOUR CUTOFFS — NEXT 12 HOURS (prompts/030). Twelve blocks, one per clock
     hour from the current one, counting the rows of NEEDS YOUR ACTION (all of
     them, not the six shown) whose cutoff falls in that hour and has not
     passed. A row's hour is SO_cutoffDisplay's hourIndex (prompts/031): whole
     seconds from the start of the current hour, so a cutoff pinned to the hour
     (the standing cases') falls in the hour it starts, not the one before; null
     when the cutoff has passed or there is none. The Supervisor runway buckets
     by the same output, so a case sits under the same hour on both pages. The
     hour start here is kept for the pick's hour key; it is built from the
     clock's UTC parts with datetime(), as the rule builds its own; the labels
     come from text(), the local frame, as the Supervisor page's do.
     Past rows, rows beyond the twelve hours and the blocks add up to the
     queue's count.
     --------------------------------------------------------------------------- */
  local!hourStart: datetime(year(local!lastRead), month(local!lastRead), day(local!lastRead), hour(local!lastRead), 0, 0),
  local!hourKey0: tointeger(round_26r11(todecimal_26r9(local!hourStart - datetime(2000, 1, 1, 0, 0, 0)) * 24, 0)),
  local!nowHourLocal: tointeger(text(local!lastRead, "HH")),
  local!needsHourIdx: tointeger(a!forEach_26r10(
    items: local!needsAll,
    expression: index(fv!item, "hourIndex", null)
  )),
  local!strip: a!forEach_26r10(
    items: enumerate(12),
    expression: a!localVariables(
      local!i: fv!item,
      local!pos: wherecontains(local!i, local!needsHourIdx),
      local!in: if(a!isNullOrEmpty(local!pos), {}, index(local!needsAll, local!pos, {})),
      a!map(
        idx: local!i,
        key: local!hourKey0 + local!i,
        label: text(mod(local!nowHourLocal + local!i, 24), "00") & ":00",
        count: count(local!pos),
        usd: a!defaultValue(sum(a!forEach_26r10(items: local!in, expression: a!defaultValue(index(fv!item, "usd", 0), 0))), 0),
        minHrs: if(
          a!isNullOrEmpty(local!in),
          null,
          min(a!forEach_26r10(items: local!in, expression: todecimal_26r9(a!defaultValue(index(fv!item, "hoursRemaining", 99999), 99999))))
        )
      )
    )
  ),
  local!stripIn12: a!defaultValue(sum(a!forEach_26r10(items: local!strip, expression: index(fv!item, "count", 0))), 0),
  local!stripPast: a!defaultValue(sum(a!forEach_26r10(items: local!needsAll, expression: if(index(fv!item, "isPast", false), 1, 0))), 0),
  local!stripBeyond: a!defaultValue(sum(a!forEach_26r10(items: local!needsHourIdx, expression: if(a!defaultValue(fv!item, -1) >= 12, 1, 0))), 0),
  local!stripCounts: local!stripPast & " past cutoff · " & local!stripBeyond & " beyond twelve hours",
  local!stripLine: if(
    local!stripIn12 = 0,
    "Nothing cuts off in the next twelve hours." & if(local!stripPast + local!stripBeyond > 0, "  ·  " & local!stripCounts, ""),
    if(local!stripPast + local!stripBeyond > 0, local!stripCounts, "")
  ),

  /* ---------------------------------------------------------------------------
     VIEW STATE. Plain locals, not refresh variables — a variable carrying
     refreshInterval cannot be a save target.
     --------------------------------------------------------------------------- */
  /* THE TOP ROW IS SELECTED WHEN THE PAGE LOADS, AND ONLY THEN (prompts/030).
     refreshOnReferencedVarChange false: the queue re-reads every 30 seconds,
     and the reader's own pick must survive that, so the value is worked out
     once. It is still a save target (the docs' table: a variable that never
     refreshes can be saved into). An empty queue gives null: the rail's empty
     card. */
  local!selectedCaseId: a!refreshVariable(
    value: index(index(local!needsAll, 1, null), "caseId", null),
    refreshOnReferencedVarChange: false
  ),
  local!showAllNeeds: false,
  /* The picked hour of the cutoff strip, as an hour key (whole hours since
     2000-01-01 UTC), so the pick names the same hour after the clock moves.
     An hour that has left the twelve is no pick. */
  local!pickedKey,
  local!pickIdx: if(
    a!isNullOrEmpty(local!pickedKey),
    -1,
    if(
      and(local!pickedKey - local!hourKey0 >= 0, local!pickedKey - local!hourKey0 <= 11),
      tointeger(local!pickedKey - local!hourKey0),
      -1
    )
  ),
  local!picked: local!pickIdx >= 0,
  local!pickLabel: if(local!picked, index(index(local!strip, local!pickIdx + 1, null), "label", ""), ""),
  /* the cleared trades' list under the band: closed when the page loads */
  local!showCleared: false,

  local!needsVisible: if(
    local!picked,
    index(local!needsAll, wherecontains(local!pickIdx, local!needsHourIdx), {}),
    if(
      or(local!showAllNeeds, local!needsCount <= local!nearest),
      local!needsAll,
      todatasubset(local!needsAll, a!pagingInfo(startIndex: 1, batchSize: local!nearest)).data
    )
  ),

  /* The row index of the selected case within the CURRENTLY VISIBLE needs-action
     list. selectionValue on a locally-sourced grid is a ROW INDEX (MEASURED);
     deriving it from the stable case id each render keeps the highlight correct
     when the view-all toggle changes the list length. */
  local!selectedIndex: if(
    a!isNullOrEmpty(local!selectedCaseId),
    null,
    index(
      a!flatten(a!forEach_26r10(items: local!needsVisible, expression: if(index(fv!item, "caseId", -1) = local!selectedCaseId, { fv!index }, {}))),
      1, null
    )
  ),

  /* The rail follows the selection. It is resolved from the WHOLE open row set,
     not from the visible page, so collapsing the view-all toggle never blanks a
     rail that is already showing a case. */
  local!selected: if(
    a!isNullOrEmpty(local!selectedCaseId),
    null,
    index(
      a!flatten(a!forEach_26r10(items: local!rows, expression: if(index(fv!item, "caseId", -1) = local!selectedCaseId, { fv!item }, {}))),
      1, null
    )
  ),

  /* The selected case's stored agent assessment. The triage lane writes it as
     an SO Case Comment with NO author; a person's note (a disposition note, an
     added comment, an escalation reason) carries its author. The preview reads
     the newest comment with no author, so a later note never replaces the
     agent's reasoning (the case screen makes the same choice). */
  local!assessment: if(
    a!isNullOrEmpty(local!selectedCaseId),
    null,
    index(
      a!queryRecordType(
        recordType: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment',
        fields: { 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn' },
        filters: a!queryLogicalExpression(operator: "AND", filters: {
          a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{387260a3-561d-4cd3-9df7-d65a5cc775b6}caseId', operator: "=", value: local!selectedCaseId),
          a!queryFilter(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author', operator: "is null")
        }),
        pagingInfo: a!pagingInfo(
          startIndex: 1, batchSize: 1,
          sort: a!sortInfo(field: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn', ascending: false)
        )
      ).data,
      1, null
    )
  ),

  /* ===================== TOP-LEVEL LAYOUT =====================
     a!formLayout, NOT a!headerContentLayout: the latter has NO width parameter
     at all (MEASURED), so an interface built on it renders as a centred
     fixed-width band. contentsWidth "FULL" renders as formWidth "FULL".
     validateExpression ACCEPTS contentsWidth on a!headerContentLayout with no
     errors; only the object validator rejects it. */
  a!formLayout(
    contents: {
      /* ===================== PAGE HEAD ===================== */
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: {
          a!richTextItem(text: "Pre-Settlement Watchlist", size: "MEDIUM_PLUS", color: "#1B2330", style: "STRONG"),
          a!richTextItem(text: "    Settlement cycle " & rule!SO_fmtDayDate(value: today()) & " · T+1", size: "STANDARD", color: "#454F5C")
        }
      ),
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: {
          /* ONE OR TWO LOGOS A SCREEN, WHERE THE AI OUTPUT IS (Scott, 2026-12-17,
             prompts/021). On this page the platform's logo stays on the legend
             above the first grid (model output) and on the preview rail's Risk
             profile heading; the words that name the platform stay everywhere. */
          a!richTextItem(text: "Predictions live from " & local!platPred, size: "SMALL", color: "#3E7396", style: "STRONG"),
          a!richTextItem(text: "  ·  last read " & text(local!lastRead, "hh:mm:ss") & "  ·  refreshes every 30s", size: "SMALL", color: "#6E7885")
        },
        tooltip: "Predictions are computed in " & local!platPred & " and read live; nothing is copied or synced."
      ),

      /* ===================== KPI BAND ===================== */
      /* THE SUPERVISOR PAGE'S HEADLINE TILES (prompts/030): SO_kpiCard with
         headline true, each in a column of one row, as on that page. The
         figures, sub-lines and tooltips are the ones the plain tiles had. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        columns: {
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Predicted fails — open",
            value: local!openCount,
            valueColor: "#1B2330",
            unit: "",
            sub: local!needsCount & " need action · " & local!escalatedCount & " escalated",
            accentColor: "#8793A3",
            snowMarked: false,
            headline: true,
            subColor: "#6E7885"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Value at risk",
            value: rule!SO_fmtMoney(amount: local!varTotal, currency: "", compact: true),
            valueColor: "#1B2330",
            unit: "USD eq.",
            sub: "across " & local!openCount & " open item" & if(local!openCount = 1, "", "s"),
            accentColor: "#3E6FA8",
            snowMarked: false,
            /* NO LOGO ON THIS TILE FROM 2026-12-17 (prompts/021): a platform's
               logo sits only where its AI output is. The tooltip keeps, word for
               word, the note SO_kpiCard composed while the tile was marked:
               where the number came from, then the conversion basis. */
            /* prompts/038 (2026-12-29): in BOTH mode the predictions are
               Databricks' and the trades Snowflake's, so the first sentence
               says so. The one-platform sentences are unchanged. */
            tooltip: if(
              local!dataMode = "BOTH",
              "Live from Snowflake: the value of the trades Databricks flagged, read from Snowflake's trade data, not copied here.",
              if(
                local!snowTrade,
                "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here.",
                "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here."
              )
            ) & if(a!isNullOrEmpty(local!fxBasisNote), "", "  " & local!fxBasisNote),
            headline: true,
            fillColor: "#E9F0F8",
            subColor: "#3D5876"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Inside critical window",
            value: local!inWindowCount,
            valueColor: "#8A5200",
            unit: "",
            sub: "cutoff within 4h · " & rule!SO_fmtMoney(amount: local!inWindowValue, currency: "", compact: true) & " USD eq.",
            accentColor: "#C07A12",
            snowMarked: false,
            tooltip: local!fxBasisNote,
            headline: true,
            fillColor: "#FBF0DC",
            subColor: "#7A5A1E"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Straight-through today",
            value: if(local!hasBatch, local!noTouchCount, "—"),
            valueColor: if(local!hasBatch, "#115C49", "#6E7885"),
            unit: "",
            sub: if(
              local!hasBatch,
              local!noTouchCount & " of " & local!batchCount & " in latest batch · no analyst touch",
              "no scoring batch on your desk"
            ),
            accentColor: "#17715B",
            snowMarked: false,
            headline: true,
            fillColor: "#E3F3EE",
            subColor: "#2F6B5B"
          ))
        }
      ),

      /* ===================== LATEST SCORING BATCH BAND =====================
         ONE BAND, TIMESTAMPED, NOT THE FRAME OF THE PAGE. It states what the
         most recent scoring run did on this desk and then gets out of the way;
         the queues below are the work.

         THE NO-RUN STATE IS TO HIDE, AND THAT IS A DELIBERATE READING OF THE
         TWO OPTIONS THE BRIEF ALLOWED. Every value in this band is a fact about
         a batch — a stamp, a trade count, four dispositions — so with no batch
         loaded the honest rendering is silence, not a row of zeroes. The
         alternative, "collapse to whatever the latest scoring state truthfully
         is", would mean reporting the newest scoredAt across the 50,000
         baseline predictions: real, but not a batch, and an absurd thing to put
         under the words "latest scoring batch". local!hasBatch governs this
         band, the cleared queue and the straight-through KPI together, so the
         three can never disagree about whether a batch exists. */
      a!cardLayout(
        contents: a!sideBySideLayout(
          items: {
            a!sideBySideItem(
              item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: "Latest scoring batch", size: "STANDARD", color: "#1B2330", style: "STRONG"),
                  a!richTextItem(
                    text: "  " & if(a!isNullOrEmpty(local!batchStamp), "time not recorded", text(local!batchStamp, "hh:mm")) & " today  ·  " & local!batchCount & " trade" & if(local!batchCount = 1, "", "s") & " on your desk",
                    size: "SMALL",
                    color: "#4A5462"
                  )
                },
                tooltip: "Scored in " & local!platPred & " on arrival, not overnight — the packet is scored as it lands.",
                preventWrapping: true
              ),
              width: "MINIMIZE"
            ),
            a!sideBySideItem(
              item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: local!snowClearedCount & " scored low by " & local!platPred, size: "SMALL", color: "#17715B", style: "STRONG"),
                  a!richTextItem(text: "   " & local!agentResolvedCount & " released by the agent", size: "SMALL", color: "#17715B", style: "STRONG"),
                  a!richTextItem(text: "   " & local!analystResolvedCount & " analyst-resolved", showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#17715B", style: "STRONG"),
                  a!richTextItem(text: "   " & local!batchNeedsCount & " need" & if(local!batchNeedsCount = 1, "s", "") & " review", size: "SMALL", color: "#B3261E", style: "STRONG"),
                  a!richTextItem(text: "   " & local!batchEscalatedCount & " escalated", size: "SMALL", color: "#96590A", style: "STRONG"),
                  /* Only ever non-zero while intake is still running, or if it
                     failed. Silent otherwise, and impossible to miss when it is
                     not — the chips always sum to the trade count. */
                  a!richTextItem(text: "   " & local!uncasedCount & " awaiting intake", showWhen: local!uncasedCount > 0, size: "SMALL", color: "#B3261E", style: "STRONG"),
                  /* THE LIST'S DOOR (prompts/025): at the end of the band, where the
                     count is stated. It opens the list directly under the band. */
                  a!richTextItem(text: "     ", showWhen: count(local!cleared) > 0, size: "SMALL"),
                  a!richTextItem(
                    text: if(local!showCleared, "Hide the ", "Show the ") & count(local!cleared) & " cleared trade" & if(count(local!cleared) = 1, "", "s"),
                    showWhen: count(local!cleared) > 0,
                    link: a!dynamicLink(
                      value: not(local!showCleared),
                      saveInto: local!showCleared
                    ),
                    size: "SMALL",
                    style: "STRONG"
                  )
                },
                align: "RIGHT"
              )
            )
          },
          alignVertical: "MIDDLE"
        ),
        showWhen: local!hasBatch,
        marginBelow: "STANDARD",
        style: "#EFF5F9",
        showBorder: true,
        padding: "LESS",
        shape: "SEMI_ROUNDED"
      ),

      /* ---------- THE CLEARED TRADES, UNDER THE BAND (prompts/025) ----------
         Opened and closed by the band's last link; closed when the page loads.
         COUNTING TRADES, NOT CASES: the line states what the model scored low
         (no case opened), what the agent released, what an analyst closed, and
         how much of the batch went through with no analyst at all. Those are
         separate claims and the line makes each one checkable.
         THE ROWS ARE NOT SELECTABLE, deliberately: most of them have no case at
         all, so there is nothing for the preview rail to preview. A row that
         DOES have a case carries a record link on the trade id instead: a
         resolved case opens, a never-opened case does not pretend to. */
      a!cardLayout(
        contents: {
          a!cardLayout(
            contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: local!snowClearedCount, size: "SMALL", color: "#1B2330", style: "STRONG"),
                a!richTextItem(text: " scored low risk by " & local!platPred & ", no case opened", size: "SMALL", color: "#4A5462"),
                a!richTextItem(text: "   ·   ", size: "SMALL", color: "#9AA6B3"),
                a!richTextItem(text: local!agentResolvedCount, size: "SMALL", color: "#1B2330", style: "STRONG"),
                a!richTextItem(text: " released by the agent", size: "SMALL", color: "#4A5462"),
                a!richTextItem(text: "   ·   ", showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#9AA6B3"),
                a!richTextItem(text: local!analystResolvedCount, showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#1B2330", style: "STRONG"),
                a!richTextItem(text: " resolved by an analyst", showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#4A5462"),
                a!richTextItem(text: "   ·   ", size: "SMALL", color: "#9AA6B3"),
                a!richTextItem(text: local!noTouchCount & " of " & local!batchCount & " without analyst touch", size: "SMALL", color: "#17715B", style: "STRONG")
              }
            ),
            style: "#FAFBFC",
            showBorder: false,
            padding: "LESS"
          ),
          a!gridField(
            labelPosition: "COLLAPSED",
            emptyGridMessage: "Nothing cleared in this batch.",
            data: local!cleared,
            columns: {
              a!gridColumn(
                label: "Trade",
                value: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: {
                    /* A scored-clear trade has no case, so its id is
                       plain text: there is nothing to open, and a
                       dead link would be worse than no link. */
                    a!richTextItem(
                      text: index(fv!row, "tradeId", ""),
                      showWhen: a!isNullOrEmpty(index(fv!row, "clearedCaseId", null)),
                      color: "#454F5C"
                    ),
                    a!richTextItem(
                      text: index(fv!row, "tradeId", ""),
                      showWhen: not(a!isNullOrEmpty(index(fv!row, "clearedCaseId", null))),
                      link: a!recordLink(
                        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
                        identifier: index(fv!row, "clearedCaseId", null)
                      ),
                      style: "STRONG"
                    )
                  },
                  preventWrapping: true
                ),
                sortField: "tradeId",
                width: "NARROW_PLUS"
              ),
              a!gridColumn(
                label: "Instrument",
                value: rule!SO_instrumentCell(
                  direction: index(fv!row, "direction", ""),
                  ticker: index(fv!row, "ticker", ""),
                  assetClass: index(fv!row, "assetClass", ""),
                  detail: index(fv!row, "quantityDisplay", ""),
                  sideColor: index(fv!row, "sideColor", "#4A5462"),
                  sideStrong: true,
                  tickerColor: "#454F5C",
                  detailColor: "#6E7885"
                ),
                sortField: "ticker",
                width: "AUTO"
              ),
              a!gridColumn(
                label: "Counterparty",
                value: index(fv!row, "counterparty", ""),
                sortField: "counterparty",
                width: "NARROW_PLUS"
              ),
              a!gridColumn(
                label: "Value",
                value: index(fv!row, "valueDisplay", ""),
                sortField: "notional",
                align: "END",
                width: "NARROW"
              ),
              a!gridColumn(
                label: "Fail risk",
                helpTooltip: "Live from " & local!platPred & " — the model's fail probability and risk tier for this trade.",
                value: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: {
                    a!richTextItem(text: index(fv!row, "probDisplay", "—"), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                    a!richTextItem(text: "  " & index(fv!row, "riskTier", ""), size: "SMALL", color: "#6E7885")
                  },
                  align: "RIGHT",
                  preventWrapping: true
                ),
                sortField: "probPct",
                align: "END",
                width: "NARROW"
              ),
              a!gridColumn(
                label: "How it cleared",
                value: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: {
                    /* No logo on the rows (prompts/021, prompts/025). */
                    a!richTextItem(text: index(fv!row, "howCleared", ""), size: "SMALL", color: index(fv!row, "dispColor", "#454F5C"), style: "STRONG"),
                    a!richTextItem(text: index(fv!row, "howClearedBy", ""), size: "SMALL", color: "#6E7885")
                  }
                ),
                sortField: "clearedOrder",
                width: "MEDIUM"
              ),
              a!gridColumn(
                label: "Time",
                value: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(text: index(fv!row, "timeDisplay", ""), size: "SMALL", color: "#6E7885"),
                  preventWrapping: true
                ),
                /* Sorts on what the column SHOWS. A scored-clear row
                   shows its scoring time and an agent-resolved row
                   shows when it resolved, so sorting on the scoring
                   stamp would order the column by a value one of its
                   row kinds never displays. */
                sortField: "timeDisplay",
                width: "NARROW"
              )
            },
            pageSize: 25,
            selectable: false,
            spacing: "DENSE",
            borderStyle: "LIGHT"
          )
        },
        showWhen: and(local!hasBatch, local!showCleared),
        marginBelow: "STANDARD",
        style: "NONE",
        showBorder: true,
        padding: "NONE",
        shape: "SEMI_ROUNDED"
      ),

      /* ===================== YOUR CUTOFFS — NEXT 12 HOURS (prompts/030) =====================
         Under the batch band and its list of cleared trades, above the two
         queues. The list stays directly under the band (prompts/025), so the
         strip comes after it. Each block with cases is a card with a link:
         picking it shows only that hour's rows in NEEDS YOUR ACTION, picking it
         again (or Clear) shows the queue as it was. An empty hour has no link.
         Colour by the hour's most urgent row: inside 1h red, inside 4h amber,
         later blue; an empty hour grey with a dot. Whether the twelve blocks
         sit on one row with every value whole is a browser check. */
      a!cardLayout(
        contents: {
          a!sideBySideLayout(
            alignVertical: "MIDDLE",
            marginBelow: "LESS",
            items: {
              a!sideBySideItem(
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(text: "YOUR CUTOFFS — NEXT 12 HOURS", size: "SMALL", color: "#454F5C", style: "STRONG")
                )
              ),
              a!sideBySideItem(
                width: "MINIMIZE",
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  align: "RIGHT",
                  value: a!richTextItem(text: "pick an hour to show only its cases · pick it again to clear", size: "SMALL", color: "#6E7885")
                )
              )
            }
          ),
          a!columnsLayout(
            spacing: "DENSE",
            marginBelow: "NONE",
            columns: a!forEach_26r10(
              items: local!strip,
              expression: a!localVariables(
                local!n: index(fv!item, "count", 0),
                local!h: todecimal_26r9(a!defaultValue(index(fv!item, "minHrs", null), 99999)),
                local!isPick: index(fv!item, "idx", -1) = local!pickIdx,
                local!bg: if(local!n = 0, "#EEF1F5", if(local!h < 1, "#A8322A", if(local!h < 4, "#F2C97D", "#DCE5F0"))),
                local!ink: if(local!n = 0, "#B4BCC8", if(local!h < 1, "#FFFFFF", if(local!h < 4, "#3D2A00", "#2A4468"))),
                a!columnLayout(contents: {
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED", align: "CENTER", marginBelow: "NONE",
                    value: a!richTextItem(
                      text: index(fv!item, "label", ""),
                      color: if(local!isPick, "#2322F0", if(fv!index = 1, "#1B2330", "#6E7885")),
                      size: "SMALL",
                      style: if(or(local!isPick, fv!index = 1), "STRONG", "PLAIN")
                    )
                  ),
                  a!cardLayout(
                    padding: "EVEN_LESS", shape: "SEMI_ROUNDED", showBorder: false,
                    style: local!bg,
                    link: if(
                      local!n = 0,
                      null,
                      a!dynamicLink(saveInto: a!save(local!pickedKey, if(local!isPick, null, index(fv!item, "key", null))))
                    ),
                    accessibilityText: index(fv!item, "label", "") & ": " & local!n & if(local!n = 1, " case", " cases"),
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "CENTER",
                      marginAbove: "LESS", marginBelow: "LESS",
                      value: {
                        a!richTextItem(text: if(local!n = 0, "·", local!n & ""), color: local!ink, size: "STANDARD", style: "STRONG"),
                        char(10),
                        a!richTextItem(
                          text: if(local!n = 0, char(160), rule!SO_fmtMoney(amount: index(fv!item, "usd", 0), currency: "", compact: true)),
                          color: local!ink, size: "SMALL"
                        )
                      }
                    )
                  )
                })
              )
            )
          ),
          a!richTextDisplayField(
            showWhen: local!stripLine <> "",
            labelPosition: "COLLAPSED",
            marginAbove: "LESS",
            value: a!richTextItem(text: local!stripLine, size: "SMALL", color: "#6E7885")
          )
        },
        marginBelow: "STANDARD",
        style: "NONE",
        showBorder: true,
        padding: "STANDARD",
        shape: "SEMI_ROUNDED"
      ),

      /* ===================== WORKBENCH ===================== */
      a!columnsLayout(
        columns: {
          a!columnLayout(
            contents: {

              /* ---------- QUEUE 1: NEEDS YOUR ACTION ---------- */
              a!cardLayout(
                contents: {
                  a!cardLayout(
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: {
                        a!richTextIcon(icon: "circle", size: "SMALL", color: "#B3261E"),
                        a!richTextItem(text: "  NEEDS YOUR ACTION ", size: "SMALL", color: "#454F5C", style: "STRONG"),
                        a!richTextItem(
                          text: "(" & if(local!picked, count(local!needsVisible) & " of " & local!needsCount, local!needsCount & "") & ")",
                          size: "SMALL", color: "#6E7885", style: "STRONG"
                        ),
                        a!richTextItem(
                          text: if(local!picked, "  ·  cutoff in the " & local!pickLabel & " hour", "  ·  sorted by priority"),
                          size: "SMALL", color: "#6E7885"
                        ),
                        a!richTextItem(showWhen: local!picked, text: "     ", size: "SMALL"),
                        a!richTextItem(
                          showWhen: local!picked,
                          text: "Clear",
                          link: a!dynamicLink(saveInto: a!save(local!pickedKey, null)),
                          size: "SMALL",
                          style: "STRONG"
                        )
                      }
                    ),
                    style: "#FAFBFC",
                    showBorder: false,
                    padding: "LESS"
                  ),
                  /* PROVENANCE LEGEND. The mark belongs on the two model-output
                     columns, but a!gridColumn's label is a TEXT parameter: a
                     component placed there renders as its serialized object
                     graph (MEASURED). Repeating the image per cell would imply
                     the VALUE is Snowflake intelligence rather than the COLUMN.
                     So the mark appears once here and names its columns, and
                     both headers keep a helpTooltip saying so on hover. */
                  /* IN BOTH MODE THE LINE ALSO NAMES SNOWFLAKE (Scott, 2026-12-18,
                     prompts/031: "shouldn't it also be on the "needs your
                     action" section?"). The grid's instrument, side,
                     counterparty and value are read through SO_dataRef keys
                     that return the Snowflake reference in BOTH mode (read in
                     the rule's source that day), while the two model-output
                     columns are Databricks'. So the line says both, each after
                     its own logo. In SNOWFLAKE and DATABRICKS mode the line and
                     its tooltip are what they were, word for word. */
                  a!cardLayout(
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: if(
                        local!dataMode = "BOTH",
                        {
                          rule!SO_databricksMark(showWhen: true),
                          a!richTextItem(text: "  " & "Fail reason", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " and ", size: "SMALL", color: "#6E7885"),
                          a!richTextItem(text: "Fail risk", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " are model output, computed in Databricks.", size: "SMALL", color: "#6E7885"),
                          a!richTextItem(text: "  ", size: "SMALL", color: "#6E7885"),
                          rule!SO_snowflakeMark(showWhen: true),
                          a!richTextItem(text: "  " & "Trades and counterparties are read from Snowflake. Both are read live, never copied here.", size: "SMALL", color: "#6E7885")
                        },
                        {
                          rule!SO_snowflakeMark(showWhen: local!snowPred),
                          rule!SO_databricksMark(showWhen: not(local!snowPred)),
                          a!richTextItem(text: "  " & "Fail reason", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " and ", size: "SMALL", color: "#6E7885"),
                          a!richTextItem(text: "Fail risk", size: "SMALL", color: "#3E7396", style: "STRONG"),
                          a!richTextItem(text: " are model output — computed in " & local!platPred & ", read live, never copied here.", size: "SMALL", color: "#6E7885")
                        }
                      ),
                      tooltip: if(
                        local!dataMode = "BOTH",
                        "Fail reason and fail risk are model output, computed in Databricks. Trades and counterparties are read from Snowflake. Both are read live.",
                        "Fail reason and fail risk are model output, computed in " & local!platPred & " and read live."
                      )
                    ),
                    style: "NONE",
                    showBorder: false,
                    padding: "EVEN_LESS"
                  ),
                  a!gridField(
                    labelPosition: "COLLAPSED",
                    emptyGridMessage: "Nothing needs your action. The scoring batch has raised nothing on your book — or the feed has not arrived yet.",
                    data: local!needsVisible,
                    /* COLUMN WIDTHS (prompts/032): ALL RELATIVE, never a
                       fixed width beside them and never AUTO beside weighted
                       widths (the docs, Grid Column). Seven fixed NARROW_PLUS
                       and NARROW columns came to about 1,024 px before the
                       Instrument column took its share, against roughly
                       1,000 px of grid at 1,440 with the preview panel open, so
                       the grid scrolled sideways. Relative widths share what
                       the grid has. Budgeted from the longest unbroken word
                       each column must seat, header included, at about 32 px
                       a unit on a 1,000 px grid (estimates, not measurements):
                       Trade "TRD9DEMO01" bold, one line (4X) · Instrument, the
                       instrument's name, which wraps (5X) · Counterparty its
                       header and "Securities" (4X) · Value "18.7M" (3X) ·
                       Fail risk the bar of ten cells (4X) · Agent the score bar
                       of eleven (4X) · Cutoff "1h 43m" (3X) · Next step
                       "disposition", "Unassigned" (4X). Each bar now sits on
                       its own line: no preventWrapping on those cells. The
                       Escalated queue takes the same first five widths, so its
                       edges line up with this one; Escalation takes 8X and
                       Status 3X. Whether each bar keeps one line and nothing
                       scrolls at the presenter's width is a browser check. */
                    columns: {
                      a!gridColumn(
                        label: "Trade",
                        /* A LINK COMPONENT MUST NEVER SIT IN A TEXT CONTEXT.
                           a!gridColumn's value is Text-typed, so a bare
                           a!recordLink VALIDATES CLEAN and renders its
                           serialized object graph in the cell (MEASURED twice).
                           The working form is always a rich text component
                           carrying the link in a!richTextItem(link: ...). */
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(
                              text: index(fv!row, "tradeId", ""),
                              link: a!recordLink(
                                recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
                                identifier: index(fv!row, "caseId", null)
                              ),
                              style: "STRONG"
                            )
                          },
                          preventWrapping: true
                        ),
                        sortField: "tradeId",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Instrument",
                        value: rule!SO_instrumentCell(
                          direction: index(fv!row, "direction", ""),
                          ticker: index(fv!row, "ticker", ""),
                          assetClass: index(fv!row, "assetClass", ""),
                          detail: index(fv!row, "instrumentName", ""),
                          sideColor: index(fv!row, "sideColor", "#4A5462"),
                          sideStrong: true,
                          tickerColor: "STANDARD",
                          detailColor: "#454F5C"
                        ),
                        sortField: "ticker",
                        width: "5X"
                      ),
                      a!gridColumn(
                        label: "Counterparty",
                        value: index(fv!row, "counterparty", ""),
                        sortField: "counterparty",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Value",
                        value: index(fv!row, "valueDisplay", ""),
                        sortField: "notional",
                        align: "END",
                        width: "3X"
                      ),
                      a!gridColumn(
                        label: "Fail risk",
                        helpTooltip: "Live from " & local!platPred & " — the model's fail probability and risk tier for this trade.",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          /* prompts/030: the percentage and the tier on one line,
                             and under them a bar of ten cells filled to the
                             percentage in its own colour. */
                          value: {
                            a!richTextItem(text: index(fv!row, "probDisplay", "—"), color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "riskTier", ""), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462")),
                            char(10),
                            a!forEach_26r10(
                              items: if(a!isNullOrEmpty(index(fv!row, "probPct", null)), tointeger({}), enumerate(10) + 1),
                              expression: a!richTextItem(
                                text: "▇",
                                size: "SMALL",
                                color: if(fv!item <= round_26r11(a!defaultValue(index(fv!row, "probPct", 0), 0) / 10, 0), index(fv!row, "tierColor", "#4A5462"), "#E9EDF2")
                              )
                            )
                          },
                          align: "RIGHT"
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Agent",
                        /* prompts/030: on a "Held · N" row the line under the
                           score is the score bar the case screen draws (ten
                           cells of ten points, the gate mark after the
                           eighth), and the words that sat there are the
                           cell's tooltip. Every other row is as it was. */
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          tooltip: if(index(fv!row, "agentHeld", false), index(fv!row, "agentTip", ""), null),
                          value: a!localVariables(
                            local!fill: tointeger(max({ 0, min({ 10, floor(a!defaultValue(index(fv!row, "arScore", 0), 0) / 10) }) })),
                            local!gateAfter: tointeger(max({ 0, min({ 10, floor(a!defaultValue(index(fv!row, "arGate", 80), 80) / 10) }) })),
                            {
                              a!richTextItem(text: index(fv!row, "agentLine", ""), size: "SMALL", color: index(fv!row, "agentColor", "#454F5C"), style: "STRONG"),
                              char(10),
                              if(
                                index(fv!row, "agentHeld", false),
                                a!forEach_26r10(
                                  items: enumerate(11) + 1,
                                  expression: a!richTextItem(
                                    text: if(fv!item = local!gateAfter + 1, "┃", "▇"),
                                    size: "SMALL",
                                    color: if(
                                      fv!item = local!gateAfter + 1,
                                      "#1B2330",
                                      if(if(fv!item <= local!gateAfter, fv!item, fv!item - 1) <= local!fill, index(fv!row, "agentColor", "#96590A"), "#E9EDF2")
                                    )
                                  )
                                ),
                                a!richTextItem(text: index(fv!row, "agentSub", ""), size: "SMALL", color: "#6E7885")
                              )
                            }
                          )
                        ),
                        sortField: "agentLine",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Cutoff",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "countdown", ""), color: index(fv!row, "cutoffColor", "#1B2330"), style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "cutoffAt", ""), size: "SMALL", color: "#6E7885")
                          },
                          preventWrapping: true
                        ),
                        sortField: "cutoffSortKey",
                        /* prompts/030: red past cutoff or inside an hour, amber
                           inside four hours, none otherwise; the words stay. */
                        backgroundColor: index(fv!row, "cutoffTint", "NONE"),
                        width: "3X"
                      ),
                      /* NEXT STEP replaces Status in this queue (prompts/030):
                         SO_caseNextStep's short words, a red dot when the case
                         needs the reader and a grey one when it does not, and
                         who holds it under them. */
                      a!gridColumn(
                        label: "Next step",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextIcon(icon: "circle", size: "SMALL", color: if(index(fv!row, "nextNeedsYou", false), "#A8322A", "#B4BCC8")),
                            a!richTextItem(text: " " & index(fv!row, "nextShort", ""), size: "SMALL", color: "#1B2330", style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "ownerLabel", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),
                        sortField: "nextShort",
                        width: "4X"
                      )
                    },
                    pageSize: 50,
                    selectable: true,
                    selectionValue: local!selectedIndex,
                    selectionSaveInto: a!save(
                      local!selectedCaseId,
                      if(
                        a!isNullOrEmpty(save!value),
                        null,
                        index(index(local!needsVisible, index(save!value, 1, 0), null), "caseId", null)
                      )
                    ),
                    maxSelections: 1,
                    /* SUBTLE_HIGHLIGHT, not ROW_HIGHLIGHT: the solid fill made
                       every semantic colour in the row unreadable at once — the
                       red countdown, the amber agent cell, the status colours.
                       The row's meaning is carried by those colours. */
                    selectionStyle: "SUBTLE_HIGHLIGHT",
                    spacing: "DENSE",
                    borderStyle: "LIGHT"
                  ),
                  /* THE FOOTER IS THE PAGER. A grid pageSize of four would page
                     the whole queue four rows at a time; what the queue wants is
                     a short default view of the top of the queue with everything
                     one click away, which is a toggle over the assembled list,
                     not a page control. Hidden entirely when everything fits. */
                  a!cardLayout(
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(
                          text: if(local!showAllNeeds, "showing all " & local!needsCount, "showing top " & local!nearest & " by priority"),
                          size: "SMALL",
                          color: "#4A5462"
                        ),
                        a!richTextItem(text: "     ", size: "SMALL"),
                        a!richTextItem(
                          text: if(local!showAllNeeds, "Show top " & local!nearest, "View all " & local!needsCount),
                          link: a!dynamicLink(
                            value: not(local!showAllNeeds),
                            saveInto: local!showAllNeeds
                          ),
                          size: "SMALL",
                          style: "STRONG"
                        )
                      }
                    ),
                    showWhen: and(not(local!picked), local!needsCount > local!nearest),
                    style: "#FAFBFC",
                    showBorder: false,
                    padding: "LESS"
                  )
                },
                marginBelow: "STANDARD",
                style: "NONE",
                showBorder: true,
                padding: "NONE",
                shape: "SEMI_ROUNDED"
              ),

              /* ---------- QUEUE 2: ESCALATED — WITH SUPERVISOR ----------
                 MUTED, AND WITH NO ACTION AFFORDANCES, BECAUSE THE WORK IS NOT
                 THE ANALYST'S. These cases left their book for a supervisor's
                 credit decision; the queue exists so the analyst can see where
                 they went, not so anything can be done to them here. The rows
                 are therefore not selectable — selecting one would open a rail
                 whose whole purpose is deciding a case this analyst may not
                 decide. */
              a!cardLayout(
                contents: {
                  a!cardLayout(
                    contents: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: {
                        a!richTextIcon(icon: "circle", size: "SMALL", color: "#96590A"),
                        a!richTextItem(text: "  ESCALATED — WITH SUPERVISOR ", size: "SMALL", color: "#454F5C", style: "STRONG"),
                        a!richTextItem(text: "(" & local!escalatedCount & ")", size: "SMALL", color: "#6E7885", style: "STRONG"),
                        a!richTextItem(text: "  ·  raised from your book, no action needed", size: "SMALL", color: "#6E7885")
                      }
                    ),
                    style: "#FAFBFC",
                    showBorder: false,
                    padding: "LESS"
                  ),
                  a!gridField(
                    labelPosition: "COLLAPSED",
                    emptyGridMessage: "Nothing escalated.",
                    data: local!escalated,
                    /* COLUMN WIDTHS (prompts/032): relative, the Needs your
                       action queue's first five, so the two queues' edges line
                       up; see the note there. Its Fail risk was NARROW, too
                       narrow for the ten-cell bar on a line of its own. */
                    columns: {
                      a!gridColumn(
                        label: "Trade",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(
                              text: index(fv!row, "tradeId", ""),
                              link: a!recordLink(
                                recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
                                identifier: index(fv!row, "caseId", null)
                              ),
                              color: "#5A7392"
                            )
                          },
                          preventWrapping: true
                        ),
                        sortField: "tradeId",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Instrument",
                        value: rule!SO_instrumentCell(
                          direction: index(fv!row, "direction", ""),
                          ticker: index(fv!row, "ticker", ""),
                          assetClass: index(fv!row, "assetClass", ""),
                          detail: index(fv!row, "instrumentName", ""),
                          sideColor: "#6E7885",
                          sideStrong: false,
                          tickerColor: "#454F5C",
                          detailColor: "#6E7885"
                        ),
                        sortField: "ticker",
                        width: "5X"
                      ),
                      a!gridColumn(
                        label: "Counterparty",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: a!richTextItem(text: index(fv!row, "counterparty", ""), size: "SMALL", color: "#454F5C")
                        ),
                        sortField: "counterparty",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Value",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: a!richTextItem(text: index(fv!row, "valueDisplay", ""), size: "SMALL", color: "#454F5C"),
                          align: "RIGHT"
                        ),
                        sortField: "notional",
                        align: "END",
                        width: "3X"
                      ),
                      a!gridColumn(
                        label: "Fail risk",
                        helpTooltip: "Live from " & local!platPred & " — the model's fail probability and risk tier for this trade.",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "probDisplay", "—"), size: "SMALL", color: index(fv!row, "tierColor", "#4A5462"), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "riskTier", ""), size: "SMALL", color: "#6E7885"),
                            char(10),
                            a!forEach_26r10(
                              items: if(a!isNullOrEmpty(index(fv!row, "probPct", null)), tointeger({}), enumerate(10) + 1),
                              expression: a!richTextItem(
                                text: "▇",
                                size: "SMALL",
                                color: if(fv!item <= round_26r11(a!defaultValue(index(fv!row, "probPct", 0), 0) / 10, 0), index(fv!row, "tierColor", "#4A5462"), "#E9EDF2")
                              )
                            )
                          },
                          align: "RIGHT"
                        ),
                        sortField: "probPct",
                        align: "END",
                        width: "4X"
                      ),
                      a!gridColumn(
                        label: "Escalation",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "escLine", ""), size: "SMALL", color: "#B3261E", style: "STRONG"),
                            char(10),
                            a!richTextItem(text: index(fv!row, "escSub", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),
                        sortField: "escLine",
                        width: "8X"
                      ),
                      a!gridColumn(
                        label: "Status",
                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "statusLabel", ""), size: "SMALL", color: "#6E7885", style: "STRONG"),
                            char(10),
                            a!richTextItem(text: "cutoff " & index(fv!row, "cutoffAt", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),
                        sortField: "statusLabel",
                        width: "3X"
                      )
                    },
                    pageSize: 25,
                    selectable: false,
                    spacing: "DENSE",
                    borderStyle: "LIGHT"
                  )
                },
                showWhen: local!escalatedCount > 0,
                marginBelow: "STANDARD",
                style: "NONE",
                showBorder: true,
                padding: "NONE",
                shape: "SEMI_ROUNDED"
              )
            },
            width: "AUTO"
          ),

          /* ---------- PREVIEW RAIL ----------
             Unchanged in structure and unchanged in contract: it takes one
             assembled row map plus the stored assessment. What changed beneath
             it is which grid feeds the selection — NEEDS YOUR ACTION, the only
             queue whose rows are a decision the analyst still owns. */
          a!columnLayout(
            contents: rule!SO_watchlistPreviewRail(
              row: local!selected,
              dataMode: local!dataMode,
              assessmentText: if(
                a!isNullOrEmpty(local!assessment),
                null,
                local!assessment['recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText']
              ),
              assessmentAt: if(
                a!isNullOrEmpty(local!assessment),
                null,
                local!assessment['recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{4143f703-c044-40d9-a2fd-927d6a67795d}createdOn']
              )
            ),
            width: "NARROW_PLUS"
          )
        },
        alignVertical: "TOP"
      )
    },
    focusOnFirstInput: false,
    contentsWidth: "FULL",
    backgroundColor: "#F3F5F8"
  )
)
