# Closeout — 2026-12-18 — prompts/027: what the agent checked, the seller's pane as the exchange, the Approve Plan dialog as two cards, and Stock Loan Desk's 45-second wait

**The note's dates read "19 Dec 2026" in all three modes.** On each Prepare's main case the stored stock-loan note read "Needed by: 19 Dec 2026." and held no "2026-12": SO-410 (Snowflake, run 83), SO-415 (Databricks, run 84), SO-420 (both, run 85) and SO-425 (both, run 86).

**After the approval, Stock Loan Desk's reply landed at 47.3 s and the close at 50.9 s.** `alex.analyst` approved the plan on SO-420 through sail (process 536925100). The process started at 06:11:48.25 UTC, the timer ran 45.03 s, the reply was written at 06:12:35.59 and the close ended at 06:12:39.13. A fresh read at 30 s said "Waiting for Stock Loan Desk to confirm the borrow."; one at 67 s said "Stock Loan Desk confirmed the borrow, so the case closed itself as Settled - Borrow Executed."

## Scope and identity
- **Dev MCP:** everything ran as `scott.thorn@appian.com`, a member of `SO Users` and `SO Supervisors` and not of `SO Analysts`, so its reads are full scope. The runtime server was not used.
- **sail:**
  - `~/.sail-alex.analyst` (`alex.analyst`, `SO Analysts`, desk EQ_FLOW): read SO-420, opened and closed its links, opened and cancelled the Approve Plan dialog, then approved (one write, initiator `alex.analyst`), and read escalated SO-421.
  - `~/.sail-sam.supervisor` (`sam.supervisor`): read SO-420 after the close.
  - Both were live. The default `~/.sail` holds an expired `fraud.specialist` session; it was reported and not touched.
- **Claude Code:** the session ran there. `credits.py` was not run, so this file has no credits line. The context was summarized once mid-session.
- **Start:** `git pull origin main` brought `HEAD` to `e28436b`. Preflight: plan real, design surface present, plugin 26.9.35 (build `20261207-185142`), the installed appian-supplemental equal to the repo copy. The script's sail check failed as before (TODO item on the site cell); liveness was checked by hand.

## What changed, by object
| Object | Version | Change |
|---|---|---|
| `SO_approvePlanCase` | 9.0 → 10.0 | Node 10 waits 45 s (Delay until `now() + intervalds(0, 0, 45)`). Nothing else changed. |
| `SO_caseNextStep` | → 3 | `facts.asOf`; a new CLOSING state ("Nothing needed from you", "Stock Loan Desk confirmed the borrow. Closing the case."). CONFIRMED_OPEN only once the reply is 2 min old. The close is told by `resolvedOn`. |
| `SO_recordDispositionCaseForm` | → 4 | Opens empty on an Escalated case. |
| `SO_caseContext` | → 10 | The SELLER REPLY line's two dates read "d mmm yyyy". Nothing else changed. |
| `SO_caseDetail` | 29 → 30 | A page clock passed as `asOf`. The evidence heading reads "What the agent checked · N sources · <run time>", and each pane's label is its question. The seller's pane is the exchange. The chat is SHORT_PLUS, adds the fail reason to its context, and in both mode gets a new first question. The score bar has 10 cells. |
| `SO_approvePlanCaseForm` | 1 → 2 | "Approve the plan" as two cards side by side, and the button "Approve and send both". |
| `zz_p27ctxOld` | created, deleted | A frozen copy of `SO_caseContext` 9 for check 1. After the delete, a read answered 404. |

Not changed: `SO_triageCase` (and its nodes 16, 17, 18), the agents, the standing cases, the Approve Plan action (its dialog is MEDIUM_PLUS), `SO_planForCase`.

