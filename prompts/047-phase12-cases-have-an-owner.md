# 047 · Phase 12 · A case that needs a person gets an owner

The main case and the escalated case show "Unassigned". The demo says every case has an owner, so the process should give it one when it routes the case. Scott said yes on 2026-12-31. No mockup: two small additions to a built screen.

| Case | Owner |
|---|---|
| Held for a person, on `EQ_FLOW` (the main case) | `alex.analyst` |
| Held for a person, on any other desk | nobody: there is no analyst account for those desks |
| Escalated, any desk | `sam.supervisor` |
| Released by the agent, or still being assessed | nobody |

## How to work

- **Budget:** one Prepare using both, one render each of `SO_caseDetail` and `SO_caseStory`, and the sail reads in Checks. No throwaway `zz` objects.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: `.work/pm_SO_triageCase.md`; `.work/gen/p34_lane_score.py` and `.work/gen/p16_lane_seller.py` for the lane writes and node 43; the case screen's templates in `.work/p46/tpl/` with `.work/gen/p46_build.py` (copy it to `p47_build.py`, with its two inputs). Put what this prompt deploys in `.work/p47/`.
- **No write may touch nodes 16, 17 or 18 of `SO_triageCase`.** Read the three back after every write to the model.

## Part 1 · Who gets it, in one rule

- Two Text constants holding usernames: `SO_EQ_FLOW_ANALYST` = `alex.analyst`, `SO_SUPERVISOR_ON_DUTY` = `sam.supervisor`.
- The expression rule **`SO_assigneeForCase`**, inputs `caseId` (Integer) and `lane` (Text, as `SO_triageLane` returns it). It returns a User, by the table above, or null. It also returns null when the case already has an assignee: a person's choice is never replaced.

## Part 2 · The process assigns the case

In `SO_triageCase`:

- A new variable `assignTo` (User).
- A new script node, "Who gets this case?", between node 13 and node 3. It sets `assignTo` from `SO_assigneeForCase`, with the lane from `SO_triageLane` on the same six variables nodes 4 and 12 use.
- **Nodes 20 and 40:** the case write also sets `assignee`, only when `assignTo` has a value. When it is empty the field is left out of the write, so nothing is blanked.
- **Nodes 23 and 43:** when `assignTo` has a value, the same node also writes a second event, "Assigned" (event type 4): no user, comment "Assigned to <first and last name>", composed as `SO_assignCase` composes it. Use the automation value the process's other non-AI entries carry (the Case Created event), because a rule chose the owner. The first event does not change.
- Node 30 and node 33 do not change.

Every write of the case below node 14 stays behind it.

## Part 3 · The case screen shows the owner

- **Trade strip, line two:** "desk EQ_FLOW" becomes "desk EQ_FLOW · with Alex Analyst" when the case has an assignee (first and last name, the username where the directory has none). With no assignee it reads as today.
- **"What happened":** one more row, when the case has an Assigned event that names no person: its time, the chip SYS, and "Assigned to Alex Analyst." It goes after the agent's row or the escalation row, and before the approval. An assignment a person made stays in the audit trail only, as today.

No new query: the page already reads the assignee and the events.

## Part 4 · The standing cases match

Read the assignee of the standing cases in the table, then write only the ones that are empty, by id, `assignee` and nothing else:

| Cases | Owner |
|---|---|
| 36, 38, 47, 49 (`EQ_FLOW`, waiting for a person or in remediation) | `alex.analyst` |
| 39, 40, 43 (escalated) | `sam.supervisor` |

The planning chat expects the first four to be Alex's already, from the Supervisor page's counts. Name the ids you will write before the call. Write no event for them: this is a fixture correction, not something that happened.

Leave 44 alone (`FX_DESK`), and the cases with status New.

## Records

- **`project.md`,** in place: the ownership rule (Business rules); the new node and variable; the strip and the "What happened" row (Working style, The case screen); the entry on Sam holding a case (Known data artifacts), which now also holds the escalated cases; the Files line for `.work/p47/`.
- **`TODO.md`:** close "The main case shows Unassigned".
- Leave `demo-script-15min-client-awareness.md` alone. The planning chat changes it after this runs.

## Checks

As the design account:

1. **The rule,** through `testRule`: the main case's id with ANALYST gives Alex; the escalated case's with ESCALATE gives Sam; case 44 with ANALYST gives nobody; any case with STRAIGHT_THROUGH gives nobody; case 36 with ESCALATE gives nobody, because it already has an owner. Run the first two before Part 2's Prepare, on the cases now loaded, and include one expectation made wrong on purpose.
2. **Prepare using both.** The main case's owner is Alex, the escalated one's is Sam, the three released cases have none. Each of the first two has exactly one Assigned event; the released three have none. All five ended where they are scripted to, and the console reads Ready.

Through sail, on that run. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`:**

3. Watchlist: the main case's Next step cell reads "Approve the plan" with Alex under it, and no longer "Unassigned".
4. The main case: "desk EQ_FLOW · with Alex Analyst", the "Assigned to Alex Analyst." row between the agent's row and "Now", and the entry in the full audit trail. Approve Plan is still offered.
5. Approve the plan as drafted. After the close, a fresh read: the case is Settled - Borrow Executed and still "with Alex Analyst".

**As `sam.supervisor`:**

6. TRD9DEMO02: "with Sam Supervisor", the Assigned row, and Record Disposition still in the pane.
7. Supervisor page, Analyst Queues. With the main case closed, the planning chat expects Unassigned 6, Alex 4 and Sam 5, 15 in all. If a count differs, list the cases behind it.
8. A released case (TRD9DEMO03): the strip reads "desk EQ_FLOW" alone and there is no Assigned row.

**Last:** Prepare using both again, so the main case is unapproved and the console reads Ready.

## Scott's browser checklist

1. Main case: line two of the trade strip stays on one line with the owner's name, and the strip still ends about level with the "Needs you" pane.
2. "What happened" with the extra row still reads cleanly.
