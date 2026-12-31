# 048 · Phase 12 · When the agent does not answer

On 2026-12-31 two of five agent calls failed on one Prepare. One never started, and its case stayed New with nobody on it. The other came back empty and was stored as a score of 0. The same two failures were seen before: a call that failed on 2026-10-22 and an empty answer on 2026-12-07.

**What it becomes:** a case with no answer after two minutes is tried once more. If there is still no answer, it goes to a person, and the case says why. Nothing is stored as a score of 0 that the agent did not give.

No mockup: a few words change on built screens.

## How to work

- **Budget:** three Prepares using both at most (the last one included), one render each of `SO_casePlanCard` and `SO_analystWatchlist`, and the sail reads in Checks. No throwaway `zz` objects. No approval.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: `.work/pm_SO_triageCase.md`, `.work/pm_SO_intakeRun.md`; the newest `.work/pNN/` copy of each rule and interface; the case screen's templates in `.work/p47/tpl/` with `.work/gen/p47_build.py` (copy it to `p48_build.py`). Put what this prompt deploys in `.work/p48/`.
- **No write may touch nodes 16, 17 or 18 of `SO_triageCase`.** Read the three back after every write to the model.

## Part 1 · Triage writes only a real answer, and only once

In `SO_triageCase`, between the agent nodes and node 11:

- **Node 14, "Case still exists?"**, also requires the case's status to be New. So of two tries only the first to finish writes, and a case a person has already acted on is left alone.
- **A new gateway after it, "Did the agent answer?"**: yes when `assessment` has text and `confidence` has a value; then node 11, as today. Otherwise End, with nothing written, so the case stays New for Part 2.

Check first that nothing before node 14 changes the status, and that no other caller starts this model on a case that is not New.

## Part 2 · A second try, then a person

A new process model, **`SO_triageWatch`**, parameters `caseId` (Integer) and `waitSeconds` (Integer; empty means 120). Security as `SO_triageCase`.

1. Wait `waitSeconds`, with the timer form `SO_approvePlanCase` node 10 uses.
2. Is the case there and still New? If not, End.
3. Start `SO_triageCase` on it again, asynchronously.
4. Wait `waitSeconds` again.
5. Still there and still New? If not, End.
6. Hand it to a person (Part 3).

`SO_intakeRun` starts it, asynchronously, straight after it starts triage for a case.

**Before settling on 120 seconds,** read how long the last ten triage runs took from the process history, and give the longest in the close-out. If any took more than 100, use the longest plus 30.

## Part 3 · The hand-off

One rule, **`SO_noAnswerHandoff`**, input `caseId`. **The fixed rules still decide first:** it takes the lane from `SO_triageLane` with no agent answer (no score, no escalate flag), working out whether the window is gone as `SO_triageCase` nodes 11 and 13 do.

| | Lane ESCALATE | Any other lane |
|---|---|---|
| Status | Escalated | Pending Analyst |
| Owner | `SO_assigneeForCase` with that lane | the same |
| `decisionReason` | what `SO_decisionReason` gives for that lane | "The agent gave no answer after two tries, so a person decides." |
| Events, no user, automation as the Assigned event carries | "Escalated" (type 7): "The agent gave no answer after two tries. <the decision reason>"; then "Assigned" (type 4): "Assigned to <name>" | "Assigned" (type 4): "The agent gave no answer after two tries. Assigned to <name>"; with no owner, "The agent gave no answer after two tries. A person decides this case" |

`SO_triageWatch` writes the case, and then the events only if that write succeeded. No score, no proposed remediation and no assessment comment are stored, because the agent gave none.

## Part 4 · The screens say so

Where a case has no score and its status is neither New nor Agent Triage:

- **The agent's card on the case screen:** "No answer from the agent" in place of "Not yet scored", and "It was asked twice. A person decides this case." in place of "Triage has not run on this case yet."
- **The watchlist's Agent cell:** "No answer" over "a person decides", in place of "Not yet scored" over "awaiting triage".
- **The watchlist's preview panel:** "No answer from the agent" in place of "Not yet scored".

A case that is New or in triage reads as today.

## Part 5 · The console does not say Ready over a case with no answer

Today, an empty answer on the main case leaves it Awaiting review, which is its scripted status. So the console says Ready, and the main case has no plan to approve. In `SO_demoRunState`, once every story has its decision, and before the test for a story out of place:

- **The main case is Pending Analyst and stores no short quantity above 0:** "Not ready. The main case has no plan to approve. Prepare the demo again."
- **Any story's case has no score:** "Not ready. The agent gave no answer on a case. Prepare the demo again."

Both amber, both a state of their own, `NO_ANSWER`. No other line changes.

## Records

- **`project.md`,** in place: what happens when the agent does not answer (Business rules); the new model and rule; the console's new state; the Files line for `.work/p48/`. Outlines for `SO_triageWatch`, `SO_triageCase` and `SO_intakeRun`.
- **`TODO.md`:** close "An agent call that fails leaves a demo case unfinished" and "An agent run returned nothing, and the straight-through story was held".
- Leave the demo scripts alone. The planning chat changes them after this runs.

## Checks

As the design account:

1. **Prepare using both.** All five cases end where they are scripted to, each with one set of triage events, and the console reads Ready. Four minutes after the load, read them again: no second set of events, and every `SO_triageWatch` has ended.
2. **The second try works.** Create a case in the DEMO session on TRD9DEMO04 with `SO_createTriageCase`, fail reason `operational_error`, cutoff nine hours out, and start no triage. Start `SO_triageWatch` on it with 5 seconds. **Pass:** triage runs, or the case is handed to a person first as in check 3; say which.
3. **The hand-off, and a late answer.** The same on TRD9DEMO08, with 5 seconds, which is too short for any answer. **Pass:** the case is Pending Analyst with Alex, no score, the reason in Part 3 and one Assigned event. When the late triage run ends, the case is unchanged.
4. **The rule wins without the agent.** `SO_noAnswerHandoff` through `testRule`: the escalated demo case gives Escalated, Sam and the window reason; the case from check 3 gives Pending Analyst and Alex. One expectation made wrong on purpose.
5. **"Did the agent answer?"** as a table: text and a score of 0.4, yes; text and a score of 0, yes; no text and 0.4, no; text and no score, no; neither, no.
6. **The console's two new lines,** by reading the rule against these cases or a probe expression. Do not blank a field on a demo case to force them.

If check 2 is handed off before triage can answer, run it once more with 90 seconds. It must show a second try that is stored normally.

Through sail, before the last Prepare. If a persona's session is not live, say so and skip its checks.

7. **As `alex.analyst`,** the case from check 3: the agent's card reads "No answer from the agent"; "What happened" has "The agent gave no answer after two tries. Assigned to Alex Analyst."; the pane asks for a decision and offers Record Disposition. The watchlist row reads "No answer".
8. **As `alex.analyst`,** the main case reads as before.

**Last:** Prepare using both, so the two test cases are gone, the main case is unapproved and the console reads Ready.

**Not testable here, so say so:** a real failed agent call. It cannot be forced without touching the agent nodes.

## Scott's browser checklist

None. Every change is a word or a process step, and sail reads both.
