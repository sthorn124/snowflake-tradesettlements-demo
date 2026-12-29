# 041 · Phase 12 · Approve Plan opens and returns faster

Run after `prompts/040`.

Scott, in his browser pass of 2026-12-29: "both opening the approval screen AND the screen closing after clicking 'approve' take a LONG time. can we reduce this somehow?" Nobody has timed the parts. This prompt times them, makes the one cut the source already shows, and reports the rest for a ruling.

**No screen changes what it shows.** No copy of platform data is kept anywhere: every read of Snowflake and Databricks stays live.

## What the source shows

- **Opening the dialog** runs the whole of `SO_planForCase`. That includes the live read of the counterparty's fail history (`SO_usualDaysLate`) and the penalty and borrow-cost figures built from it. The dialog shows none of them. Once the analyst changes anything, the dialog runs the whole rule again on every change.
- **Pressing Approve** waits for the process's chained steps, then the whole case page is drawn again. Node 3 of `SO_approvePlanCase` runs the same whole rule on that chained path.
- **The case page** hands the fail history to `SO_planForCase` (`usual`), so that read runs once. The rule still reads the case with its trade, instrument and counterparty fields again, after `SO_caseScreenFacts` has read the same case.

## How to work

- **Budget:** the timings in Part 1, the comparisons in Parts 2 and 3 through `validateExpression`, and the sail reads in Checks. No throwaway `zz` objects.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: `.work/p35/SO_planForCase.sail`, `.work/p40/SO_approvePlanCaseForm.sail`, `.work/pm_SO_approvePlanCase.md`, and the case screen's sources as `prompts/040` left them. Put what this prompt deploys in `.work/p41/`.
- Work in both mode. Prepare using both first, unless the console already reads Ready.
- **No Dev MCP write touches a node of `SO_approvePlanCase` other than node 3.** Read nodes 10 to 14 back after the write and say they are unchanged.

## Part 1 · Time it, before any change

On the main case, as the design account. Run each three times in a row and keep all three numbers. **A first run far above the other two is a finding** (a warehouse waking up): report it, and do not average it away.

| What | How |
|---|---|
| The dialog | server time of `SO_approvePlanCaseForm` |
| The plan rule | `SO_planForCase(caseId)` alone |
| The plan rule's read of the case | its `a!queryRecordByIdentifier`, alone |
| Its parts | `SO_usualDaysLate`, `SO_firstOnwardDelivery` and `SO_penaltyAccrual`, each alone with the main case's inputs |
| The case page | server time of `SO_caseDetail` |
| The page's facts | `SO_caseScreenFacts(caseId)` alone, and each rule it calls that runs a query, alone |
| Trade details | `SO_caseMore`'s own read of recent fails |
| The approval's chained steps | from the process history of one approval: start to the Plan Approved event |

Then, as `alex.analyst` through sail, with the shell's clock: the command that opens the dialog, three times, and one approval (80,000 and a reason) from the submit to the page coming back. Prepare using both again after it. This and the approval in Part 4 are the only two approvals the prompt makes.

**Give the table in the close-out, slowest first.**

## Part 2 · A light plan for the dialog and the process

`SO_planForCase` gets one optional input, **`light`** (Boolean; empty means false).

- With `light` true the rule does not call `SO_usualDaysLate` or `SO_penaltyAccrual`, and returns null for every output built from them (the penalty and borrow-cost figures and their lines).
- **Every other output is equal to the full rule's:** both plan lines, the note with its lines, subject and body, the confirmation, the event text, Stock Loan Desk's reply, the close note, the quantities.
- With `light` empty or false, every output is what it is today.

**Who passes `light: true`:**

- `SO_approvePlanCaseForm`, in both of its calls.
- `SO_approvePlanCase` node 3.

The case screen and `SO_caseNextStep` keep the full rule.

**Prove it before saving a caller,** through `validateExpression` on the main case: the full rule against the light one, output by output, for (a) no optional input, (b) 80,000 with a reason, (c) `withCloseNote` true. Only outputs built from those two rules may differ; list them. Add one control with a wrong expectation and show it fails.

## Part 3 · The page: one cut if it pays, the rest reported

- **The one cut:** if Part 1 shows the plan rule's own read of the case costs 300 ms or more, let `SO_caseScreenFacts` hand the rule the case row it already holds (an optional input, as `usual` is handed today), adding to the page's one case query any field the rule needs. If it costs less, leave it and say so.
- **Prove it:** `SO_caseScreenFacts`' whole map, old against new through `validateExpression`, equal on the main case, the escalated demo case, a released demo case and standing case SO-36.
- **Everything else the table shows is reported, not built:** each read of 300 ms or more that the page repeats or does not show, with what cutting it would save and what it would touch. Scott rules on those.

## Part 4 · Time it again

The same table, after. The sail timings again: the dialog three times and one approval. That approval is the one Checks 2 to 5 read.

## Records

**`project.md`,** in place: `SO_planForCase`'s `light` input, what it leaves out and who passes it; node 3; the case-row input if Part 3 built it; the Files line (`.work/p41/`).

**`.work/pm_SO_approvePlanCase.md`:** node 3 as it now stands.

**`BUILD_LOG.md`:** both tables.

**`TODO.md`:** in "What Scott flagged in his browser pass of 2026-12-29", close the speed part with the before and after numbers, and open one item listing the reads reported in Part 3. Update "The case screen takes 3 to 5 seconds to open on the main case" with the page's new times.

## Checks

Through sail. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`, the main case:**

1. **Before approving, the agent's card still shows its three figures** ("If the onward delivery fails", "The borrow costs", "It protects") with the amounts it showed before this prompt.
2. **The dialog opens with every word `prompts/040` left:** the top line, both plan lines, each message's To and Subject, the note's lines.
3. **Put 80,000 in "Shares to borrow":** the second plan line, the subject and the "Borrow" line follow it, and "Why you changed it" shows.
4. **Type a reason and approve.** A fresh read shows "Waiting for Stock Loan Desk…". Read the two messages the approval stored: the note's subject and body and the confirmation are what the dialog showed.
5. **After 60 seconds:** Stock Loan Desk's reply is stored, the case has closed itself, and its close note names 80,000 shares.

**As `sam.supervisor`:**

6. **The escalated demo case** opens and reads with no error, its pane and agent's card as before.

**Last:** Prepare using both again.

## Scott's browser checklist

1. Open the main case and press Approve Plan. Does the dialog open faster than this afternoon?
2. Change the quantity to 80,000, type a reason and approve. Does the page come back faster?

The close-out gives the measured seconds for both, before and after.
