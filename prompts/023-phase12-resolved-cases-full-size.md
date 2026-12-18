# Phase 12, session 16: the three resolved standing cases get full-size trades, so "Penalties avoided" reads like money

The Supervisor page's tile "Penalties avoided (est.)" adds up the expected penalty of every resolved case. On a fresh Prepare that is the three resolved standing cases (41, 42 and 50) and the run's released case. Case 41 sits on a 2.4M JPY ETF and case 42 on an 11.1M JPY bond, so they give 6.17 and 5.11 USD eq. Case 50, a bond at 0.1 bp a day, gives 2,033. The tile reads about 2.7K over "of ~4.8M a year lost to fails". Scott, 2026-12-17: "that's not compelling".

This session moves the three onto equity trades the size of the open cases', as `prompts/019` did for the five open ones. The target is a tile of about 50K on a fresh Prepare. Scott does nothing before it. No agent change and no script.

## Part 1: the tile as it stands

`prompts/022` read "2.0K" as `sam.supervisor`, where the per-case figures of `prompts/020` check 7 give about 2.7K. Before any write, with a run loaded and its released case Resolved - Straight Through, read the tile and list each resolved case with its expected penalty in USD eq. Say whether the released case is in the sum.

- **It is in the sum:** the 2.0K was a read during a Prepare. Say so and go on.
- **It is not:** find the cause from the source and the data before changing anything. Fix it only if the cause is in `SO_supervisorCommand`'s own sum, as one change, and say what the change was. Otherwise stop and report.

## Part 2: pick

Read first: the Supervisor page, the watchlist and the three case screens as they stand, saved for the checks.

For each of cases 41, 42 and 50 the new trade must be all of these:

- an equity, on no case, in an instrument no other standing case and none of the demo's 15 trades shows;
- worth 10M to 40M USD eq. through `SO_fxToUsd`;
- the direction and prediction risk tier the case shows now, with a counterparty of the same risk tier;
- a counterparty with five or more failed settlements for the case's fail reason, so the expected penalty uses that counterparty's own average;
- a trade for which `SO_remediationForReason` returns the remediation the case stores;
- a confirmation lag that keeps true what the stored assessment says about timing, worked out as `prompts/018` did.

Pick on `EQ_FLOW`, the desk all three are on. Take another desk only where `EQ_FLOW` has no trade that qualifies, and say so.

Among the trades that qualify, choose the three so that their expected penalties add up to between 45K and 60K USD eq., with none under 8K. Where more than one set does, take the one whose fail probabilities are closest to the cases' now.

Before picking, report how many trades qualified for each case. If no set meets the target, pick the nearest and report the gap. The reader `prompts/019` used is `.work/gen/p19_candidates.sailt`.

## Part 3: write, as `prompts/019` did

1. **The case by id:** its trade, and its desk if that changed. Nothing else.
2. **Its assessment by id, and each of its events whose text quotes the trade** (events 121 and 122 on case 41, 123 and 124 on case 42). Keep the stored text and replace what came from the old trade, read from the record with the screen's rounding. Rewrite and report any sentence that no longer holds. Add no sentence about size.
3. **Confirm nothing else moved:** the status, score, remediation, disposition, assignee, cutoff and resolved time. `SO_remediationForCase` still returns the remediation each case stores.
4. **Update what names these trades or the tile's figure:** `.work/standing-cases.md`, the notes in `SO_standingCaseOffsets`, `project.md`, and the `TODO.md` item "Resolved standing cases 41 and 42 read a few dollars".

**Report and do not change:** case 50's stored remediation and disposition. If the remediation includes a borrow, say so in the close-out. Since `prompts/016` the process holds a plan with a borrow for a person, so a straight-through case with one is a state the process no longer produces. What to do about it is Scott's ruling.

## Rules

- Every write names its id, after a check that the id exists. Only these three cases, their three assessments and those four events.
- The baseline trades are read, never written.
- Do not change the penalty rates, `SO_casePriority`, any offset, the agents, the demo's 15 trades, or any screen (Part 1's one fix aside).
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. **Each of the three case screens:** the header shows the new instrument with "shares". Every figure in the assessment equals the header's. The Resolution card's "Penalties avoided (est.)" reads the case's expected penalty, and the line under it names the counterparty's average.
2. **In Databricks mode** the three cases read the same trade values as in Snowflake mode.
3. **The tile after a fresh Prepare on both,** read once the status line says Ready: it equals the sum of the four resolved cases' expected penalties. Report each and the total. Then say what it will read after the main case is closed, by adding the main case's expected penalty in USD eq. Do not close the main case.
4. **Against the renders saved in Part 2:** the watchlist is unchanged. On the Supervisor page only the tile changed, and any figure that shows one of these three cases. Value at risk is unchanged.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** each of the three cases still on `EQ_FLOW` opens to its new instrument, and its Resolution card reads the figure check 1 recorded.
- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. The tile reads check 3's total over "of ~4.8M a year lost to fails".

Scott's browser list:

1. The Supervisor page's six tiles are still the same height with the new figure.
2. One of the three cases, opened, reads like a desk's equity case from the header down to the assessment.

Close out as core §10 says. Say first what the tile reads on a fresh Prepare and what it will read after the main case is closed.
