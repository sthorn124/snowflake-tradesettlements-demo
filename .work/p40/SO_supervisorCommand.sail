/*
 * SO_supervisorCommand — the house view. Structural authority:
 * mockups/supervisor_command.html.
 *
 * FROM 2026-12-18 (prompts/028, version 23) THE TOP OF THE PAGE IS
 * mockups/supervisor_command_v2.html: two outcome cards (penalties avoided,
 * straight-through with its gauge and four weekly figures), then four tiles
 * through SO_kpiCard's headline tile, then the runway as twelve hour blocks,
 * with Analyst Queues under Exposure by desk and the rail holding Ask and the
 * reasons. Every figure, sub-line and tooltip is the one the page had: only
 * where each sits and how it is drawn changed. The straight-through trend card
 * is gone; its four points are in the straight-through card.
 *
 * ================= ONE QUERY, ONE ROW SET, EVERY NUMBER =================
 * THE RUNWAY/KPI COHERENCE INVARIANT IS ENFORCED BY CONSTRUCTION, not by care.
 * Every figure on this screen — the six KPIs, the runway bars, the desk grid,
 * the reason mix, the analyst queues, the escalations table — comes from ONE
 * query (local!cases) and ONE derived row set (local!rows). Nothing is counted
 * twice by two different expressions, so a chart and the KPI above it cannot
 * drift apart: "unresolved value inside the critical window" IS the
 * inside-window KPI, because it is literally the same list filtered once.
 *
 * The failure this rules out is silent. Two queries per card, each individually
 * correct, together produce a screen whose bar chart and headline number
 * disagree — and nothing errors, because both queries returned valid rows. That
 * is why the invariant is structural rather than a review checklist item.
 *
 * NOR IS CUTOFF STATE RECOMPUTED HERE. SO_cutoffDisplay already emits
 * hoursRemaining, isPast, insideCriticalWindow and a local-frame displayHour —
 * the last two exist FOR this screen. A derived-state rule carries its state to
 * consumers and consumers read it (CLAUDE.md); re-deriving "is this inside four
 * hours" locally is how the KPI and the rail came to disagree at gate A.
 *
 * ================= WHAT THE PERSONA CHANGES =================
 * RECORD-LEVEL SECURITY DOES THE DESK SCOPING AND THIS SCREEN DOES NOTHING TO
 * HELP IT. sam.supervisor carries an unconditional branch on SO Trade and sees
 * every desk; alex.analyst is scoped to EQ_FLOW and would see a one-desk house
 * view with EQ_FLOW-only totals. BOTH ARE CORRECT. The page is gated to
 * SO Supervisors, and the analyst-shaped result is what proves the scoping is
 * real rather than cosmetic (appian-supplemental §5: a count taken as an analyst
 * is never a total).
 *
 * ================= CROSS-CURRENCY, STATED PLAINLY =================
 * The book runs several currencies at once (rule!SO_fxToUsd holds the list;
 * nothing here repeats it) and NOTHING IN THE DATA CARRIES AN
 * FX RATE. Every aggregate goes through rule!SO_fxToUsd, which holds indicative
 * static rates, and every figure it produces renders as "USD eq." with the basis
 * in its tooltip. See that rule's header. Per-currency totals would be honest
 * too, and useless — "value at risk across all desks" is not a number you can
 * read five times.
 *
 * TYPE SCALE: SMALL muted labels, STANDARD semibold ink values everywhere this
 * screen composes text itself. THE EXCEPTIONS ARE THE HEADLINE NUMBERS: the
 * tiles' values, which SO_kpiCard's headline tile renders at LARGE_PLUS, the
 * penalties figure at EXTRA_LARGE and the straight-through count line at
 * MEDIUM_PLUS (prompts/028; until then SO_kpiCard rendered them at LARGE —
 * verified by render, not assumed). That is the
 * ratified KPI treatment from the watchlist gate and it is not this screen's to
 * change; the rail canon's "no LARGE anywhere" governs rails and panels, where
 * a headline number would be competing with prose. A KPI tile IS a headline
 * number and nothing else. Noted explicitly because an earlier draft of this
 * comment claimed no LARGE on the screen at all, which the render disproved.
 *
 * PROVENANCE: field-level marks on Snowflake intelligence (fail probability,
 * predicted reason, counterparty history); card-level "live read" tags on
 * wholly-Snowflake-served panels. Counts of our own cases and every penalty
 * figure are Appian-computed and carry no mark.
 * FROM 2026-12-17 (prompts/021) THE LOGO SHOWS IN TWO PLACES ONLY, where the
 * platform's AI output is: the "Open fails by predicted reason" tag and the
 * Ask panel's title. The top line and the value-at-risk tile keep their words
 * and tooltips; the "Exposure by desk" tag is gone, its tooltip on the heading.
 *
 * PROMPTS/029 (2026-12-18): a "Predicted fails prevented" card under the
 * penalties card, in the outcomes row's left column (one number, a bar, one
 * line; the rest in its tooltip), and "$" on the penalties card's two money
 * figures. No other figure on the page takes a "$".
 *
 * DATA MODE (prompts/011, 2026-12-12): every trade, instrument, counterparty,
 * prediction and settlement-history reference comes from rule!SO_dataRef for the
 * mode read once from rule!SO_dataMode. A mark shows only where the value is read
 * from Snowflake (local!snowPred, local!snowTrade); labels and tooltips name the
 * platform read.
 */
