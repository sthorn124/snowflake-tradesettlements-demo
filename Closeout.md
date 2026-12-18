# Closeout — 2026-12-17 — prompts/022: the desk's past cases on the agent card, and the money after the trade sizes were scaled

## The three findings, and whether each agent carried them

`SO_pastCases` gives these findings from the desk's 35 closed cases in `SO Past Case`:

| Story | Finding |
|---|---|
| Main case (Diamond Trust, insufficient securities, BUY, 14 cases) | "9 of 14 past cases were covered by a borrow. Those settled on time. The other 5 settled 8.6 days late on average." |
| Escalated case (Horizon Securities, funding gap, BUY, 8 cases) | "6 of 8 past cases were funded. Those settled on time. The other 2 settled 2.5 days late on average." |
| Released case (Rosewood Trust, operational error, SELL, 9 cases) | "9 of 9 past cases were corrected and resubmitted. Those settled on time." |

One Prepare on each platform. Every assessment carried one sentence beginning "Past cases:" with the figures exact.

| Mode, run | Agent | Main case | Escalated | Released |
|---|---|---|---|---|
| SNOWFLAKE, run 70 | `SO_TriageAgent` | SO-355: yes, word for word. Pending Analyst, 0.4 | SO-356: yes, word for word. Escalated, 0.25 | SO-357: yes, after the line's prefix. Resolved - Straight Through, 0.9 |
| DATABRICKS, run 71 | `SO_TriageAgentDatabricks` | SO-358: yes, sentences joined. Pending Analyst, 0.5 | SO-359: yes, after the prefix. Escalated, 0.25 | SO-360: yes, after the prefix, joined. Resolved - Straight Through, 0.92 |
| BOTH, run 72 | `SO_TriageAgentBoth` | SO-361: yes, sentences joined. Pending Analyst, 0.6 | SO-362: yes, word for word. Escalated, 0.25 | SO-363: yes, after the prefix, joined. Resolved - Straight Through, 0.92 |

**Scores before this session, for comparison.** The main case scored:
- 0.45 on run 69 (BOTH, session 14, the last run before the change);
- 0.55, 0.60 and 0.55 on `prompts/017`'s three runs;
- 0.40 once on `prompts/021`, when it escalated on the agent's flag.

The escalated case scored 0.25 on run 69 and the released case 0.9.

**Lanes and decision reasons are the process's in all three modes.** Every lane matches the script. The finding changed no lane, no decision reason and no remediation.

**Two wording changes the sheet asked for, read in all three modes:**
- **No escalated assessment says where the case goes or who gets it.** Run 69's did ("this goes to an analyst").
- **The main case escalated on the agent's flag in none of the three runs.**

"After the prefix" means the sentence repeats the context line's opening, as in "Past cases: this desk's closed cases with Rosewood Trust for operational error on a sale: 9 of 9…". The figures are still exact. That is a TODO for the planning chat.

## Scope and identity
- **Dev MCP:** every read, write, render, process run and Prepare ran as `scott.thorn@appian.com`. It is in `SO Supervisors` and `SO Users` (full scope) and not in `SO Analysts`, read back at start.
- **sail, reads only:**
  - `~/.sail-alex.analyst` (`alex.analyst`, `SO Analysts`, desk EQ_FLOW): the main case and its list.
  - `~/.sail-sam.supervisor` (`sam.supervisor`): the Supervisor page, and the escalated case and its list.
  - Both sessions are live.
- **The preflight script's sail liveness check failed with HTTP 500 for every persona directory.** It passed the build parameter's whole cell, note included, as the site name. The two personas were checked by hand with the stub alone.
- **Not used:** the runtime server; any Snowflake or Databricks path except Appian record types; Designer; Agent Studio. No script for Scott.
- **The session ran in Claude Code.** `credits.py` was not run, so this file carries no credits line. The context was summarized once mid-session.
- **Preflight:**
  - The plan is real and the design surface is present.
  - Plugin 26.9.35, build `20261207-185142`. Version drift as in sessions 10 to 14, not acted on.
  - The installed appian-supplemental `SKILL.md` equals the repo's copy.

## What changed, by object
- **New record type `SO Past Case`** (`08e35598-1e37-4b9c-a832-c63245f61165`):
  - cloud DB, table `SO_PAST_CASE` on `jdbc/Appian`, in the application;
  - 35 rows inserted by id from `fixtures/past-cases.csv`: 18 Diamond Trust, 8 Horizon Securities, 9 Rosewood Trust;
  - administrator `SO Administrators`, viewer `SO Users`, default no access, no record-level rule;
  - field UUIDs are in `BUILD_LOG.md`, session 15.
