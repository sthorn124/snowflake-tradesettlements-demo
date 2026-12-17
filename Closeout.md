# Closeout — 2026-12-17 — prompts/020: what a fail costs, and the fix confirmed

## The three sizes of the money

- **The main case's expected penalty: about 15.2K EUR** (15,174.94 EUR). That is 18.7M EUR × 1.0 bp a day × the 8.1 days Diamond Trust's fails for insufficient securities have run late.
- **Diamond Trust's total: about 23.1K USD eq.** (23,125.61). That is what its 87 past fails for this reason accrued, read at full scope. An analyst reads no total (Deviations).
- **The book's yearly figure: about 549K USD eq. a year** (549,261.34). That is 1,397,026 USD eq. over 6,416 failed settlements between 2023-01-03 and 2025-07-20, 2.54 years.

The amounts are small because CSDR-style accrual is about 1 bp a day on equities, and less on ETFs and bonds. The large figure on the main case is the client delivery it protects: 18.8M EUR to Vertex Holdings.

## Scope and identity

- **Dev MCP** as `scott.thorn@appian.com` (`SO Supervisors`, full scope) for every read, write, render, process run and Prepare. The runtime server was not used.
- **sail:**
  - `alex.analyst` (`~/.sail-alex.analyst`, EQ_FLOW) made two Approve Plan submits and one Record Disposition, and read the case screen.
  - `sam.supervisor` (`~/.sail-sam.supervisor`) read the Supervisor page.
  - Both sessions were live. Every other persona directory reported expired.
- **Not used:** Snowflake and Databricks were reached only through Appian record types. No script for Scott, no Designer or Agent Studio step.
- **The session ran in Claude Code.** `credits.py` was not run. Context was summarized once mid-session.
- **The prompt** is the planning chat's banked `prompts/020-phase12-money-on-the-case.md`.

## What changed, by object

The deployed sources are in `.work/p20/`.

**Rules**
- **New rules:**
  - `SO_penaltyRateBp`: equity 1.0 (the constant), ETF 0.5, bond 0.1, FX forward none.
  - `SO_failHistoryStats`: one query grouped by counterparty and fail reason.
  - `SO_usualDaysLate`: version 3.
  - `SO_failsCostPerYear`: version 3.
- **New constant:** `SO_BORROW_FEE_BPS` = 30.
- **`SO_penaltyAccrual` version 3:** asset class and days in; total out; whole numbers under 1,000; "None" for an FX forward. With no asset class it answers as before.
- **`SO_firstOnwardDelivery` version 3:** the onward delivery's value, currency and client.
- **`SO_planForCase` version 3:** What it protects, Stock Loan Desk's reply, and the cost of the borrow. A name ending in s takes the apostrophe alone.

**Case screen, `SO_caseDetail` version 27**
- "Expected penalty" replaces "Five-day fail cost".
- A foot line gives the seller's past total.
- "Penalties avoided (est.)" is on the Resolution card.
- "What it protects" sits under the plan.
- "Awaiting Stock Loan Desk." then "Stock Loan Desk confirmed the borrow · <time>" and the cost line.
- The lag's minutes are rounded, and a resolved case's lag is in plain ink.
- The Appian logo stands before "Appian agent".

**Supervisor page, `SO_supervisorCommand` version 19**
- "Penalties avoided (est.)" is the sum of resolved cases' expected penalties, in USD eq.
- The line under it reads "of ~549.3K a year lost to fails".
- The tooltip is the prompt's, followed by the FX basis note.

**`SO_approvePlanCase` 6.0**
- After the Plan Approved event, over an unchained flow, it waits on a one-minute timer.
- It then checks "Case still there?".
- If the case exists, it writes the STOCK_LOAN_REPLY message from Stock Loan Desk.

