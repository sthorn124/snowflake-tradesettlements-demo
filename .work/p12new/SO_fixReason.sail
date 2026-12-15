/*
 * SO_fixReason (prompts/014, 2026-12-14)
 * One sentence for the agent card's "Why this fix" line: why the remediation
 * SO_remediationForReason gives is the right fix for this case. It takes the
 * same inputs as that rule and follows the same branches, through the same
 * rule!SO_failSide, so the sentence and the remediation cannot disagree.
 *
 *   fail reason              direction  onward  sentence
 *   insufficient_securities  SELL       any     We are short the securities to deliver.
 *   insufficient_securities  BUY        1+      The seller is short and N onward deliveries depend on this trade.
 *   insufficient_securities  BUY        0       The seller is short and nothing onward depends on this trade.
 *   funding_gap              BUY        any     We are short the cash to pay for this trade.
 *   funding_gap              SELL       any     The buyer is short the cash to pay.
 *   counterparty_default     any        any     The counterparty may not perform at all, which is a credit decision.
 *   operational_error        any        any     The instruction has an error on our side.
 *   anything else                               no sentence (null)
 *
 * One onward delivery reads "1 onward delivery depends on this trade."
 *
 * With no direction, insufficient_securities takes the SELL row and
 * funding_gap the BUY row, as SO_remediationForReason does. A null onward
 * count is read as 0, as there.
 *
 * proposedRemediation is OPTIONAL: the remediation text the case stores. When
 * it is given and SO_remediationForReason no longer returns that text for
 * these inputs, the rule has moved on since the case was triaged, and this
 * rule returns no sentence: a reason for a fix the case was not given would
 * be a claim the record does not carry.
 */
a!localVariables(
  local!reason: a!defaultValue(ri!failReason, ""),
  local!theirs: a!defaultValue(
    rule!SO_failSide(failReason: local!reason, direction: ri!direction),
    ""
  ) = "theirs",
  local!onward: tointeger(a!defaultValue(ri!onwardDeliveries, 0)),
  local!ruleText: index(
    rule!SO_remediationForReason(
      failReason: ri!failReason,
      direction: ri!direction,
      onwardDeliveries: ri!onwardDeliveries
    ),
    "remediation",
    ""
  ),
  local!movedOn: and(
    not(a!isNullOrEmpty(ri!proposedRemediation)),
    a!defaultValue(local!ruleText, "") <> a!defaultValue(ri!proposedRemediation, "")
  ),
  if(
    local!movedOn,
    null,
    a!match(
      value: local!reason,
      equals: "insufficient_securities",
      then: if(
        local!theirs,
        if(
          local!onward >= 1,
          "The seller is short and " & local!onward
            & if(local!onward = 1, " onward delivery depends", " onward deliveries depend")
            & " on this trade.",
          "The seller is short and nothing onward depends on this trade."
        ),
        "We are short the securities to deliver."
      ),
      equals: "funding_gap",
      then: if(
        local!theirs,
        "The buyer is short the cash to pay.",
        "We are short the cash to pay for this trade."
      ),
      equals: "counterparty_default",
      then: "The counterparty may not perform at all, which is a credit decision.",
      equals: "operational_error",
      then: "The instruction has an error on our side.",
      default: null
    )
  )
)
