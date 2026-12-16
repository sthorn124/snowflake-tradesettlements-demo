/*
 * SO_deliveryRequestText — the message Settlement Operations sends a seller who
 * is short, asking whether they will deliver in full (prompts/016, 2026-12-16).
 *
 * Returns a!map(subject, body, toName) only for a case whose fail reason is
 * insufficient_securities and whose fail is the counterparty's (SO_failSide
 * "theirs": we buy, the seller is short). Every other case returns null: there
 * is no one to ask for a delivery.
 *
 * Every value is read through SO_dataRef for the mode, so the request quotes the
 * trade as the platform the demo was prepared on holds it. The quantity is
 * worded by SO_quantityDisplay ("340,000 shares"). The value uses the same
 * format as SO_caseContext's notional. toName is the counterparty's ops contact;
 * where the counterparty has none, the counterparty's name.
 *
 * Written by SO_intakeRun after the case is written and before its triage starts
 * (an SO Case Message, kind DELIVERY_REQUEST, direction SENT, from "Settlement
 * Operations"). dataMode is optional; empty reads SO_dataMode once.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!fReason: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
  local!fTradeId: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.tradeId"),
  local!fDir: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.direction"),
  local!fQty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!fNotional: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.notional"),
  local!fCcy: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.currency"),
  local!fEsd: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.expectedSettlementDate"),
  local!fTicker: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.ticker"),
  local!fIName: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.name"),
  local!fIsin: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.isin"),
  local!fCsd: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.csd"),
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
        local!fReason, local!fTradeId, local!fDir, local!fQty, local!fNotional,
        local!fCcy, local!fEsd, local!fTicker, local!fIName, local!fIsin,
        local!fCsd, local!fAsset, local!fCpName, local!fOps
      }
    )
  ),
  local!reason: if(a!isNullOrEmpty(local!c), null, local!c[local!fReason]),
  local!side: rule!SO_failSide(
    failReason: local!reason,
    direction: if(a!isNullOrEmpty(local!c), null, local!c[local!fDir])
  ),
  if(
    or(
      a!isNullOrEmpty(local!c),
      a!defaultValue(local!reason, "") <> "insufficient_securities",
      a!defaultValue(local!side, "") <> "theirs"
    ),
    null,
    a!localVariables(
      local!qty: rule!SO_quantityDisplay(
        quantity: local!c[local!fQty],
        assetClass: local!c[local!fAsset]
      ).display,
      local!settles: if(
        a!isNullOrEmpty(local!c[local!fEsd]),
        "date not available",
        text(local!c[local!fEsd], "d mmm yyyy")
      ),
      local!ticker: a!defaultValue(local!c[local!fTicker], "not available"),
      local!toName: if(
        a!isNullOrEmpty(local!c[local!fOps]),
        a!defaultValue(local!c[local!fCpName], "Settlements team"),
        local!c[local!fOps]
      ),
      a!map(
        subject: "Delivery confirmation: " & local!ticker & ", " & local!qty & ", settling " & local!settles,
        body: local!toName & "," & char(10) & char(10)
          & "Please confirm that you will deliver in full on the trade below." & char(10) & char(10)
          & "We buy from you: " & local!qty & " of " & a!defaultValue(local!c[local!fIName], "not available")
          & " (" & local!ticker & ", ISIN " & a!defaultValue(local!c[local!fIsin], "not available") & ")" & char(10)
          & "Value: " & text(a!defaultValue(local!c[local!fNotional], 0), "#,###,###,##0.00") & " " & a!defaultValue(local!c[local!fCcy], "") & char(10)
          & "Settling: " & local!settles & " at " & a!defaultValue(local!c[local!fCsd], "not available") & char(10)
          & "Our reference: " & a!defaultValue(local!c[local!fTradeId], "not available") & char(10) & char(10)
          & "If you cannot deliver in full, tell us how many you can deliver and when you expect the rest." & char(10) & char(10)
          & "Settlement Operations",
        toName: local!toName
      )
    )
  )
)
