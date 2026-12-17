# Closeout — 2026-12-17 — Phase 12 session 11: the watchlist reads as a securities desk (`prompts/018`)

**No standing case sits on an FX forward.** Five of the 17 were on FX forwards, not the three the planning chat expected: cases 39, 43, 44, 45 and 46. All five now sit on equity trades on `EQ_FLOW`, with their assessments rewritten from the new rows. By asset class the standing cases went from equity 2, bond 8, ETF 2, FX forward 5 to **equity 7, bond 8, ETF 2, FX forward 0**.

**The Instrument cell is two lines on all three grids:** "Buy" or "Sell" and the ticker, then the asset class and the name ("Equity · Siemens AG"). An FX forward reads "FX forward" alone. On the cleared-trades grid the quantity takes the name's place.

**The setup-status fault is fixed.** It was reproduced first, on a throwaway copy with the trades read forced empty. Then `SO_demoRunState` was read 16 times from the press of a Prepare using both to Ready, and no read failed. One of those reads caught the state that failed before.

**A ruling is owed** (`TODO.md`). The prompt's order for picking trades says nothing about size, and the five trades it picked are small (7.1K JPY to 388.5K EUR). Every standing case is now on one desk. So Supervisor Command reads "1 desk", where it read "5 desks", and Value at risk reads 238.1M USD eq., where it read 698.4M.

NY is left prepared on both: "Ready to present on Snowflake and Databricks. Loaded today at 12:29 AM by Scott Thorn." Run 61: the main case is SO-328 (Pending Analyst), with SO-329 Escalated and SO-330 Resolved - Straight Through.

## Scope and identity
- **Dev MCP:** every read, write, render, process run and Prepare ran as `scott.thorn@appian.com` (`SO Supervisors`, full scope; `SO Demo Admins`).
- **sail:** `alex.analyst` (`~/.sail-alex.analyst`) and `sam.supervisor` (`~/.sail-sam.supervisor`), reading only. Both were live (`sail pages settlement-ops`). The start-up report's 500 for them is the open preflight item.
- **Not used:**
  - The runtime server.
  - Any script. Snowflake and Databricks were read only through Appian record types, and no baseline row was written.
- **Not changed, as the prompt ruled:** `SO_casePriority`, `SO_caseDetail`, the Supervisor page, the agents, `SO_triageCase` and the demo's 15 trades.
- **Claude Code:** the session ran there, so `credits.py` was not run and no credit figure is given. The session's context was summarized once partway through.
- **Preflight drift, flagged only, none acted on:**
  - The Dev MCP bundle (`20261207-185142`, plugin 26.9.35) and sail are ahead of the pins in `reference/toolchain.md`.
  - The Appian skill manifest (`c9dd7748…`) differs from the plugin's commit (`09f2e130…`).
  - The Kiro-installed appian-supplemental is older than the repo copy, which equals `~/.claude`'s (2026-12-08). Which way to sync is Scott's call.

## What changed on NY, by object
- **`SO_instrumentCell`** (`_a-0000f0dd-89f9-8000-9c6d-011c48011c48_642913`), a new interface, version 1:
  - One rich text field. Line one is "Buy" or "Sell" (SMALL, the side colour) and the ticker in bold.
  - Line two is SMALL: `SO_assetClassDisplay`, then " · " and the detail.
  - The two lines are joined by a line break, with no `preventWrapping`: the docs say that setting truncates each paragraph to one line.
- **`SO_analystWatchlist`**, version 28 → **29**:
  - Its three grids call the cell, each with its own colours.
  - The cleared-trades rows carry `assetClass`.
  - The widths stay `AUTO`, and sorting stays on the ticker.
- **`SO Settlement Case`, five rows by id**, each written as `tradeID` and `desk` only:

| Case | Was | Now | Counterparty |
|---|---|---|---|
| 39 | TRD001089 CHFJPY 1M FWD, 38.2M CHF | TRD022161 NG LN, BUY 700 shares, 146.9K GBP | Liberty Trust (same) |
| 43 | TRD000136 EURHUF 1M FWD, CREDIT, 36.5M EUR | TRD002690 9983 JT, SELL 100 shares, 7.1K JPY | Delta Securities (same) |
| 44 | TRD026551 GBPUSD 1M FWD, FI_TRADING, 154.7M GBP | TRD004654 RWE GY, BUY 1,100 shares, 388.5K EUR | Beacon Finance (was Delta; same tier) |
| 45 | TRD005533 GBPSEK 1M FWD, FX_DESK, 101.3M GBP | TRD037781 SIE GY, SELL 100 shares, 8.8K EUR | Vanguard Prime (was Eagle Rock; same tier) |
| 46 | TRD040366 AUDJPY 1M FWD, ETF_MM, 80.8M AUD | TRD045847 MBG GY, SELL 400 shares, 128.6K EUR | Delta Securities (same) |

