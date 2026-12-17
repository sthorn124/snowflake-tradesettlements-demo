# Closeout — 2026-12-17 — Phase 12 session 12: the five moved standing cases get full-size trades on their own desks (`prompts/019`)

**Where each of the five landed:**

| Case | Desk | Trade | Value |
|---|---|---|---|
| 39 | EQ_FLOW | TRD030318 HOLN SW (Holcim AG), BUY 71,000 shares | 4.9M CHF (5.5M USD eq.) |
| 43 | CREDIT | TRD028734 LGEN LN (Legal & General Group PLC), SELL 22,400 shares | 7.6M GBP (9.7M USD eq.) |
| 44 | FX_DESK | TRD000774 SSE LN (SSE PLC), BUY 20,100 shares | 1.6M GBP (2.0M USD eq.) |
| 45 | FX_DESK | TRD030857 AAPL US (Apple Inc), SELL 7,800 shares | 1.3M USD |
| 46 | ETF_MM | TRD022363 BP LN (BP PLC), SELL 111,200 shares | 5.1M GBP (6.5M USD eq.) |

Four of the five are back on the desk they had before `prompts/018`. **Case 44 is on FX_DESK, not FI_TRADING:** FI_TRADING had no qualifying trade, and only three trades qualified on any desk.

**Supervisor Command now reads "4 desks", where it read "1 desk".** Value at risk is 262.4M USD eq., where it read 238.1M. It is not back near the 698.4M of the FX forwards: the new trades are worth 1.3M to 9.7M USD eq., against 36.5M to 154.7M for the forwards.

**`alex.analyst` sees 9 rows and 3 escalations again, and the main case is 2nd for him.** For an account that sees every desk, the main case is 4th on this load.

NY is left prepared on both: "Ready to present on Snowflake and Databricks. Loaded today at 12:59 AM by Scott Thorn." This is run 62. The main case is SO-331 (Pending Analyst); SO-332 is Escalated and SO-333 Resolved - Straight Through.

## Scope and identity
- **Dev MCP:** every read, write, render, process run and Prepare ran as `scott.thorn@appian.com`. That account is in `SO Supervisors` and `SO Users`, so reads are full scope.
- **sail:** `alex.analyst` (`~/.sail-alex.analyst`) and `sam.supervisor` (`~/.sail-sam.supervisor`), reading only.
  - Both were live (`sail pages settlement-ops`).
  - The start-up report's 500 for them is the open preflight item.
- **Not used:**
  - The runtime server.
  - Any script or agent change.
  - Any write to a baseline trade: Snowflake and Databricks were read only through Appian record types.
- **Not changed, as the prompt ruled:** `SO_casePriority`, any offset, any screen, the agents and the demo's 15 trades.
- **Claude Code:** the session ran there, so `credits.py` was not run and no credit figure is given. The session's context was summarized once partway through.
- **Preflight:**
  - The plan is real.
  - The design surface is present.
  - Plugin 26.9.35, build `20261207-185142`, up to date.
  - Groups read back as `project.md` records them.
  - Prepare had already run that day (run 61), so the standing cases were re-dated.
- **Drift, flagged only, none acted on (unchanged from sessions 10 and 11):**
  - The bundle and sail are ahead of the pins in `reference/toolchain.md`.
  - The Appian skill manifest (`c9dd7748…`) differs from the plugin's commit (`09f2e130…`).
  - The Kiro-installed appian-supplemental is older than the repo copy. Which way to sync is Scott's call.

## How the five were picked
Each new trade is all of the following:
- an equity, on no case, in an instrument that no other standing case and none of the demo's 15 trades shows;
- worth 1M to 50M USD eq. through `SO_fxToUsd`;
- the case's direction and prediction tier (all Critical), with a counterparty of the same tier (all high);
- a trade for which `SO_remediationForReason` returns the stored remediation;
- a lag that keeps the stored timing verdict.

The order of choice was:
1. the desk the case had before `prompts/018`;
2. then 5M USD eq. or more;
3. then the closest fail probability.

Qualifying trades by desk (qualifying / of those, 5M USD eq. or more):

| Case | EQ_FLOW | CREDIT | FI_TRADING | FX_DESK | ETF_MM |
|---|---|---|---|---|---|
| 39 | 12 / 1 | 12 / 3 | 15 / 2 | 12 / 1 | 13 / 0 |
| 43 | 6 / 1 | 9 / 2 | 14 / 0 | 9 / 1 | 14 / 2 |
| 44 | 0 | 2 / 0 | 0 | 1 / 0 | 0 |
| 45 | 1 / 0 | 1 / 1 | 1 / 0 | 1 / 0 | 3 / 0 |
| 46 | 11 / 2 | 12 / 3 | 18 / 0 | 11 / 1 | 15 / 2 |

