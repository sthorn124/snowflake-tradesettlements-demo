# Closeout — 2026-12-31 — prompts/048: when the agent does not answer

**All five parts are built and all eight checks passed.** A case the agent gave no answer on is tried once more after two minutes. If there is still no answer, it goes to a person, and the case says why. No score of 0 is stored that the agent did not give. **A real failed agent call has not been seen going through this:** one cannot be forced here, so the tests stood in for it with short waits.

NY is left on run 137 (both platforms), Ready, with the main case unapproved and the test cases gone.

## Scope
- Ran in Claude Code as `scott.thorn@appian.com` (member of `SO Supervisors`), so readbacks are full-scope. Screens were read through sail as `alex.analyst`.
- `credits.py` was not run; it reads Kiro's records.
- Two of the three allowed Prepares, both on both platforms. One render each of `SO_casePlanCard` and `SO_analystWatchlist`. No approval, no delete, no throwaway object. The runtime server was not called.

## How it works now
1. Intake starts a case's triage and, beside it, the new `SO_triageWatch`.
2. The watch waits 120 seconds. If the case is still New, it starts triage again and waits another 120.
3. If the case is still New after that, the fixed rules decide. A breached window or a counterparty default goes to the supervisor. Any other case goes to its desk's analyst, or to nobody on a desk without one.
4. Triage writes only to a case that is still New, and only when the agent gave both text and a score. So of two tries only the first to finish writes.

**The longest of the last ten triage runs was 58.6 seconds, so the wait is 120.** One run after the change took 70.2. If triage gets slower than about 100 seconds, raise the wait.

## What changed
| Object | Version | Change |
|---|---|---|
| `SO_triageWatch` (process model) | new, 1.0 | The second try and the hand-off |
| `SO_noAnswerHandoff` (rule) | new, 1 | What the hand-off writes |
| `SO_PM_TRIAGE_WATCH` (constant) | new, 1 | Points at the new model |
| `SO_triageCase` | 90.0 → 94.0 | New gateway "Did the agent answer?"; node 14 now asks that the case is still New |
| `SO_intakeRun` | 5.0 → 7.0 | Node 19 starts the watch |
| `SO_demoRunState` | 8 → 9 | State NO_ANSWER |
| `SO_casePlanCard` | 11 → 12 | "No answer from the agent" / "It was asked twice. A person decides this case." |
| `SO_analystWatchlist` | 37 → 38 | "No answer" / "a person decides" |
| `SO_watchlistPreviewRail` | 27 → 28 | "No answer from the agent" |

The console's two new lines:
- "Not ready. The main case has no plan to approve. Prepare the demo again."
- "Not ready. The agent gave no answer on a case. Prepare the demo again."

## Checks (`.work/p48/checks/results.txt`)
| # | Check | Result |
|---|---|---|
| 1 | A normal run | Pass. Five cases as before, one set of events each, Ready. Nearly five minutes after the load nothing had been written twice and all five watches had ended |
| 2 | The second try answers | Pass at 90 seconds: started at 91 s, released at 92, the watch wrote nothing. At 5 seconds the case was handed off first, as the prompt foresaw |
| 3 | No answer, a held case | Pass. Awaiting review, Alex, no score, the reason, one Assigned entry. The agent's late answer (90) was dropped |
| 4 | What the rule says | Pass. Main case to Alex, escalated case to Sam. The control failed as it should |
| 5 | Did the agent answer? | Pass, with a control |
| 6 | The console's two lines | Pass, nine rows with a control |
| 7 | The screens, as Alex | Pass: the card, the pane with Record Disposition, the owner, the watchlist row, the preview panel |
| 8 | The main case, as Alex | Pass. Only times, the score and the agent's own sentence differ from the last session |

The three agent nodes of `SO_triageCase` are equal to the read before the change.

## Not verified
- A real failed or empty agent call.
- An escalated hand-off written by the process. The rule's answer for one was read.
- The console page showing the new lines. The rule behind it was read.
- Loads on Snowflake only or Databricks only.

## Deviations
- The three agent nodes were read once for the first two writes to the model, which belong together, and after each later write.
- The 90-second test used a new case on TRD9DEMO07, because a second open case on TRD9DEMO04 is refused.
- The new Start Process nodes are version 6 of that node; the Dev MCP can no longer create version 5.

## Ruling needed
**A New case that a person assigns by hand would say the agent "was asked twice",** which is not true of it. Assign moves a New case to Awaiting review with no score, and the new words show on any such case. I built the prompt's condition as written. I would show the words only when the case stores the hand-off's own reason, or is escalated with no score. It is in `TODO.md`.

## Browser checklist for Scott
None.

## Records
- `BUILD_PLAN.md`: `prompts/048` ticked. `BUILD_LOG.md`: session 44. `project.md`: Business rules, the console's states, the agent's card, Files. Outlines: `SO_triageWatch` (new), `SO_triageCase`, `SO_intakeRun`.
- The descriptions of `SO_intakeRun` and the three interfaces on NY do not mention this change.
- Promotion candidates: 3 found, listed; 1 re-staged; the rest carried, not exercised; none promoted.

TODO changes:
- **Closed:** "An agent call that fails leaves a demo case unfinished"; "An agent run returned nothing, and the straight-through story was held".
- **Added:** "A New case assigned by hand would say the agent was asked twice".

## Next, by likelihood of breaking
1. Agent runs near or over 120 seconds: the second try would start while the first is still working. Only one writes, but the case takes longer.
2. The hand-off lands about four and a half minutes after the load, just inside the console's five-minute limit. A slower load could read "did not finish" for a moment first.
