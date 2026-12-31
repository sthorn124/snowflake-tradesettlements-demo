# Closeout — 2026-12-31 — prompts/047: a case that needs a person gets an owner

BUILD_LOG session 43. NY is prepared on both, run 135, loaded 12:34 PM ET, main case SO-670 unapproved, escalated SO-671. Ready lasts until about 1:39 PM ET.

**In one paragraph.** Triage now gives the main case to Alex Analyst and an escalated case to Sam Supervisor. It logs an Assigned event, and the case screen names the owner. All four parts are built and all eight checks passed. On the first Prepare two of the five agent calls failed, before any step this session changed; the second Prepare was clean.

## What changed

| Part | Before | Now |
|---|---|---|
| 1 | No rule for who owns a case | `SO_assigneeForCase`: a held EQ_FLOW case goes to Alex, an escalated case on any desk to Sam, everything else to nobody. It never replaces an owner |
| 2 | Triage left every case unassigned | A new step, "Who gets this case?", decides once; the held and escalated lanes write the owner and an "Assigned to …" event with no user on it |
| 3 | The strip read "desk EQ_FLOW" | "desk EQ_FLOW · with Alex Analyst", and a row "Assigned to Alex Analyst." in "What happened" |
| 4 | Standing escalations 39, 40 and 43 had no owner | Sam's. 36, 38, 47 and 49 were already Alex's and were not written |

A person's own Escalate action does not change the owner; the rule runs at triage only.

## Checks

| # | As | Check | Result |
|---|---|---|---|
| 1 | design account | The rule on five cases, before any Prepare. A second table with one expectation wrong on purpose: only that row failed | Pass |
| 2 | design account | Run 135: main case held at 0.50, Alex, one Assigned event; escalation at 0.25, Sam, one; three released at 0.92, 0.90, 0.90, nobody, none; Ready | Pass |
| 3 | `alex.analyst`, sail | Watchlist: "Approve the plan" with Alex Analyst under it | Pass |
| 4 | `alex.analyst`, sail | Main case: the strip, the row between the agent's and "Now", the audit entry, Approve Plan still offered | Pass |
| 5 | `alex.analyst`, sail | Approved as drafted; the case closed itself as Settled - Borrow Executed and is still Alex's | Pass |
| 6 | `sam.supervisor`, sail | Escalated case: "with Sam Supervisor", the row, Record Disposition in the pane | Pass |
| 7 | `sam.supervisor`, sail | Analyst Queues, below | Pass, over two reads |
| 8 | `sam.supervisor`, sail | Released case: "desk EQ_FLOW" alone, no Assigned row | Pass |

**Check 7.** You expected 6 unassigned, 4 Alex, 5 Sam with the main case closed.
- **Run 134, main case closed:** 7, 5 and 5. The two extra are SO-668 (New, nobody) and SO-669 (held, Alex), the failed agent calls.
- **Run 135, main case open:** 6, 5 and 5: the expected count plus the main case.

Checks 3 to 8 ran on run 134. The evidence is in `.work/p47/checks/` (`results.txt` and the sail outputs).

## The failed agent calls

- **SO-668:** the agent never started. Appian's error: "Failed to assemble tool list … HTTP/1.1 header parser received no bytes", so it lost its connection to its Snowflake or Databricks tools before running. The case stayed New.
- **SO-669:** held with a score of 0 and no reason, which looks like an empty answer. Its process was not read.
- **Effect:** the console did not reach Ready, and it refuses a new Prepare until five minutes after the load. The next Prepare worked.
- The triage process has no path for a failed agent call. That was so before this session.

## Objects

| Object | Version |
|---|---|
| `SO_assigneeForCase` | new, 1 (`_a-0000f0e2-dcf6-8000-9c71-011c48011c48_651791`) |
| `SO_EQ_FLOW_ANALYST`, `SO_SUPERVISOR_ON_DUTY` | new, 1 (`…_651779`, `…_651785`) |
| `SO_triageCase` | 83.0 → 90.0 (variable `assignTo`, node 19, nodes 13, 20, 23, 40, 43) |
| `SO_caseDetail` | 48 → 49 |
| `SO_caseStory` | 7 → 8 |

The three agent nodes (16, 17, 18) were compared with their state before the change after the writes and never differed. Deployed sources read back equal to `.work/p47/`. No query was added. Before the change the live objects equalled the repo, except for two versioned function names in node 43 (`round_26r11`, `todecimal_26r9`).

## The Dev MCP was updated

NY's plugin had moved to 26.9.40, so every call was refused at the start. The server in `~/appian-dev-mcp-server` is now 26.9.40; the old one is `~/appian-dev-mcp-server-rollback-20261207-185142`. Still on 26.9.35: `~/.claude/skills/appian`, and the copy `sail` runs from.

## Not verified

- **How the owner's name looks:** the browser checklist.
- **Triage of a held case on another desk, or of a case someone already owns:** no demo story is either. The rule was checked for both.
- **Snowflake-only and Databricks-only loads:** both Prepares were on both.

## Deviations

- **The agent nodes were read once for two writes** (creating the new step and wiring it in), so the step was not left unconnected. They were read after every other write.
- **While looking for SO-669's process by guessing ids, the session opened two finished processes of another application,** read only, and stopped.

## Scott's browser checklist

Open the main case (TRD9DEMO01) at your usual width:
1. The strip's second line, "desk EQ_FLOW · with Alex Analyst", stays on one line, and the strip still ends about level with the "Needs you" pane.
2. "What happened" with the extra row reads cleanly.

## Rulings needed

- **A failed agent call:** build a retry, with a clear reason when there is still no answer? Until then the remedy is to press Prepare again.

## Promotion candidates

2 found, listed; 1 re-staged; 10 carried, not exercised; none promoted.
- **Staged at gate 1:** from 26.9.40 the plugin places new process nodes itself.
- **Staged at gate 1:** an agent node whose tool connection fails leaves its process active, with the error on the node.
- **Re-staged:** sail lists an action once when the header and the page both have it.

## TODO changes

- **Closed:** "The main case shows Unassigned".
- **Added:** the failed agent call; the owner line for the 15-minute script (planning chat); the two browser looks; the two tooling copies still on 26.9.35.

## Other records

- **`.kiro/steering/project.md`,** in place: the ownership rule, the strip, the "What happened" row, "Sam Supervisor holds cases", where the next case-screen change starts, and the Files line for `.work/p47/`.
- **`BUILD_PLAN.md`:** `prompts/047` done. **`BUILD_LOG.md`:** session 43, with the promotion checkpoint. **`.work/pm_SO_triageCase.md`** and **`.work/standing-cases.md`** updated.
- **Session ran in Claude Code:** `credits.py` not run. No deletes, no throwaway object, runtime server not called.
