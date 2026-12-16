# Closeout — 2026-12-16 — Phase 12 session 9: the short-delivery story, triage half (`prompts/016`)

**All three Prepares ended Ready.** Snowflake took 86 s, Databricks 99 s and both 107 s, from the press to the last triage event. The last two are over the prompt's 68 to 96 s.

**The agent read 100,000 short in every mode.** `shortQuantity` is 100000 on SO-304 (Snowflake), SO-307 (Databricks) and SO-310 (both). Each `sellerFinding` begins "240,000 of 340,000 shares will be delivered.", and each main case is held for the borrow.

NY is left prepared on both (run 55): "Ready to present on Snowflake and Databricks. Loaded today at 1:10 PM by Scott Thorn."

## Scope and identity
- **Dev MCP:** every read, write, render and Prepare ran as `scott.thorn@appian.com` (`SO Supervisors`, full scope; `SO Demo Admins`).
- **sail:** persona checks ran as `alex.analyst` (`~/.sail-alex.analyst`; pages Watchlist and Cases) and `sam.supervisor` (`~/.sail-sam.supervisor`; pages Watchlist, Cases and Supervisor). Both were live, read only, and nothing was submitted.
- **Not used:** the runtime server. Snowflake and Databricks were reached only through Appian.
- **Before the session, Scott ran** the three scripts (`snowflake/simulate-reset-procedures.sql`, `snowflake/verification-summary.sql`, `databricks/bayer-isin.sql`) and changed the three triage agents from `agent/triage-seller-reply.md`.
- **Mid-session, Scott mapped** the three new outputs on nodes 16, 17 and 18 in Designer (`SO_triageCase` 76.0).
- **Claude Code:** the session ran there, so `credits.py` was not run and no credit figure is given.
- **Preflight drift, flagged only:** the Dev MCP bundle (`20261207-185142`, plugin 26.9.35, App Market up to date) and sail are ahead of the pins in `reference/toolchain.md`.

## What changed on NY, by object
| Object | UUID | Version | Change |
|---|---|---|---|
| `SO_demoFeedRows` | `_a-0000f0d8-4312-8000-9c6b-011c48011c48_641379` | 1 → 2 | Row 01 Bayer (INS0057, BUY 340,000, 18,700,000 EUR); row 13 the onward sale (SELL 340,000 to CP0041, 18,768,000 EUR); `tradeDay` and `settleDay` per row |
| `SO_demoFeedDatabricksRecords` | `…_641391` | 1 → 2 | Row 13 trades on the run date, settles the day after, matched 51 minutes before the load and never before the start of the run date |
| `SO Case Message` (new record type) | `b6398ba8-04e3-46c6-8cd1-45f5733920f0` | 5 | Built as `SO Case Comment`: readable only through its case; `body` 4000, proven by a real write; `caseMessages` relationship on the case, CASCADING |
| `SO_deliveryRequestText` (new) | `_a-0000f0dd-89f9-8000-9c6d-011c48011c48_642426` | 1 | The delivery confirmation request for a short seller |
| `SO_intakePlan` | `_a-0000f060-57b9-8000-9c4d-011c48011c48_565618` | 3 → 4 | Story 01 carries the seller's reply |
| `SO_intakeRun` | `0000f060-f4bd-8000-2419-7f0000014e7a` | 4.0 → 5.0 | Nodes 14 to 18 write the request and the reply after the case is written, before triage starts |
| `SO_firstOnwardDelivery` (new) | `…_642436` | 2 | First onward settlement date and quantity |
| `SO_caseContext` | `_a-0000f04a-c437-8000-9c47-011c48011c48_561804` | 7 → 8 | Last line SELLER REPLY, only for a case with a reply |
| `SO Settlement Case` | `09405a10-06c7-4368-9d5e-41a148dffd15` | 35 | `sellerFinding` (Text 4000), `shortQuantity` (Integer), `stockLoanNote` (**EXTRA_LONG_TEXT**) |
| `SO_sellerReplyReading` (new) | `…_642478` | 1 | Checks the agent's three values before they are stored |
| `SO_triageLane` | `…_614285` | 1 → 2 | A case whose straight-through code is "Settled - Borrow Executed" never goes STRAIGHT_THROUGH |
| `SO_decisionReason` | `…_642085` | 1 → 2 | "The plan includes a borrow, which a person approves." |
| `SO_triageCase` | `0000f04e-ff8f-8000-2381-7f0000014e7a` | 74.0 → 80.0 | 75.0 three variables; 76.0 Scott's mapping; 77.0 to 79.0 lane writes 20, 30, 40 store the three fields; 80.0 node 43 gives the borrow as the reason for the hold |

Nodes 16, 17 and 18 were never written. They were read back after each of the five writes to the model, and each held `_agentInput_caseContext` and eleven outputs.

## How it works now
1. Prepare loads Bayer as row 01 and the onward sale as row 13, on every platform the mode loads.
2. For each case it writes, intake asks `SO_deliveryRequestText` for a request. Only the main case gets one. Intake writes the request, then the seller's reply from the plan, both before triage starts.
3. `SO_caseContext` gives the agent the reply as its last line, with our trade's quantity and date and the first onward delivery (340,000 on the next day).
4. The agent returns `sellerFinding`, `shortQuantity` and `stockLoanNote`. The lane writes store them only after `SO_sellerReplyReading` passes them.
5. The remediation rule returns "Arrange cover borrow for onward deliveries / accept partial delivery" with code "Settled - Borrow Executed". `SO_triageLane` sends any case with that code to an analyst, whatever it scores.