Every case had a qualifying trade, so none was left as it was. The reader is `.work/gen/p19_candidates.sailt`. Why each trade was taken is in `.work/standing-cases.md`.

## What changed on NY, by object
- **`SO Settlement Case`**, cases 39, 43, 44, 45 and 46: `tradeID` and `desk` only, each written by id after a read showed the id exists.
- **`SO Case Comment`**, the four assessments, comments 43 (case 39), 47 (43), 48 (44) and 49 (45):
  - The stored text is kept.
  - What came from the old trade is replaced, read from the record at the screen's rounding: trade id, instrument, quantity, notional, probability, lag, counterparty, tier and fail rate.
  - Case 46 is New and has no assessment.
- **Event History**, events 117 and 118 on case 39:
  - 117: "Overnight scoring flagged TRD030318 at 76% fail probability on desk EQ_FLOW — case opened from the prediction feed."
  - 118: "Escalated by agent: funding gap — broker confirmation lag is 1.2h against 1.0h remaining to cutoff, so a treasury chase cannot complete before the window closes."
- **One sentence was rewritten because it no longer held.** Case 39's ", the worst rate on this book" now reads ", more than twice the 9.2% book average". Diamond Trust's 19.9% is not the worst on the book: Liberty Trust, on case 42, is at 21.6%. No sentence about size was added.
- **`SO_standingCaseOffsets`**, version 6 → **7**, comments only:
  - the lag line;
  - a note on this re-pick;
  - the notes on cases 39, 43 and 44.
  The code outside the comments is unchanged. Source: `.work/p19/SO_standingCaseOffsets.sail`.
- **Read back:**
  - Status, score, remediation, assignee, cutoff, disposition, every stamp and the comments' authors are unchanged on all five.
  - `SO_remediationForCase` returns the stored remediation for each case in SNOWFLAKE, DATABRICKS and BOTH mode.

## Checks
- **Check 1, the five case screens** (rendered as the design account through a throwaway copy of `SO_caseDetail` 25 with the assessment open; every render had no error):
  - Every header shows the new instrument with "shares".
  - Every figure in the assessment equals the header's.
  - The Timing card and the assessment agree on whether the fix fits:
    - 39: Past cutoff.
    - 43: Fits, 1.3h against 8.1h.
    - 44: Does not fit, 3.5h against 2.1h.
    - 45: Fits, 0.5h against 1.6h.
    - 46: unscored; Fits, 5.9h against 20.6h.
  - **Case 39's header reads its 1.2h lag as "1h 11m":** the screen floors the minutes of a floating-point fraction. This is older than this session and is now a `TODO.md` item.
- **Check 2, Databricks mode:** the five cases read 37 of 37 fields equal in Snowflake and Databricks mode. A control with the rows shifted matched only 10 to 14 of 37, so the comparison can fail.
- **Check 3, the watchlist against the render taken before any change:** 34 of 3,809 leaves changed, all of them one of:
  - the moved rows;
  - the two money totals: Value at risk 238.1M → 262.4M, and "cutoff within 4h" 69.0M → 71.9M USD eq.;
  - the clock.
  Nothing else changed.
- **Check 4, before and after:**

| | Before | After |
|---|---|---|
| Case 39 | EQ_FLOW, 146.9K GBP | EQ_FLOW, 4.9M CHF |
| Case 43 | EQ_FLOW, 7.1K JPY | CREDIT, 7.6M GBP |
| Case 44 | EQ_FLOW, 388.5K EUR | FX_DESK, 1.6M GBP |
| Case 45 | EQ_FLOW, 8.8K EUR | FX_DESK, 1.3M USD |
| Case 46 | EQ_FLOW, 128.6K EUR | ETF_MM, 5.1M GBP |
| Supervisor desk count | 1 desk | 4 desks |
| Value at risk | 238.1M USD eq. | 262.4M USD eq. |
| Main case, design account | 4th (run 61, load 05:29:57 UTC) | 4th (run 62, load 05:59:56 UTC), under SSE LN, AAPL US and ULVR LN |

- **Prepare using both** (run 62, pressed at 05:59:34 UTC):
  - Read Ready 114 s after the load.
  - The three demo cases are in their lanes.
  - Both platforms report "OK … trades=15 predictions=15 high_or_critical=3".

## Persona checks through sail (run 62, prepared on both)
- **As `alex.analyst`:**
  - The watchlist reads "9 need action · 3 escalated", Value at risk 242.9M USD eq.
  - The main case (TRD9DEMO01) is **2nd**, under ULVR LN.
  - Of the five moved cases he sees only SO-39, which is on EQ_FLOW. It opens to "HOLN SW · Case SO-39" and "BUY 71,000 shares · 4.9M CHF".
  - LGEN LN, SSE LN, AAPL US and BP LN do not appear on his page.
  - No moved row shows a value under 1M USD eq.
