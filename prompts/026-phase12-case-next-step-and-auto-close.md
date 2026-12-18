# Phase 12, session 19: the case says what to do next, and closes itself when stock loan confirms

Scott clicked through the main case on 2026-12-17. After he approved the plan and Stock Loan Desk confirmed, the only change on the screen was two small green lines. The amber "Held for review" stayed in two places, he had to refresh by hand, and closing the case still meant opening Record Disposition and picking from an empty form. His words: "wouldn't that basically record the disposition for us? the process here is very NOT intuitive on what the analyst needs to do and when."

The approved design is `mockups/case_next_step.html` (Scott, 2026-12-17: "yep"). Build from it. No agent change and no script. Run this before `prompts/027`.

## Part 1: Stock Loan Desk's confirmation closes the case

In `SO_approvePlanCase`, after the reply is written (node 12):

1. **Guard.** Go on only if the case still exists and its status is still "In Remediation". If it was escalated, closed by hand or deleted during the wait, write nothing more.
2. **Close it the way Record Disposition does**, in the same order and under the approver (`pp!initiator`):
   - the note, a case comment whose author is the approver;
   - the case: status "Resolved - Analyst", the disposition `SO_remediationForCase` gives as the straight-through code ("Settled - Borrow Executed" here), and `resolvedOn`;
   - the "Disposition Recorded" event, worded as Record Disposition words it.
3. **The note** comes from `SO_planForCase`, as a new output `closeNote`: "Closed automatically when Stock Loan Desk confirmed the borrow of <short quantity> shares, under the plan approved at <hh:mm>."

Use `SO_recordDispositionCase` as a subprocess if the Dev MCP can add one; otherwise make the same writes. Either way the Resolution card must read as it does after a Record Disposition by hand: "Resolved by <approver's name>", "Accepted as proposed.", and the note.

## Part 2: the next-step strip

One card directly under the header row, above the Resolution card and the agent card, on every case. Two things in it:

- **A milestone bar** (`a!milestoneField`, chevron style): the steps done, the step the case is on, and the steps to come.
- **One line**: a tag, one bold sentence, and the action when there is one.

Both come from one new rule, `SO_caseNextStep(caseId)`, which reads the stored status, whether `SO_planForCase` returns a plan, the Plan Approved event and the stock loan reply. The screen reads the rule; it works nothing out itself.

| Case | Steps (the one in capitals is current) | Tag | Line |
|---|---|---|---|
| Not yet scored | Flagged · N% · AGENT ASSESSING · Decision · Closed | In progress (slate) | **The agent is assessing this case.** |
| Held, with a plan | Flagged · N% · Seller asked · Seller replied · Plan proposed · YOUR APPROVAL · Stock loan confirms · Closed | Needs you (red tint) | **Approve the plan.** It accepts the <deliverable> shares and borrows the other <short>. Then the Approve Plan action as a button. |
| Plan approved, no reply yet | … Approved · hh:mm · STOCK LOAN CONFIRMS · Closed | Nothing needed from you (slate) | **Waiting for Stock Loan Desk to confirm the borrow.** This page updates itself. |
| Closed by Part 1 | every step done: … Approved · hh:mm · Confirmed · hh:mm · Closed · hh:mm | Closed (green) | **Stock Loan Desk confirmed the borrow, so the case closed itself as <disposition>.** Under <approver's name>'s approval. Penalty avoided: about <the Resolution card's figure>. |
| Held, no plan | Flagged · N% · Agent assessed · YOUR DECISION · Closed | Needs you | **Record how this was settled.** The form opens with the agent's proposal filled in. Then the Record Disposition action as a button. |
| In remediation, no plan | Flagged · N% · Agent assessed · IN REMEDIATION · Closed | Needs you | **Record the disposition when it settles.** Then the Record Disposition action. |
| Escalated | Flagged · N% · Agent assessed · WITH THE SUPERVISOR · Closed | Nothing needed from you; for a member of `SO Supervisors`, Needs you | **With the supervisor.** For a supervisor: **Decide this escalation.** |
| Released by the agent | every step done: Flagged · N% · Agent assessed · Released by the agent · Closed · hh:mm | Closed | **The agent released it at <hh:mm>.** No analyst touched it. |
| Closed by a person, no plan | every step done: … Analyst decided · Closed · hh:mm | Closed | **<Name> recorded <disposition> at <hh:mm>.** |

