# 043 · Phase 12 · Where the seconds go, and the cuts the record supports

Run after `prompts/042`.

Scott timed his browser on 2026-12-30, on the main case in both mode: **8.5 s** from pressing Approve Plan to the dialog being drawn, and **13 s** from "Approve and send both" to the case page being back. Through sail the same two steps took 4.3 to 4.8 s and 9.5 s. His ruling that day: the approval stays in its dialog, and "there's something in our design that is causing this. the platform can handle it."

Later that day, after `prompts/042`, the build session's own browser drew the same dialog 3.9 to 5.2 s after the click (five readings, runs 125 and 126). So part of his 8.5 s may be his browser and not the site; Part 1 says which. The Approve Plan dialog has had a fixed height since then (EXTRA_TALL, record type version 43).

This prompt records where the browser's seconds go, request by request. Then it makes the cuts the record supports. Then it records again.

**Nothing on a screen changes.** **No copy of platform data is stored:** what the page reads, it holds only while it is open.

## What the source shows (read by the planning chat; not yet measured in a browser)

1. **Every refresh of the case page runs every platform read again.** The page's facts (`local!ctx`) are one call of `SO_caseScreenFacts`, and that call depends on the case row, the events, the notes, the messages and the clock. When any of them refreshes, the whole rule runs again: the case with its trade, instrument, counterparty and prediction fields, `SO_usualDaysLate`, `SO_onwardDeliveries`, `SO_remediationForCase`, `SO_planForCase` with `SO_firstOnwardDelivery`, and after it `SO_caseMore`'s recent fails. That happens after a record action, after a note from the chat, and every 30 seconds while a plan waits for Stock Loan Desk. An approval changes none of those reads. It changes four Appian tables.
2. **The record's title runs its own platform query** (an `a!queryRecordByIdentifier` on the case, for the ticker) wherever Appian draws the record's header. Nobody has timed it. The Add Comment dialog, whose form reads nothing, takes 2.6 s to open through sail.
3. **One read is made twice.** The page calls `SO_remediationForCase`, which reads the case and the onward deliveries a second time. (The dialog's second read of the case went with its grey line in `prompts/042`.)

## How to work

- **Budget:** the recordings in Parts 1 and 5, the timings in Part 2, the comparisons through `validateExpression`, and the sail reads in Checks. No throwaway `zz` objects.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: `.work/p42/` (what `prompts/042` deployed, and the case screen's templates), with `.work/p41/` and the older folders for what it left alone. Put what this prompt deploys in `.work/p43/`, and build the case screen from a copy of `.work/gen/p42_build.py`.
- Work in both mode. **An approval uses up the main case,** so Prepare using both before each recording. At most four Prepares, the last one leaving NY ready.
- **No Dev MCP write touches any node of `SO_approvePlanCase`.**
- This changes how the page reads, not what it shows. If a part cannot be done without changing what a screen shows, stop and say so.

## Part 1 · Record the browser, before any change

**The browser.** Use the Playwright MCP's browser tools in this session. Set the window to 1440 × 800, the size `prompts/042` measured at. Read the site's hostname from the sail session file's `hostname` field with the one-line extractor and open the site. If that window is not already signed in as `alex.analyst`, stop and ask Scott to sign in there. Never type, ask for or store a password. If the tools are not in this session, or the sign-in cannot be done, say so, skip the browser recordings, and go on with sail and server timings alone.

**What to record for each step:** the seconds from the click until the page has stopped changing, and every request the browser made in that time. For each request: its path with the hostname, the query string and any id taken out, its start in seconds after the click, its duration, and its response size. The browser's own resource-timing entries hold these.

**The steps,** on a freshly prepared main case:

| Step | What |
|---|---|
| a | From the watchlist, open TRD9DEMO01 |
| b | Open the Add Comment dialog, then close it without submitting |
| c | Press Approve Plan, until the dialog is drawn |
| d | Put 80,000 and a reason, press "Approve and send both", until the page reads "Waiting for Stock Loan Desk" |
| e | Leave the page alone for 75 seconds: each request it makes by itself, and whether the pane reaches the closed state with no reload |

Run a, b and c twice. A first run far above the second is a finding: report both, and do not average.

**Through sail as `alex.analyst`,** steps a to d with the shell's clock, as `prompts/041` did.

Save both as `.work/p43/checks/browser_before.md`. **No hostname, cookie, header or token goes in any file.**

**Say in the close-out, in plain words, where the 8.5 and the 13 seconds go:** which requests, how long each took, and what each one is (the dialog's form, the process, the page's refresh, the record's header, or something else).

## Part 2 · The title, tested and put back

On standing case SO-36, with the title as it is: through sail as `alex.analyst`, open the case three times and open its Add Comment dialog three times. In the browser, the same once each.

Then set the record's title to an expression that reads only the case's own fields (the trade id and the case number) and runs no query. Repeat the same timings.

**Then put the title back exactly as it was, and read it back equal.** Read the record type's five actions back too: Approve Plan's dialog height is still EXTRA_TALL and the other four are still AUTO. Report both sets of numbers. Scott rules on whether the ticker leaves the title.

## Part 3 · A refresh reads nothing from the platforms

**Build this part if** Part 1 shows the page's own request after the dialog closes (step d), or a request the page makes by itself (step e), taking 1.5 s or more. If both took less, do not build it, and say so. If Part 1 had no browser, build it.

- **Read once, when the page opens:** everything that comes from a Snowflake or Databricks record type. That is the case's trade, instrument, counterparty and prediction fields, the usual days late, the onward deliveries and the first onward delivery, what the remediation needs, and the recent fails. The data mode and the past cases may be read once too.
- **Hold those in page variables that do not run again:** no `refreshAfter`, no interval, and `refreshOnReferencedVarChange` false.
- **Read on every refresh, as today:** the case's own fields, the events, the notes people wrote, the messages and the clock. The case query that refreshes names no field of a related record.
- `SO_caseScreenFacts` and `SO_planForCase` take what was read once as inputs and, given it, run no query against a platform. Given a case id alone, each reads everything itself, as today.
- Everything worked out from the status, the approval, the messages and the clock still follows a refresh: the chevrons, the pane, the plan's cards, "What happened", the Resolution card, the countdown.

**Prove it three ways:**

1. **From the source:** list every query a refresh can reach, with its record type. None is one of the ten platform record types.
2. **What the screens show:** sail's listing of the main case, the escalated demo case, a released demo case and SO-36, taken before this part and after it. They differ only in text the clock drives.
3. **In the browser, in Part 5:** after the approval, with no reload, the page reads what a fresh sail read of the same case reads.

## Part 4 · The read made twice

- **The page:** the remediation's text and its straight-through code come from what the page already holds (the fail reason, the direction, the onward count), through `SO_remediationForReason`. No second read of the case or of the onward deliveries.
- **Prove it** through `validateExpression`: old against new, equal on the main case, the escalated demo case, a released demo case, SO-36 and a standing case whose fail reason is a counterparty default. Add one control with a wrong expectation and show it fails.
- `SO_recordDispositionCaseForm` and `SO_triageCase` keep `SO_remediationForCase` as it is.

## Part 5 · Record again

Prepare using both. Repeat Part 1's steps a to e in the browser and a to d through sail. Save as `.work/p43/checks/browser_after.md`, and give one table in the close-out: each step, before and after.

## Reported, not built

Every request in Part 1 or Part 5 that takes 1 s or more and that Parts 3 and 4 do not remove: what it is, what causes it if the source shows it, and what cutting it would touch. **Above all, whatever the browser spends that sail does not.**

## Records

- **`project.md`,** in place: how the case page reads (what is read once, what refreshes), the new inputs of `SO_caseScreenFacts` and `SO_planForCase`, and the Files line (`.work/p43/`).
- **`BUILD_LOG.md`:** both recordings and the title's two sets of numbers.
- **`TODO.md`:** update "What Scott flagged in his browser pass of 2026-12-30" (item 7) and "The case screen takes 3 to 5 seconds to open on the main case" with the numbers; close "Where the rest of the Approve Plan time goes"; open one item for what "Reported, not built" lists, and one for Scott's ruling on the title.

## Checks

Through sail. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`:**

1. **The main case before approving** reads word for word as it did at the start of this prompt, text the clock drives aside.
2. **The dialog** reads word for word as `prompts/042` left it.
3. **Put 80,000 in "Shares to borrow":** the second plan line, the subject and the "Borrow" line follow it, and "Why you changed it" shows. Type a reason and approve. A fresh read shows "Waiting for Stock Loan Desk…", and the two stored messages are what the dialog showed.
4. **After 60 seconds** the case has closed itself and its close note names 80,000 shares.
5. **SO-36 and one released demo case** read as before.

**As `sam.supervisor`:**

6. **The escalated demo case** reads as before, and its Record Disposition form opens with the words it had.

**In the browser as `alex.analyst`, if Part 1 had one:**

7. **After the approval in Part 5, with no reload,** the pane turns to "Waiting for Stock Loan Desk…" and then to the closed state by itself.

**Last:** Prepare using both.

## Scott's browser checklist

With a stopwatch, on a freshly prepared main case:

1. Press Approve Plan. Stop when the dialog is drawn. It was 8.5 s.
2. Put 80,000 and a reason, press "Approve and send both". Stop when the page is back. It was 13 s.