- **New rule `SO_pastCases`** (`_a-0000f0dd-89f9-8000-9c6d-011c48011c48_645609`, version 1). Given a counterparty, a fail reason and a direction, it returns the count, the rows (newest first), the commonest resolution and the finding. The finding is null under three cases.
- **`SO_caseContext` 8 → 9:**
  - adds a PAST CASES line between ONWARD DELIVERIES and SELLER REPLY, when there is a finding;
  - the 17 standing cases' context is unchanged in all three modes, 51 of 51.
- **`SO_caseDetail` 27 → 28** (from `.work/gen/p22_screen_patch.py`):
  - **The pane "Appian · Past cases"** under "Evidence at triage". It shows the finding with its "9 of 14" large, a lineage box ("read live from this desk's closed cases", "SO Past Case · <counterparty> · <reason>") and "See the N cases".
  - **The list** opens in place, newest first, with these columns: Closed, Instrument, Value, Resolution, Days late, Closed by, Note.
  - **Layout in BOTH mode:** on the main case, two rows, the two Appian panes and then the two platform panes.
  - **Layout in one-platform mode:** one row, the seller's pane 1X, past cases 1X, the platform 2X.
- **Not changed:**
  - `SO_triageCase`, the lane and remediation rules, the Supervisor page and the watchlist;
  - the agents, apart from Scott's paste;
  - the 15 demo trades.
  - The finding is not stored on the case.
- **The repo:**
  - the sources are in `.work/p22/`, each equal to the deployed object;
  - the generator and the readers are in `.work/gen/p22_*`;
  - `project.md` records the record type, the rule, the context line, the pane and the trade scaling.

## Checks
Each check's expected value was stated before it ran.
1. **The rows: PASS.** 35 rows. Their fingerprints equal the file: notional 209,180,000; days late 49; ids 630; text and note lengths; closed minus opened 87 days.
2. **The rule: PASS.** The three findings above. Diamond Trust's funding-gap sales (2 cases) give no finding. A control with one wrong expectation failed, as it should.
3. **The context: PASS.** Standing cases unchanged in all three modes. The demo cases differ by the PAST CASES line only.
4. **The three modes: PASS.** Covered by the tables at the top. One more check here: the main case's screen names no other platform anywhere, tooltips included.
   - SO-355 in Snowflake mode has no "Databricks".
   - SO-358 in Databricks mode has no "Snowflake".
5. **The screen: PASS.** Run 72 (BOTH), each render error-free:
   - SO-361 shows two rows of panes.
   - SO-362 reads "6 of 8".
   - SO-363 reads "9 of 9".
   - Standing case 36 has no pane.
   - With the list open (a probe copy, deleted), the 14 and 8 rows equal the file cell for cell.

## The money after the scaling (Part 5)
- **Diamond Trust, insufficient securities, both modes:** 87 fails, 8.1 days, **214,801.07 USD eq.** This equals both scripts' grids.
- **The book's yearly cost, both modes:** 12,324,084.63 USD eq. over 6,416 fails and 2.5434633812 years, **4,845,394.95 a year**.
  - The prompt expected 4,845,395.68.
  - The grids divide by the span rounded to six places (2.543463), and that ratio also explains the 0.08 gap before the scaling.
  - The totals are equal to the cent.
- **As `sam.supervisor` via sail:** the Supervisor tile reads "Penalties avoided (est.) 2.0K USD eq." over **"of ~4.8M a year lost to fails"**.
- **The 17 standing cases:** daily and expected penalties are 17 of 17 equal to the `prompts/020` record, because their trades were not scaled. Their foot lines grew, for example case 46, Beacon Finance, 77 fails, 227.2K USD eq.
- **The main case (SO-361):** "~1.9K EUR / day", "Expected penalty ~15.2K EUR", and "Diamond Trust's 87 past fails for this reason accrued about 214.8K USD eq. in penalties."

## As personas, through sail (run 72)
- **`alex.analyst` on SO-361:**
  - The panes are "Appian · Seller's reply" and "Appian · Past cases". The pane reads "9 of 14 past cases were covered by a borrow." and "Those settled on time. The other 5 settled 8.6 days late on average."
  - "See the 14 cases" became "Hide the 14 cases" and added the list, "showing 1-14 of 14", first row "6 Nov 2026, SAP GY SAP SE, 10.5M EUR, Settled - Borrow Executed, On time, Alex Analyst, …".
  - No warning line. The analyst sees all 14 because the table has no row rule.
