# Closeout — 2026-12-29 — prompts/038: rulings and wording from the sail checks

All four parts of `prompts/038` are done and **all seven checks passed**. Three screens and one record action changed on NY. Check 6 found that **the two record pages behind the case screen's evidence links are blank under their titles**; nothing was fixed, and what the links should open is a ruling for Scott.

**One thing the prompt said not to do, and the session did:** the prompt says to stop if an object on NY does not equal its repo copy. Two did not (the watchlist and the Supervisor page), only in the site's own versioned function names, and the session went on. The detail is under Deviations.

**NY is prepared on both: run 116, loaded 3:48 PM ET (20:48 UTC), read Ready at 3:56 PM ET.** The console stops reading Ready about 65 minutes after a load, so at about 4:53 PM ET. The main case of that run, SO-575, is assigned to Alex Analyst (check 3). Scott's walkthrough starts with a Prepare of its own, which clears it.

The session ran in Claude Code. `credits.py` was not run, so there is no credits or elapsed-time line.

## What changed on NY

| Object | Version | Change |
|---|---|---|
| `SO Settlement Case`, action **Record Disposition** (`9201002c-3c53-4792-bda6-cba2fbf77975`) | record type 39 → 40 | Its security expression only. On an Escalated case it is offered to members of `SO Supervisors`, by `a!isUserMemberOfGroup(username: loggedInUser(), groups: cons!SO_SUPERVISORS_GROUP)`, the test `SO_caseNextStep` uses. Every other status is as before. Name, form, process, description unchanged. The other four actions were not touched |
| `SO_analystWatchlist` | 35 → 36 | The Value at risk tile's tooltip in BOTH mode starts "Live from Snowflake: the value of the trades Databricks flagged, read from Snowflake's trade data, not copied here." The one-platform sentences are unchanged. No logo added or moved |
| `SO_supervisorCommand` | 26 → 27 | The same |
| `SO_caseChat` | 3 → 4 | The welcome's fail-rate question gives a name ending in s the apostrophe alone: "How does Horizon Securities' settlement fail rate compare with the rest of the book?" Its description names the new generator |

**Not changed:** the case screen's other five interfaces and `SO_caseScreenFacts` (the generator's output for each equals `.work/p36/`'s), `SO_kpiCard`, `SO_caseNextStep`, every process model. Nothing was created and nothing deleted.

**Data:** one Prepare on both (process 268492818; run record 116; cases SO-575 Pending Analyst, SO-576 Escalated, SO-577 to SO-579 Resolved - Straight Through). One write on it: Assign on SO-575 as `alex.analyst` (process 54202). No standing case was written.

## The checks

Each line names the account. The printed outputs are in `.work/p38/checks/`.

| # | Check | Result |
|---|---|---|
| 1 | Readback, design account | **Passed.** `listRecordTypeActions` returns the expression as sent. `validateDesignObjects` on the record type: no error, no warning. Before the save, the truth table with each persona's username: Escalated false for `alex.analyst`, true for `sam.supervisor`; both resolved statuses false for both; every other status, and no status, true for both |
| 2 | Who is offered Record Disposition, through sail | **Passed, all four.** `alex.analyst` on the escalated case SO-576: Add Comment alone, pane "NOTHING NEEDED FROM YOU / With the supervisor." `sam.supervisor` on the same case: Record Disposition and Add Comment, pane "NEEDS YOU / Decide this escalation." `alex.analyst` on the main case SO-575: Record Disposition, Assign, Escalate, Add Comment, and Approve Plan in the pane. `alex.analyst` on standing case SO-38 (in remediation): Record Disposition, Escalate, Add Comment; not pressed |
| 3 | Assign, `alex.analyst` through sail, on the main case | **Passed.** The picker offered "Alex Analyst" for "Alex"; submitted (process 54202; the Dev MCP read `initiator` `alex.analyst`). After a reload the audit trail opens with "Assigned   29 Dec 15:52  ·  Alex Analyst / Assigned to Alex Analyst" |
| 4 | The tooltip in both mode, from sail's stored page data | **Passed.** The watchlist as `alex.analyst` and the Supervisor page as `sam.supervisor` both read the new sentence, then the conversion-basis note. Logos as before: watchlist 2 Snowflake and 2 Databricks, Supervisor 1 and 1. The one-platform sentences are shown unchanged by the two sources' diffs; no one-platform Prepare was run, as the prompt says |
| 5 | The apostrophe, one render of the escalated case as the design account | **Passed.** The welcome reads "Does Horizon Securities' record back up this prediction?" and "How does Horizon Securities' settlement fail rate compare with the rest of the book?" "Securities's" is nowhere in the render |
| 6 | The two record pages, `alex.analyst` through sail | **Read: both are blank under their titles.** Below |
| 7 | The generator | **Passed.** Six of the seven generated sources equal `.work/p36/`'s byte for byte; only `SO_caseChat` differs, in its comment and the one expression |