- N is the fail probability as the header shows it. Times are the stored ones.
- **The Approve Plan button moves to the strip.** It leaves the agent card's plan block, so there is one place to approve. The plan's lines, the note link and the three lines under it stay where they are. The button keeps the action's own name.
- The header's shortcuts stay as they are.

## Part 3: the page keeps up by itself

While the strip says "Waiting for Stock Loan Desk", the case, its events, notes and messages re-read on a short interval, so the confirmation and the close appear with no manual refresh. Consult the docs on `a!refreshVariable`'s interval first. If the interval cannot be limited to that state, leave it on for every case. The chat's page variables must not be among the refreshed ones.

## Part 4: "Held for review" goes quiet once a person has acted

On a case with a Plan Approved event, or with status "Resolved - Analyst", the header's Auto-release cell and the agent card's lane tag take the muted colour `#6E7885`. The words stay. The header cell already does this on a resolved case.

## Part 5: Record Disposition opens filled in

On an open case, the form opens with the dropdown on the straight-through code `SO_remediationForCase` gives, and the note reading "Carried out as the agent proposed: <stored proposed remediation>." Under the title, one line: "Filled in from the agent's proposal. Change either if the outcome was different." Where the rule has no code (a counterparty default), the form opens empty as now. The analyst can change both before submitting.

## Rules

- No Dev MCP write touches nodes 16, 17 or 18 of `SO_triageCase`. This session does not change that model, the agents, `SO_caseContext` or the standing cases' data.
- Every flow that a page waits on stays chained. The new nodes come after the timer, where nothing is chained.
- Consult the docs before the layout edit (the milestone component, the record action field).
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Do not submit a disposition on a standing case. Read its form and cancel.
- Record the rule, the strip, the close and the form in `project.md`. End with NY prepared on both.

## Checks

1. **The close, on the main case after a Prepare on both.** Approve the plan. Before the reply: status "In Remediation", no disposition. After it: status "Resolved - Analyst", disposition "Settled - Borrow Executed", `resolvedOn` set, one note by the approver with Part 1's words, one Disposition Recorded event under the approver. Nobody opened Record Disposition. Report the seconds from the approval to the close.
2. **The guard, proven by breaking it,** each on a fresh main case:
   - escalate the case during the wait: it stays Escalated, with no disposition and no note;
   - record a different disposition by hand during the wait: it is not overwritten;
   - start a Prepare during the wait: nothing is written for the deleted case.
3. **`SO_caseNextStep`:** one row for each line of Part 2's table that NY can produce, expected stated before the run. A control with one expectation wrong fails.
4. **The strip on the screen:** the main case in its three states, an escalated case, a released case and a standing case of each open status. Each reads as the table says.
5. **Against renders saved before the change,** for the main case and one standing case: only the strip, the Approve Plan button's place and Part 4's colours changed.
6. **The form:** on the main case before approval it opens on "Settled - Borrow Executed" with the note filled; on an escalated counterparty-default case it opens empty.
7. **The Supervisor page after check 1:** the tile reads "136 of 215 resolved" and Penalties avoided about 230.7K.
8. **Case screen server time,** three reads before and three after.

## Verification

Through sail, where a live session exists. Otherwise the checks join Scott's list.

- **`alex.analyst`, on a fresh Prepare on both:** the main case's strip says "Needs you" and "Approve the plan." He approves from the strip. A fresh read says "Waiting for Stock Loan Desk". About 75 seconds later a fresh read says "Closed", the Resolution card reads "Resolved by Alex Analyst" and "Accepted as proposed.", and the process's initiator is `alex.analyst`. Prepare again afterwards.
- **`sam.supervisor`:** an escalated case's strip says "Needs you" and "Decide this escalation."

Scott's browser list:

1. The strip's chevrons sit on one row at his width, and no step's words are cut off.
2. After he approves, the page changes to "Closed" by itself within about a minute and a half, with no refresh.
3. With the chat open and one question answered, the conversation is still there after the page has refreshed itself.

Close out as core §10 says. Say first how many seconds the close took after the approval, and whether the page caught it without a refresh.
