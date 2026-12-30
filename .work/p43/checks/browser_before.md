# prompts/043 Part 1: the browser, before any change

Recorded 2026-12-30, 22:37 to 23:10 UTC (5:37 to 6:10 PM in New York), before any object was
changed. NY was prepared on both platforms at 22:37 UTC (run 127); the main case was SO-630
(TRD9DEMO01), awaiting review.

**How it was recorded.** The browser this session drives (Playwright), 1440 x 800, already
signed in as `alex.analyst`; no password was typed, asked for or stored. One script per step
(`.work/gen/p43_record.js.tpl`, written out by `.work/gen/p43_rec.py`): it listens to every
request the page makes, presses the control, waits for the named things to be drawn, and
then waits until the page has made no request and changed nothing for 2 seconds. Times are
seconds after the press, on the browser's clock. "Server wait" is from the request going out
to the first byte coming back; "Duration" is to the last byte. Bytes are of the body as
sent. Each address is cut to its path with the ids replaced: no hostname, cookie, header or
token is in this file.

**The steps.** a: open TRD9DEMO01 from the watchlist. b: open the Add Comment dialog, and
close it without submitting. c: press Approve Plan, until the dialog is drawn. d: type 80,000
and the reason "We already hold 20,000 in inventory", press "Approve and send both", until
the page reads "Waiting for Stock Loan Desk". e: leave the page alone for 75 seconds. a, b
and c were run twice and both runs are given.

## What it shows, in short