- **Assessment comments 43, 47, 48 and 49**, and **events 117 and 118** of case 39, rewritten by id from the new rows.
  - Each id was checked to exist before it was written.
  - Rewritten because they no longer held:
    - case 44: "barely half an hour of margin" (now "almost no margin");
    - case 44: "The notional is the largest on the book…" (removed);
    - case 45: "the notional is large for the desk" (now "that, not the timing, is what holds this back").
  - Why each trade was picked, and the full 17-case table: `.work/standing-cases.md`.
- **`SO_standingCaseOffsets`**, version 5 → **6**. Comments only: the lag note and the notes on cases 43 and 44. Every offset is unchanged.
- **`SO_intakePlan`**, version 4 → **5**:
  - When the desk list is empty, it is not searched, and such a row has no desk.
  - Why the list can be empty: in BOTH mode the predictions are in Databricks and the trades in Snowflake, and a Prepare clears and loads the two platforms one after the other. For a few seconds the run's predictions are found and its trades are not.
- **Six throwaway objects**, created and deleted this session, each read back 404:
  - `zz_p18standing` and `zz_p18candidates`;
  - `zz_p18watchProbe` and `zz_p18caseProbe`;
  - `zz_p18intakeOld` and `zz_p18intakeNew`.

## Checks
1. **The cell, one row of each class:**
   - Equity: "Sell SIE GY / Equity · Siemens AG".
   - Bond: "Buy HSBC 2.962 01/29 / Bond · HSBC Holdings PLC 2.962% 2029".
   - ETF: "Buy XDWD GY / ETF · Xtrackers MSCI World UCITS ETF".
   - The cleared-trades grid is hidden on the live page, so a probe copy rendered it: "Buy KFW 3.062 08/31 / Bond · 5,000,000 face", "Sell AUDJPY 1M FWD / FX forward", "Buy SPY US / ETF · 12,500 shares".
2. **The watchlist against the render saved before any change**, design account, leaf by leaf. Only these changed:
   - the Instrument cells;
   - the five moved rows (trade id, counterparty, value; case 43's 87% → 85%; case 39's lag 3.0h → 3.2h);
   - the clock;
   - the two money totals that add the moved rows: Value at risk 698.4M → 238.1M, and inside 4h 393.7M → 69.0M.
3. **Each moved case's screen.** A probe copy of the case screen showed the full assessment; the case screen itself was not changed.
   - The header shows the new instrument with "shares", desk EQ_FLOW and asset class Equity.
   - Every figure in the assessment equals the header's.
   - The Timing card agrees with the assessment on whether the remediation fits:
     - 39: past cutoff, no remediation;
     - 43: fits, 2.6h against 8.6h;
     - 44: does not fit, 3.5h against 2.6h;
     - 45: fits, 0.5h against 2.1h;
     - 46: unscored, no assessment.
4. **Databricks mode:** the five cases read the same trade, instrument, counterparty and prediction values as in Snowflake mode, character for character (24 keys each).
5. **Prepare using both** (run 61):
   - 16 reads of `SO_demoRunState` from the press to Ready, none failed.
   - The second read found the Snowflake packet trades gone and the Databricks predictions still there, which is the state that failed before. It answered RUNNING.
   - Press 05:29:40 UTC; Ready about 05:31:47.
   - Cases 328, 329 and 330 each landed in their lane.
   - The reads were 2 to 5 s apart for the first 30 s, then 20 to 30 s apart while triage ran.
6. **Before and after:**
   - Standing cases by asset class: above.
   - Supervisor Command: "5 desks" → "1 desk".
   - The main case for the design account: 3rd on the 05:10 UTC load, before and after the moves; 4th on the 05:29:57 load. That is the minute-of-load rule `project.md` records.

**Part 3, reproduced before the fix:**
- The throwaway copy of version 4, with the trades read forced empty, failed with run 59's error word for word: "wherecontains … Invalid types, can only act on data of the same type (Text, 8539c3b7-…)". That type id is `SO Trade`'s.
- The fixed copy, forced the same way, returned the run's three stories with no error.
- On the loaded run, the old and fixed copies returned identical output in all three modes.

## Persona checks through sail (run 61, prepared on both)
- **`alex.analyst`:**
  - "NEEDS YOUR ACTION (12)" and "ESCALATED — WITH SUPERVISOR (4)". Before this session the account saw 9 of the 12.
  - All 16 Instrument cells read "Buy" or "Sell", the ticker, the asset class and the name. No FX forward.
  - The main case is **4th**.
  - Each moved case opens to its new instrument, for example "TRD037781 — SIE GY · Case SO-45", "S Siemens AG · SELL 100 shares · 8.8K EUR".