## Verified
- **Check 1:** the 17 standing cases' context is unchanged, 51 of 51 equal to a frozen copy of version 7. A shifted control mismatched.
- **Checks 2 and 3:** three Prepares, all Ready. Rows 01 and 13 equal `packet-spec.md` on every platform loaded, including Databricks' risk factors and row 13's matched time, 51 minutes before each load.
- **Check 4:** on each main case, the request and then the reply, word for word. The request's quantity, value, date and ISIN equal the trade, as do the reply's ticker and 340k.
  - `SO_onwardDeliveries` returns 1, and the context ends with the SELLER REPLY line.
  - Status Pending Analyst; the borrow remediation; the borrow sentence.
  - `shortQuantity` 100000.
  - Each stock-loan note has four labelled lines with 100,000, DE000BAY0017, 2026-12-17, 87 fails and 8.1 days late.
  - All three fields are quoted per mode in `BUILD_LOG.md`.
- **Check 5:** every history finding's counts and average days late equal the mode's data: 228 / 87 / 8.1, 227 / 70 / 7.1, 49 / 13 / 9.9.
- **Check 6:** the escalated and straight-through cases have no messages, none of the three fields, and the same lanes as before.
- **Check 7:** the main case screen renders with no error as the design account. The agent card's words are listed in the log.
- **Persona checks through sail:**
  - As `alex.analyst`:
    - the Watchlist shows BAYN GY;
    - the case shows Bayer AG, DE000BAY0017 and 340,000 shares;
    - the card reads "Held for review" and proposes "Arrange cover borrow for onward deliveries / accept partial delivery";
    - "Why this fix" reads "The seller is short and 1 onward delivery depends on this trade.", and "Why held" reads "The plan includes a borrow, which a person approves.";
    - the four header actions are there, and no message is shown.
  - As `sam.supervisor`:
    - the escalated case reads "Why escalated" with "Confirmation takes 26.0h and 2.4h were left to cutoff.";
    - the straight-through case reads "Why released";
    - the Supervisor page loads.

## What reads wrong on the main case screen (reported, not fixed)
- The screen does not yet show the seller's reply, the shortfall or the stock-loan note, while "Why held" speaks of a borrow. That is build session 2.
- The "Predicted reason" tooltip says "Live from Databricks", but the reason comes from the case record. This predates the session.
- The escalated cases' assessments still say "this goes to an analyst". This is an open TODO item, seen again today.

## Not verified
- **Browser checks** (`TODO.md`, "Browser checks of `prompts/016`"):
  1. Designer shows `SO_triageCase` with 11 outputs on each agent step.
  2. Agent Studio Monitor shows the input ending with the SELLER REPLY line and the three outputs filled.
  3. The history finding's sentence "Those ran 8.1 days late on average." is not cut off on the card.
- **Message rows after a reset:** that a reset leaves them stored and unreadable is expected from the comment behaviour, not measured on a message row.
- **Prepare time:** the cause of the longer Databricks and both times is not isolated (one draw per mode).

## Deviations from the prompt
- `stockLoanNote` is EXTRA_LONG_TEXT, because Text 4000 was refused: the case table is at MariaDB's 65,535-byte row limit. A new text field on `SO Settlement Case` must be EXTRA_LONG_TEXT (`project.md`).
- `SO Case Message` has a `sentByUser` relationship, which the comment type does not have.
- The 4000-character probe left one message row (id 1, "zz width probe") on case 300, which a later reset deleted. The row is stored and unreadable.

## Throwaways
These three were created and deleted this session on Scott's yes in the prompt. Dependents were read first (the application only), and absence was confirmed afterwards:
- `zz_p16caseContextV7`;
- `zz_p16messageWidth`;
- `zz_p16runRead` (its source is kept at `.work/gen/p16_runread.sailt`).

## Rulings needed
- **Prepare time over 96 s in Databricks (99 s) and both (107 s) mode:** accept it, or look for the cause (`TODO.md`).

## Promotion candidates
Promotion candidates: 2 found; listed (staged at gate 1); none promoted.
- A record type's table at MariaDB's row limit refuses a new Text field; EXTRA_LONG_TEXT works.
- `min()` and `max()` over queried Date values fail; sort the query and take row 1 instead.

## TODO changes
- **Added:** "Browser checks of `prompts/016`"; "Prepare takes longer than 96 s in Databricks and both mode".
- **Closed:** "Run the short-delivery story's three scripts"; "Start the short-delivery build: agents, then `prompts/016`, then the Designer step".
- **Amended:**
  - "Design the story that answers Mike Beckley's main complaint": its trigger fired; the planning chat writes build session 2.
  - "An escalation assessment says "this goes to an analyst"": seen again; new trigger.
  - "Reset leaves each run's assessment comments in the table, hidden": messages too.

## BUILD_PLAN.md changes
The short-delivery story's demo data, triage agents and build session 1 are marked ✅ 2026-12-16. Build session 2 and the documents stay open.

## Repo
- **New:**
  - `.work/p16/`: the deployed sources of the rules created or changed;
  - `.work/gen/p16_lane_seller.py`: the lane and node 43 expressions;
  - `.work/gen/p16_runread.sailt`: the check reader.
- **Updated:**
  - `.work/gen/SO_demoFeedRows.sail` and `.work/gen/SO_demoFeedDatabricksRecords.sail` (version 2);
  - `.work/pm_SO_intakeRun.md` and `.work/pm_SO_triageCase.md`;
  - `.kiro/steering/project.md`: `SO Case Message`, the three fields and the row limit, the borrow rule, the SELLER REPLY line, the reset note and the files;
  - `packet-spec.md` and `hero-trade-spec.md`, marked deployed.
