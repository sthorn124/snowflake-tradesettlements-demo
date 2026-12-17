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
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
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
  local!c: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    a!queryRecordByIdentifier(
      recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
      identifier: ri!caseId,
      fields: {
        local!fShort, local!fNote, local!fTradeId, local!fQty, local!fEsd,
        local!fInstr, local!fTicker, local!fAsset, local!fCpName, local!fOps
      }
    )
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
      local!onward: rule!SO_firstOnwardDelivery(
        instrumentId: local!c[local!fInstr],
        settlementDate: local!esd,
        dataMode: local!dataMode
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
      a!map(
        planLine1: "Accept partial delivery: " & local!delivNum & " of " & local!tradeQty.display
          & " settle on " & local!settles & ".",
        planLine2: "Borrow " & local!shortQ & " to cover the onward delivery on " & local!onwardText & ".",
        note: a!map(
          toName: "Stock Loan Desk",
          subject: "Borrow request: " & local!ticker & ", " & local!shortQ & ", needed by " & local!onwardText,
          body: local!note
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
        eventText: "Plan approved: accept partial delivery of " & local!deliv & " and borrow " & local!shortQ
          & " for the onward delivery on " & local!onwardText & ". Sent to Stock Loan Desk and " & local!ops & ".",
        deliverable: local!deliv,
        shortQuantity: local!shortQ,
        settlementDate: local!esd,
        onwardDate: local!onwardDate,
        opsContact: local!ops,
        tradeId: local!tradeId
      )
    )
  )
)