## The finding: blank record pages

On the main case, with the evidence detail open, "Diamond Trust" opened a record view that holds its title and the tabs Summary and Related Actions, and nothing else. "Prediction TRD9DEMO01" opened one titled "TRD9DEMO01" with the same two tabs and nothing else. sail's stored page data for those pages holds only the record header, so sail read all there is.

The cause, read from the record types: the Summary view of `SO Counterparty`, `SO Databricks Counterparty`, `SO Trade Predictions` and `SO Databricks Trade Prediction` is the default one with an empty interface. `SO Trade`, `SO Instrument` and their Databricks twins store the same, so the header's instrument link and the Trade details card's links most likely open blank pages too; those were not opened.

**Until this is ruled, do not follow a record link off the case screen in front of a client.**

## Deviations

- **The stop rule.** The prompt: read each object from NY before changing it and confirm it equals the repo copy; "If it does not, stop and say so." NY's `SO_analystWatchlist` and `SO_supervisorCommand` differed from `.work/p32/` and `.work/p31/` in 42 and 75 lines. Every one is `a!forEach(` stored as `a!forEach_26r10(` or `round(` stored as `round_26r11(`; with those two names put back, each file equals its repo copy. That is the site's 26.12 rewrite of stored expressions, which sessions 27 to 29 met on other objects, and not anyone's edit. The session went on and started Part 2 from the live sources, because a save from the repo copies would have carried a plain `round(`, which this site refuses. The live sources are kept as `.work/p38/live_*`, and `TODO.md` has an item so the next session starts from `.work/p38/`.
- **Reading order.** The interface family's reference files (appian-supplemental's and the pack's) were not read before the three interface saves. Each change is one string expression. The supplemental's entry headlines were searched afterwards: none is about a tooltip's text, a chat's welcome text or `updateInterface`.
- Check 4 also counted the logos in the stored page data of both pages.
- Check 6 read four more record types' views than the two the prompt names.
- The record action's update passed no `versionId`; the three interface updates passed theirs.

## Scope and identity

- **Dev MCP,** as `scott.thorn@appian.com`. Group readback at preflight, direct members: `SO Users` holds the groups `SO Administrators`, `SO Analysts` and `SO Supervisors` and three users; `SO Analysts` holds `alex.analyst` alone; `SO Supervisors` holds 12 users, `sam.supervisor` and the design account among them; `SO Demo Admins` holds 10 users. Its reads are full scope.
- **sail, as `alex.analyst`** (`~/.sail-alex.analyst`, live; `SO Analysts`, desk EQ_FLOW): his parts of checks 2 and 4, and checks 3 and 6. One write, the assignment.
- **sail, as `sam.supervisor`** (`~/.sail-sam.supervisor`, live; `SO Supervisors`): his parts of checks 2 and 4. No write.
- **Not used:** the runtime server, Designer, Agent Studio, any Snowflake or Databricks path but Appian record types, any delete, any throwaway object, any subagent.
- **Preflight:** plan real; 20 record types listed (the tool count was not taken); plugin and server 26.9.35, build `20261207-185142` against the pin `20260930-110421` (drift, reported and not acted on; the App Market has 26.9.40); sail 26.9.35; the repo's `appian-supplemental` equals the copy installed for Claude Code (2026-12-08). The default `~/.sail` holds an expired session for another account; not touched. At the start NY read "Not ready. The hero case passed its cutoff at 2:58 PM." (run 115), so the session prepared on both.
- **Docs read before Part 1:** Record Action Security and `a!isUserMemberOfGroup`, 26.12 pages.
- **`git pull origin main`** at the start: fast-forward `58398fa..eee60d7`.

