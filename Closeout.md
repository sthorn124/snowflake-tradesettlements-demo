# Closeout — 2026-12-29 — prompts/039: the case screen links to no blank page

`prompts/039` ran on Scott's ruling, "Remove the links", and **all four checks passed**. Five record links on the case screen are now plain text, so nothing on that screen opens a blank record page. No record page was built, and the eight trade-data record types are as they were.

**NY is prepared on both: run 117, loaded 5:24 PM ET (22:24 UTC), read Ready at 5:28 PM ET.** The console stops reading Ready about 65 minutes after a load, so at about 6:29 PM ET. Scott's pass starts with a Prepare of its own.

This is the same Claude Code session that ran `prompts/038` earlier today. That work was closed out and pushed at `558621b`, and the planning chat accepted it (`TODO.md`); its record is `BUILD_LOG.md` session 32. This file covers what came after. `credits.py` was not run, so there is no credits or elapsed-time line.

## What changed on NY

| Object | Version | Change |
|---|---|---|
| `SO_caseDetail` | 39 → 40 | Header row, first cell: the instrument's name is text. Same words, bold, in the cell's ink |
| `SO_caseEvidence` | 6 → 7 | Open detail, the counterparty-history card and the risk-drivers card: the linked name on the right is gone, and "From <table>" stands alone. Appian's two cards keep their links, which open in place |
| `SO_caseMore` | 3 → 4 | TRADE & COUNTERPARTY: the counterparty's name is text, bold, in the card's ink (`#1B2330`; it was the link blue). Recent fails grid: each trade id is text in the grid's ink |

The record-type locals nothing reads any more are gone from the three (`dr_rt_instrument`, `dr_rt_counterparty`, `dr_rt_trade`, `hRt`, `dRt`, `tradeIdVal`, and `cptyId` from the evidence piece). Each description says what changed.