- **`sam.supervisor` on SO-362:**
  - "6 of 8 past cases were funded."
  - Opened, the list reads "showing 1-8 of 8", first row "13 Nov 2026, SSE LN SSE PLC, 7.8M GBP, Settled - Funding Received, On time, Alex Analyst, Treasury funded before cutoff."

## Not verified, and why
- **Geometry is browser-only:**
  - the two rows of panes at the presenter's width;
  - the lineage box at 1X in one-platform mode;
  - the list's readability and how the notes wrap.
- **The list in one-platform mode** was not opened. Only the panes were rendered there.
- **The follow-up chat** does not get the past cases (out of scope) and was not exercised.
- **Three runs do not prove the main case's rare escalation is gone.** The TODO item counts from today.

## Browser checklist for Scott (also in `TODO.md`)
NY is prepared on both: run 72, main case SO-361 (TRD9…01).
1. **As `alex.analyst`, on the main case:**
   - Under "Evidence at triage" there are two rows: "Appian · Seller's reply" beside "Appian · Past cases", then the Snowflake and Databricks panes.
   - The past cases pane reads "9 of 14" in large type, then "past cases were covered by a borrow.", then "Those settled on time. The other 5 settled 8.6 days late on average.".
   - Nothing wraps badly at your width.
2. **Press "See the 14 cases":**
   - 14 rows appear, newest first, and the link reads "Hide the 14 cases".
   - The list reads easily and the notes wrap sensibly.
3. **Optional, after a Prepare on one platform:**
   - The pane sits at 1X between the seller's pane and the platform's pane.
   - Its lineage box is not cramped.
4. **`prompts/020`'s checks still apply, with the new figures:** "of ~4.8M a year lost to fails" and "about 214.8K USD eq. in penalties".

## Rulings needed
- None for this build.
- **Planning chat:** whether the agents should drop the context line's prefix in their "Past cases:" sentence. A TODO item, to be decided at the next change to the instructions.

## Throwaway objects
Deleted on the prompt's yes, each confirmed by 404, and no `zz_p22` rule is listed in the application:
- `zz_p22caseContextV8`
- `zz_p22caseProbe`
- `zz_p22runRead`

## Findings
- **The agent's "Past cases:" sentence repeats the context line's prefix in 4 of 9 assessments.** Figures exact in all nine.
- **The `listDatabaseTableColumns` probe failed for `SO_CASE_MESSAGE`.** Run against `jdbc/Appian`, it answered 404, because that table is on another data source handle. `SO Past Case` went on `jdbc/Appian`.
- **`min()` and `max()` over a record query's Date values printed one day early** through `text()`: 2026-01-07 for 2026-01-08, and 2026-11-19 for 2026-11-20. The rows themselves are right.

## Promotion candidates
Promotion candidates: 0 new; 1 trigger fired and its candidate was re-staged; none promoted.
- **The re-staged candidate:** "`min()`/`max()` over a record query's dates fail" (2026-12-16).
- **Why it was re-staged:** this session's call did not fail but printed a day early. Two observations of two behaviours make no rule yet.
- **New trigger:** the next min or max over a record query's dates, recording the list's contents and the time zone.

## TODO changes
- **Closed:**
  - "Run `prompts/021`, then `prompts/020`, then `prompts/022`";
  - "The generated history's trades are too small" (Appian read both platforms);
  - "An escalation assessment says 'this goes to an analyst'".
- **Amended:**
  - "The main case can escalate on the agent's flag" (3 of 3 runs since the sheet: Pending Analyst);
  - "Browser checks of `prompts/020`" (run 72 and the new figures);
  - "What is still open from Mike Beckley's notes" ((6) built).
- **Added:**
  - "Browser checks of `prompts/022`";
  - "The agent's 'Past cases:' sentence repeats the context line's prefix".

## BUILD_PLAN.md changes
- **Ticked:** `prompts/022-phase12-past-cases.md`, 2026-12-17.
- **Added under it:** the open line "Scott's browser checks of `prompts/022`".

## End state
NY is prepared on both, run 72: "Ready to present on Snowflake and Databricks. Loaded today at 7:36 PM by Scott Thorn."