a!localVariables(
  local!dataMode: rule!SO_dataMode(),
  /* PROVENANCE FOLLOWS THE DATA MODE (prompts/011): the Snowflake mark goes only on
     values read from Snowflake. Predictions are Snowflake in SNOWFLAKE mode only;
     notional and settlement history in SNOWFLAKE and BOTH. From 2026-12-14
     (prompts/012) a value read from Databricks carries the Databricks mark in the
     same place, so exactly one mark shows. */
  local!snowPred: local!dataMode = "SNOWFLAKE",
  local!snowTrade: local!dataMode <> "DATABRICKS",
  local!platPred: if(local!snowPred, "Snowflake", "Databricks"),
  local!platTrade: if(local!snowTrade, "Snowflake", "Databricks"),
  local!dr_case_trade_notional: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
  local!dr_case_trade_currency: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
  local!dr_case_trade_brokerConfirmationLagHrs: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.brokerConfirmationLagHrs"),
  local!dr_case_instrument_ticker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
  local!dr_case_instrument_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.name"),
  local!dr_case_counterparty_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
  local!dr_case_counterparty_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.riskTier"),
  local!dr_case_trade_counterpartyId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.counterpartyId"),
  local!dr_case_instrument_assetClass: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
  local!dr_case_prediction_failProbability: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.failProbability"),
  local!dr_case_prediction_riskTier: rule!SO_dataRef(dataMode: local!dataMode, key: "case.prediction.riskTier"),
  local!dr_rt_history: rule!SO_dataRef(dataMode: local!dataMode, key: "rt.history"),
  local!dr_history_daysLate: rule!SO_dataRef(dataMode: local!dataMode, key: "history.daysLate"),
  local!dr_history_status: rule!SO_dataRef(dataMode: local!dataMode, key: "history.status"),
  local!dr_history_actualSettlementDate: rule!SO_dataRef(dataMode: local!dataMode, key: "history.actualSettlementDate"),
  /* ---------------- THE ONE QUERY ----------------
     No session filter: this is the BOOK, not one demo run. Record-level
     security is what scopes it, which is the whole point of the persona
     contrast above. */
  local!cases: a!queryRecordType(
    recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
    fields: {
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{10200e99-176e-44ce-a5dc-3c5c45847da5}createdOn',
      'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4ac3036c-ab51-4940-a5d5-363e4f2a8a09}modifiedOn',
      local!dr_case_trade_notional,
      local!dr_case_trade_currency,
      local!dr_case_trade_brokerConfirmationLagHrs,
      local!dr_case_instrument_ticker,
      local!dr_case_instrument_name,
      local!dr_case_counterparty_name,
      local!dr_case_counterparty_riskTier,
      local!dr_case_prediction_failProbability,
      local!dr_case_prediction_riskTier,
      local!dr_case_trade_counterpartyId,
      local!dr_case_instrument_assetClass
    },
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500,
      sort: a!sortInfo(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', ascending: true))
  ).data,

  /* ---------------- ONE DERIVED ROW PER CASE ---------------- */
  local!rows: a!forEach_26r10(
    items: local!cases,
    expression: a!localVariables(
      local!co: rule!SO_cutoffDisplay(cutoffTs: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', null)),
      local!st: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', ""),
      local!ccy: index(fv!item, local!dr_case_trade_currency, ""),
      local!notional: todecimal_26r9(a!defaultValue(index(fv!item, local!dr_case_trade_notional, null), 0)),
      local!sd: rule!SO_statusDisplay(status: local!st),
      local!isResolved: or(local!st = "Resolved - Straight Through", local!st = "Resolved - Analyst"),
      a!map(
        caseId: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', null),
        tradeId: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID', ""),
        status: local!st,
        statusLabel: index(local!sd, "label", local!st),
        statusColor: index(local!sd, "color", "#454F5C"),
        desk: a!defaultValue(index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{0653bdd6-0407-4cb1-a790-737cd07bef85}desk', ""), "—"),
        failReason: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', ""),
        reasonLabel: index(rule!SO_failReasonDisplay(failReason: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason', ""), short: false), "label", "—"),
        ticker: a!defaultValue(index(fv!item, local!dr_case_instrument_ticker, ""), "—"),
        instName: a!defaultValue(index(fv!item, local!dr_case_instrument_name, ""), ""),
        cptyName: a!defaultValue(index(fv!item, local!dr_case_counterparty_name, ""), ""),
        cptyTier: rule!SO_riskTierDisplay(riskTier: index(fv!item, local!dr_case_counterparty_riskTier, "")),
        predTier: rule!SO_riskTierDisplay(riskTier: index(fv!item, local!dr_case_prediction_riskTier, "")),
        probability: index(fv!item, local!dr_case_prediction_failProbability, null),
        notional: local!notional,
        ccy: local!ccy,
        usd: rule!SO_fxToUsd(amount: local!notional, currency: local!ccy),
        counterpartyId: index(fv!item, local!dr_case_trade_counterpartyId, null),
        assetClass: index(fv!item, local!dr_case_instrument_assetClass, null),
        lag: todecimal_26r9(a!defaultValue(index(fv!item, local!dr_case_trade_brokerConfirmationLagHrs, null), 0)),
        hasLag: not(a!isNullOrEmpty(index(fv!item, local!dr_case_trade_brokerConfirmationLagHrs, null))),
        cutoff: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{8fad5b1f-c63c-44e6-a4de-5b87bf59f0ad}cutoffTs', null),
        hrsLeft: todecimal_26r9(a!defaultValue(index(local!co, "hoursRemaining", 0), 0)),
        isPast: a!defaultValue(index(local!co, "isPast", false), false),
        inWindow: a!defaultValue(index(local!co, "insideCriticalWindow", false), false),
        /* LOCAL-FRAME hour for the runway buckets, from SO_cutoffDisplay —
           derived through text() there precisely because hour() returns UTC. */
        displayHour: index(local!co, "displayHour", null),
        /* The cutoff's clock hour from the start of the current one, from
           SO_cutoffDisplay (prompts/031): the runway's block. Null when the
           cutoff has passed or there is none. */
        hourIndex: index(local!co, "hourIndex", null),
        atText: index(local!co, "atText", ""),
        isResolved: local!isResolved,
        isOpen: not(local!isResolved),
        isEscalated: local!st = "Escalated",
        inRemediation: local!st = "In Remediation",
        straightThrough: local!st = "Resolved - Straight Through",
        assignee: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee', null),
        assigneeName: if(
          a!isNullOrEmpty(index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee', null)),
          "Unassigned",
          user(index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee', null), "firstName") & " " & user(index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee', null), "lastName")
        ),
        confidence: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore', null),
        createdOn: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{10200e99-176e-44ce-a5dc-3c5c45847da5}createdOn', null),
        modifiedOn: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4ac3036c-ab51-4940-a5d5-363e4f2a8a09}modifiedOn', null),
        /* THE DAY IT RESOLVED, from the field that actually records it. Written
           by the resolution write path on every lane — the agent's straight
           through, the analyst's disposition — so unlike modifiedOn it is
           populated on process-written rows as well as fixtures (measured on
           all of both, 2026-09-24). This is the cycle trend's grouping key. */
        resolvedOn: index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn', null),
        ageHrs: if(a!isNullOrEmpty(index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{10200e99-176e-44ce-a5dc-3c5c45847da5}createdOn', null)), f#0.0, todecimal_26r9(index(fv!item, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{10200e99-176e-44ce-a5dc-3c5c45847da5}createdOn', null) - now()) * -24)
      )
    )
  ),

  /* ---------------- THE FILTERED SETS — index(), never a second query ----------------
     wherecontains over a parallel boolean list, because a!flatten of
     if(cond,{x},{}) returns a value whose type shifts when nothing matches and
     count() on it then lies (§4: count() returns 1 on a list of dictionaries). */
  local!openIdx: wherecontains(true, a!forEach_26r10(items: local!rows, expression: index(fv!item, "isOpen", false))),
  local!open: if(a!isNullOrEmpty(local!openIdx), {}, index(local!rows, local!openIdx, {})),
  local!escIdx: wherecontains(true, a!forEach_26r10(items: local!rows, expression: index(fv!item, "isEscalated", false))),
  local!escalated: if(a!isNullOrEmpty(local!escIdx), {}, index(local!rows, local!escIdx, {})),
  local!resIdx: wherecontains(true, a!forEach_26r10(items: local!rows, expression: index(fv!item, "isResolved", false))),
  local!resolved: if(a!isNullOrEmpty(local!resIdx), {}, index(local!rows, local!resIdx, {})),
  /* INSIDE THE CRITICAL WINDOW — this list IS the KPI and IS the leftmost
     runway bars. Same rows, filtered once, read twice. */
  local!insideIdx: wherecontains(true, a!forEach_26r10(items: local!open, expression: index(fv!item, "inWindow", false))),
  local!inside: if(a!isNullOrEmpty(local!insideIdx), {}, index(local!open, local!insideIdx, {})),
  /* CARRIED OVER: open and already past its cutoff — it did not clear in its own
     cycle, which is what carryover means. The mockup's "▲12 vs yesterday" and
     "10-day avg" cannot be built: a single-session fixture has no yesterday to
     difference against, and inventing one is the fixture-prose failure. */
  local!carriedIdx: wherecontains(true, a!forEach_26r10(items: local!open, expression: index(fv!item, "isPast", false))),
  local!carried: if(a!isNullOrEmpty(local!carriedIdx), {}, index(local!open, local!carriedIdx, {})),

  local!openCount: count(local!open),
  local!resolvedCount: count(local!resolved),
  local!varUsd: if(local!openCount = 0, 0, sum(a!forEach_26r10(items: local!open, expression: index(fv!item, "usd", 0)))),
  local!insideUsd: if(count(local!inside) = 0, 0, sum(a!forEach_26r10(items: local!inside, expression: index(fv!item, "usd", 0)))),
  /* The conversion note for every "USD eq." figure on this screen. The same
     sentence the watchlist carries. It states the basis and names no list of
     currencies: SO_fxToUsd holds the list, and a copy in a tooltip goes stale
     (this one named four of seven until 2026-11-13). */
  local!fxBasisNote: "Cross-currency total: nothing in the source data carries an FX rate. Converted at indicative static rates (SO_fxToUsd) for aggregation only — not a market feed, not a rate of record.",
  local!stCount: if(local!resolvedCount = 0, 0, sum(a!forEach_26r10(items: local!resolved, expression: if(index(fv!item, "straightThrough", false), 1, 0)))),

  /* PENALTIES AVOIDED (prompts/020) — each resolved case's expected penalty,
     as the case screen gives it: the daily accrual at its asset class's rate
     (SO_penaltyAccrual) times the days its counterparty's fails for that reason
     have usually run late (SO_usualDaysLate), converted to USD eq. The averages
     for every case come from ONE grouped query (SO_failHistoryStats).
     FROM prompts/023 THE TILE READS THE LAST 30 DAYS: these resolved cases plus
     the cases the desk closed on time in that window (SO_penaltiesAvoidedRecent,
     rows of SO Past Case), priced the same way. So the stats are read once
     whether or not a case is resolved, and passed to both. Appian-computed,
     no mark. */
  local!failStats: rule!SO_failHistoryStats(dataMode: local!dataMode),
  local!avoidedUsd: if(local!resolvedCount = 0, 0, sum(a!forEach_26r10(
    items: local!resolved,
    expression: a!localVariables(
      local!u: rule!SO_usualDaysLate(
        counterpartyId: index(fv!item, "counterpartyId", null),
        failReason: index(fv!item, "failReason", null),
        dataMode: local!dataMode,
        stats: local!failStats
      ),
      local!days: index(local!u, "days", null),
      if(
        a!isNullOrEmpty(local!days),
        0,
        rule!SO_fxToUsd(
          amount: todecimal_26r9(a!defaultValue(index(rule!SO_penaltyAccrual(
            value: index(fv!item, "notional", 0),
            currency: index(fv!item, "ccy", ""),
            assetClass: index(fv!item, "assetClass", null),
            days: local!days
          ), "total", 0), 0)),
          currency: index(fv!item, "ccy", "")
        )
      )
    )
  ))),
  local!recentAvoided: rule!SO_penaltiesAvoidedRecent(dataMode: local!dataMode, stats: local!failStats),
  local!recentCount: a!defaultValue(index(local!recentAvoided, "count", 0), 0),
  local!windowDays: a!defaultValue(index(local!recentAvoided, "windowDays", 30), 30),
  local!avoidedTotalUsd: local!avoidedUsd + a!defaultValue(index(local!recentAvoided, "totalUsd", 0), 0),
  local!avoidedCount: local!resolvedCount + local!recentCount,
  /* STRAIGHT-THROUGH OVER THE LAST 30 DAYS (prompts/024). The same rule's rows:
     every case the desk closed in the window, how many the agent released
     (closed by "SO Triage Agent"), by week and by desk. The tile, the trend and
     the desk STP column are those plus the resolved cases on this page, which
     count in the last week. The rows are SO Past Case, Appian's own table, so
     no mark. */
  local!recentClosed: a!defaultValue(index(local!recentAvoided, "closedCount", 0), 0),
  local!recentAgent: a!defaultValue(index(local!recentAvoided, "agentCount", 0), 0),
  local!recentWeeks: a!defaultValue(index(local!recentAvoided, "byWeek", {}), {}),
  local!recentDesks: a!defaultValue(index(local!recentAvoided, "byDesk", {}), {}),
  local!st30Count: local!stCount + local!recentAgent,
  local!st30Total: local!resolvedCount + local!recentClosed,
  local!st30Pct: if(local!st30Total = 0, 0, tointeger(round_26r11(100 * local!st30Count /_26r9 local!st30Total, 0))),
  /* PREDICTED FAILS PREVENTED (prompts/029). The number is the count the
     penalties card's tooltip states (local!avoidedCount), out of every case
     closed in the window (local!st30Total, the straight-through card's B). The
     30-day rows that settled late, from the same rule, feed only the card's
     tooltip. */
  local!preventedFill: if(local!st30Total = 0, 0,
    tointeger(round_26r11(32 * local!avoidedCount /_26r9 local!st30Total, 0))),
  local!lateCount: a!defaultValue(index(local!recentAvoided, "lateCount", 0), 0),
  local!lateDaysAvg: index(local!recentAvoided, "lateDaysAvg", null),
  local!lateAccruedUsd: a!defaultValue(index(local!recentAvoided, "lateAccruedUsd", 0), 0),
  local!gatePct: tointeger(round_26r11(100 * cons!SO_CONFIDENCE_THRESHOLD, 0)),
  /* WHAT FAILS COST THE BOOK A YEAR (SO_failsCostPerYear): the same sum over
     every failed settlement in the history, divided by the years it spans.
     One grouped query and two one-row reads. */
  local!failsYear: rule!SO_failsCostPerYear(dataMode: local!dataMode),

  /* HOW LONG EACH ESCALATION HAS WAITED, one value per escalated row, read by
     the escalations grid's Waiting column, its sort and the tile's oldest wait
     (prompts/031, 2026-12-18). Waiting is measured from the write that
     escalated the case (modifiedOn), not from creation. A case a process wrote
     has no modifiedOn, so the demo's own escalation read "0h 00m" until that
     day; such a case is measured from its newest "Escalated" event (event type
     7, read from SO Settlement Case Event Type that day: the type both
     SO_triageCase's escalate lane, node 23, and SO_escalateCase, node 4,
     write). One query for all such cases, by their ids; {-1} stands in for an
     empty id list, which a query filter refuses. A case with neither waits 0. */
  local!escNoModIdx: wherecontains(true, a!forEach_26r10(items: local!escalated,
    expression: a!isNullOrEmpty(index(fv!item, "modifiedOn", null)))),
  local!escNoModIds: tointeger(a!forEach_26r10(items: local!escNoModIdx,
    expression: index(index(local!escalated, fv!item, null), "caseId", null))),
  local!escEvents: if(
    a!isNullOrEmpty(local!escNoModIds),
    {},
    a!queryRecordType(
      recordType: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
      fields: {
        'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId',
        'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp'
      },
      filters: {
        a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "in", value: if(a!isNullOrEmpty(local!escNoModIds), { -1 }, local!escNoModIds)),
        a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId', operator: "=", value: 7)
      },
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500,
        sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false))
    ).data
  ),
  local!escEventIds: tointeger(a!forEach_26r10(items: local!escEvents, expression: fv!item['recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId'])),
  local!escEventTs: a!forEach_26r10(items: local!escEvents, expression: fv!item['recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp']),
  local!escWaitHrs: a!forEach_26r10(
    items: local!escalated,
    expression: a!localVariables(
      local!m: index(fv!item, "modifiedOn", null),
      /* newest first, so the first match is the newest Escalated event */
      local!pos: wherecontains(tointeger(index(fv!item, "caseId", null)), local!escEventIds),
      local!from: if(
        a!isNullOrEmpty(local!m),
        if(a!isNullOrEmpty(local!pos), null, index(local!escEventTs, index(local!pos, 1, 0), null)),
        local!m
      ),
      todecimal_26r9(if(a!isNullOrEmpty(local!from), 0,
        todecimal_26r9(a!defaultValue(local!from, now()) - now()) * -24))
    )
  ),
  /* OLDEST ESCALATION, for the SLA sub-line: the largest of those waits. */
  local!oldestEscHrs: if(count(local!escalated) = 0, f#0.0, max(local!escWaitHrs)),

  /* ---------------- HISTORIC DAYS LATE — A SAMPLE, LABELLED AS ONE ----------------
     SETTLEMENT_HISTORY holds thousands of fails; this reads the 500 most recent
     and averages DAYS_LATE. Calling a 500-row sample "the average" would be the
     fixture-prose failure in a new costume, so the sub-line says "last 500"
     out loud. */
  local!lateSample: a!queryRecordType(
    recordType: local!dr_rt_history,
    fields: { local!dr_history_daysLate },
    filters: a!queryFilter(field: local!dr_history_status, operator: "=", value: "FAILED"),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500,
      sort: a!sortInfo(field: local!dr_history_actualSettlementDate, ascending: false))
  ).data,
  local!avgDaysLate: if(
    a!isNullOrEmpty(local!lateSample),
    null,
    sum(a!forEach_26r10(items: local!lateSample, expression: todecimal_26r9(a!defaultValue(index(fv!item, local!dr_history_daysLate, 0), 0))))
      /_26r9 count(local!lateSample)
  ),

  /* ---------------- DESK ROLL-UP ---------------- */
  /* DISTINCT VIA union(list, list) — NOT union(list, {}). MEASURED here:
     the empty-array form fails validation with "Invalid types, can only act on
     data of the same type (Text, Any Type)", because {} is Any Type and union
     will not mix. Unioning a list with itself is the working distinct idiom. */
  local!deskList: a!forEach_26r10(items: local!rows, expression: index(fv!item, "desk", "—")),
  local!desks: if(a!isNullOrEmpty(local!deskList), {}, union(local!deskList, local!deskList)),
  local!deskRows: a!forEach_26r10(
    items: local!desks,
    expression: a!localVariables(
      local!d: fv!item,
      local!dOpenIdx: wherecontains(true, a!forEach_26r10(items: local!open, expression: index(fv!item, "desk", "") = local!d)),
      local!dOpen: if(a!isNullOrEmpty(local!dOpenIdx), {}, index(local!open, local!dOpenIdx, {})),
      local!dResIdx: wherecontains(true, a!forEach_26r10(items: local!resolved, expression: index(fv!item, "desk", "") = local!d)),
      local!dRes: if(a!isNullOrEmpty(local!dResIdx), {}, index(local!resolved, local!dResIdx, {})),
      /* prompts/024: the desk's cases closed in the last 30 days (byDesk). */
      local!dRecIdx: if(a!isNullOrEmpty(local!recentDesks), {},
        wherecontains(tostring(local!d), a!forEach_26r10(items: local!recentDesks, expression: tostring(index(fv!item, "desk", ""))))),
      local!dRec: if(a!isNullOrEmpty(local!dRecIdx), null, index(local!recentDesks, local!dRecIdx[1], null)),
      local!dSt: if(count(local!dRes) = 0, 0, sum(a!forEach_26r10(items: local!dRes, expression: if(index(fv!item, "straightThrough", false), 1, 0)))),
      local!dStAll: local!dSt + a!defaultValue(index(local!dRec, "agent", 0), 0),
      local!dAll: count(local!dRes) + a!defaultValue(index(local!dRec, "closed", 0), 0),
      a!map(
        desk: local!d,
        open: count(local!dOpen),
        usd: if(count(local!dOpen) = 0, 0, sum(a!forEach_26r10(items: local!dOpen, expression: index(fv!item, "usd", 0)))),
        inside: if(count(local!dOpen) = 0, 0, sum(a!forEach_26r10(items: local!dOpen, expression: if(index(fv!item, "inWindow", false), 1, 0)))),
        escalated: if(count(local!dOpen) = 0, 0, sum(a!forEach_26r10(items: local!dOpen, expression: if(index(fv!item, "isEscalated", false), 1, 0)))),
        resolved: count(local!dRes),
        stPct: if(local!dAll = 0, null,
          tointeger(round_26r11(100 * local!dStAll /_26r9 local!dAll, 0)))
      )
    )
  ),
  /* Decimal is correct here — this one is only ever a divisor for the bar
     scale, never a wherecontains needle. Guarded against zero so an empty book
     cannot divide by nothing. */
  local!maxDeskUsd: todecimal_26r9(max({ 1, if(count(local!deskRows) = 0, 1, max(a!forEach_26r10(items: local!deskRows, expression: todecimal_26r9(index(fv!item, "usd", 0))))) })),

  /* ---------------- REASON MIX ----------------
     THE FOUR CANON REASONS IN CANON ORDER, not whatever the data happens to
     contain — a reason with zero open cases is information ("nothing on
     counterparty default today"), and letting the list be data-driven would make
     it silently disappear. */
  local!reasonKeys: { "insufficient_securities", "funding_gap", "operational_error", "counterparty_default" },
  local!reasonRows: a!forEach_26r10(
    items: local!reasonKeys,
    expression: a!localVariables(
      local!r: fv!item,
      local!rIdx: wherecontains(true, a!forEach_26r10(items: local!open, expression: index(fv!item, "failReason", "") = local!r)),
      local!rSet: if(a!isNullOrEmpty(local!rIdx), {}, index(local!open, local!rIdx, {})),
      a!map(
        reason: local!r,
        label: index(rule!SO_failReasonDisplay(failReason: local!r, short: false), "label", local!r),
        n: count(local!rSet),
        usd: if(count(local!rSet) = 0, 0, sum(a!forEach_26r10(items: local!rSet, expression: index(fv!item, "usd", 0))))
      )
    )
  ),
  /* tointeger() ON THE MAX, and it is not decoration: max() over an INTEGER
     list returns Number (Decimal) (§4), and the wherecontains below then refuses
     to compare it against the integer list — "Invalid types, can only act on
     data of the same type (Number (Decimal), Number (Integer))". Measured here. */
  local!maxReasonN: tointeger(if(count(local!reasonRows) = 0, 1, max({ 1, max(a!forEach_26r10(items: local!reasonRows, expression: tointeger(index(fv!item, "n", 0)))) }))),
  local!topReason: if(count(local!reasonRows) = 0, null, index(local!reasonRows, index(wherecontains(local!maxReasonN, a!forEach_26r10(items: local!reasonRows, expression: tointeger(index(fv!item, "n", 0)))), 1, 1), null)),

  /* ---------------- ANALYST QUEUES ----------------
     Open work only, grouped by who holds it, with Unassigned as a real bucket
     rather than a gap — unowned work is the thing a supervisor is looking for. */
  local!ownerList: a!forEach_26r10(items: local!open, expression: index(fv!item, "assigneeName", "Unassigned")),
  local!owners: if(a!isNullOrEmpty(local!ownerList), {}, union(local!ownerList, local!ownerList)),
  local!queueRows: a!forEach_26r10(
    items: local!owners,
    expression: a!localVariables(
      local!o: fv!item,
      local!qIdx: wherecontains(true, a!forEach_26r10(items: local!open, expression: index(fv!item, "assigneeName", "Unassigned") = local!o)),
      local!q: if(a!isNullOrEmpty(local!qIdx), {}, index(local!open, local!qIdx, {})),
      a!map(
        owner: local!o,
        isUnassigned: local!o = "Unassigned",
        n: count(local!q),
        urgent: if(count(local!q) = 0, 0, sum(a!forEach_26r10(items: local!q, expression: if(index(fv!item, "inWindow", false), 1, 0)))),
        desks: a!localVariables(
          local!dl: a!forEach_26r10(items: local!q, expression: index(fv!item, "desk", "")),
          if(a!isNullOrEmpty(local!dl), "", joinarray(union(local!dl, local!dl), " · "))
        ),
        oldestHrs: if(count(local!q) = 0, f#0.0, max(a!forEach_26r10(items: local!q, expression: todecimal_26r9(index(fv!item, "ageHrs", 0)))))
      )
    )
  ),
  local!maxQueue: tointeger(if(count(local!queueRows) = 0, 1, max({ 1, max(a!forEach_26r10(items: local!queueRows, expression: tointeger(index(fv!item, "n", 0)))) }))),

  /* ---------------- CUTOFF RUNWAY ----------------
     TWELVE CLOCK HOURS FROM THE CURRENT ONE (prompts/031, 2026-12-18; until
     then the blocks were filled by whole hours from now under the same clock
     labels, so at 12:15 the "13:00" block held cutoffs from 13:15 to 14:15).
     A row's block is SO_cutoffDisplay's hourIndex, the hour the watchlist's
     cutoff strip reads too, so a case sits under the same hour label on both
     pages: a cutoff at 14:00 is in the "14:00" block. The label is built from
     text(now(),"HH"), the local frame (hour() would return UTC). "Settling
     later" is the rows whose hourIndex is 12 or more.
     Past-cutoff open cases fall outside this window ON PURPOSE: they are the
     carryover figure in the first KPI, and counting them here as well would
     show the same case twice. */
  local!nowHour: tointeger(text(now(), "HH")),
  local!runwayCats: a!forEach_26r10(items: enumerate(12), expression: text(mod(local!nowHour + fv!item, 24), "00") & ":00"),
  local!runwayUnresolved: a!forEach_26r10(
    items: enumerate(12),
    expression: a!localVariables(
      local!h: fv!item,
      sum(a!forEach_26r10(items: local!open, expression:
        if(and(a!defaultValue(index(fv!item, "hourIndex", null), -1) = local!h, not(index(fv!item, "inRemediation", false))),
          todecimal_26r9(index(fv!item, "usd", 0)) /_26r9 1000000, 0)))
    )
  ),
  local!runwayRemediation: a!forEach_26r10(
    items: enumerate(12),
    expression: a!localVariables(
      local!h: fv!item,
      sum(a!forEach_26r10(items: local!open, expression:
        if(and(a!defaultValue(index(fv!item, "hourIndex", null), -1) = local!h, index(fv!item, "inRemediation", false)),
          todecimal_26r9(index(fv!item, "usd", 0)) /_26r9 1000000, 0)))
    )
  ),
  local!runwayTotal: sum(local!runwayUnresolved) + sum(local!runwayRemediation),
  /* RECONCILE THE RUNWAY AGAINST THE HEADLINE, ON SCREEN.
     The bars cover twelve hours; Value at risk covers the whole open book. On
     this book that is 519M of bars under a 653M headline, and a supervisor is
     right to ask where the other 134M went. Two places, both legitimate:
     already past cutoff (the carryover figure) and settling beyond the window.
     Rather than leave the reader to subtract, the card says it. The invariant
     is not "every number is equal" — it is that every number comes from the
     same rows and the screen accounts for the difference. */
  local!beyondIdx: wherecontains(true, a!forEach_26r10(items: local!open,
    expression: a!defaultValue(index(fv!item, "hourIndex", null), -1) >= 12)),
  local!beyond: if(a!isNullOrEmpty(local!beyondIdx), {}, index(local!open, local!beyondIdx, {})),
  local!outsideUsd: local!varUsd - (local!runwayTotal * 1000000),
  /* TWELVE BLOCKS FROM THE SAME TWO SERIES (prompts/028). An hour's value is
     its two series added. An hour whose in-remediation part is more than its
     unresolved part is amber; every other hour with value is red, in three
     steps by its share of the largest such hour: up to a third, up to two
     thirds, above. An empty hour is grey and shows a dot. */
  local!runwayHours: a!forEach_26r10(
    items: enumerate(12) + 1,
    expression: a!localVariables(
      local!u: todecimal_26r9(index(local!runwayUnresolved, fv!item, 0)),
      local!r: todecimal_26r9(index(local!runwayRemediation, fv!item, 0)),
      a!map(
        label: index(local!runwayCats, fv!item, ""),
        t: local!u + local!r,
        rem: local!r > local!u
      )
    )
  ),
  local!runwayRedMax: max({ 0, max(a!forEach_26r10(items: local!runwayHours,
    expression: if(and(index(fv!item, "t", 0) > 0, not(index(fv!item, "rem", false))), index(fv!item, "t", 0), 0))) }),
  /* The two sentences that sat under the old chart, word for word: they are
     now the heading's tooltip. */
  local!runwayNote: rule!SO_fmtMoney(amount: local!runwayTotal * 1000000, currency: "", compact: true) & " USD eq. settling in the next 12 hours"
    & if(
      local!outsideUsd <= 0,
      "  —  the whole open book settles inside twelve hours.",
      "  ·  " & rule!SO_fmtMoney(amount: local!outsideUsd, currency: "", compact: true)
        & " outside them (" & count(local!carried) & " past cutoff, "
        & count(local!beyond) & " settling later) — the two make up the "
        & rule!SO_fmtMoney(amount: local!varUsd, currency: "", compact: true) & " headline."
    )
    & char(10)
    & "At-risk value only — the book's total hourly settlement volume is not derivable (settlement dates carry no time of day).",

  /* ---------------- STRAIGHT-THROUGH, BY WEEK ----------------
     From prompts/028 the four weekly figures are drawn in the straight-through
     card and the trend card is gone. The by-day cycle rows that fed only that
     card's text when the rule returned no rows went with it. */
  /* prompts/024: THE TREND IS BY WEEK OVER THE LAST 30 DAYS. Four points,
     oldest first, from the rule's byWeek; the resolved cases on this page count
     in the last. The cycle rows above feed only the text shown when the rule
     returns no rows. */
  local!weekLabels: { "4 wks", "3 wks", "2 wks", "last 7 days" },
  local!weekRows: a!forEach_26r10(
    items: { 1, 2, 3, 4 },
    expression: a!localVariables(
      local!w: index(local!recentWeeks, fv!item, null),
      local!wClosed: a!defaultValue(index(local!w, "closed", 0), 0) + if(fv!item = 4, local!resolvedCount, 0),
      local!wAgent: a!defaultValue(index(local!w, "agent", 0), 0) + if(fv!item = 4, local!stCount, 0),
      a!map(
        label: index(local!weekLabels, fv!item, ""),
        closed: local!wClosed,
        agent: local!wAgent,
        pct: if(local!wClosed = 0, null, tointeger(round_26r11(100 * local!wAgent /_26r9 local!wClosed, 0)))
      )
    )
  ),
  local!haveTrend: local!recentClosed > 0,
  /* The change over four weeks: the last week's figure less the first's. */
  local!wFirst: index(index(local!weekRows, 1, null), "pct", null),
  local!wLast: index(index(local!weekRows, 4, null), "pct", null),
  local!wDelta: if(or(a!isNullOrEmpty(local!wFirst), a!isNullOrEmpty(local!wLast)), null,
    tointeger(local!wLast) - tointeger(local!wFirst)),

  /* ---------------- ESCALATIONS, WITH THE REASON COMPOSED ----------------
     "Why escalated" is composed from the row at render time, in the same order
     the triage lane decides it: a reason override first (counterparty default
     routes to a human whatever it scored), then timing, then the gate. A stored
     free-text reason would drift from the case; this cannot. */
  /* SORTED OLDEST-FIRST FOR REAL, because the card header claims it. Sorting a
     dictionary array goes through todatasubset + a!pagingInfo(sort:) — the
     Function Recipes form; a!sortInfo's own page prohibits it and is wrong
     (appian-supplemental §1: a working example outranks a general prohibition,
     proven by render). */
  local!escRowsUnsorted: a!forEach_26r10(
    items: local!escalated,
    expression: a!localVariables(
      local!e: fv!item,
      /* TYPED ON EVERY ROW (2026-12-14). This is the sort key of escRows, and
         todatasubset refuses a key whose rows differ in type. The f#0.0 literal
         read back as type 198 under testInterface on the process-written case
         (empty modifiedOn) while the stamped rows were type 2, and the page did
         not render. todecimal_26r9 around the whole value makes it Number
         (Decimal) on every row. */
      /* the row's wait, as local!escWaitHrs worked it out (prompts/031) */
      local!waitHrs: todecimal_26r9(index(local!escWaitHrs, fv!index, 0)),
      local!lag: todecimal_26r9(index(local!e, "lag", 0)),
      local!hrs: todecimal_26r9(index(local!e, "hrsLeft", 0)),
      local!timingFails: and(index(local!e, "hasLag", false), or(index(local!e, "isPast", false), local!lag >= local!hrs)),
      a!map(
        caseId: index(local!e, "caseId", null),
        tradeId: index(local!e, "tradeId", ""),
        ticker: index(local!e, "ticker", "—"),
        instName: index(local!e, "instName", ""),
        desk: index(local!e, "desk", "—"),
        reasonLabel: index(local!e, "reasonLabel", "—"),
        failReason: index(local!e, "failReason", ""),
        money: rule!SO_fmtMoney(amount: index(local!e, "notional", 0), currency: index(local!e, "ccy", ""), compact: true),
        why: if(
          index(local!e, "failReason", "") = "counterparty_default",
          "Credit decision required",
          if(local!timingFails, "Confirmation lag exceeds window", "Held below the release gate")
        ),
        whyNote: if(
          index(local!e, "failReason", "") = "counterparty_default",
          "counterparty-default cases route to a human regardless of score",
          if(
            local!timingFails,
            if(
              index(local!e, "isPast", false),
              text(round_26r11(local!lag, 1), "0.0") & "h lag · cutoff passed at " & index(local!e, "atText", "") & " — fail management, not remediation",
              text(round_26r11(local!lag, 1), "0.0") & "h lag · " & text(round_26r11(local!hrs, 1), "0.0") & "h to cutoff — cannot complete straight-through"
            ),
            if(
              a!isNullOrEmpty(index(local!e, "confidence", null)),
              "no auto-release score on this case",
              "auto-release score " & tointeger(round_26r11(100 * todecimal_26r9(index(local!e, "confidence", 0)), 0)) & " below the gate at " & tointeger(round_26r11(100 * cons!SO_CONFIDENCE_THRESHOLD, 0))
            )
          )
        ),
        waitHrs: local!waitHrs,
        waitText: floor(local!waitHrs) & "h " & text(floor((local!waitHrs - floor(local!waitHrs)) * 60), "00") & "m",
        waitColor: if(local!waitHrs >= 2, "#B3261E", if(local!waitHrs >= 1, "#96590A", "#1B2330"))
      )
    )
  ),
  local!escRows: if(
    count(local!escRowsUnsorted) = 0,
    {},
    todatasubset(local!escRowsUnsorted, a!pagingInfo(startIndex: 1, batchSize: 100,
      sort: a!sortInfo(field: "waitHrs", ascending: false))).data
  ),

  /* ---------------- OUTCOMES (prompts/028) ----------------
     The penalties card's bar is the tile's value as a share of the monthly
     figure the tile's line already quoted, 100 at most. No yearly figure, no
     bar and no share. */
  local!monthUsd: if(a!isNullOrEmpty(index(local!failsYear, "perYearUsd", null)), null,
    todecimal_26r9(index(local!failsYear, "perYearUsd", 0)) / 12),
  local!avoidedPct: if(or(a!isNullOrEmpty(local!monthUsd), a!defaultValue(local!monthUsd, 0) <= 0), null,
    tointeger(round_26r11(100 * local!avoidedTotalUsd /_26r9 local!monthUsd, 0))),
  local!avoidedBarFill: if(a!isNullOrEmpty(local!avoidedPct), 0,
    tointeger(round_26r11(32 * min({ 100, local!avoidedPct }) /_26r9 100, 0))),
  /* The escalations tile turns solid while the oldest escalation has waited
     longer than the SLA of one hour that its sub-line states. */
  local!escPastSla: and(count(local!escalated) > 0, local!oldestEscHrs > 1),

  a!formLayout(
    backgroundColor: "#F3F5F8",
    contentsWidth: "FULL",
    focusOnFirstInput: false,
    contents: {
      /* ================= PAGE HEAD ================= */
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: {
          a!richTextItem(text: "Supervisor Command", color: "#1B2330", size: "MEDIUM", style: "STRONG"),
          a!richTextItem(
            text: "    " & if(count(local!desks) = 1, "1 desk", count(local!desks) & " desks")
              & "  ·  settlement cycle " & rule!SO_fmtDayDate(value: today()) & "  ·  T+1",
            color: "#454F5C", size: "SMALL"
          )
        }
      ),
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        marginBelow: "STANDARD",
        tooltip: "Fail probabilities and predicted reasons are read live from " & local!platPred & "; case state is Appian's.",
        value: {
          /* ONE OR TWO LOGOS A SCREEN, WHERE THE AI OUTPUT IS (Scott, 2026-12-17,
             prompts/021). On this page the platform's logo stays on the "Open
             fails by predicted reason" tag (model output) and on the Ask
             panel's title; the words that name the platform stay everywhere. */
          a!richTextItem(text: "Predictions live from " & local!platPred, color: "#3E7396", size: "SMALL", style: "STRONG"),
          /* THE DESK COUNT IS WHAT THE READER CAN SEE, not a hardcoded five.
             Under an analyst's row security this line honestly says "1 desk". */
          a!richTextItem(
            text: "  ·  house view across " & count(local!desks) & if(count(local!desks) = 1, " desk", " desks")
              & "  ·  " & count(local!rows) & " cases in scope  ·  read " & text(now(), "hh:mm:ss"),
            color: "#454F5C", size: "SMALL"
          )
        }
      ),

      /* ================= OUTCOMES — TWO CARDS (prompts/028) =================
         They replace the last two tiles and the straight-through trend card.
         Each keeps its tile's tooltip, word for word. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        alignVertical: "TOP",
        columns: {
          a!columnLayout(contents: {
          a!cardLayout(
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: false,
            style: "#0F5E4B",
            tooltip: "An estimate. " & local!avoidedCount & if(local!avoidedCount = 1, " case", " cases") & " closed on time in the last " & local!windowDays & " days, each at a CSDR-style daily accrual for its asset class times the days its counterparty's fails for that reason have usually run late. The monthly figure is the same sum over every failed settlement in the history, per month. "
              & local!fxBasisNote,
            contents: {
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: {
                  /* "$" ON THE NUMBER, the unit in the label (prompts/029). */
                  a!richTextItem(text: "PENALTIES AVOIDED · LAST " & local!windowDays & " DAYS · USD EQ.", color: "#BFE5DA", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: "$" & rule!SO_fmtMoney(amount: local!avoidedTotalUsd, currency: "", compact: true), color: "#FFFFFF", size: "EXTRA_LARGE", style: "STRONG")
                }
              ),
              /* THE BAR IS GLYPHS, as every bar on this page is: 32 cells of
                 about 3 points each, white on a lighter green. A progress bar's
                 track colour cannot be set, and its light track would not read
                 on this fill. No preventWrapping: whether 32 cells sit on one
                 line at the presenter's width is a browser check. */
              a!richTextDisplayField(
                showWhen: a!isNotNullOrEmpty(local!avoidedPct),
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: a!forEach_26r10(items: enumerate(32) + 1, expression: a!richTextItem(
                  text: "▇",
                  color: if(fv!item <= local!avoidedBarFill, "#FFFFFF", "#448173")
                ))
              ),
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: if(
                  a!isNullOrEmpty(local!avoidedPct),
                  a!richTextItem(
                    text: local!avoidedCount & if(local!avoidedCount = 1, " fail prevented", " fails prevented") & " · CSDR est.",
                    color: "#E4F4EF", size: "STANDARD"
                  ),
                  {
                    a!richTextItem(text: local!avoidedPct & "%", color: "#FFFFFF", size: "STANDARD", style: "STRONG"),
                    a!richTextItem(
                      /* The count of cases closed on time left this line in
                         prompts/029: it is the number of the card below. */
                      text: " of the ~$" & rule!SO_fmtMoney(amount: local!monthUsd, currency: "", compact: true)
                        & " this book loses to fails in a month",
                      color: "#E4F4EF", size: "STANDARD"
                    )
                  }
                )
              )
            }
          ),
          /* PREDICTED FAILS PREVENTED (prompts/029): the green card's anatomy,
             the straight-through card's shape and padding. One number, a bar
             and one line; the rest in the tooltip ("too much info for one KPI
             card", Scott, 2026-12-18). No height is set: the two cards in this
             column end where their contents end. */
          a!cardLayout(
            showWhen: local!st30Total > 0,
            marginAbove: "STANDARD",
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: true,
            tooltip: "Cases closed in the last " & local!windowDays & " days. Prevented means the trade settled on its intended date."
              & if(
                or(local!lateCount = 0, a!isNullOrEmpty(local!lateDaysAvg)),
                "",
                " The " & local!lateCount & " that settled late took "
                  & text(round_26r11(local!lateDaysAvg, 1), "0.0") & " days on average"
                  & if(a!isNullOrEmpty(local!avgDaysLate), "",
                      ", against the book's usual " & text(round_26r11(local!avgDaysLate, 1), "0.0"))
                  & ", and accrued about $" & rule!SO_fmtMoney(amount: local!lateAccruedUsd, currency: "", compact: true)
                  & " in penalties."
              ),
            contents: {
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: {
                  a!richTextItem(text: "PREDICTED FAILS PREVENTED · LAST " & local!windowDays & " DAYS", color: "#6E7885", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: local!avoidedCount & "", color: "#17715B", size: "EXTRA_LARGE", style: "STRONG")
                }
              ),
              /* 32 glyphs, as the green card's bar: green to the prevented
                 share, red after. No preventWrapping (a browser check). */
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: a!forEach_26r10(items: enumerate(32) + 1, expression: a!richTextItem(
                  text: "▇",
                  color: if(fv!item <= local!preventedFill, "#17715B", "#A8322A")
                ))
              ),
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: a!richTextItem(
                  text: "of " & local!st30Total & " cases closed · "
                    & (local!st30Total - local!avoidedCount) & " settled late",
                  color: "#454F5C", size: "STANDARD"
                )
              )
            }
          )
        }),
          a!columnLayout(contents: a!cardLayout(
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: true,
            tooltip: "The share of cases closed in the last " & local!windowDays & " days that the agent released without a person. The gate has been " & local!gatePct & " throughout.",
            contents: a!sideBySideLayout(
              alignVertical: "MIDDLE",
              marginBelow: "NONE",
              items: {
                a!sideBySideItem(width: "MINIMIZE", item: a!gaugeField(
                  label: "Straight-through, last " & local!windowDays & " days",
                  labelPosition: "COLLAPSED",
                  percentage: if(local!st30Total = 0, 0, local!st30Pct),
                  primaryText: if(local!st30Total = 0, "—", a!gaugePercentage()),
                  secondaryText: "target 60",
                  color: if(local!st30Total = 0, "#6E7885", if(local!st30Pct >= 60, "#17715B", "#96590A")),
                  size: "LARGE",
                  align: "CENTER",
                  marginBelow: "NONE"
                )),
                a!sideBySideItem(item: {
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "NONE",
                    value: a!richTextItem(text: "STRAIGHT-THROUGH · LAST " & local!windowDays & " DAYS", color: "#6E7885", size: "SMALL", style: "STRONG")
                  ),
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "LESS",
                    value: a!richTextItem(
                      text: if(local!st30Total = 0, "Nothing resolved yet",
                        local!st30Count & " of " & local!st30Total & " cases closed with no analyst"),
                      color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"
                    )
                  ),
                  /* FOUR WEEKLY FIGURES, oldest first, the last filled green.
                     Each is a tag over its label; the arrows are text. */
                  a!sideBySideLayout(
                    showWhen: local!haveTrend,
                    alignVertical: "TOP",
                    spacing: "DENSE",
                    marginBelow: "NONE",
                    items: a!flatten(a!forEach_26r10(
                      items: { 1, 2, 3, 4 },
                      expression: {
                        a!sideBySideItem(width: "MINIMIZE", item: {
                          a!tagField(
                            labelPosition: "COLLAPSED",
                            align: "CENTER",
                            size: "STANDARD",
                            marginBelow: "NONE",
                            tags: a!tagItem(
                              text: a!defaultValue(index(index(local!weekRows, fv!item, null), "pct", null), "—") & "",
                              backgroundColor: if(fv!item = 4, "#17715B", "#E3F3EE"),
                              textColor: if(fv!item = 4, "#FFFFFF", "#115C49")
                            )
                          ),
                          a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            align: "CENTER",
                            marginBelow: "NONE",
                            value: a!richTextItem(text: index(local!weekLabels, fv!item, ""), color: "#6E7885", size: "SMALL")
                          )
                        }),
                        a!sideBySideItem(width: "MINIMIZE", showWhen: fv!item < 4, item: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          marginBelow: "NONE",
                          value: a!richTextItem(text: "→", color: "#9AA3AF", size: "STANDARD")
                        ))
                      }
                    ))
                  ),
                  a!richTextDisplayField(
                    showWhen: local!haveTrend,
                    labelPosition: "COLLAPSED",
                    marginAbove: "LESS",
                    value: {
                      a!richTextItem(
                        showWhen: a!isNotNullOrEmpty(local!wDelta),
                        text: if(a!defaultValue(local!wDelta, 0) > 0,
                          "▲ " & local!wDelta & if(local!wDelta = 1, " point", " points") & " in four weeks",
                          if(a!defaultValue(local!wDelta, 0) < 0,
                            "▼ " & abs(local!wDelta) & if(abs(local!wDelta) = 1, " point", " points") & " in four weeks",
                            "No change in four weeks")),
                        color: if(a!defaultValue(local!wDelta, 0) > 0, "#17715B", if(a!defaultValue(local!wDelta, 0) < 0, "#96590A", "#454F5C")),
                        size: "SMALL", style: "STRONG"
                      ),
                      a!richTextItem(
                        text: if(a!isNullOrEmpty(local!wDelta), "Gate held at " & local!gatePct & " throughout",
                          " · gate held at " & local!gatePct & " throughout"),
                        color: "#454F5C", size: "SMALL"
                      )
                    }
                  )
                })
              }
            )
          ))
        }
      ),

      /* ================= FOUR TILES (prompts/028) =================
         SO_kpiCard's headline tile: the number first and larger, the card
         filled. Figures, sub-lines and tooltips are the ones the six-tile band
         had for these four. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        columns: {
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Predicted fails — open",
            value: local!openCount & "",
            valueColor: "#1B2330",
            unit: "",
            /* CARRYOVER, and the honest version of the mockup's sub-line. There
               is no "vs yesterday" and no "10-day average" in a single-session
               fixture, so neither is invented; carried-over means open and
               already past its own cutoff, which is a real state on this book.
               The days-late figure is a labelled 500-row sample. */
            /* ONE LINE. Six tiles are only equal height while every sub fits
               one line, and this one was 65 characters against a ~37-character
               budget in a sixth of 1400px. The sampling qualification is not
               deleted — it moves to the tooltip, where length is free. */
            sub: count(local!carried) & " carried over"
              & if(a!isNullOrEmpty(local!avgDaysLate), "",
                  " · avg " & text(round_26r11(local!avgDaysLate, 1), "0.0") & "d late"),
            accentColor: "#8793A3",
            snowMarked: false,
            tooltip: "Carried over = open and already past its own cutoff, so it did not clear in its own cycle."
              & if(a!isNullOrEmpty(local!avgDaysLate), "",
                  " Days late is the mean DAYS_LATE over the " & count(local!lateSample)
                  & " most recent settled fails in SETTLEMENT_HISTORY — a sample of the history, not all of it."),
            headline: true,
            subColor: "#6E7885"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Value at risk",
            value: rule!SO_fmtMoney(amount: local!varUsd, currency: "", compact: true),
            valueColor: "#1B2330",
            unit: "USD eq.",
            sub: "across " & local!openCount & " open item" & if(local!openCount = 1, "", "s"),
            accentColor: "#3E6FA8",
            snowMarked: false,
            /* THE CONVERSION BASIS BELONGS WITH THE PROVENANCE NOTE, not in the
               sub-line: one tooltip carries where the number came from and what
               was done to it. */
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
            value: count(local!inside) & "",
            valueColor: "#8A5200",
            unit: "",
            sub: "cutoff within 4h · " & rule!SO_fmtMoney(amount: local!insideUsd, currency: "", compact: true) & " USD eq.",
            accentColor: "#C07A12",
            snowMarked: false,
            tooltip: local!fxBasisNote,
            headline: true,
            fillColor: "#FBF0DC",
            subColor: "#7A5A1E"
          )),
          a!columnLayout(contents: rule!SO_kpiCard(
            label: "Escalations awaiting action",
            value: count(local!escalated) & "",
            valueColor: if(local!escPastSla, "#FFFFFF", if(count(local!escalated) > 0, "#B3261E", "#17715B")),
            unit: "",
            sub: if(
              count(local!escalated) = 0,
              "nothing waiting on a supervisor",
              "oldest waiting " & floor(local!oldestEscHrs) & "h "
                & text(floor((local!oldestEscHrs - floor(local!oldestEscHrs)) * 60), "00") & "m · SLA 1h"
            ),
            accentColor: "#7C211B",
            snowMarked: false,
            tooltip: "SLA is one hour from the escalation write. Waiting is measured from that write, not from when the case was created.",
            headline: true,
            /* Solid while the oldest escalation has waited past the SLA;
               otherwise white with the bar. */
            fillColor: if(local!escPastSla, "#A8322A", null),
            inkColor: if(local!escPastSla, "#FFFFFF", null),
            subColor: if(local!escPastSla, "#FBDAD7", "#6E7885"),
            tag: if(local!escPastSla, "PAST SLA", null)
          ))
        }
      ),

      /* ============ WORK ZONE — wide left, rail right ============
         FROM prompts/028 (2026-12-18): the left column holds the runway (twelve
         hour blocks, no chart), Exposure by desk and Analyst Queues; the rail
         holds Ask across the book and Open fails by predicted reason. The
         straight-through trend card is gone. What follows is the record of
         the 2026-09-09 layout, and its notes on the chart's height are history.

         LAYOUT RULED BY SCOTT, 2026-09-09, AND IT DEPARTS FROM THE MOCKUP.
         Recorded here because a structural delta is a delta: the mockup's own
         DOM (supervisor_command.html) puts the straight-through chart BESIDE the
         runway in a two-card `.trendband` row, and puts reasons + analyst queues
         in a `.midrow` INSIDE the left column, with only the Ask panel in the
         360px rail. The first build followed that DOM. This build does not: one
         two-column zone, everything narrow moved into the rail, Ask at its top.

         THE MOCKUP IS STILL THE STRUCTURAL AUTHORITY, so it is now out of date
         with the build — logged, and it needs the same edit in the pre-Phase-5
         mockup pass or the next session will "restore" the old shape from it.

         Why the rail reads better, for the record: the runway and the desk grid
         are the two WIDE artefacts and they now share a column sized for them,
         instead of the runway being squeezed to 1.6fr beside a chart that only
         needed 1fr. Everything that is a list — ask, trend, reasons, queues —
         is narrow by nature and stacks.

         ===== BOTTOM-ALIGNING THE TWO COLUMNS IS NOT NATIVELY ACHIEVABLE =====
         Checked properly rather than guessed at. THE MECHANISM THAT EXISTS:
         a!cardLayout HAS a `height` parameter — EXTRA_SHORT / SHORT / SHORT_PLUS
         / MEDIUM / MEDIUM_PLUS / TALL / TALL_PLUS / EXTRA_TALL / AUTO (default).
         THE MECHANISM THAT DOES NOT: there is no "stretch to fill the column"
         and no cross-column bottom-align. `alignVertical` on a!columnsLayout
         positions content within the row; it does not stretch a card.

         AND THE HEIGHT PARAMETER IS THE WRONG TOOL HERE, by its own
         documentation: "When set to a fixed value, the card contents will
         SCROLL if they don't fit within the selected height." A fixed height is
         therefore clipping with a scrollbar — precisely what was excluded. A
         supervisor scrolling inside a 300px card to find the fourth analyst
         queue is worse than an uneven column edge.

         a!cardGroupLayout(cardHeight:) equalises cards WITH EACH OTHER, which
         would make the four rail cards mutually equal — it still cannot make
         their total match the left column, and it inherits the same scroll
         behaviour.

         WHAT WAS DONE INSTEAD: shortened the left column at its only elastic
         point (the chart, TALL -> MEDIUM), which also pulls Escalations toward
         the fold. Any residual is absorbed by SPACING — each rail card carries
         marginBelow STANDARD, which is the lever with the finest granularity
         that does not touch content. The residual gap CANNOT be quantified from
         a session: chart and card heights are named enums with no documented
         pixel values, and the render tree carries no geometry at all. It is a
         browser measurement, and it is on the gate C checklist. */
      a!columnsLayout(
        marginBelow: "STANDARD",
        alignVertical: "TOP",
        columns: {
          a!columnLayout(width: "AUTO", contents: {
            a!cardLayout(
                        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                        contents: {
                          a!sideBySideLayout(
                            alignVertical: "MIDDLE", marginBelow: "STANDARD",
                            items: {
                              a!sideBySideItem(item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                tooltip: if(local!runwayTotal > 0, local!runwayNote, null),
                                value: a!richTextItem(text: "CUTOFF RUNWAY — NEXT 12 HOURS", color: "#454F5C", size: "SMALL", style: "STRONG")
                              )),
                              a!sideBySideItem(width: "MINIMIZE", showWhen: local!runwayTotal > 0, item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED", align: "RIGHT",
                                value: {
                                  a!richTextItem(text: rule!SO_fmtMoney(amount: local!runwayTotal * 1000000, currency: "", compact: true) & " USD eq.",
                                    color: "#1B2330", size: "SMALL", style: "STRONG"),
                                  a!richTextItem(text: " at risk, settling by hour", color: "#6E7885", size: "SMALL")
                                }
                              ))
                            }
                          ),
                          a!richTextDisplayField(
                            showWhen: local!runwayTotal = 0,
                            labelPosition: "COLLAPSED",
                            value: a!richTextItem(
                              text: "Nothing at risk in the next twelve hours." & if(count(local!carried) = 0, "",
                                "  " & count(local!carried) & if(count(local!carried) = 1, " case is", " cases are") & " already past cutoff and shown as carryover."),
                              color: "#6E7885", size: "STANDARD"
                            )
                          ),
                          /* TWELVE HOUR BLOCKS (prompts/028), in place of the
                             column chart. The hour above each block, the first in
                             bold; in the block the hour's value at risk, or a dot.
                             Colours by local!runwayHours. Whether twelve blocks
                             sit on one row with each value whole is a browser
                             check: the render carries no geometry. */
                          a!columnsLayout(
                            showWhen: local!runwayTotal > 0,
                            spacing: "DENSE",
                            marginBelow: "LESS",
                            columns: a!forEach_26r10(
                              items: local!runwayHours,
                              expression: a!localVariables(
                                local!t: todecimal_26r9(index(fv!item, "t", 0)),
                                local!share: if(local!runwayRedMax <= 0, 0, local!t /_26r9 local!runwayRedMax),
                                local!bg: if(local!t <= 0, "#EEF1F5",
                                  if(index(fv!item, "rem", false), "#D9A441",
                                    if(local!share <= 1 / 3, "#F3C9C4",
                                      if(local!share <= 2 / 3, "#DE7D74", "#A8322A")))),
                                local!ink: if(local!t <= 0, "#B4BCC8",
                                  if(index(fv!item, "rem", false), "#3D2A00",
                                    if(local!share <= 1 / 3, "#6E1A14", "#FFFFFF"))),
                                a!columnLayout(contents: {
                                  a!richTextDisplayField(
                                    labelPosition: "COLLAPSED", align: "CENTER", marginBelow: "NONE",
                                    value: a!richTextItem(
                                      text: index(fv!item, "label", ""),
                                      color: if(fv!index = 1, "#1B2330", "#6E7885"),
                                      size: "SMALL",
                                      style: if(fv!index = 1, "STRONG", "PLAIN")
                                    )
                                  ),
                                  a!cardLayout(
                                    padding: "EVEN_LESS", shape: "SEMI_ROUNDED", showBorder: false,
                                    style: local!bg,
                                    contents: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED", align: "CENTER",
                                      marginAbove: "LESS", marginBelow: "LESS",
                                      value: a!richTextItem(
                                        text: if(local!t <= 0, "·", rule!SO_fmtMoney(amount: local!t * 1000000, currency: "", compact: true)),
                                        color: local!ink, size: "STANDARD", style: "STRONG"
                                      )
                                    )
                                  )
                                })
                              )
                            )
                          ),
                          a!richTextDisplayField(
                            showWhen: local!runwayTotal > 0,
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "■ ", color: "#A8322A", size: "SMALL"),
                              a!richTextItem(text: "Predicted fail, unresolved (darker = more)", color: "#454F5C", size: "SMALL"),
                              a!richTextItem(text: "     ■ ", color: "#D9A441", size: "SMALL"),
                              a!richTextItem(text: "In remediation", color: "#454F5C", size: "SMALL"),
                              a!richTextItem(
                                text: "     ·     " & if(
                                  local!outsideUsd <= 0,
                                  "The whole open book settles inside twelve hours.",
                                  rule!SO_fmtMoney(amount: local!outsideUsd, currency: "", compact: true)
                                    & " outside the window: " & count(local!carried) & " past cutoff, "
                                    & count(local!beyond) & " settling later"
                                ),
                                color: "#454F5C", size: "SMALL"
                              )
                            }
                          )
                        }
                      ),
            a!cardLayout(
                          padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                          contents: {
                            a!sideBySideLayout(
                              alignVertical: "MIDDLE", marginBelow: "STANDARD",
                              items: {
                                /* NO TAG FROM 2026-12-17 (prompts/021): the column
                                   already says "Value at risk". Its tooltip, which
                                   names the platform, moved onto the heading. */
                                a!sideBySideItem(item: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED",
                                  tooltip: "Value at risk is " & local!platTrade & "-sourced notional, converted at indicative static rates.",
                                  value: a!richTextItem(text: "EXPOSURE BY DESK", color: "#454F5C", size: "SMALL", style: "STRONG")
                                ))
                              }
                            ),
                            a!gridField(
                              labelPosition: "COLLAPSED",
                              data: local!deskRows,
                              spacing: "DENSE",
                              borderStyle: "LIGHT",
                              shadeAlternateRows: false,
                              columns: {
                                /* HEADERS: A GRID HEADER HAS NO WRAP CONTROL AT ALL.
                                   a!gridColumn's `label` is a plain Text parameter —
                                   no preventWrapping on it and none on the column, so
                                   the only levers are the WIDTH and the WORD.
                                   "Escalated" broke mid-word in a NARROW column
                                   ("Escalate / d") — the gate-A defect in a new grid.
                                   "Inside 4h" is the SAME LENGTH and is fine, because
                                   it contains a space and breaks there. THE RULE IS
                                   ABOUT UNBREAKABLE WORDS, not length: a header that
                                   is one long word in a narrow column gets shortened,
                                   and the full term moves to helpTooltip so nothing is
                                   lost. Every header in this grid now carries an
                                   explicit width and a tooltip. */
                                a!gridColumn(label: "Desk", width: "NARROW", 
                                  helpTooltip: "Trading desk. Analysts are scoped to their own desk; a supervisor sees them all.",
                                  value: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", preventWrapping: true,
                                  value: a!richTextItem(text: index(fv!row, "desk", "—"), color: "#2E5A88", style: "STRONG", size: "STANDARD"))),
                                a!gridColumn(label: "Open", width: "NARROW", align: "END", 
                                  helpTooltip: "Cases not yet resolved on this desk.",
                                  value: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                                  value: a!richTextItem(text: index(fv!row, "open", 0), color: "#1B2330", style: "STRONG", size: "STANDARD"))),
                                /* VALUE-AT-RISK BAR AS RICH-TEXT GLYPHS — the proven pattern.
                                   A native progress bar cannot sit inside a grid cell beside
                                   its own number, and twelve cells scale cleanly against the
                                   heaviest desk. preventWrapping is CORRECT here and only
                                   here: this cell IS one line by construction, with no
                                   char(10) in it to collapse. */
                                a!gridColumn(label: "Value at risk", width: "AUTO", align: "END", value: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                                  value: a!localVariables(
                                    local!fill: tointeger(max({ 0, min({ 12, tointeger(round_26r11(12 * todecimal_26r9(index(fv!row, "usd", 0)) /_26r9 local!maxDeskUsd, 0)) }) })),
                                    {
                                      a!forEach_26r10(items: enumerate(12) + 1, expression: a!richTextItem(
                                        text: "▇",
                                        color: if(fv!item <= local!fill, "#7FA3C4", "#EEF1F5")
                                      )),
                                      a!richTextItem(text: "  " & rule!SO_fmtMoney(amount: index(fv!row, "usd", 0), currency: "", compact: true),
                                        color: "#1B2330", style: "STRONG", size: "STANDARD")
                                    }
                                  ))),
                                a!gridColumn(label: "Inside 4h", width: "NARROW", align: "END", 
                                  helpTooltip: "Open cases whose cutoff falls within the next four hours.",
                                  value: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                                  value: a!richTextItem(
                                    text: index(fv!row, "inside", 0),
                                    color: if(index(fv!row, "inside", 0) > 0, "#B3261E", "#6E7885"),
                                    style: if(index(fv!row, "inside", 0) > 0, "STRONG", "PLAIN"), size: "STANDARD"))),
                                a!gridColumn(label: "Esc.", width: "NARROW", align: "END", 
                                  helpTooltip: "Escalated — open cases awaiting a supervisor decision.",
                                  value: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                                  value: a!richTextItem(
                                    text: index(fv!row, "escalated", 0),
                                    color: if(index(fv!row, "escalated", 0) > 0, "#96590A", "#6E7885"),
                                    style: if(index(fv!row, "escalated", 0) > 0, "STRONG", "PLAIN"), size: "STANDARD"))),
                                a!gridColumn(label: "STP", width: "NARROW", align: "END", 
                                  helpTooltip: "Straight-through — the share of this desk's cases resolved in the last " & local!windowDays & " days that cleared without a human touch.",
                                  value: a!richTextDisplayField(
                                  labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                                  value: a!richTextItem(
                                    text: if(a!isNullOrEmpty(index(fv!row, "stPct", null)), "—", index(fv!row, "stPct", 0) & "%"),
                                    color: if(a!isNullOrEmpty(index(fv!row, "stPct", null)), "#6E7885",
                                      if(index(fv!row, "stPct", 0) >= 60, "#17715B", "#96590A")),
                                    style: "STRONG", size: "STANDARD")))
                              }
                            ),
                            /* HOUSE TOTAL AS A LINE, NOT A GRID ROW. A totals row inside a
                               locally-sourced grid is indistinguishable from a desk and
                               would be counted as one by anything reading the grid. */
                            a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {
                                a!richTextItem(text: "House   ", color: "#454F5C", size: "SMALL", style: "STRONG"),
                                a!richTextItem(
                                  text: local!openCount & " open  ·  " & rule!SO_fmtMoney(amount: local!varUsd, currency: "", compact: true)
                                    & " USD eq.  ·  " & count(local!inside) & " inside 4h  ·  " & count(local!escalated) & " escalated"
                                    & if(local!st30Total = 0, "", "  ·  " & local!st30Pct & "% straight-through"),
                                  color: "#1B2330", size: "SMALL", style: "STRONG"
                                )
                              }
                            )
                          }
                        ),
            a!cardLayout(
                              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true,
                              contents: {
                                /* prompts/028: under Exposure by desk, with the
                                   count beside the heading where the footer was. */
                                a!sideBySideLayout(
                                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                                  items: {
                                    a!sideBySideItem(item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED",
                                      value: a!richTextItem(text: "ANALYST QUEUES", color: "#454F5C", size: "SMALL", style: "STRONG")
                                    )),
                                    a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED", align: "RIGHT",
                                      value: a!richTextItem(
                                        text: "open work, by who holds it"
                                          & if(count(local!queueRows) = 0, "",
                                            " · " & local!openCount & " in queue across " & count(local!queueRows)
                                              & if(count(local!queueRows) = 1, " holder", " holders")),
                                        color: "#6E7885", size: "SMALL"
                                      )
                                    ))
                                  }
                                ),
                                a!richTextDisplayField(
                                  showWhen: count(local!queueRows) = 0,
                                  labelPosition: "COLLAPSED",
                                  value: a!richTextItem(text: "No open cases on the book.", color: "#6E7885", size: "STANDARD")
                                ),
                                a!forEach_26r10(
                                  items: local!queueRows,
                                  expression: a!localVariables(
                                    local!q: fv!item,
                                    local!fill: tointeger(max({ 0, min({ 14, tointeger(round_26r11(14 * tointeger(index(local!q, "n", 0)) /_26r9 local!maxQueue, 0)) }) })),
                                    local!urg: tointeger(max({ 0, min({ 14, tointeger(round_26r11(14 * tointeger(index(local!q, "urgent", 0)) /_26r9 local!maxQueue, 0)) }) })),
                                    a!richTextDisplayField(
                                      labelPosition: "COLLAPSED",
                                      marginBelow: "LESS",
                                      value: {
                                        a!richTextItem(
                                          text: index(local!q, "owner", ""),
                                          color: if(index(local!q, "isUnassigned", false), "#96590A", "#1B2330"),
                                          size: "STANDARD", style: "STRONG"
                                        ),
                                        a!richTextItem(text: "   " & index(local!q, "desks", ""), color: "#6E7885", size: "SMALL"),
                                        char(10),
                                        a!forEach_26r10(items: enumerate(14) + 1, expression: a!richTextItem(
                                          text: "▇",
                                          color: if(fv!item <= local!urg, "#A8574F", if(fv!item <= local!fill, "#7FA3C4", "#EEF1F5"))
                                        )),
                                        a!richTextItem(text: "   " & index(local!q, "n", 0) & " open", color: "#1B2330", size: "SMALL", style: "STRONG"),
                                        a!richTextItem(
                                          text: "  ·  oldest " & text(round_26r11(todecimal_26r9(index(local!q, "oldestHrs", 0)), 1), "0.0") & "h"
                                            & if(index(local!q, "urgent", 0) = 0, "", "  ·  " & index(local!q, "urgent", 0) & " inside 4h"),
                                          color: if(index(local!q, "urgent", 0) > 0, "#96590A", "#6E7885"), size: "SMALL"
                                        )
                                      }
                                    )
                                  )
                                )
                              }
                            )
          }),
          a!columnLayout(width: "MEDIUM_PLUS", contents: {
            /* ---------- ASK ACROSS THE BOOK — LIVE, Phase 6 Part 1 ----------
               Was an inert shell: chips that could not be pressed and a DISABLED
               text field. It is now the shared rule!SO_askPanel, pointed at
               Snowflake Cortex through SO_askSnowflake.
               CONTEXT LINE IS EMPTY HERE, deliberately: the supervisor's question
               IS the house question, so there is no scope to prepend. The analyst
               panel passes its selected case instead — same rule, different scope.
               THE FIRST AND THIRD CHIPS ARE THE SEMANTIC MODEL'S OWN VERIFIED
               QUERIES (project.md: "do not invent others without testing").
               THE SECOND WAS CHANGED 2026-12-17 (prompts/021) to a question a
               supervisor acts on, after one test through SO_askSnowflake whose
               answer named counterparties with their average days late and
               matched SO Settlement History (BUILD_LOG, that day). */
            rule!SO_askPanel(
              title: "ASK ACROSS THE BOOK",
              /* THE MODE PICKS WHERE THE PANEL ASKS (prompts/012 Part 3): Genie
                 through SO_AskAgentDatabricks in DATABRICKS, Cortex in SNOWFLAKE
                 and BOTH. The blurb names the same platform. */
              dataMode: local!dataMode,
              blurb: if(local!dataMode = "DATABRICKS",
                "Answers computed in Databricks over all 50,000 trades — nothing copied, nothing synced.",
                "Answers computed in Snowflake over all 50,000 trades — nothing copied, nothing synced."),
              /* SHORT LABEL ON THE CHIP, FULL QUESTION SENT AND IN THE TOOLTIP.
                 Paired by position. The full text still reaches the agent and
                 still echoes in bold above the answer. */
              /* LABELS READ AS QUESTIONS, NOT REPORT TITLES — ruled 2026-09-24.
                 The Part 1d labels ("Highest fail-rate counterparties") were
                 accurate and read like column headings on a report; a panel whose
                 whole premise is "ask the book something" should offer questions.
                 Sentence case is deliberate: the site's uppercase button setting
                 is being unticked in Designer, and these are written for that.
                 LENGTH NOTE: this panel sits in a MEDIUM_PLUS column, and the
                 longest label previously shipped here was 32 characters. Two of
                 these are 40 and 42, so they are the truncation risk on this
                 screen rather than the composed case labels in their full-width
                 card. The tooltip carries the full question either way. */
              labels: {
                "Who has the highest fail rates?",
                "Whose fails run the longest?",
                "How much notional is at risk, by currency?"
              },
              questions: {
                "Which counterparties have the highest settlement fail rates?",
                "Which counterparties' settlement fails run the most days late on average?",
                /* CHANGED Part 1d: was "...total notional at risk for High and
                   Critical risk trades?", which the agent answered by SUMMING
                   NOTIONALS ACROSS EUR/GBP/JPY/CHF and reporting "25.62 billion"
                   with no unit. CLAUDE.md already ruled a house value-at-risk is
                   not computable from the data alone, because nothing in the
                   source carries an FX rate. Asking BY CURRENCY makes the answer
                   arithmetically honest without needing a rate. */
                "What is the notional at risk for High and Critical risk trades, by currency?"
              },
              contextLine: "",
              idleText: "Pick a question above, or ask your own.",
              placeholder: "Ask about the book — fails, exposure, counterparties, trends…"
            ),
            a!cardLayout(
                              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
                              contents: {
                                a!sideBySideLayout(
                                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                                  items: {
                                    a!sideBySideItem(item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED",
                                      value: a!richTextItem(text: "OPEN FAILS BY PREDICTED REASON", color: "#454F5C", size: "SMALL", style: "STRONG")
                                    )),
                                    a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                                      labelPosition: "COLLAPSED", align: "RIGHT",
                                      tooltip: "Live from " & local!platPred & " — the model's predicted fail reason on each open case.",
                                      value: {
                                        rule!SO_snowflakeMark(showWhen: local!snowPred),
                                        rule!SO_databricksMark(showWhen: not(local!snowPred)),
                                        a!richTextItem(text: " predicted reasons", color: "#3E7396", size: "SMALL", style: "STRONG")
                                      }
                                    ))
                                  }
                                ),
                                /* ---- REASON ROWS: THE GLYPH BUDGET IS SIZED TO THE
                                   RAIL, and the previous version was not.
                                   It put 16 glyphs in a FLEXIBLE middle
                                   sideBySideItem between two fixed 3X siblings, so
                                   the fixed siblings claimed their width first, the
                                   glyph run got whatever remained of MEDIUM_PLUS,
                                   and preventWrapping turned that overflow into an
                                   ellipsis — a bar chart ending in "…". Same
                                   starvation family as the gate-A ticker beside a
                                   MINIMIZE sibling, and the canon rule is the same:
                                   a fixed-glyph run must own its line, not compete
                                   for it.

                                   BUDGET 14, taken from evidence rather than
                                   arithmetic: the Analyst Queues card directly below
                                   renders 14 glyphs in this same MEDIUM_PLUS rail
                                   followed by a LONGER trailer ("   9 open  ·  oldest
                                   7.4h  ·  3 inside 4h", ~41 characters) and does not
                                   truncate. This row's trailer is ~16 characters
                                   ("   8  ·  489.5M"), so it sits well inside a
                                   budget already proven in the same column.

                                   NO preventWrapping HERE. It carries a char(10), and
                                   preventWrapping collapses char(10) paragraphs into
                                   one truncated line (§2) — which is what it is being
                                   removed to avoid. */
                                a!forEach_26r10(
                                  items: local!reasonRows,
                                  expression: a!localVariables(
                                    local!r: fv!item,
                                    local!fill: tointeger(max({ 0, min({ 14, tointeger(round_26r11(14 * tointeger(index(local!r, "n", 0)) /_26r9 local!maxReasonN, 0)) }) })),
                                    local!isTop: tointeger(index(local!r, "n", 0)) = local!maxReasonN,
                                    a!richTextDisplayField(
                                      labelPosition: "COLLAPSED",
                                      marginBelow: "LESS",
                                      value: {
                                        a!richTextItem(text: index(local!r, "label", "—"), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                        char(10),
                                        a!forEach_26r10(items: enumerate(14) + 1, expression: a!richTextItem(
                                          text: "▇",
                                          color: if(fv!item <= local!fill, if(local!isTop, "#A8574F", "#54759B"), "#EEF1F5")
                                        )),
                                        a!richTextItem(text: "   " & index(local!r, "n", 0), color: "#1B2330", size: "STANDARD", style: "STRONG"),
                                        a!richTextItem(text: "  ·  " & rule!SO_fmtMoney(amount: index(local!r, "usd", 0), currency: "", compact: true),
                                          color: "#454F5C", size: "SMALL")
                                      }
                                    )
                                  )
                                ),
                                /* THE INSIGHT FOOTER IS COMPUTED, NOT WRITTEN. It names
                                   whichever reason actually leads and says what that implies,
                                   so it cannot go stale against the bars above it. The
                                   mockup's day-over-day deltas (▲7, ▼2) are NOT built: a
                                   single-session fixture has no prior cycle, and a delta
                                   against nothing is a fabricated number. */
                                a!richTextDisplayField(
                                  labelPosition: "COLLAPSED",
                                  value: if(
                                    or(a!isNullOrEmpty(local!topReason), local!openCount = 0),
                                    a!richTextItem(text: "No open predicted fails on the book.", color: "#6E7885", size: "SMALL"),
                                    {
                                      a!richTextItem(text: index(local!topReason, "label", ""), color: "#1B2330", size: "SMALL", style: "STRONG"),
                                      a!richTextItem(
                                        text: " leads the open book at " & index(local!topReason, "n", 0) & " of " & local!openCount
                                          & " — " & a!match(
                                            value: index(local!topReason, "reason", ""),
                                            equals: "insufficient_securities", then: "borrow-desk capacity is the constraint",
                                            equals: "funding_gap", then: "treasury timing is the constraint",
                                            equals: "operational_error", then: "instruction quality is the constraint",
                                            equals: "counterparty_default", then: "credit review is the constraint",
                                            default: "review the remediation mix"
                                          ) & ".",
                                        color: "#454F5C", size: "SMALL"
                                      )
                                    }
                                  )
                                )
                              }
                            )
          })
        }
      ),

      /* ================= ESCALATIONS — FULL WIDTH ================= */
      a!cardLayout(
              padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true,
              contents: {
                a!sideBySideLayout(
                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(text: "ESCALATIONS AWAITING SUPERVISOR", color: "#454F5C", size: "SMALL", style: "STRONG"),
                        a!richTextItem(text: "   held by the agent or referred by an analyst · oldest first", color: "#6E7885", size: "SMALL")
                      }
                    )),
                    a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "RIGHT",
                      value: a!richTextItem(
                        text: count(local!escRows) & if(count(local!escRows) = 1, " open", " open"),
                        color: "#6E7885", size: "SMALL"
                      )
                    ))
                  }
                ),
                a!richTextDisplayField(
                  showWhen: count(local!escRows) = 0,
                  labelPosition: "COLLAPSED",
                  value: a!richTextItem(
                    text: "Nothing is waiting on a supervisor. Escalated cases appear here with the reason the agent or the analyst gave.",
                    color: "#6E7885", size: "STANDARD"
                  )
                ),
                a!gridField(
                  showWhen: count(local!escRows) > 0,
                  labelPosition: "COLLAPSED",
                  data: local!escRows,
                  spacing: "DENSE",
                  borderStyle: "LIGHT",
                  shadeAlternateRows: false,
                  columns: {
                    /* ONE DOOR: the trade id is the only link out of this row.
                       prompts/040: the column is "Trade" and shows the trade
                       id, which the watchlist and the case page's title lead
                       with; it opens the case, as the case number did. The
                       case number is not shown. NARROW_PLUS seats "TRD9DEMO02"
                       in bold on one line, as the watchlist's Trade cell. */
                    a!gridColumn(label: "Trade", width: "NARROW_PLUS", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(
                        text: index(fv!row, "tradeId", ""),
                        link: if(a!isNullOrEmpty(index(fv!row, "caseId", null)), null,
                          a!recordLink(recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case', identifier: index(fv!row, "caseId", null))),
                        linkStyle: "STANDALONE",
                        color: "#2E5A88", style: "STRONG", size: "STANDARD"))),
                    /* AUDITED IN THE SAME PASS. Every header here is short or
                       breaks at a space, so none wraps mid-word — but the grid
                       carried TWO "AUTO" columns and the canon allows exactly one
                       (the widest absorbs the remainder; two of them share it
                       unpredictably). Instrument is now MEDIUM; "Why escalated"
                       keeps AUTO because the composed why-note is the longest
                       content in the row. */
                    a!gridColumn(label: "Instrument", width: "MEDIUM", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: {
                        a!richTextItem(text: index(fv!row, "ticker", "—"), color: "#1B2330", style: "STRONG", size: "STANDARD"),
                        a!richTextItem(text: "   " & index(fv!row, "instName", ""), color: "#454F5C", size: "SMALL")
                      })),
                    a!gridColumn(label: "Desk", width: "NARROW", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(text: index(fv!row, "desk", "—"), color: "#454F5C", size: "STANDARD"))),
                    a!gridColumn(label: "Fail reason", width: "NARROW", 
                      helpTooltip: "The model's predicted fail reason, read live from " & local!platPred & ".",
                      value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(text: index(fv!row, "reasonLabel", "—"), color: "#1B2330", size: "STANDARD"))),
                    a!gridColumn(label: "Value", width: "NARROW", align: "END", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                      value: a!richTextItem(text: index(fv!row, "money", ""), color: "#1B2330", style: "STRONG", size: "STANDARD"))),
                    /* WHY ESCALATED — headline plus the arithmetic under it. NO
                       preventWrapping on this one: it carries a char(10) and must
                       stack, which is exactly the cell that preventWrapping would
                       silently collapse into one truncated line. */
                    a!gridColumn(label: "Why escalated", width: "AUTO", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(text: index(fv!row, "why", ""), color: "#1B2330", size: "STANDARD"),
                        char(10),
                        a!richTextItem(text: index(fv!row, "whyNote", ""), color: "#6E7885", size: "SMALL")
                      })),
                    a!gridColumn(label: "Waiting", width: "NARROW", align: "END", 
                      helpTooltip: "Time since the escalation was written. SLA is one hour.",
                      value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                      value: a!richTextItem(
                        text: index(fv!row, "waitText", ""),
                        color: index(fv!row, "waitColor", "#1B2330"), style: "STRONG", size: "STANDARD")))
                  }
                )
              }
            )
    }
  )
)
