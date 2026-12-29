# 039 · Phase 12 · The case screen links to no blank page

`prompts/038` check 6 found that the record pages behind the case screen's links are blank under their titles. This prompt takes those links off. The names stay on the screen as plain text. It builds no record page.

**The ruling is Scott's, given by running this prompt.** It is the planning chat's recommendation of 2026-12-29: nothing in the demo needs those pages, and a name nobody can press cannot lead to a blank one.

## How to work

- The sail reads at the end are the whole budget. No `testInterface` comparison and no throwaway `zz` copies.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- The case screen is generated. Copy `.work/gen/p38_build.py` and `.work/p38/tpl/` for this prompt and make the changes there. Save only the pieces that come out different, and put the deployed sources in `.work/p39/`.
- Prepare using both first, unless the console already reads Ready.

## The change: five links become plain text

| Piece | Where | Today | After |
|---|---|---|---|
| `SO_caseDetail` | the header row's first cell | the instrument's name is a link | the same words, same size and weight, in the cell's ink, no link |
| `SO_caseEvidence` | the counterparty-history card, open | "From <table>" on the left, the counterparty's name as a link on the right | "From <table>" alone |
| `SO_caseEvidence` | the risk-drivers card, open | "From <table>" on the left, "Prediction <trade id>" as a link on the right | "From <table>" alone |
| `SO_caseMore` | TRADE & COUNTERPARTY | the counterparty's name is a link | plain text, same weight |
| `SO_caseMore` | the recent settlement fails grid, Trade column | each trade id is a link in `#2E5A88` | plain text in the grid's ink |

- **The two Appian evidence cards keep their links** ("Read the reply", "See the N cases"): they open in place.
- **Links to a case are not touched** anywhere: the watchlist, its preview panel, the Supervisor page.
- **The two links in `SO_caseMore` are carried from the version-32 source,** so they change in the generator, the way it already patches old definitions.
- **The generator refuses an unused local.** Drop the record-type locals that nothing reads once the links are gone.
- **The eight trade-data record types are left as they are.** No Summary view is built or changed.
- `SO_casePlanCard`, `SO_caseStory` and `SO_caseChat` must come out equal to the deployed copies.

## Records

**`project.md`,** in place, as the current state:

- The case screen's header row, cell 1: the instrument's name is text.
- The evidence table's Link column: none for the two platform cards.
- The sentence on the blank record pages becomes: no link on the case screen opens a trade-data record page; those eight record types' Summary views are empty; a link to one is added only together with a page for it.
- `SO_caseMore`: the counterparty's name and the Trade column are text.
- The generator pointer and the Files line (`.work/p39/`).

**`TODO.md`:** close "The record pages behind the case screen's links are blank under their titles".

**`browser-walkthrough.md`:** in Part I, the note under I1 says the links were taken off by this prompt.

## Checks

Through sail. If a persona's session is not live, say so and skip its checks.

1. **The generator:** which pieces changed, with each one's diff against the deployed copy. Nothing differs but the five places above and the dropped locals.
2. **As `alex.analyst`, the main case (TRD9DEMO01),** first as it opens, then with "Show the detail" pressed:
   - no item on the page opens a record view (`prompts/038` listed seven as it opens: "Bayer AG", "Diamond Trust" and five trade ids);
   - "Bayer AG", "Diamond Trust" and the five trade ids are still on the page as text;
   - "Read the reply" and "See the 14 cases" still open in place.
3. **As `sam.supervisor`, the escalated demo case (TRD9DEMO02),** with the detail open: no item opens a record view, and the page reads with no error.
4. **As `alex.analyst`, standing case SO-36:** the same.

## Scott's browser checklist

`browser-walkthrough.md`, "The pass", unchanged. One more look in step 3: the instrument's name in the header, and the foot of the Snowflake and Databricks evidence cards, read cleanly as plain text and nothing is out of line.