- **As `sam.supervisor`:**
  - Supervisor Command loads with no error: "4 desks", Value at risk 262.4M USD eq.
  - Exposure by desk: EQ_FLOW 12 open (242.9M), FX_DESK 2 (3.3M), CREDIT 1 (9.7M), ETF_MM 1 (6.5M).
  - **Case 45 is held by Sam Supervisor:** "Sam Supervisor FX_DESK 1 open".

## Departures from the prompt
- **Case 44 is on FX_DESK:** FI_TRADING had no qualifying trade. FX_DESK and CREDIT tied on desk and size (no trade there is worth 5M), so the trade closest in probability was taken.
- **Case 45's lag window (0.5h or less) is inferred.** `prompts/018` took 0.5 and recorded that 0.8 would not do. Every trade that qualified has a lag of 0.5.
- **Case 46's probability moved 92% → 83%, and all five changed counterparty (same tier).** The order puts desk and size before probability, and the prompt asks only for the same counterparty tier.
- **Two of the five are under 5M USD eq.:** case 44 (2.0M) and case 45 (1.3M). Their desks had no trade of 5M or more.
- **Grounding gap:** only the two skills' `SKILL.md` files were read. No family reference was read before the writes, which were record rows by id and one rule's comments, as `prompts/018` made them.
- **The first push was refused:** the prompt is the planning chat's banked copy, `prompts/019-phase12-standing-cases-size-and-desk.md`, pushed to `origin/main` (6aeac74, with its evaluation of the `prompts/018` close-out) while this session ran. The session's own copy of the paste was dropped when it rebased onto that commit; the conflicts in `BUILD_PLAN.md` and `TODO.md` were resolved keeping both sides' notes.

## Not verified
- **Geometry:** how the top rows and their sizes read at the presenter's width. This is a browser check (below).
- **The main case's rank for a load in minutes 00 to 29 of the hour** with these cases: one Prepare was run, at minute 59.

## Scott's browser checklist (`TODO.md`, "Browser checks of `prompts/018`", amended)
NY is prepared on both (run 62); the main case is SO-331.
1. **The watchlist at your usual width:** each Instrument cell is two lines, and nothing wraps or is cut off. Press "View all 12" (your own account) or "View all 9" (`alex.analyst`).
2. **The top six rows read as a securities desk, with sizes a desk would recognise.**
   - Your own account: SSE LN 1.6M GBP, AAPL US 1.3M USD, ULVR LN 8.3M GBP, BAYN GY 18.7M EUR, ENGI FP 11.8M EUR, HSBC 2.962 01/29 11.7M GBP.
   - `alex.analyst`: ULVR LN, BAYN GY, ENGI FP, HSBC, NESNCH, BPLN.
3. **The admin console:** press "Prepare the demo using both" and refresh within five seconds. It shows "Preparing the demo." and no error.

## Promotion candidates
Promotion candidates: 1 found; discarded.
- **Discarded:** minutes floored from a floating-point fraction (1.2 → 11). It is general floating-point behaviour and fails gate 3: it contradicts no Appian doc or pack file. The fix is a `TODO.md` item.

Promotion checkpoint: current through this session's entry.

## TODO changes
- **Closed:** "The five moved standing cases sit on small equity trades, and every standing case is on one desk" (ruled and built by `prompts/019`), and "Two of the four standing cases that top the watchlist are FX forwards", which the planning chat had left open for this re-pick.
- **Amended:** "Browser checks of `prompts/018`":
  - run 62 and SO-331;
  - item 1 gives the View-all count per account;
  - item 2 also asks for sizes a desk would recognise, and lists the new top six.
- **Added:** "The case screen shows a broker confirmation lag of 1.2 hours as "1h 11m"". Trigger: the next session that opens `SO_caseDetail`.

## `BUILD_PLAN.md` changes
- **Phase 12:** this prompt is ✅ 2026-12-17, and the ruling item under `prompts/018` is closed. The browser-check item now asks for sizes too.
- **Persona section:**
  - a `prompts/019` block (what each persona sees);
  - the two `prompts/018` lines it supersedes are struck;
  - the `prompts/005` and `prompts/006` lines are corrected for the 9-row view and case 45's instrument.

## `project.md` changes
- **Known data artifacts:** case 45 is AAPL US on FX_DESK.
- **Needs your action is ordered by priority:** the standing cases are on four desks; `alex.analyst` sees 9 and 3 with the main case 2nd; the main case is 4th for the presenter on a minute-59 load; the history of `prompts/018`.
- **Files in this repo:** `.work/p19/` and `.work/gen/p19_candidates.sailt`.
- **Also rewritten:** `.work/standing-cases.md`.

## Credits and elapsed time
The session ran in Claude Code, so `credits.py` was not run and `CREDITS.md` is unchanged (it is built from Kiro's records).
