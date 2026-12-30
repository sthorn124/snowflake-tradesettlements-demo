# prompts/043 Part 5: the browser, after the change

Recorded 2026-12-30, 23:13 to 23:35 UTC (6:13 to 6:35 PM in New York), with `SO_caseDetail` 46,
`SO_caseScreenFacts` 9, `SO_planForCase` 12, `SO_caseMore` 5 and `SO_casePlatformFacts` 1 saved. The
same browser, window size (1440 x 800), account (`alex.analyst`), scripts and steps as
`browser_before.md`. No hostname, cookie, header or token is in this file.

Three loads, all on both platforms: run 128 (23:11 UTC, main case SO-635) for the browser's steps a to e
and sail's steps a to c; run 129 (23:20 UTC, SO-640) for sail's step d; run 130 (23:27 UTC, SO-645), the
load NY was left on, for a second set of opens with nothing submitted.

## Before and after

Browser times are seconds from the press until the named thing is drawn; sail times are the wall time of
the whole `sail` command as `alex.analyst`. Every reading is given; none is averaged.

| Step | Before | After |
|---|---|---|
| a. Open TRD9DEMO01 from the watchlist, browser | 4.39 / 4.51 | 5.35 / 4.95 (run 128), 5.41 / 3.98 (run 130) |
| ... its one long request, `GET .../view/summary` | 4.09 / 4.33 | 5.02 / 4.81, 4.93 / 3.83 |
| a. The same, sail | 6.04 / 4.56 / 5.16 | 4.59 / 4.35 / 4.77 (run 128), 7.78 (run 129), 4.50 / 4.84 / 4.01 (run 130) |
| b. Open Add Comment, browser | 3.19 / 2.64 | 3.12 / 3.16 |
| ... `GET .../actionDialog/<id>` | 2.83 / 2.42 | 2.94 / 3.01 |
| b. The same, sail | 2.78 / 2.71 / 2.71 | 2.72 / 4.77 / 2.43 |
| c. Open Approve Plan, browser | 3.64 / 3.65 | 4.15 / 4.14 (run 128), 4.64 / 5.13 (run 130) |
| ... `GET .../actionDialog/<id>` | 3.38 / 3.56 | 3.72 / 3.63, 4.48 / 4.63 |
| c. The same, sail | 4.54 / 4.04 / 3.66 | 3.91 / 3.80 / 3.38 (run 128), 4.05 (run 129), 3.93 / 3.84 / 4.10 (run 130) |
| d. Type 80,000, browser (`POST .../actionDialog/<id>`) | 0.90 | 0.92 |
| d. Type the reason, browser | 0.09 | 0.08 |
| **d. "Approve and send both" until the page reads "Waiting for Stock Loan Desk", browser** | **10.94** | **9.37** |
| ... the submit, `POST .../actionDialog/<id>` | 3.61 | 4.09 |
| ... the whole record view again, `GET .../view/summary` (351 KB) | 5.07 | 4.60 |
| **... the page's own re-read after the action, `POST .../view/summary`** | **1.77** | **0.34** |
| ... one more `POST .../view/summary` | 1.21, starting 12.26 s after the press | none in the 11.8 s recorded (see the note) |
| d. The last request ended | 13.47 s after the press | 9.16 s after the press |
| **e. The page's own re-reads while it waits, `POST .../view/summary`** | **1.19 and 1.23** | **0.21 and 0.28** |
| e. The pane read the closed state, with no reload | 51.1 s into the wait | 49.0 s into the wait |
| d. Type 80,000, sail | not run | 1.44 |
| d. The submit, sail | not run (`prompts/041`, 2026-12-29: 4.30) | 5.08 |
| d. A fresh read of the case after it, sail | not run (`prompts/041`: 5.16) | 4.20 |
| SO-36: open the case, browser | 4.36 | 3.84 / 4.38 |
| SO-36: open the case, sail | 6.38 / 5.20 / 4.59, 4.98 | 3.79, 4.56 / 3.76 / 4.62 |
| SO-36: open Add Comment, browser | 2.61 | 3.11 |
| SO-36: open Add Comment, sail | 2.42 / 2.68 / 2.73 | 2.60 / 2.94 / 2.98 |

