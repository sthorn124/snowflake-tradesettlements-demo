/*
 * SO_decisionReason: one sentence for why a triaged case is in its lane (prompts/014, 2026-12-14).
 * SO_triageCase's lane writes (nodes 20, 30, 40) store it on SO Settlement Case.decisionReason,
 * and the case screen's agent card shows it under "Why released", "Why escalated" or "Why held".
 *
 * The lane comes from SO_triageLane on the same six routing variables the gateways read, so
 * this rule cannot disagree with the route the case took. Then:
 *   escalated for a breached window  "Confirmation takes <lag>h and <hours>h were left to cutoff."
 *                                    The figures are printed as node 23 prints them,
 *                                    text(x, "0.0"). A cutoff already past reads
 *                                    "... and the cutoff was already <h>h past.", as node 23
 *                                    words that case.
 *   escalated for counterparty_default
 *                                    "A counterparty default is a credit decision and is never
 *                                    auto-released."
 *   held because the plan includes a borrow (straight-through code "Settled - Borrow Executed";
 *   prompts/016, 2026-12-16)      "The plan includes a borrow, which a person approves.",
 *                                    whatever it scored. Tested first in the analyst lane.
 *   held with a score at or above the gate
 *                                    the reason node 43 gives, as a sentence: "This fail reason
 *                                    has no straight-through disposition." or "The cutoff has
 *                                    already passed."
 *   every other case                 the agent's scoreReason output (escalated by the agent's
 *                                    own flag, released straight through, held below the gate).
 *
 * The breached window is tested before the fail reason, as SO_triageLane's escalate test and
 * node 23 do. An empty scoreReason returns null, so the card leaves the line out.
 */
a!localVariables(
  local!lane: rule!SO_triageLane(
    windowBreached: ri!windowBreached,
    failReason: ri!failReason,
    agentEscalate: ri!agentEscalate,
    confidence: ri!confidence,
    stDisposition: ri!stDisposition,
    cutoffFuture: ri!cutoffFuture
  ),
  local!lag: a!defaultValue(ri!lagHrs, 0),
  local!rem: a!defaultValue(ri!hoursRemaining, 0),
  local!agentReason: if(
    a!isNullOrEmpty(trim(a!defaultValue(ri!scoreReason, ""))),
    null,
    trim(ri!scoreReason)
  ),
  a!match(
    value: local!lane,
    equals: "ESCALATE",
    then: if(
      a!defaultValue(ri!windowBreached, false),
      "Confirmation takes " & text(local!lag, "0.0") & "h and "
        & if(
          local!rem < 0,
          "the cutoff was already " & text(abs(local!rem), "0.0") & "h past.",
          text(local!rem, "0.0") & "h were left to cutoff."
        ),
      if(
        a!defaultValue(ri!failReason, "") = "counterparty_default",
        "A counterparty default is a credit decision and is never auto-released.",
        local!agentReason
      )
    ),
    equals: "ANALYST",
    then: if(
      a!defaultValue(ri!stDisposition, "") = "Settled - Borrow Executed",
      "The plan includes a borrow, which a person approves.",
      if(
        todecimal_26r9(a!defaultValue(ri!confidence, 0)) >= cons!SO_CONFIDENCE_THRESHOLD,
        if(
          a!isNullOrEmpty(ri!stDisposition),
          "This fail reason has no straight-through disposition.",
          "The cutoff has already passed."
        ),
        local!agentReason
      )
    ),
    default: local!agentReason
  )
)