**Not changed:** `SO_casePlanCard`, `SO_caseStory`, `SO_caseChat` and `SO_caseScreenFacts` (the generator's output for each equals the deployed copy); every record type; the links to a case on the watchlist, its preview panel and the Supervisor page.

**Data:** one Prepare on both (process 536926035; run record 117; cases SO-580 Pending Analyst, SO-581 Escalated, SO-582 to SO-584 Resolved - Straight Through). The personas only read. Nothing was deleted and no throwaway object was created.

## The checks

The printed outputs are in `.work/p39/checks/`.

| # | Check | Result |
|---|---|---|
| 1 | The generator | **Passed.** `SO_casePlanCard`, `SO_caseStory`, `SO_caseScreenFacts` equal `.work/p36/`'s and `SO_caseChat` equals `.work/p38/`'s, byte for byte. The three diffs against the sources read from NY hold only the five link sites, the dropped locals, the comments beside them and each header's generator line. The six pieces together hold no `a!recordLink(`. Each saved expression, written back by the tool, equalled the generated source |
| 2 | `alex.analyst` via sail, the main case SO-580 (TRD9DEMO01) | **Passed.** As it opens: no item opens a record view (seven did before); sail's stored page data holds 18 dynamic links, 5 related-action links and no record link. "Bayer AG", "Diamond Trust" and the five trade ids (TRD005628, TRD022509, TRD030691, TRD038941, TRD040796) are on the page as text. With "Show the detail" pressed: still none; the platform cards read "From SETTLEMENT_HISTORY" and "From trade_predictions". "Read the reply" and "See the 14 cases" each opened in place and turned to "Hide …" |
| 3 | `sam.supervisor` via sail, the escalated case SO-581 (TRD9DEMO02), detail open | **Passed.** No item opens a record view, no record link in the stored page data, no error. The instrument's name, "Horizon Securities", five trade ids and both "From …" lines are on the page |
| 4 | `alex.analyst` via sail, standing case SO-36 (TRD026800) | **Passed.** No item opens a record view, no record link in the stored page data, no error. "Engie SA", "Vanguard Prime" and six trade ids are on the page |

**Before the change,** NY's three pieces each equalled the repo copy byte for byte, so the prompt's exception for versioned function names was not needed.

## How it was done

- The case screen is generated. `.work/gen/p39_build.py` is a copy of `p38_build.py` pointed at `.work/p39/`, with the templates copied to `.work/p39/tpl/`.
- Three of the links are in templates (`SO_caseDetail.sailt`, `SO_caseEvidence.sailt`) and changed there.
- The two in `SO_caseMore` are carried from the version-32 source by line number, so the script changes them after the template is expanded: four exact blocks, each of which must be found once. It then refuses any piece that still holds `a!recordLink`.
- The docs page for the rich text item says a null `link` shows plain text, so each item kept its colour, size and weight with the two link parameters removed.

## Scope and identity

- **The ruling:** Scott, in chat, to the question "What should the case screen's record links open?": "Remove the links / Take the record links off the case screen; the names stay as plain text". The planning chat had pushed `prompts/039` for that answer; it came in with `git pull --ff-only` (`558621b..76d2fa9`).
- **Dev MCP,** as `scott.thorn@appian.com`, member of `SO Supervisors`: three reads, three saves, one Prepare, the run-state reads.
- **sail, as `alex.analyst`** (`~/.sail-alex.analyst`, live; `SO Analysts`, desk EQ_FLOW): checks 2 and 4.
- **sail, as `sam.supervisor`** (`~/.sail-sam.supervisor`, live; `SO Supervisors`): check 3.
- **Not used:** the runtime server, Designer, Agent Studio, any Snowflake or Databricks path but Appian record types, any delete, any throwaway object, any `testInterface` render, any subagent.
- **Read before the saves:** appian-supplemental `references/interfaces.md` and the pack's `references/interfaces.md`, both whole; the Rich Text Item docs page (26.12).

## Not verified

- How the plain names look: the instrument's name in the header, the counterparty's name, the Trade column, and the foot of the two platform cards with the name gone. Scott's step 3.
- A resolved case, and a case from a Snowflake-only or Databricks-only run. The five places are on every case and do not depend on status or mode.
- No `testInterface` render was run, as the prompt says.

## Deviations

- The pack's rich-text and side-by-side reference files, which appian-supplemental names for such an edit, were not read. The docs page for the rich text item was. The change removes components and adds no parameter.
- Each of the three descriptions was updated; the prompt does not ask for it. All three named an earlier generator and two described the links.
- The first sail interact on the main case named its case id (SO-580) before the id was read. sail matched it, and the page's title confirms it.

## Scott's browser checklist

`browser-walkthrough.md`, "The pass", unchanged. One more look in step 3: the instrument's name in the header, and the foot of the Snowflake and Databricks evidence cards, read cleanly as plain text and nothing is out of line.

## Rulings needed

None.

## Promotion candidates

0 new. 2 carried sail candidates seen again with no trigger fired. The candidate on an empty record view (staged in session 32) stays staged: this session linked to no record type. None promoted. The installed skill did not change.

## TODO changes

- **Closed (✅ 2026-12-29):** "Run `prompts/039`: the case screen links to no blank page"; "The record pages behind the case screen's links are blank under their titles".
- **Changed:** "Scott's browser walkthrough": `prompts/039` ran, and one more look in step 3.
- **Added:** none.

## BUILD_PLAN changes

Under `prompts/038`: the ruling on the record pages is ticked (2026-12-29), with what `prompts/039` did. Scott's browser pass stays open.

## Other records

- `BUILD_LOG.md`: session 33 appended; promotion checkpoint current through it.
- `.kiro/steering/project.md`: the header row's first cell; the evidence table's Link column (none for the two platform cards); the sentence on the record pages (no link on the case screen opens a trade-data record page; the eight Summary views are empty; a link to one is added only together with a page for it); `SO_caseMore`'s name and Trade column; the generator pointer (`.work/p39/tpl/`, `.work/gen/p39_build.py`); the Files lines.
- `browser-walkthrough.md`: the note under I1 says the links were taken off.
- `.work/p39/` and `.work/gen/p39_build.py`: the three deployed sources, the three live sources read before the change, the templates, the generator's inputs and the checks' printed results.
