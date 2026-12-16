/*
 * SO_sellerReplyReading — checks the triage agent's reading of a seller's reply before
 * SO_triageCase stores it (prompts/016, 2026-12-16). The lane writes (nodes 20, 30, 40)
 * store the three values this rule returns, and nothing the agent said directly.
 *
 * Returns a!map(sellerFinding, shortQuantity, stockLoanNote); a value that fails its check
 * is null, so the field stays empty on the case.
 *
 *   sellerFinding  stored when the case has a SELLER_REPLY SO Case Message and the agent's
 *                  text is not "none" (case and surrounding spaces ignored) and not empty.
 *   shortQuantity  stored when it is above zero and below the trade's quantity (read
 *                  through SO_dataRef, "case.trade.quantity").
 *   stockLoanNote  stored when shortQuantity passed and the agent's text is not "none" and
 *                  not empty.
 *
 * The agents return "none", 0 and "none" for a case with no SELLER REPLY line
 * (agent/triage-seller-reply.md), so every other case stores three empty fields.
 * dataMode is optional; empty reads SO_dataMode, as node 11 does.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  local!fQty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!tradeQty: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    a!queryRecordByIdentifier(
      recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
      identifier: ri!caseId,
      fields: { local!fQty }
    )[local!fQty]
  ),
  local!hasReply: if(
    a!isNullOrEmpty(ri!caseId),
    false,
    a!isNotNullOrEmpty(
      a!queryRecordType(
        recordType: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message',
        fields: { 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{3a6a6446-83cf-46f1-b0ba-a0171a3c9393}id' },
        filters: a!queryLogicalExpression(
          operator: "AND",
          filters: {
            a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{86a3b683-5d9e-430b-993f-798716dbcbae}caseId', operator: "=", value: ri!caseId),
            a!queryFilter(field: 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{228f2c0c-b661-4434-90b6-e336a2799012}kind', operator: "=", value: "SELLER_REPLY")
          }
        ),
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
      ).data
    )
  ),
  /* trim() is used only to test for "none" or blank; the stored text is the agent's,
     untouched, because trim() also collapses repeated spaces inside the text. */
  local!findingTest: lower(trim(a!defaultValue(ri!sellerFinding, ""))),
  local!noteTest: lower(trim(a!defaultValue(ri!stockLoanNote, ""))),
  local!short: a!defaultValue(tointeger(ri!shortQuantity), 0),
  local!shortOk: and(
    local!short > 0,
    a!isNotNullOrEmpty(local!tradeQty),
    local!short < todecimal_26r9(a!defaultValue(local!tradeQty, 0))
  ),
  a!map(
    sellerFinding: if(
      and(local!hasReply, local!findingTest <> "", local!findingTest <> "none"),
      ri!sellerFinding,
      null
    ),
    shortQuantity: if(local!shortOk, local!short, null),
    stockLoanNote: if(
      and(local!shortOk, local!noteTest <> "", local!noteTest <> "none"),
      ri!stockLoanNote,
      null
    )
  )
)