**Unchanged:** `SO_caseContext` (the main case's text is equal before and after), the agents, `SO_triageCase`, the watchlist and the 15 demo trades.

## Verified

Every expected value was stated before its run.

1. **Rules, Snowflake and Databricks.** All eight checks passed in both modes. The negative control failed only on the count it was set to fail on. Rule time was 278 and 347 ms.
2. **The main case (SO-343).**
   - "~15.2K EUR" over "at 8.1 days late, this counterparty's average".
   - The foot line, at full scope.
   - Both What it protects lines.
   - Lag "1h 09m".
   - One Appian logo.
3. **The 17 standing cases and SO-343.**
   - The daily and expected penalties were recomputed independently, and all 18 equal the render.
   - Every other text difference is accounted for.
   - Resolved 41, 42 and 50 show "Penalties avoided (est.)".
4. **The riders.** SO-343 reads "1h 09m" and case 39 "1h 12m". Resolved cases show the lag in `#1B2330`.
5. **Approve Plan as `alex.analyst`.**
   - The page returned reading "Awaiting Stock Loan Desk.".
   - At 42 s there was no reply.
   - The timer waited **60.81 s**, and the reply was written at 23:00:23 UTC.
   - The fresh page read "Stock Loan Desk confirmed the borrow · 17 Dec 18:00" and "Cost of the borrow: about 372 EUR over the usual 8.1 days, at 30 bps a year.".
   - Activity lists the reply, with its EXT chip and its full body.
   - **The second wait was 60.79 s** (SO-346).
6. **Record Disposition as `alex.analyst`.**
   - The Resolution card reads "Penalties avoided (est.)" "~15.2K EUR".
   - As `sam.supervisor`, the tile went from **2.7K to 19.1K USD eq.** (expected 19,113.82).
7. **The tile equals its cases.** 41: 6.17, 42: 5.11, 50: 2,033.30, 345: 680.31 and 343: 16,388.93 USD eq. sum to 19,113.82.
   - The other tiles moved only because SO-343 left the open set.
   - Page server time was 1.9 to 4.0 s before the change and 1.9 to 2.3 s after, so the yearly figure ships.
8. **The guard.**
   - SO-349 was approved, and a Prepare started 3 s later.
   - The timer fired after 60.05 s, and "Case still there?" went to End.
   - The reply write never started. SO-349 to 351 read 0 rows.

**Throwaway objects.** `zz_p20check1` was deleted. Its read returns 404, and a "zz" search of the application returns none.

**End state.** NY is prepared on both: run 69, "Ready to present on Snowflake and Databricks.", main case SO-352.

## Not verified

- **Geometry:** wrapping of the new lines, the logo's size, the tiles' height, and the yearly figure on one line.
- **A browser refresh after the timer:** the reply was read through sail.
- **The book-average basis on a real case:** no counterparty and reason pair on NY has fewer than five fails.
- **The screens in Databricks-only mode:** they were rendered in BOTH mode only. The rules were checked in both.

## Browser checklist (Scott)

1. **The main case (TRD9…01), as `alex.analyst`.** "What it protects" and its two lines, "Expected penalty" "~15.2K EUR", and lag "1h 09m" read without bad wraps. The Appian logo sits before "Appian agent".
2. **Approve Plan.** Press "Approve and send": the page shows "Awaiting Stock Loan Desk.". Talk for a minute, then refresh: the confirmation and "Cost of the borrow: about 372 EUR …" show, and Activity lists the reply.
3. **Supervisor page, as `sam.supervisor`.** The six tiles are the same height, and "of ~549.3K a year lost to fails" sits on one line.
4. **The main case as yourself.** The foot line "Diamond Trust's 87 past fails for this reason accrued about 23.1K USD eq. in penalties." shows. As `alex.analyst` it does not.

## Deviations

- **A total that row security hides in part is withheld.**
  - As `alex.analyst` the foot line first read "about 1.5K USD eq.". The count of 87 comes from the settlement history. The values are read through `SO Trade`, which is scoped to his desk.
  - Both total rules now give a total only when every fail's trade was read. The analyst sees no foot line; full-scope accounts read 23.1K and 549.3K.
  - **Ruling wanted:** `TODO.md`, "An analyst does not see the seller's total".
- An FX forward's expected penalty reads "None". No case on NY is one.

## Rulings needed

- **Whether an analyst sees the seller's total.** Options: (a) leave it; (b) show his desk's share with words that say so; (c) keep a precomputed table that is not row-secured. (a) is recommended for the demo.

## Findings

- `getProcessInstance` read ACTIVE for a process that had completed. The process history also lagged by about 15 s.
- A one-minute timer fired after 60.05 to 60.81 s, three times.
- Triage after a Prepare on both took over 2.5 minutes once, against the console's "About two minutes".

## Promotion candidates

Promotion candidates: 3 found; staged. None promoted.
- Stale `getProcessInstance` status; read the history, and read it again.
- An aggregation through a relationship into a row-secured type under-counts its values silently while its counts stay whole.
- Timer precision on NY.

## TODO changes

- **Closed:** the resolved lag colour rider and the "1h 11m" rider.
- **Added:** "Browser checks of `prompts/020`" and "An analyst does not see the seller's total; should he?".
- **Amended:** the run-order item (020 ran; 022 is next, after Scott pastes the agent texts) and Mike Beckley's item ((1) and (5) built).

## BUILD_PLAN.md changes

- `prompts/020` is marked ✅ 2026-12-17.
- Two items were added under it: Scott's browser checks, and the ruling on the analyst's total.

## Next

`prompts/022` (past cases). Before it, Scott pastes the three texts of `agent/triage-past-cases.md` into Agent Studio.

Credits and elapsed time: not recorded. The session ran in Claude Code, where `credits.py` does not apply.