**What changed.** The page's re-read after a record action went from 1.77 s to 0.34 s, and each re-read
the page makes by itself while a plan waits from about 1.2 s to 0.2 to 0.3 s. That is Part 3: those
re-reads no longer ask Snowflake or Databricks anything. The approval, press to "Waiting for Stock Loan
Desk", went from 10.9 s to 9.4 s on one reading each.

**What did not change.** Opening the case and opening either dialog. The readings after are spread from
3.8 to 5.4 s for the case and 3.4 to 5.1 s for the Approve Plan dialog, around the readings before; the
dialog was not touched by this prompt and its readings moved as much as the page's, so the spread is the
site's, not the change's. The submit itself (3.6 and 4.1 s) and the whole record view the browser fetches
after it (5.1 and 4.6 s) are the same work as before.

**Note on the row "one more POST".** The script stops recording when the page has been quiet for 2 s.
Before, the third request was still running at that point and the fourth, at 12.26 s, was caught. After,
the page went quiet at 9.8 s and the recording stopped at 11.8 s, so a request at about 12 s would not
have been recorded. Step e's two requests are 30 s apart (18.8 s and 48.6 s into the wait), as before.

## Check 7, and Part 3's third proof

Step e, on SO-635 with no reload: the page first read "Waiting for Stock Loan Desk to confirm the borrow"
0.3 s into the wait and "the case closed itself" 49.0 s into it. The page's whole text was then saved
and compared with a fresh read of the same case through sail as `alex.analyst` taken straight afterwards
(`a1_after_close_fresh.txt`): all 144 lines sail lists are on the browser's page, word for word
(`a1_browser_vs_sail.txt`).

## Through sail as `alex.analyst`, after

| Step | Run 128, three passes (s) | Run 129 (s) | Run 130, three passes (s) | Files |
|---|---|---|---|---|
| load the watchlist | 2.67 / 2.20 / 2.44 | 2.63 | 2.38 / 2.47 / 2.44 | `a1_wl_*.txt`, `c3_wl.txt` |
| a: open TRD9DEMO01 | 4.59 / 4.35 / 4.77 | 7.78 | 4.50 / 4.84 / 4.01 | `a1_a_main_*.txt`, `c3_main.txt` |
| b: open Add Comment | 2.72 / 4.77 / 2.43 | | | `a1_b_addcomment_*.txt` |
| b: back, nothing submitted | 0.17 / 0.17 / 0.16 | | | `a1_b_back_*.txt` |
| c: open Approve Plan | 3.91 / 3.80 / 3.38 | 4.05 | 3.93 / 3.84 / 4.10 | `a1_c_dialog_*.txt`, `c3_dialog.txt` |
| c: back, nothing submitted | 0.16 / 0.17 / 0.17 | | 0.16 / 0.17 / 0.17 | `a1_c_back_*.txt` |
| d: type 80,000 | | 1.44 | | `c3_qty.txt` |
| d: type the reason | | 0.24 | | `c3_reason.txt` |
| d: "Approve and send both" | | 5.08 (process 536926207, initiator `alex.analyst`) | | `c3_submit.txt` |
| d: a fresh read of the case, at once | | 4.20 | | `c3_fresh_at_once_case.txt` |
| a fresh read 63 to 72 s after the submit | | 3.86 | | `c4_fresh_after_60s.txt` |

The 7.78 s open on run 129 was the first open of the case, about 100 s after the load was pressed. The
first open on run 127 took 6.04 s and on run 128 4.59 s.

## The browser's requests, step by step (run 128, SO-635)

### Step a, run 1: open TRD9DEMO01 from the watchlist

