/*
 * SO_planForCase — the plan for a case whose seller is short, in words: the two
 * plan lines, the note to stock loan, the confirmation to the seller and the
 * text of the Plan Approved event (prompts/017, 2026-12-16).
 *
 * ONE HOME FOR THE WORDS. The Approve Plan form, the case screen and the
 * SO_approvePlanCase process all read this rule, so what the analyst reads,
 * what is sent and what the audit trail says cannot drift apart.
 *
 * Returns null unless the case stores a short quantity (above 0) and a
 * stock-loan note, and has a SELLER_REPLY message. The third condition follows
 * from the first two (SO_sellerReplyReading stores the quantity and the note only
 * on a case with a reply); the confirmation answers that reply, so it is checked
 * rather than assumed.
 *
 * Quantities are worded by SO_quantityDisplay ("240,000 shares"). Plan line 1
 * says the unit once: "240,000 of 340,000 shares", as the seller's reply does.
 * Dates read "d mmm yyyy". The settlement date is the trade's, read through
 * SO_dataRef; the onward date comes from SO_firstOnwardDelivery. The seller's ops
 * contact is the counterparty's ops contact name, or its name where it has none,
 * the same fallback SO_deliveryRequestText uses, so the confirmation goes to the
 * person the request went to. The note's body is the stored stockLoanNote,
 * unchanged. dataMode is optional; empty reads SO_dataMode once.
 *
 * FROM prompts/020 (2026-12-17) THREE MORE THINGS, all on the same plan:
 *  - protectLine1 / protectLine2, "What it protects": our first onward delivery
 *    (SO_firstOnwardDelivery: client, date, quantity, value) and the penalty
 *    that would be ours if it failed with this trade: SO_penaltyAccrual on the
 *    onward delivery's value, at the asset class's rate, over the days the
 *    seller's fails for this reason have usually run late (SO_usualDaysLate).
 *    With the book's average the line ends "at the book's usual N days late
 *    for this fail reason." No onward delivery: no lines; no usual days: no
 *    second line.
 *  - stockLoanReply: the message Stock Loan Desk sends back once the plan is
 *    approved (SO_approvePlanCase writes it after its timer), kind
 *    STOCK_LOAN_REPLY. The fee is cons!SO_BORROW_FEE_BPS.
 *  - borrowCostLine: short quantity x the trade's price (notional / quantity) x
 *    the fee x the usual days / 360.
 * usual (optional): what SO_usualDaysLate returned for this case, so a caller
 * that already has it (the case screen) does not query twice.
 *
 * FROM prompts/026 (2026-12-18) closeNote: the note SO_approvePlanCase writes
 * when Stock Loan Desk's confirmation closes the case, "Closed automatically
 * when Stock Loan Desk confirmed the borrow of <short quantity>, under the plan
 * approved at <hh:mm>." The time is the case's newest Plan Approved event
 * (event type 8), read only when withCloseNote is true, so the form and the
 * screen run no extra query; with no such event closeNote is null.
 *
 * FROM prompts/033 (2026-12-28) the pieces the case screen's plan card shows:
 * lead, step1Title, step1Line, step1Sends, step2Title, step2Line, step2Sends,
 * and three figures (figRisk, figCost, figProtect), each a map of label,
 * labelResolved, amount, currency, line and lineResolved, or null when its
 * figure is missing. Also borrowCostText, onwardValueText and client, which
 * the next-step strip's sentence is built from, and feeBps. Every earlier
 * output is unchanged.
 *
 * FROM prompts/034b (2026-12-28), after Scott's browser review: step1Line and
 * step2Line drop the year ("240,000 of 340,000 shares settle on 29 Dec.",
 * "Covers delivery to Vertex Holdings on 30 Dec."), so each fits on one line
 * under its half's title; figCost's line and lineResolved are two lines
 * ("100,000 shares at 30 bps a year," then "over those 8.1 days"). Every
 * other output keeps "d mmm yyyy" and its words.
 *
 * FROM prompts/035 (2026-12-28) THE ANALYST MAY CHANGE THE AGENT'S DRAFT BEFORE
 * APPROVING: how much to borrow, and the Why and Term lines of the request.
 * Five optional inputs: borrowQuantity, noteWhy, noteTerm, changeReason,
 * approverName.
 *  - The borrow quantity is borrowQuantity when given; otherwise the case's
 *    stored approvedBorrowQuantity when it has one; otherwise the stored short
 *    quantity. The reason is changeReason when given, otherwise the stored
 *    approvalReason.
 *  - These follow the borrow quantity: plan line 2, the note's subject and
 *    body (SO_stockLoanNoteText), the borrow's cost and every output built
 *    from it, the borrow-cost tile's line, Stock Loan Desk's reply, the close
 *    note and the event text.
 *  - These keep the seller's shortfall: the lead sentence and the confirmation
 *    to the seller.
 *  - step2Title is "Borrow the other 100,000", or "Borrow 80,000 of the
 *    100,000 short" when the borrow is under the shortfall.
 *  - The event text says "Plan approved with a change: ... (the agent proposed
 *    ...)" when the quantity changed and "Plan approved with the borrow request
 *    edited: ..." when only the wording or a reason did, each with
 *    "Reason: <reason>" when there is one.
 *  - New outputs: borrowQuantity and agentQuantity (numbers), quantityChanged,
 *    changeReason, noteLines (SO_stockLoanNoteText's lines, for the dialog),
 *    borrowQuantityText ("80,000 shares"), borrowQuantityNum and
 *    agentQuantityNum ("80,000", "100,000").
 * With no new input on a case with no approval, every earlier output is as it
 * was. The agent's proposal stays in shortQuantity and stockLoanNote.
 *
 * FROM prompts/041 (2026-12-29) A LIGHT PLAN, for the callers that show no
 * money: the Approve Plan dialog (both of its calls) and SO_approvePlanCase
 * node 3. One optional input, light (Boolean; empty means false). With light
 * true the rule does not call SO_usualDaysLate (a live read of the
 * counterparty's fail history) or SO_penaltyAccrual, and these seven outputs,
 * the ones built from them, are null: usual, borrowCost, borrowCostLine,
 * borrowCostText, figRisk, figCost and protectLine2. Every other output is the
 * full rule's, word for word: both plan lines, the note with its lines,
 * subject and body, the confirmation, the event text, Stock Loan Desk's
 * reply, the close note, the quantities, figProtect and onwardValueText. With
 * light empty or false every output is what it was. The case screen and
 * SO_caseNextStep keep the full rule.
 *
 * ALSO FROM prompts/041: caseRow (optional), the case row a caller already
 * read, with the fields this rule reads (SO_caseScreenFacts passes the page's
 * row). Given, the rule runs no read of the case itself; empty, it reads the
 * case by its id as before.
 *
 * FROM prompts/042 (2026-12-30) ONE MORE OUTPUT, assetClass: the instrument's
 * asset class, as this rule reads it for its quantities. The Approve Plan
 * dialog reads it for the quantity field's label and the note's text, so the
 * dialog runs no query of its own. Every other output is what it was.
 *
 * FROM prompts/043 (2026-12-30) TWO MORE OPTIONAL INPUTS, firstOnwardGiven and
 * firstOnward, so a caller that already read our first onward delivery (the
 * case screen, which reads it once when the page opens: SO_casePlatformFacts)
 * hands it over. With firstOnwardGiven true the rule takes firstOnward as what
 * SO_firstOnwardDelivery returned (null: there is no onward delivery) and does
 * not call that rule. With caseRow and usual given as well, the rule then
 * queries no Snowflake or Databricks record type: what is left is the seller's
 * reply, read from SO Case Message. With firstOnwardGiven empty or false every
 * output is what it was.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  /* prompts/041: true leaves out the fail history and the penalty. */
  local!light: a!defaultValue(ri!light, false()),
  local!fShort: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity',
  local!fNote: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote',
  local!fTradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.tradeId"),
  local!fQty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!fEsd: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.expectedSettlementDate"),
  local!fInstr: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.instrumentId"),
  local!fTicker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
  local!fAsset: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
  local!fCpName: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
  local!fOps: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.opsContactName"),
  local!fCpId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.counterpartyId"),
  local!fVal: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
  local!fCcy: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
  local!fFail: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
  local!fApprovedQty: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity',
  local!fApprovalReason: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason',
  local!c: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    if(
    not(a!isNullOrEmpty(ri!caseRow)),
    ri!caseRow,
    a!queryRecordByIdentifier(
      recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
      identifier: ri!caseId,
      fields: {
        local!fShort, local!fNote, local!fTradeId, local!fQty, local!fEsd,
        local!fInstr, local!fTicker, local!fAsset, local!fCpName, local!fOps,
        local!fCpId, local!fVal, local!fCcy, local!fFail,
        local!fApprovedQty, local!fApprovalReason
      }
    ))
  ),
  local!short: if(a!isNullOrEmpty(local!c), null, local!c[local!fShort]),
  local!note: if(a!isNullOrEmpty(local!c), "", trim(a!defaultValue(local!c[local!fNote], ""))),
  local!stored: and(
    not(a!isNullOrEmpty(local!short)),
    a!defaultValue(local!short, 0) > 0,
    local!note <> ""
  ),
  /* The newest reply from the seller: its subject is the confirmation's. */
  local!reply: if(
    not(local!stored),
    null,
    index(
      a!queryRecordType(
        recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
        fields: {
          'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject',
          'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn'
        },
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
          sort: a!sortInfo(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', ascending: false)
        )
      ).data,
      1,
      null
    )
  ),
  if(
    or(not(local!stored), a!isNullOrEmpty(local!reply)),
    null,
    a!localVariables(
      local!tradeQtyNum: a!defaultValue(local!c[local!fQty], 0),
      local!asset: local!c[local!fAsset],
      local!tradeQty: rule!SO_quantityDisplay(quantity: local!tradeQtyNum, assetClass: local!asset),
      local!delivQ: rule!SO_quantityDisplay(quantity: local!tradeQtyNum - local!short, assetClass: local!asset),
      local!shortQ: rule!SO_quantityDisplay(quantity: local!short, assetClass: local!asset).display,
      local!deliv: local!delivQ.display,
      /* The deliverable without its unit, for "240,000 of 340,000 shares". */
      local!delivNum: if(
        a!defaultValue(local!delivQ.unit, "") = "",
        local!deliv,
        left(local!deliv, len(local!deliv) - len(local!delivQ.unit) - 1)
      ),
      local!esd: local!c[local!fEsd],
      local!settles: if(a!isNullOrEmpty(local!esd), "date not available", text(local!esd, "d mmm yyyy")),
      /* prompts/034b: the settlement date without its year, for step1Line only,
         so the line under each half's title fits on one line. */
      local!settlesShort: if(a!isNullOrEmpty(local!esd), "date not available", text(local!esd, "d mmm")),
      /* prompts/043: the caller's read when it made one (firstOnwardGiven). */
      local!onward: if(
        a!defaultValue(ri!firstOnwardGiven, false()),
        ri!firstOnward,
        rule!SO_firstOnwardDelivery(
          instrumentId: local!c[local!fInstr],
          settlementDate: local!esd,
          dataMode: local!dataMode
        )
      ),
      local!onwardDate: index(local!onward, "settlementDate", null),
      local!onwardText: if(a!isNullOrEmpty(local!onwardDate), "date not available", text(local!onwardDate, "d mmm yyyy")),
      local!ticker: a!defaultValue(local!c[local!fTicker], "not available"),
      local!tradeId: a!defaultValue(local!c[local!fTradeId], "not available"),
      local!ops: if(
        a!isNullOrEmpty(local!c[local!fOps]),
        a!defaultValue(local!c[local!fCpName], "Settlements team"),
        local!c[local!fOps]
      ),
      local!cpName: a!defaultValue(local!c[local!fCpName], "the counterparty"),
      local!shortNumQ: rule!SO_quantityDisplay(quantity: local!short, assetClass: local!asset),
      local!shortNum: if(
        a!defaultValue(local!shortNumQ.unit, "") = "",
        local!shortQ,
        left(local!shortQ, len(local!shortQ) - len(local!shortNumQ.unit) - 1)
      ),
      /* prompts/035: what is borrowed. The seller's shortfall (local!short)
         stays the agent's proposal; the borrow is the analyst's quantity when
         one is given or stored. */
      local!storedBorrow: local!c[local!fApprovedQty],
      local!borrow: if(
        not(a!isNullOrEmpty(ri!borrowQuantity)),
        ri!borrowQuantity,
        if(a!isNullOrEmpty(local!storedBorrow), local!short, local!storedBorrow)
      ),
      local!quantityChanged: local!borrow <> local!short,
      local!borrowQd: rule!SO_quantityDisplay(quantity: local!borrow, assetClass: local!asset),
      local!borrowQ: local!borrowQd.display,
      local!borrowNum: if(
        a!defaultValue(local!borrowQd.unit, "") = "",
        local!borrowQ,
        left(local!borrowQ, len(local!borrowQ) - len(local!borrowQd.unit) - 1)
      ),
      local!reason: if(
        a!isNullOrEmpty(trim(a!defaultValue(ri!changeReason, ""))),
        trim(a!defaultValue(local!c[local!fApprovalReason], "")),
        trim(ri!changeReason)
      ),
      local!noteText: rule!SO_stockLoanNoteText(
        agentNote: local!note,
        agentQuantity: local!short,
        assetClass: local!asset,
        borrowQuantity: local!borrow,
        noteWhy: ri!noteWhy,
        noteTerm: ri!noteTerm,
        changeReason: local!reason,
        approverName: ri!approverName
      ),
      /* "Reason: ..." for the event text: one sentence, closed with a full
         stop when the analyst left it open, and kept inside the event's
         4000-character detail. */
      local!reasonCut: left(local!reason, 1000),
      local!reasonPart: if(
        local!reasonCut = "",
        "",
        " Reason: " & local!reasonCut
          & if(find(right(local!reasonCut, 1), ".!?") > 0, "", ".")
      ),
      local!usual: if(
        local!light,
        null,
        if(
          a!isNullOrEmpty(ri!usual),
          rule!SO_usualDaysLate(
            counterpartyId: local!c[local!fCpId],
            failReason: local!c[local!fFail],
            dataMode: local!dataMode
          ),
          ri!usual
        )
      ),
      local!usualDays: index(local!usual, "days", null),
      local!usualDaysText: index(local!usual, "daysDisplay", null),
      local!hasUsual: not(a!isNullOrEmpty(local!usualDays)),
      local!client: a!defaultValue(index(local!onward, "clientDisplay", null), "our clients"),
      local!onwardValue: index(local!onward, "value", null),
      local!onwardCcy: index(local!onward, "currency", null),
      local!onwardPen: if(
        or(local!light, a!isNullOrEmpty(local!onward), not(local!hasUsual)),
        null,
        rule!SO_penaltyAccrual(
          value: local!onwardValue,
          currency: local!onwardCcy,
          assetClass: local!asset,
          days: local!usualDays
        )
      ),
      local!fee: a!defaultValue(cons!SO_BORROW_FEE_BPS, 30),
      local!tradeValue: a!defaultValue(local!c[local!fVal], 0),
      local!price: if(local!tradeQtyNum > 0, local!tradeValue / local!tradeQtyNum, 0),
      local!borrowCost: if(
        local!hasUsual,
        local!borrow * local!price * local!fee / 10000 * local!usualDays / 360,
        null
      ),
      local!noteSubject: "Borrow request: " & local!ticker & ", " & local!borrowQ & ", needed by " & local!onwardText,
      local!securities: if(lower(a!defaultValue(local!asset, "")) = "bond", "bonds", "shares"),
      /* The approval this close follows (prompts/026): read only when asked. */
      local!approvedAt: if(
        not(a!defaultValue(ri!withCloseNote, false())),
        null,
        index(
          index(
            a!queryRecordType(
              recordType: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History',
              fields: { 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp' },
              filters: a!queryLogicalExpression(
                operator: "AND",
                filters: {
                  a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId', operator: "=", value: ri!caseId),
                  a!queryFilter(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId', operator: "=", value: 8)
                }
              ),
              pagingInfo: a!pagingInfo(
                startIndex: 1,
                batchSize: 1,
                sort: a!sortInfo(field: 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp', ascending: false)
              )
            ).data,
            1,
            null
          ),
          'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{2997cf09-138c-489d-a6ff-221de2e77243}timestamp',
          null
        )
      ),
      /* prompts/033: the pieces the plan card and the next-step strip show.
         Amounts are SO_fmtMoney's compact text without the currency, which the
         card prints small beside the figure. */
      local!hasOnward: not(a!isNullOrEmpty(local!onward)),
      local!onwardQtyQ: rule!SO_quantityDisplay(quantity: index(local!onward, "quantity", 0), assetClass: local!asset),
      local!onwardQtyNum: if(
        a!defaultValue(local!onwardQtyQ.unit, "") = "",
        local!onwardQtyQ.display,
        left(local!onwardQtyQ.display, len(local!onwardQtyQ.display) - len(local!onwardQtyQ.unit) - 1)
      ),
      local!onwardShort: if(a!isNullOrEmpty(local!onwardDate), "", text(local!onwardDate, "d mmm")),
      local!ccy: a!defaultValue(local!c[local!fCcy], ""),
      local!riskHas: and(not(a!isNullOrEmpty(local!onwardPen)), index(local!onwardPen, "hasRate", false)),
      local!riskText: if(
        local!riskHas,
        rule!SO_fmtMoney(amount: index(local!onwardPen, "total", null), currency: local!onwardCcy, compact: true),
        ""
      ),
      local!costText: if(
        a!isNullOrEmpty(local!borrowCost),
        "",
        rule!SO_fmtMoney(amount: local!borrowCost, currency: local!ccy, compact: true)
      ),
      local!protectText: if(
        or(not(local!hasOnward), a!isNullOrEmpty(local!onwardValue)),
        "",
        rule!SO_fmtMoney(amount: local!onwardValue, currency: local!onwardCcy, compact: true)
      ),
      local!usualTail: if(
        index(local!usual, "basis", "") = "COUNTERPARTY",
        "at " & local!cpName & if(right(local!cpName, 1) = "s", "'", "'s") & " usual " & local!usualDaysText & " days late",
        "at the book's usual " & local!usualDaysText & " days late"
      ),
      a!map(
        planLine1: "Accept partial delivery: " & local!delivNum & " of " & local!tradeQty.display
          & " settle on " & local!settles & ".",
        planLine2: "Borrow " & local!borrowQ & " to cover the onward delivery on " & local!onwardText & ".",
        note: a!map(
          toName: "Stock Loan Desk",
          subject: local!noteSubject,
          body: local!noteText.body
        ),
        confirmation: a!map(
          toName: local!ops,
          subject: index(local!reply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{ca0e8d61-e3ce-4744-abd8-16c61522a6e9}subject', ""),
          body: local!ops & "," & char(10) & char(10)
            & "Thank you. We have switched our instruction to allow partial settlement (PART), so the "
            & local!deliv & " you can deliver will settle on " & local!settles & "." & char(10) & char(10)
            & "Please deliver the remaining " & local!shortQ & " as soon as you can, and tell us when you have a firm date." & char(10) & char(10)
            & "Our reference: " & local!tradeId & char(10) & char(10)
            & "Settlement Operations"
        ),
        eventText: if(
          local!quantityChanged,
          "Plan approved with a change: accept partial delivery of " & local!deliv & " and borrow " & local!borrowQ
            & " (the agent proposed " & local!shortQ & ") for the onward delivery on " & local!onwardText & "."
            & local!reasonPart & " Sent to Stock Loan Desk and " & local!ops & ".",
          if(
            or(local!noteText.wordingChanged, local!reason <> ""),
            "Plan approved with the borrow request edited: accept partial delivery of " & local!deliv & " and borrow " & local!borrowQ
              & " for the onward delivery on " & local!onwardText & "."
              & local!reasonPart & " Sent to Stock Loan Desk and " & local!ops & ".",
            "Plan approved: accept partial delivery of " & local!deliv & " and borrow " & local!shortQ
              & " for the onward delivery on " & local!onwardText & ". Sent to Stock Loan Desk and " & local!ops & "."
          )
        ),
        protectLine1: if(
          a!isNullOrEmpty(local!onward),
          null,
          "Our delivery to " & local!client & " on " & local!onwardText & ": "
            & rule!SO_quantityDisplay(quantity: index(local!onward, "quantity", 0), assetClass: local!asset).display
            & ", " & rule!SO_fmtMoney(amount: local!onwardValue, currency: local!onwardCcy, compact: true) & "."
        ),
        protectLine2: if(
          or(a!isNullOrEmpty(local!onwardPen), not(index(local!onwardPen, "hasRate", false))),
          null,
          "If it fails with this trade, the penalty is ours: about "
            & rule!SO_fmtMoney(amount: index(local!onwardPen, "total", null), currency: local!onwardCcy, compact: true)
            & if(
              index(local!usual, "basis", "") = "COUNTERPARTY",
              " at " & local!cpName & if(right(local!cpName, 1) = "s", "'", "'s") & " usual " & local!usualDaysText & " days late.",
              " at the book's usual " & local!usualDaysText & " days late for this fail reason."
            )
        ),
        stockLoanReply: a!map(
          kind: "STOCK_LOAN_REPLY",
          fromName: "Stock Loan Desk",
          toName: "Settlement Operations",
          subject: "Re: " & local!noteSubject,
          body: "Covered. " & local!borrowNum & " " & local!ticker & " borrowed for value " & local!onwardText
            & ", open term, " & local!fee & " bps a year, against cash collateral. The " & local!securities
            & " will be in the account before your delivery to " & local!client & ". Tell us when "
            & local!cpName & " delivers the balance and we will return the loan." & char(10) & char(10)
            & "Stock Loan Desk"
        ),
        closeNote: if(
          a!isNullOrEmpty(local!approvedAt),
          null,
          "Closed automatically when Stock Loan Desk confirmed the borrow of " & local!borrowQ
            & ", under the plan approved at " & text(local!approvedAt, "hh:mm") & "."
        ),
        borrowCost: local!borrowCost,
        borrowCostLine: if(
          a!isNullOrEmpty(local!borrowCost),
          null,
          "Cost of the borrow: about " & rule!SO_fmtMoney(amount: local!borrowCost, currency: local!c[local!fCcy], compact: true)
            & " over the usual " & local!usualDaysText & " days, at " & local!fee & " bps a year."
        ),
        /* prompts/033: the plan card's words. */
        lead: "The seller is " & local!shortQ & " short"
          & if(
            or(not(local!hasOnward), local!onwardShort = ""),
            ".",
            ", and we deliver "
              & if(a!defaultValue(index(local!onward, "quantity", 0), 0) >= local!tradeQtyNum, "all ", "")
              & local!onwardQtyNum & " onward on " & local!onwardShort & "."
          ),
        step1Title: "Accept the partial delivery",
        step1Line: local!delivNum & " of " & local!tradeQty.display & " settle on " & local!settlesShort & ".",
        step1Sends: "Our acceptance to " & local!ops,
        step2Title: if(
          local!borrow < local!short,
          "Borrow " & local!borrowNum & " of the " & local!shortNum & " short",
          "Borrow the other " & local!borrowNum
        ),
        step2Line: if(
          local!hasOnward,
          "Covers delivery to " & local!client & " on "
            & if(local!onwardShort = "", "date not available", local!onwardShort) & ".",
          "Covers what we deliver onward."
        ),
        step2Sends: "A borrow request to Stock Loan Desk",
        figRisk: if(
          local!riskText = "",
          null,
          a!map(
            label: "IF THE ONWARD DELIVERY FAILS",
            labelResolved: "PENALTY AVOIDED",
            amount: "~" & left(local!riskText, len(local!riskText) - len(a!defaultValue(local!onwardCcy, "")) - 1),
            currency: a!defaultValue(local!onwardCcy, ""),
            line: "penalty, paid by us, " & local!usualTail,
            lineResolved: local!usualTail
          )
        ),
        figCost: if(
          local!costText = "",
          null,
          a!map(
            label: "THE BORROW COSTS",
            labelResolved: "THE BORROW COST",
            amount: "~" & left(local!costText, len(local!costText) - len(local!ccy) - 1),
            currency: local!ccy,
            /* prompts/034b: two lines, to match the tiles beside it. */
            line: local!borrowQ & " at " & local!fee & " bps a year," & char(10)
              & "over those " & local!usualDaysText & " days",
            lineResolved: local!borrowQ & " at " & local!fee & " bps a year," & char(10)
              & "over those " & local!usualDaysText & " days"
          )
        ),
        figProtect: if(
          local!protectText = "",
          null,
          a!map(
            label: "IT PROTECTS",
            labelResolved: "IT PROTECTED",
            amount: left(local!protectText, len(local!protectText) - len(a!defaultValue(local!onwardCcy, "")) - 1),
            currency: a!defaultValue(local!onwardCcy, ""),
            line: local!onwardQtyQ.display & " to " & local!client & if(local!onwardShort = "", "", ", " & local!onwardShort),
            lineResolved: local!onwardQtyQ.display & " to " & local!client & if(local!onwardShort = "", "", ", " & local!onwardShort)
          )
        ),
        /* What the next-step strip says the borrow costs and protects; each
           is empty when its figure is missing. */
        borrowCostText: if(local!light, null, local!costText),
        onwardValueText: local!protectText,
        client: if(local!hasOnward, index(local!onward, "clientDisplay", null), null),
        feeBps: local!fee,
        usual: local!usual,
        deliverable: local!deliv,
        shortQuantity: local!shortQ,
        settlementDate: local!esd,
        onwardDate: local!onwardDate,
        opsContact: local!ops,
        tradeId: local!tradeId,
        /* prompts/035: what is borrowed beside what the agent proposed. */
        borrowQuantity: local!borrow,
        agentQuantity: local!short,
        quantityChanged: local!quantityChanged,
        changeReason: local!reason,
        noteLines: local!noteText.lines,
        borrowQuantityText: local!borrowQ,
        borrowQuantityNum: local!borrowNum,
        agentQuantityNum: local!shortNum,
        /* prompts/042: for the Approve Plan dialog, which reads no case row. */
        assetClass: local!asset
      )
    )
  )
)