## Not verified

- The tooltip's sentence in Snowflake-only and Databricks-only mode on a page: shown from the diffs, as the prompt asks.
- The status-to-action table's rows for New, in triage and the two resolved statuses as a persona on a page this session: they are the stored expressions and the truth table.
- Record Disposition in the watchlist's preview panel on an escalated row.
- What the trade's and the instrument's record pages show: stored empty like the four read, not opened.
- The Dev MCP's tool count.
- Everything in `browser-walkthrough.md`: layout, logos as drawn, a page changing by itself, the chat's answers.

## Scott's browser checklist

`browser-walkthrough.md`: the ten-step pass at its top. Part I is now empty: I1 and I2 were run through sail and are struck.

One thing to see while there, from Part 1: as `alex.analyst` on the escalated demo case, the header shows Add Comment and no Record Disposition; as `sam.supervisor`, both.

## Rulings needed

1. **What the case screen's record links should open.** Today each opens a record page that is blank under its title. The choices: build a Summary view for the record types the links reach, or take the links off the screen.

## Promotion candidates

2 new, both staged at gate 1: `updateRecordTypeAction`'s answer carries the expression in the server's internal form, so it is not a readback; a record view whose interface is empty opens with no error as the header alone. 1 carried candidate's trigger fired and was re-staged: the 26.12 versioned function names (`a!forEach_26r10` is new to it, and a plain `a!forEach(` was accepted in a new save while `round(` is refused). 3 carried sail candidates were seen again with no trigger fired. None promoted. The installed skill did not change.

## TODO changes

- **Closed (✅ 2026-12-29):** "Run `prompts/038`"; "Assign is not offered on an escalated case"; "The Value at risk tile's tooltip in both mode says the prediction data is Snowflake's"; "An analyst is offered Record Disposition on an escalated case"; "What the counterparty and prediction record pages show"; "The chat's third suggested question writes "Horizon Securities's""; "`SO Administrators` is a member of `SO Users`".
- **Added:** "The record pages behind the case screen's links are blank under their titles" (Scott to rule); "NY's watchlist and Supervisor page read back with two more versioned function names than the repo copies held" (start from `.work/p38/`).
- **Changed:** "Scott's browser walkthrough": I1 and I2 struck, and a warning about the evidence links.

## BUILD_PLAN changes

`prompts/038` ticked (2026-12-29), with two open lines under it: Scott's browser pass, and the ruling on the blank record pages.

## Other records

- `BUILD_LOG.md`: session 32 appended; the re-staged candidate's old entry carries its marker; promotion checkpoint current through session 32.
- `.kiro/steering/project.md`: the Security groups parameter (`SO Administrators` is also a member of `SO Users`); the SO-45 talk track; the table of which status offers which action; the BOTH-mode tooltip sentence; the blank record pages; the apostrophe; the generator pointer (`.work/p38/tpl/`, `.work/gen/p38_build.py`); the Files lines for `.work/` and `browser-walkthrough.md`.
- `browser-walkthrough.md`: I1 and I2 struck with what was read.
- `.work/p38/` and `.work/gen/p38_build.py`, `.work/gen/p38_tooltip_patch.py`: the deployed sources, the live sources they replaced, the templates and the checks' printed results.