- What happened is drawn: 5.35 s after the click
- Trade details is drawn: 5.35 s after the click
- the page stopped changing 7.12 s after the click (last request activity 5.13 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.09 | 0.09 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 4.99 | 5.01 | 0 | 219783 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 5.12 | 0.00 | 0.00 | 0 | (cached) |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 5.12 | 0.00 | 0.00 | 0 | (cached) |

### Step b, run 1: open the Add Comment dialog

- the dialog frame is there: 0.83 s after the click
- the form is drawn: 3.12 s after the click
- the page stopped changing 5.00 s after the click (last request activity 2.96 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 2.93 | 2.94 | 0 | 81999 |

### Step b, run 1: close the dialog without submitting

- the dialog is gone: 0.04 s after the click
- the page stopped changing 0.34 s after the click (last request activity 0.26 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.20 | 0.24 | 612 | 137047 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.07 | 0.07 | 1043 | 17480 |

### Step c, run 1: press Approve Plan

- the dialog frame is there: 0.82 s after the click
- Approve and send both is drawn: 4.15 s after the click
- the page stopped changing 5.79 s after the click (last request activity 3.73 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 3.70 | 3.72 | 0 | 144062 |

### Step c, run 1: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.22 s after the click (last request activity 0.21 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 0.02 | 0.03 | 0.03 | 847 | 462 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.03 | 0.16 | 0.18 | 612 | 137020 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.06 | 0.06 | 1043 | 17479 |

### Between the runs: back to the watchlist

- the queue is drawn: 1.91 s after the click
- the page stopped changing 3.33 s after the click (last request activity 1.80 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.08 | 0.08 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A | fetch | 200 | 0.03 | 1.75 | 1.76 | 0 | 176811 |

### Step a, run 2: open TRD9DEMO01 from the watchlist

- What happened is drawn: 4.95 s after the click
- Trade details is drawn: 4.95 s after the click
- the page stopped changing 5.62 s after the click (last request activity 4.92 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.11 | 0.12 | 0 | 21841 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.02 | 4.78 | 4.81 | 0 | 206756 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A | fetch | 200 | 1.56 | 1.71 | 1.73 | 879 | 176779 |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.91 | 0.00 | 0.00 | 0 | (cached) |
| 5 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 4.91 | 0.00 | 0.00 | 0 | (cached) |

### Step b, run 2: open the Add Comment dialog

- the dialog frame is there: 0.83 s after the click
- the form is drawn: 3.16 s after the click
- the page stopped changing 5.06 s after the click (last request activity 3.03 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 3.00 | 3.01 | 0 | 81998 |

### Step b, run 2: close the dialog without submitting

- the dialog is gone: 0.04 s after the click
- the page stopped changing 0.34 s after the click (last request activity 0.19 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.16 | 0.17 | 612 | 137038 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.06 | 0.06 | 1043 | 17480 |

### Step c, run 2: press Approve Plan (this dialog stays open for step d)

- the dialog frame is there: 0.81 s after the click
- Approve and send both is drawn: 4.14 s after the click
- the page stopped changing 5.67 s after the click (last request activity 3.64 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 3.61 | 3.62 | 0 | 144071 |

### Step d, part 1: type 80,000 in "Shares to borrow" and leave the field

- Why you changed it is drawn: 1.31 s after the click
- the page stopped changing 0.96 s after the click (last request activity 0.93 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 0.92 | 0.92 | 875 | 37020 |

### Step d, part 2: type the reason and leave the field

- the page stopped changing 0.11 s after the click (last request activity 0.09 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 0.08 | 0.08 | 901 | 38814 |

### Step d, part 3: press "Approve and send both"

- the dialog is gone: 9.37 s after the click
- the page reads Waiting for Stock Loan Desk: 9.37 s after the click
- the page stopped changing 9.82 s after the click (last request activity 9.16 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 4.09 | 4.09 | 908 | 3211 |
| 2 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 3.02 | 0.03 | 0.03 | 1570 | 462 |
| 3 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 4.12 | 4.55 | 4.60 | 0 | 351488 |
| 4 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 4.12 | 0.11 | 0.11 | 1043 | 17480 |
| 5 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 8.74 | 0.33 | 0.34 | 1386 | 136786 |
| 6 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 9.11 | 0.03 | 0.03 | 1035 | 462 |

### Step e: leave the page alone for 75 seconds

- the page stopped changing 49.23 s after the click (last request activity 48.88 s)
- first read "Waiting for Stock Loan Desk to confirm the borrow": 0.3 s
- first read "the case closed itself": 49.0 s
- first read "CONFIRMED": 49.0 s

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 18.79 | 0.20 | 0.21 | 1047 | 136148 |
| 2 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 46.67 | 0.03 | 0.03 | 236 | 462 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 48.60 | 0.26 | 0.28 | 1047 | 147625 |

## A second set of opens, nothing submitted (run 130, SO-645)

### Run 130. Step a, run 1: open TRD9DEMO01 from the watchlist

- What happened is drawn: 5.41 s after the click
- Trade details is drawn: 5.42 s after the click
- the page stopped changing 7.04 s after the click (last request activity 5.04 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.07 | 0.07 | 0 | 21841 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 4.89 | 4.93 | 0 | 219803 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 5.04 | 0.00 | 0.00 | 0 | (cached) |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 5.04 | 0.00 | 0.00 | 0 | (cached) |

### Run 130. Step c, run 1: press Approve Plan

- the dialog frame is there: 0.82 s after the click
- Approve and send both is drawn: 4.64 s after the click
- the page stopped changing 6.55 s after the click (last request activity 4.50 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 4.46 | 4.48 | 0 | 144042 |

### Run 130. Step c, run 1: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.23 s after the click (last request activity 0.22 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 0.02 | 0.03 | 0.03 | 847 | 462 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.03 | 0.18 | 0.19 | 612 | 137049 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.05 | 0.05 | 1043 | 17479 |

### Run 130. Between the runs: back to the watchlist

- the queue is drawn: 1.87 s after the click
- the page stopped changing 3.33 s after the click (last request activity 1.73 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.02 | 0.08 | 0.08 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A | fetch | 200 | 0.03 | 1.68 | 1.70 | 0 | 176828 |

### Run 130. Step a, run 2: open TRD9DEMO01 from the watchlist

- What happened is drawn: 3.98 s after the click
- Trade details is drawn: 3.99 s after the click
- the page stopped changing 4.64 s after the click (last request activity 3.95 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.11 | 0.11 | 0 | 21841 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 3.81 | 3.83 | 0 | 206768 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 3.94 | 0.00 | 0.00 | 0 | (cached) |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 3.94 | 0.00 | 0.00 | 0 | (cached) |

### Run 130. Step c, run 2: press Approve Plan

- the dialog frame is there: 0.81 s after the click
- Approve and send both is drawn: 5.13 s after the click
- the page stopped changing 6.69 s after the click (last request activity 4.64 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 4.62 | 4.63 | 0 | 144024 |

**c_close (run 2)**

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.21 s after the click (last request activity 0.20 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 0.02 | 0.03 | 0.03 | 847 | 462 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.03 | 0.16 | 0.18 | 612 | 137050 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.06 | 0.06 | 1043 | 17478 |

## SO-36 (TRD026800) after the change, the title as it is

Read from the script's own summaries; the raw rows of the first three were not kept (a later script
cleared them before they were saved).

| Step | Until drawn (s) | The request |
|---|---|---|
| open the case, first | 3.84 | `GET .../view/summary` 3.67 s, 165 KB |
| open Add Comment | 3.11 | `GET .../actionDialog/<id>` 2.98 s, 82 KB |
| close the dialog | 0.03 | `POST .../view/summary` 0.18 s, 101 KB |
| open the case, second | 4.38 | `GET .../view/summary` 4.06 s, 179 KB, while the watchlist's own 30-second refresh (1.72 s) was still running |
