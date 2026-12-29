# 037 · Phase 12 · The open persona checks, through sail

Run this after `prompts/036` has closed out. **It builds nothing and changes no Appian object.** It runs, as each persona, the checks that earlier prompts left to Scott's browser and that sail can do: words, values, links, forms and submits.

What only a person can see (layout, logos, a page changing by itself, the chat) is in `browser-walkthrough.md`. Scott does that after this session, so end with a fresh load.

## How to work

- The checks below are the whole budget. No screen comparisons and no throwaway `zz` copies. The only page renders are the two in checks 12 and 13.
- Each check says what a persona should read. Read it once and record what you read, word for word where it differs.
- **Fix nothing.** A check that fails is a finding for the close-out and a `TODO.md` item. It is not a reason to change an object.
- If a persona's sail session is not live, say so and skip that persona's checks. Never fall back to another account.
- The writes this session makes are an added comment, an approval, an assignment and a disposition, all on this run's demo cases. The next Prepare clears them. **Never submit anything on a standing case.**
- A tooltip is read from sail's stored page data. Where that does not hold a tooltip, say so and move the check to Part I of `browser-walkthrough.md`.

## Both mode

Prepare using both first, unless the console already reads Ready.

**As `alex.analyst`:**

1. **The watchlist.**
   - It opens with the top row selected and the side panel filled.
   - On a held row the panel reads "Confidence N of 100, releases on its own at 80".
   - Pick an hour block that holds cases. The heading reads "NEEDS YOUR ACTION (<shown> of <all>) · cutoff in the <hh>:00 hour" with "Clear", and only that hour's rows show. Pick it again: the whole queue is back.
   - Tooltips: the line above the grid reads "Fail reason and fail risk are model output, computed in Databricks. Trades and counterparties are read from Snowflake. Both are read live." The Value at risk tile's tooltip names the platform its figure comes from.
2. **The main case (TRD9DEMO01), before any approval.**
   - Trade details, the exposure card: "Each day this trade settles late", "~1.9K EUR / day", "CSDR-style penalty, paid by the seller" in plain ink. Then "If we then deliver late to Vertex Holdings", "~15.2K EUR", "paid by us, at 8.1 days late, this counterparty's average". Then the onward deliveries.
   - The line "Diamond Trust's 87 past fails for this reason accrued about … USD eq. in penalties." is **not** there for him.
   - With the evidence detail open, the counterparty link opens Diamond Trust's record, and "Prediction TRD9DEMO01" opens the prediction.
   - Add Comment with one line of text. "Full audit trail" then shows a "Note" under Alex Analyst with that text, and no "Comment Added" entry.
3. **A released case (TRD9DEMO03).**
   - The pane: "CLOSED", "The agent released it at hh:mm.", "No analyst touched it.", and no button.
   - The agent's card: "Released with no analyst", "A score of 80 or more releases on its own.", and the title "The fix".
   - The Resolution card: resolved by the agent's name, and "Released by the agent without analyst review."
   - Trade details: "CSDR-style penalty, paid by us", in the warning colour.
4. **The escalated case (TRD9DEMO02):** the pane reads "NOTHING NEEDED FROM YOU" and "With the supervisor.", with no button.
5. **Standing case SO-37 (status New):** the pane reads "The agent is assessing this case." and the agent's card "Not yet scored" and "Triage has not run on this case yet."

**As `sam.supervisor`:**

6. **The main case:** Trade details ends with "Diamond Trust's 87 past fails for this reason accrued about 214.8K USD eq. in penalties."
7. **Standing case SO-44.**
   - The pane: "Record how this was settled.", with the Record Disposition button in it.
   - The agent's card: "Held for your review" with no sentence under it, no "Why this score", the title "The agent's proposal", and no evidence row. "Read the agent's written assessment" opens the assessment.
   - Open Record Disposition: it opens filled in, with "Filled in from the agent's proposal. Change either if the outcome was different." **Close it without submitting.**
8. **The Supervisor page's tooltips.**
   - The green card: "An estimate. 189 cases closed on time in the last 30 days, each at a CSDR-style daily accrual for its asset class times the days its counterparty's fails for that reason have usually run late. The monthly figure is the same sum over every failed settlement in the history, per month.", then the note on the conversion basis.
   - The fails prevented card: "Cases closed in the last 30 days. Prevented means the trade settled on its intended date. The 25 that settled late took 3.4 days on average, against the book's usual 7.9, and accrued about $23.4K in penalties."
   - The straight-through card: "The share of cases closed in the last 30 days that the agent released without a person. The gate has been 80 throughout."
   - The EXPOSURE BY DESK heading: "Value at risk is Snowflake-sourced notional, converted at indicative static rates."

**Then the approval and what follows it:**

9. **As `alex.analyst`,** open Approve Plan on the main case and approve without changing anything. After 60 seconds, on a fresh read: the case is closed, and the Resolution card reads "Accepted as proposed."
10. **As `sam.supervisor`, the Supervisor page after that close.** These figures were computed and never read:
    - "$230.7K" and "57% of the ~$403.8K this book loses to fails in a month";
    - "190" and "of 215 cases closed · 25 settled late";
    - "63%" and "136 of 215 cases closed with no analyst";
    - the weekly figures 58, 61, 65, 68, and "▲ 10 points in four weeks · gate held at 80 throughout".
11. **As `sam.supervisor`, the escalated case (TRD9DEMO02).** Do this after check 10, because it changes the page's figures.
    - The pane: "NEEDS YOU", "Decide this escalation.", and no button in it. The header lists the actions.
    - Assign it to `alex.analyst`: the audit trail gains "Assigned to Alex Analyst".
    - Open Record Disposition from the header: it opens **empty**. Choose "Settled - Funding Received", type a note and submit.
    - On a fresh read: the Resolution card names Sam Supervisor, gives its one verdict and shows the note. The header's Cutoff cell reads "Resolved" with no countdown, and there is no priority chip.

## Snowflake only

12. Prepare using Snowflake.
    - **As `alex.analyst`,** the main case with the evidence detail open: the words "Databricks" and "Genie" are nowhere in the page. The evidence heading says "4 answers". The written assessment has no sentence beginning "Genie:".
    - The watchlist as him, and the Supervisor page **as `sam.supervisor`:** "Databricks" is nowhere.
    - One render of the main case as the design account: no logo captioned "Live from Databricks".

## Databricks only

13. Prepare using Databricks.
    - **As `alex.analyst`,** the watchlist: every row is on EQ_FLOW. **As `sam.supervisor`:** rows from every desk.
    - **As `alex.analyst`,** the main case with the evidence detail open: "Snowflake" and "Cortex" are nowhere in the page. The written assessment has a sentence beginning "Genie:" with 228 and 87.
    - **As `sam.supervisor`,** the escalated case's written assessment has a "Genie:" sentence with 227 and 70. On the Supervisor page "Snowflake" is nowhere.
    - One render of the main case as the design account: no logo captioned "Live from Snowflake".

## Last

14. Prepare using both, and confirm the console reads Ready. Say the load time in the close-out: Scott's walkthrough starts with a Prepare of its own.

## Records

- **`Closeout.md`:** one line per check: passed, failed with what was read, or not run with the reason.
- **`TODO.md`:** tick "Run `prompts/037`" when every check ran. Each failure is its own item with what was read and where.
- **`browser-walkthrough.md`:** add under Part I any check sail could not run. Change nothing else in it.
- **`project.md`,** Files in this repo: add one line for `browser-walkthrough.md`.

## Scott's browser checklist

`browser-walkthrough.md`, Parts A to H, after this session has closed out.