| Step | What was pressed | Until drawn (s) | The request that took the time |
|---|---|---|---|
| a, run 1 | TRD9DEMO01 on the watchlist | 4.39 | `GET .../record/<id>/view/summary` 4.09 s, 220 KB |
| a, run 2 | the same | 4.51 | the same request, 4.33 s, 207 KB |
| b, run 1 | Add Comment (in the header's More actions menu) | 3.19 | `GET .../actionDialog/<id>` 2.83 s, 82 KB |
| b, run 2 | the same | 2.64 | the same request, 2.42 s |
| b, closing | Close | 0.05 | `POST .../view/summary` 0.17 to 0.18 s, 137 KB |
| c, run 1 | Approve Plan | 3.64 | `GET .../actionDialog/<id>` 3.38 s, 144 KB |
| c, run 2 | the same | 3.65 | the same request, 3.56 s |
| c, closing | Close | 0.05 | `POST .../view/summary` 0.32 s |
| d, typing 80,000 | Tab out of the field | 0.94 | `POST .../actionDialog/<id>` 0.90 s |
| d, the reason | Tab out of the field | 0.1 | `POST .../actionDialog/<id>` 0.09 s |
| d, submit | Approve and send both | 10.94 | three requests, one after another: `POST .../actionDialog/<id>` 3.61 s (the submit), then `GET .../view/summary` 5.07 s, 351 KB (the whole record view again), then `POST .../view/summary` 1.77 s, 137 KB (the page's own re-read after a record action) |
| d, after it | nothing | | one more `POST .../view/summary`, 1.21 s, starting 12.26 s after the press; the last request ended at 13.47 s |
| e | nothing, for 75 s | | two `POST .../view/summary`, 1.19 s and 1.23 s, 19.4 s and 49.7 s into the wait (30 s apart); the pane read the closed state 51.1 s into the wait, with no reload |

- **The page's own request after the dialog closes took 1.77 s, and the ones it makes by
  itself 1.19 to 1.23 s.** The first is over the 1.5 s that Part 3 names, so Part 3 was built.
- In step e the chevrons read "Approved · 17:43", "Confirmed · 17:44", "Closed · 17:44"
  without a reload, about 67 s after the approval was pressed. A fresh read of the same case
  through sail as `alex.analyst` straight afterwards read the same closed pane
  (`b1_after_close_fresh.txt`).
- On the slow opens the page changed once more about 2 s after the last response (the
  "stopped changing" time), with no request behind it. Not explained.

## Through sail as `alex.analyst`, the same steps, on this machine's clock

Three passes, each from a fresh load of the watchlist. Wall time of the whole `sail` command.

| Step | Pass 1 (s) | Pass 2 (s) | Pass 3 (s) | Files |
|---|---|---|---|---|
| load the watchlist | 2.49 | 2.56 | 2.73 | `b1_wl_*.txt` |
| a: open TRD9DEMO01 | 6.04 | 4.56 | 5.16 | `b1_a_main_*.txt` |
| b: open Add Comment | 2.78 | 2.71 | 2.71 | `b1_b_addcomment_*.txt` |
| b: back, nothing submitted | 0.19 | 0.16 | 0.19 | `b1_b_back_*.txt` |
| c: open Approve Plan | 4.54 | 4.04 | 3.66 | `b1_c_dialog_*.txt` |
| c: back, nothing submitted | 0.17 | 0.17 | 0.18 | `b1_c_back_*.txt` |

**Step d was not run through sail before the change.** One approval uses up one Prepare, and
the prompt allows four: the three approvals went to the browser before, the browser after and
sail after. `prompts/041` measured the same step through sail on 2026-12-29, with the sources
as they were until today: the submit 4.30 s and a fresh re-read of the case 5.16 s
(`.work/p41/checks/timings.md`).

Other opens that day, once each, as `alex.analyst`: the escalated case 4.50 s, SO-36 4.98 s,
the released case TRD9DEMO11 4.48 s, the closed main case 4.78 s. As `sam.supervisor`: the
escalated case 4.04 s, its Record Disposition form 3.19 s.

## The browser's requests, step by step

### Step a, run 1: open TRD9DEMO01 from the watchlist

- What happened is drawn: 4.39 s after the click
- Trade details is drawn: 4.39 s after the click
- the page stopped changing 6.22 s after the click (last request activity 4.22 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.08 | 0.08 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 4.08 | 4.09 | 0 | 219793 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.14 |  | 0.00 | 0 | (cached) |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.15 |  | 0.00 | 0 | (cached) |

### Step b, run 1: open the Add Comment dialog

- the dialog frame is there: 0.84 s after the click
- the form is drawn: 3.19 s after the click
- the page stopped changing 4.89 s after the click (last request activity 2.85 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.03 | 2.82 | 2.83 | 0 | 81990 |

### Step b, run 1: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.35 s after the click (last request activity 0.19 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.03 | 0.15 | 0.17 | 612 | 137030 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.06 | 0.06 | 1043 | 17479 |

### Step c, run 1: press Approve Plan

- the dialog frame is there: 0.81 s after the click
- Approve and send both is drawn: 3.64 s after the click
- the page stopped changing 5.44 s after the click (last request activity 3.40 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 3.37 | 3.38 | 0 | 144064 |

### Step c, run 1: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.38 s after the click (last request activity 0.35 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 0.02 | 0.07 | 0.07 | 847 | 462 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.03 | 0.31 | 0.32 | 612 | 137048 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.04 | 0.12 | 0.12 | 1043 | 17479 |

### Between the runs: back to the watchlist

- the queue is drawn: 1.84 s after the click
- the page stopped changing 3.33 s after the click (last request activity 1.72 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.02 | 0.10 | 0.10 | 0 | 21841 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A | fetch | 200 | 0.03 | 1.67 | 1.69 | 0 | 176810 |

### Step a, run 2: open TRD9DEMO01 from the watchlist

- What happened is drawn: 4.51 s after the click
- Trade details is drawn: 4.51 s after the click
- the page stopped changing 5.17 s after the click (last request activity 4.48 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.08 | 0.08 | 0 | 21841 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 4.32 | 4.33 | 0 | 206766 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A | fetch | 200 | 0.78 | 1.65 | 1.67 | 879 | 176796 |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.47 | 0.00 | 0.00 | 0 | (cached) |
| 5 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.47 | 0.00 | 0.00 | 0 | (cached) |

### Step b, run 2: open the Add Comment dialog

- the dialog frame is there: 0.84 s after the click
- the form is drawn: 2.64 s after the click
- the page stopped changing 4.63 s after the click (last request activity 2.45 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.03 | 2.41 | 2.42 | 0 | 81990 |

### Step b, run 2: close the dialog without submitting

- the dialog is gone: 0.03 s after the click
- the page stopped changing 0.34 s after the click (last request activity 0.20 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.16 | 0.18 | 612 | 137029 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.02 | 0.06 | 0.06 | 1043 | 17479 |

### Step c, run 2: press Approve Plan (this dialog stays open for step d)

- the dialog frame is there: 0.81 s after the click
- Approve and send both is drawn: 3.65 s after the click
- the page stopped changing 5.62 s after the click (last request activity 3.57 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 3.53 | 3.56 | 0 | 144055 |

### Step d, part 1: type 80,000 in "Shares to borrow" and leave the field

- Why you changed it is drawn: 1.33 s after the click
- the page stopped changing 0.98 s after the click (last request activity 0.93 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.03 | 0.90 | 0.90 | 875 | 37014 |

### Step d, part 2: type the reason and leave the field

- the page stopped changing 0.14 s after the click (last request activity 0.12 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.03 | 0.09 | 0.09 | 901 | 38807 |

### Step d, part 3: press "Approve and send both"

- the dialog is gone: 10.94 s after the click
- the page reads Waiting for Stock Loan Desk: 10.95 s after the click
- the page stopped changing 11.28 s after the click (last request activity 13.47 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.03 | 3.61 | 3.61 | 908 | 3211 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 3.67 | 5.03 | 5.07 | 0 | 351471 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 3.67 | 0.06 | 0.06 | 1043 | 17479 |
| 4 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 8.76 | 1.74 | 1.77 | 1386 | 136797 |
| 5 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 9.40 | 0.03 | 0.04 | 1570 | 462 |
| 6 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 10.57 | 0.03 | 0.03 | 1035 | 462 |
| 7 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 12.26 | 1.19 | 1.21 | 1047 | 136159 |

### Step e: leave the page alone for 75 seconds

- the page stopped changing 51.22 s after the click (last request activity 50.88 s)
- first read "Waiting for Stock Loan Desk to confirm the borrow": 0.3 s
- first read "the case closed itself": 51.1 s
- first read "CONFIRMED": 51.1 s

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 19.36 | 1.17 | 1.19 | 1047 | 136176 |
| 2 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 46.48 | 0.03 | 0.03 | 236 | 462 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 49.65 | 1.21 | 1.23 | 1047 | 147637 |

## Part 2: the title, on SO-36 (TRD026800)

The title as is reads "TRD026800 — ENGI FP  ·  Case SO-36": the ticker comes from a query the
title expression runs (`.work/p43/title_asis.sail`). The test title read "TRD026800  ·  Case
SO-36" from the case's own fields, with no query (`.work/p43/title_test_noquery.sail`). The
title was then put back exactly and read back equal (record type version 43, then 44 with the
test, then 45 as it was).

| | Title as is | Test title, no query |
|---|---|---|
| sail, open the case, three times (s) | 6.38 / 5.20 / 4.59 | 4.31 / 4.22 / 4.21 |
| sail, open Add Comment, three times (s) | 2.42 / 2.68 / 2.73 | 0.18 / 0.17 / 0.17 |
| browser, open the case: until drawn (s) | 4.36 (`GET .../view/summary` 4.24 s) | 3.92 (the same request, 3.78 s) |
| browser, open Add Comment: until the form is drawn (s) | 2.61 (`GET .../actionDialog/<id>` 2.51 s) | 0.22 (the same request, 0.10 s) |

sail files: `p2_asis_case_*.txt`, `p2_asis_addcomment_*.txt`, `p2_test_case_*.txt`,
`p2_test_addcomment_*.txt`. The browser's requests:

### SO-36, title as is: open TRD026800 from the watchlist

- What happened is drawn: 4.36 s after the click
- Trade details is drawn: 4.36 s after the click
- the page stopped changing 5.03 s after the click (last request activity 4.33 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.08 | 0.08 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 4.22 | 4.24 | 0 | 165003 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.33 | 0.00 | 0.00 | 0 | (cached) |

### SO-36, title as is: open Add Comment

- the dialog frame is there: 0.81 s after the click
- the form is drawn: 2.61 s after the click
- the page stopped changing 4.62 s after the click (last request activity 2.53 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 2.51 | 2.51 | 0 | 81986 |

### SO-36, title as is: close the dialog

- the dialog is gone: 0.04 s after the click
- the page stopped changing 0.34 s after the click (last request activity 1.78 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.13 | 0.14 | 608 | 101391 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.05 | 0.06 | 1043 | 17479 |
| 3 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 1.75 | 0.03 | 0.03 | 1004 | 462 |

### SO-36, test title (no query): open TRD026800 from the watchlist

- What happened is drawn: 3.92 s after the click
- Trade details is drawn: 3.93 s after the click
- the page stopped changing 4.60 s after the click (last request activity 3.80 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.07 | 0.08 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 3.77 | 3.78 | 0 | 164900 |

### SO-36, test title (no query): open Add Comment

- the dialog frame is there: 0.22 s after the click
- the form is drawn: 0.22 s after the click
- the page stopped changing 0.43 s after the click (last request activity 0.12 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 0.09 | 0.10 | 0 | 81985 |

### SO-36, test title (no query): close the dialog

- the dialog is gone: 0.03 s after the click
- the page stopped changing 0.33 s after the click (last request activity 0.15 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.12 | 0.14 | 608 | 101408 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.02 | 0.05 | 0.06 | 1043 | 17479 |