## How it works
- **The close and the page.** Stock Loan Desk's reply now lands about 47 s after the approval and the close about 51 s after it, between the page's re-reads at 30 s and 60 s. If a re-read does land inside the close, the strip says "Closing the case." rather than "Record the disposition.". The page passes its own clock (`local!clock`, refreshed on the case row's test) to `SO_caseNextStep`, so the strip can change state on an open page without a reload.
- **The evidence.** "What the agent checked" counts the panes shown: the seller's pane, the past cases pane, and one platform pane (two in both mode). The labels read "How did cases like this end before?", "How has this counterparty failed before?" and "Why did the model flag this trade?".
- **The seller's pane.** It shows our automatic request ("We asked · <time> · sent automatically when the case opened", its subject, "Read our request"), then the reply ("<sender> replied · <time>", the finding, "Read the reply"), then "The Appian agent read the reply and built the plan from it.".
- **The dialog.** Each card is one line of the plan and the one message it sends. Every word comes from `SO_planForCase`, and the note's lines are split at the first ": " into label and value rows.

## Verified
- **Check 0, the truth table.** Twelve rows pass: the nine from `prompts/026` and three new ones (reply 30 s old; `resolvedOn` 3 s after the reply with no disposition event; reply 2 min 30 s old). The control with one expectation wrong failed.
- **Check 0, the form.** It opens empty on SO-406 (Escalated) and filled on SO-405.
- **Check 0, the timing.** As above. The model reads back as version 10.0.
- **Check 1, the Prepares.** Three Prepares (runs 83 Snowflake, 84 Databricks, 85 both) each held the main case (0.40, 0.55, 0.50), escalated the second story (0.30, 0.20, 0.30) and released three (0.90 to 0.93). Each main case's note reads "19 Dec 2026". The 17 standing cases' context equals the frozen version 9 copy in all three modes, 51 of 51. On the main case only the SELLER REPLY dates differ.
- **Check 2, the evidence block.** Main case: 3, 3 and 4 sources (Snowflake, Databricks, both). Escalated case: 2, 2 and 3. The labels are as above. In Snowflake mode no string on either render names "Databricks" or "Genie", and in Databricks mode none names "Snowflake" or "Cortex".
- **Check 3, the seller's pane.** Both boxes show, and the request's subject equals the stored message. As `alex.analyst` both links opened their message in place and closed again.
- **Check 4, the dialog.** On SO-405 every word of both messages equals the old form's render. With no plan (SO-406) the button is disabled.
- **Check 5, against the before-renders.** On SO-405 only the evidence heading and labels, the seller's pane, the chat (context, height, welcome) and the bar changed, plus clock text. On standing 36 only the chat (context, height, welcome in both mode) and the bar changed, plus clock text.
- **Check 6, the welcome.** In both mode the list starts "Does Diamond Trust's record back up this prediction?" ("Horizon Securities' record" on the escalated case). Snowflake and Databricks mode are unchanged.
- **Check 7, server time on SO-405.** Before: 5,027, 3,515 and 4,058 ms. After: 3,836, 4,191 and 3,278 ms. Standing 36: 2,312 → 2,413 ms.
- **Persona checks.** As `alex.analyst` the main case reads "What the agent checked · 4 sources", with "We asked" above "Diamond Trust Settlements replied". From the strip the dialog opens on "Approve the plan" with two cards and "Approve and send both". On the escalated case the strip reads "Nothing needed from you" / "With the supervisor.". `sam.supervisor` reads the same main case.
- **End state.** NY is prepared on both (run 86): "Ready to present on Snowflake and Databricks. Loaded today at 1:14 AM by Scott Thorn." Main case SO-425 is open (Pending Analyst), SO-426 is escalated, and SO-427 to SO-429 were released.

## Not verified
- That an open page turns "Closed" by itself and never shows "Record the disposition." (sail fetches and does not wait).
- Geometry: the dialog's cards side by side in a MEDIUM_PLUS dialog; the chat's height against the source cards; the bar at Scott's width.
- The new both-mode question lighting both source cards. It needs Scott's paste into `SO_AskAgentBoth`; the chat was not asked anything.
- CLOSING and CONFIRMED_OPEN on a live case (truth table only).

## Scott's browser checklist (as `alex.analyst`, NY prepared on both, main case SO-425 / TRD9…01)
0. Approve from the strip and leave the page alone. About 65 s later it turns "Closed" by itself, the strip included, and never shows "Record the disposition." on the way. This replaces check 2 of `prompts/026`; its checks 1 and 3 still stand.
1. Before approving, open the dialog. The two cards sit side by side and nothing in either is cut off. If they are cramped, widening the Approve Plan action's dialog from MEDIUM_PLUS to WIDE is one setting, and it needs your ruling.
2. The chat is about as tall as the two source cards beside it.
3. The score bar shows whole: 11 glyphs, the gate mark after the eighth cell, no "…".
4. After pasting section 3 of `agent/ask-agents.md` into `SO_AskAgentBoth`, the first question "Does Diamond Trust's record back up this prediction?" lights both source cards, and the answer shows in the chat.

## Deviations
- Check 3's links were opened as `alex.analyst` through sail, not as the design account, because `testInterface` cannot click.
- The dialog's "Standard reply" and "Internal" tags use the screen's SYS chip colours (`#ECEFF3` on `#4A5462`). The prompt says "slate"; the mockup uses `#EEF1F5`.
- The "about 35 s" read was taken at 30 s.

## Findings
- Once the context's dates changed, the agent wrote the note's onward sentence as "We deliver 340,000 shares onward on 19 Dec 2026." in place of "Our onward delivery: … on 2026-12-19.".
- `fixed()` is unavailable on this site; `text(x, "0.00")` works.
- The chat's third suggested question writes "Horizon Securities's". The fault predates this session; the prompt kept the other questions as they were, so it is in TODO.

## Rulings needed
- Only if browser check 1 shows the cards cramped: widen the Approve Plan dialog from MEDIUM_PLUS to WIDE.

## Promotion candidates
Promotion candidates: 0 new; 1 staged carried (a Sub-Process node over the Dev MCP as `internal.38`; its trigger did not fire); none promoted. Checkpoint current through the 2026-12-18 session 20 entry.

## TODO changes
Added "Browser checks of `prompts/027`" and "The chat's third suggested question writes "Horizon Securities's"". Updated "Browser checks of `prompts/026`" and "Scott's click-through, 2026-12-17" with what `prompts/027` did.

## BUILD_PLAN.md changes
`prompts/027` marked ✅ 2026-12-18. `prompts/028` (the Supervisor page) is next and has not been started.

## Files
- `.work/p27/`: the five objects as deployed.
- `.work/gen/p27_screen_patch.py` and `p27_rules_patch.py`: the generators.
- `p27_nextStepTable.sailt`: the truth table.
- `p27_evidenceCheck.py`: the render checker.
- `p27_runread.sailt`: the run reader.
- `.work/pm_SO_approvePlanCase.md`: the model outline, now at version 10.0.
- `.kiro/steering/project.md`: records the pane, the dialog, the chat, the bar, the CLOSING state and the 45-second wait.
