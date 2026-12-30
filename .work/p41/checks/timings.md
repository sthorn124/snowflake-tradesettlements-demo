# prompts/041: the timings, before and after

NY, both mode, 2026-12-29 evening ET (2026-12-30 01:20 to 01:50 UTC). Before: run 120, main case SO-595.
After: run 121, main case SO-600 (the same trade, counterparty and settlement dates). Every figure is
three runs in a row, in the order run; nothing is averaged.

## Server time, design account (`testRule` / `testInterface` `diagnostics.durationMs`, ms)

Slowest first, by the before figures.

| What | Before | After |
|---|---|---|
| The case page, `SO_caseDetail` | 6,521 / 4,925 / 4,332 | 5,175 / 4,040 / 3,563 |
| Trade details, `SO_caseMore` alone (given only a case id it reads the page's facts itself) | 3,389 / 3,153 / 3,693 | 2,446 / 3,041 / 2,444 |
| The page's facts, `SO_caseScreenFacts(caseId)` (reads the four row sets itself) | 2,736 / 2,542 / 2,421 | 1,544 / 2,495 / 1,928 |
| The dialog, `SO_approvePlanCaseForm` | 2,608 / 2,858 / 2,405 | 1,928 / 1,402 / 1,422 |
| The plan rule, `SO_planForCase(caseId)` | 2,704 / 1,313 / 2,197 (one earlier run: 1,462) | 1,085 / 1,070 / 893 |
| The plan rule, light (`caseId`, `light: true`), as the dialog and node 3 now call it | not there | 636 / 807 / 708 |
| The plan rule with the mode given (`caseId`, BOTH) | 968 / 880 / 1,046 | 718 / 1,028 / 700 |
| The plan rule with the mode given, light | not there | 705 / 1,092 / 931 |
| The plan rule's read of the case (see the note) | 705 / 951 / 1,033 | 504 / 949 / 795 |
| The plan rule as the page called it (`caseId`, BOTH, `usual` given) | 741 / 722 / 891 | cannot be called alone (see the note) |
| `SO_remediationForCase(caseId, BOTH)` | 362 / 374 / 410 | 633 / 520 / 404 |
| `SO_usualDaysLate` (Diamond Trust, insufficient securities, BOTH) | 103 / 141 / 208 | 142 / 111 / 146 |
| `SO_firstOnwardDelivery` (INS0057, 30 Dec, BOTH) | 156 / 147 / 117 | 107 / 78 / 91 |
| `SO_onwardDeliveries` (INS0057, 30 Dec, BOTH) | 76 / 111 / 77 | 102 / 121 / 121 |
| `SO_pastCases` (Diamond Trust, insufficient securities, BUY) | 21 / 19 / 81 | 22 / 19 / 20 |
| `SO_dataMode()` | 12 / 12 / 9 | 32 / 10 / 14 |
| `SO_penaltyAccrual` (18.8M EUR, equity, 8.1 days) | 2 / 2 / 3 | 2 / 2 / 2 |

Notes.
- **The plan rule's read of the case could not be timed alone.** `now()` holds one value for a whole
  evaluation (an expression that read it before and after the query returned 0 ms), and
  `validateExpression` returns no duration. The figure is the rule on the run's escalated case
  (SO-596 before, SO-601 after), where it returns null straight after that read and one small query
  of the seller's reply.
- **The plan rule as the page calls it now** takes the page's case row (`caseRow`), and a test
  input is a literal, so `testRule` cannot pass one. What it costs now is inside the facts row.
- **`SO_caseMore`'s own read of the recent fails was not timed alone** either. The piece alone, less
  the facts it reads for itself, comes to 0.5 to 1.3 s; that also holds the piece's own drawing.
- **The site ran faster during the after batch.** `SO_planForCase(caseId)` runs the same
  code before and after and read 1.3 to 2.7 s before and 0.9 to 1.1 s after. So a part of every
  after figure is the site, not the change.
- **The first run of the case page is 1 to 1.6 s above the other two,** both times (6,521 against
  4,925 and 4,332; 5,175 against 4,040 and 3,563). `SO_planForCase(caseId)` did the same once
  (2,704). A presenter opens each page once, so the first figure is the one seen.

## The approval's chained steps (process history; initiator `alex.analyst` both times)

| | Before (process 536926065, model 15.0, SO-595) | After (process 54254, model 16.0, SO-600) |
|---|---|---|
| Process start | 01:26:55.28 UTC | 01:48:52.81 UTC |
| Node 3, "Read the case and its plan" | 1,030 ms (start event to complete event) | not read from the history |
| The two messages' `sentOn` (node 5 starts) | 01:26:56.36 (1.08 s after the start) | 01:48:53.81 (1.00 s after the start) |
| Plan Approved event written | 01:26:56.64 | 01:48:53.99 (the event's own timestamp) |
| **Start to the Plan Approved event** | **1.36 s** | **1.18 s** |
| Timer | 45.38 s | (reply stored 46.4 s after the event) |
| Process end | 51.34 s after the start | 51.70 s after the start |

The before column is from `listProcessEvents`; the after column is from `getProcessInstance` and the
stored rows' own times (the messages' `sentOn`, the events' timestamps), read as the design account.

## Through sail as `alex.analyst` (the shell's clock around each command, seconds)

| What | Before | After |
|---|---|---|
| Watchlist, fresh load | 2.49 | 3.54 |
| The main case's page, opened from the watchlist | 6.34 | 5.25 |
| **The Approve Plan dialog, opened three times** | **4.71 / 4.34 / 4.58** (a fourth, for the approval: 4.04) | **4.84 / 4.38 / 4.28** (a fourth: 4.85) |
| The Add Comment dialog on the same case, opened three times (for comparison; nothing submitted) | not run | 3.22 / 2.59 / 2.58 |
| Typing 80,000 into "Shares to borrow" (the plan is built again) | 1.90 | 1.19 |
| Typing the reason | 0.27 | 0.25 |
| **"Approve and send both", to sail's "returned to record view"** | **4.38** | **4.30** |
| **Re-reading the case page after it** | **6.00** | **5.16** (and 5.14 one minute later) |
| Submit and re-read together | 10.38 | 9.46 |

sail's submit does not fetch the record page again, so "the page coming back" is the submit plus a
re-read. A browser does both in one step; what it spends is Scott's to see.