- **`sam.supervisor`:**
  - The same 16 cells.
  - Supervisor Command loads with no error ("1 desk", Value at risk 238.1M USD eq.).
  - **Case 45 is held by Sam Supervisor**: "Sam Supervisor EQ_FLOW 1 open" in Analyst Queues, and "In remediation · Sam Supervisor" on its row.

## Departures from the prompt
- Five FX-forward cases, not three, and all five moved.
- The Supervisor page shows one desk, not one fewer. The FX cases were on four desks other than EQ_FLOW, and the prompt put every new trade on EQ_FLOW.
- Cases 44 and 45 changed counterparty: no trade with the old one met every condition. Each kept the counterparty tier.
- Check 3 used a probe copy of the case screen, because the live screen shows the assessment only on a click.

## Ruling needed
**The five moved standing cases sit on small trades, and every standing case is on one desk** (`TODO.md`):
- The trades: 7.1K JPY to 388.5K EUR, where the forwards carried 36.5M EUR to 154.7M GBP. A Critical 7.1K JPY sale of Fast Retailing now sits among the escalations.
- The options:
  - (a) leave it;
  - (b) re-pick the five on EQ_FLOW with a notional floor;
  - (c) the same, also allowing equities on other desks, which keeps the supervisor page's desk breakdown and gives `alex.analyst` fewer rows.

## Not verified
- Geometry: whether either line of the cell wraps or is cut off at Scott's width, and how the top six look. Browser-only.
- The console page itself in the first seconds of a Prepare: the rule it reads was read instead.

## Scott's browser checklist (`TODO.md`, "Browser checks of `prompts/018`")
1. The watchlist at your usual width:
   - Each Instrument cell is two lines, and nothing wraps or is cut off.
   - Press "View all 12" to see the longest second lines: "Bond · Republic of the Philippines 4.412% 2029" and "Bond · HSBC Holdings PLC 2.962% 2029".
2. The top six rows read as a securities desk. On the 2026-12-17 load they were SIE GY, ULVR LN, RWE GY, BAYN GY (the main case), ENGI FP and HSBC 2.962 01/29.
3. The admin console:
   - Press "Prepare the demo using both" and refresh within five seconds. It should read "Preparing the demo." with no error.
   - Then wait for "Ready to present on Snowflake and Databricks."

## Promotion candidates
Promotion candidates: 1 found; listed, not promoted.
- **What it says:** `a!forEach` over an empty list returns an empty list of the items' own type, whatever its expression returns, and `wherecontains` then refuses it.
- **Evidence:** measured with controls (a record type's list, `List of Variant`, `List of Number (Integer)`), and it is the cause of the fault fixed here.
- **What it corrects:** appian-supplemental `sail/wherecontains-empty-throws`, which says such a list is Any Type.
- **Why not promoted:** it meets the five gates, but the skill's source is the Kiro workspace, which this session does not edit.
- **Trigger:** the next session that edits the supplemental there.

The checkpoint is current through this session's entry.

## TODO changes
- Closed: "`SO_demoRunState` can fail for a few seconds during a Prepare using both".
- Rewritten: "Run `prompts/018`, then its browser checks" is now "Browser checks of `prompts/018`".
- Added: "The five moved standing cases sit on small equity trades, and every standing case is on one desk", ruling owed.
- Amended:
  - "The watchlist's Instrument cell …" and "Two of the four standing cases … are FX forwards": built, and they close when this close-out is accepted.
  - "Record header TITLE …": it reads "TRD022161 — NG LN  ·  Case SO-39" through sail.

## `BUILD_PLAN.md` changes
- The `prompts/018` item is marked ✅ 2026-12-17. Two sub-items are added: Scott's browser checks, and the ruling on the five trades.
- A new persona block, "Added 2026-12-17": what each account sees now. `alex.analyst` sees every row, and the Supervisor page shows one desk.
- Two older persona lines now note what changed on 2026-12-17.

## `project.md` changes
- New entry: the Instrument cell rule (Working style).
- New entry: `SO_intakePlan`'s two-platform read and its guard (Repeatability).
- The order of Needs your action now gives every account the same queue, with the measured positions.
- The "Sam Supervisor holds a case" line now names SIE GY on EQ_FLOW.
- This session's files are added to the file list.

## Credits and elapsed time
The session ran in Claude Code, so `credits.py` was not run and no credit or elapsed figure is recorded.
