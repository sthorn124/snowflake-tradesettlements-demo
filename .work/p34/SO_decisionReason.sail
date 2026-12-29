/*
 * SO_decisionReason: Appian's rule for the lane a triaged case is in, as one sentence.
 * SO_triageCase's lane writes (nodes 20, 30, 40) store it on SO Settlement Case.decisionReason,
 * and the case screen's agent card shows it under "APPIAN'S RULE".
 *
 * The agent's own sentence on its score is not this rule's any more (prompts/034): the lane
 * writes store it on SO Settlement Case.scoreReason, and the card shows it as "Why this score".
 * ri!scoreReason is kept so the nodes' calls still validate; nothing here reads it.
 *
 * The lane comes from SO_triageLane on the same six routing variables the gateways read, so
 * this rule cannot disagree with the route the case took. G is the gate as SO_autoReleaseDisplay
 * prints it (cons!SO_CONFIDENCE_THRESHOLD on a 0 to 100 scale). Then:
 *   escalated for a breached window  "Confirmation takes <lag>h and <hours>h were left to cutoff."
 *                                    The figures are printed as node 23 prints them,
 *                                    text(x, "0.0"). A cutoff already past reads
 *                                    "... and the cutoff was already <h>h past.", as node 23
 *                                    words that case.
 *   escalated for counterparty_default
 *                                    "A counterparty default is a credit decision and is never
 *                                    auto-released."
 *   escalated on the agent's own flag
 *                                    "The agent flagged this case for the supervisor."
 *   held because the plan includes a borrow (straight-through code "Settled - Borrow Executed")
 *                                    "A plan that includes a borrow always needs a person,
 *                                    whatever the score." Tested first in the analyst lane.
 *   held with a score at or above the gate
 *                                    the reason node 43 gives, as a sentence: "This fail reason
 *                                    has no straight-through disposition." or "The cutoff has
 *                                    already passed."
 *   held with a score under the gate "A score under G goes to a person."
 *   released                         "A score of G or more releases on its own."
 *
 * The breached window is tested before the fail reason, as SO_triageLane's escalate test and
 * node 23 do.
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
  local!gate: tointeger(round_26r11(100 * todecimal_26r9(a!defaultValue(cons!SO_CONFIDENCE_THRESHOLD, 0.8)), 0)),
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
        "The agent flagged this case for the supervisor."
      )
    ),
    equals: "ANALYST",
    then: if(
      a!defaultValue(ri!stDisposition, "") = "Settled - Borrow Executed",
      "A plan that includes a borrow always needs a person, whatever the score.",
      if(
        todecimal_26r9(a!defaultValue(ri!confidence, 0)) >= cons!SO_CONFIDENCE_THRESHOLD,
        if(
          a!isNullOrEmpty(ri!stDisposition),
          "This fail reason has no straight-through disposition.",
          "The cutoff has already passed."
        ),
        "A score under " & local!gate & " goes to a person."
      )
    ),
    default: "A score of " & local!gate & " or more releases on its own."
  )
)
