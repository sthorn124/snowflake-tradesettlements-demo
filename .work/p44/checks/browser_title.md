# The record title without the ticker: the measurements

Recorded 2026-12-30, about 23:52 to 23:56 UTC (6:52 to 6:56 PM in New York), after the title of
`SO Settlement Case` was saved without its query (record type version 46). The way `prompts/043`
measured: the same browser (Playwright, 1440 x 800, signed in as `alex.analyst`; no password typed),
the same scripts and steps, and sail as `alex.analyst`. Run 130 (both platforms, loaded 23:27 UTC),
main case SO-645. No hostname, cookie, header, token or screenshot is in this file.

Browser times are seconds from the press until the named thing is drawn. sail times are the wall time
of the whole `sail` command. Every reading is given; none is averaged. "After `prompts/043`" is that
prompt's "after" column (`.work/p43/checks/browser_after.md`), taken about half an hour earlier the same
evening with the ticker still in the title.

| Step | After `prompts/043`, ticker in the title | Now, no ticker |
|---|---|---|
| Open the case from the watchlist, sail | 4.59 / 4.35 / 4.77, 7.78, 4.50 / 4.84 / 4.01 | 4.54 / 3.51 / 4.24 |
| Open the case from the watchlist, browser | 5.35 / 4.95, 5.41 / 3.98 | 3.34 / 3.83 |
| ... its one long request, `GET .../view/summary` | 5.02 / 4.81, 4.93 / 3.83 | 3.16 / 3.66 |
| **Open Add Comment, sail** | 2.72 / 4.77 / 2.43 | **0.17 / 0.18 / 0.17** |
| **Open Add Comment, browser** | 3.12 / 3.16 | **0.16 / 0.13** |
| ... `GET .../actionDialog/<id>` | 2.94 / 3.01 | 0.07 / 0.07 |
| **Open Approve Plan, sail** | 3.91 / 3.80 / 3.38, 4.05, 3.93 / 3.84 / 4.10 | **1.04 / 1.18 / 0.94** |
| **Open Approve Plan, browser** | 4.15 / 4.14, 4.64 / 5.13 | **0.87 / 1.06** |
| ... `GET .../actionDialog/<id>` | 3.72 / 3.63, 4.48 / 4.63 | 0.77 / 0.97 |
| Type 80,000 and leave the field, browser (`POST .../actionDialog/<id>`) | 0.92 | 1.53 |
| Type the reason and leave the field, browser | 0.08 | 0.09 |
| **"Approve and send both" until the page reads "Waiting for Stock Loan Desk", browser** | **9.37** | **5.35** |
| **... the submit, `POST .../actionDialog/<id>`** | **4.09** | **1.30** |
| ... the whole record view again, `GET .../view/summary` (351 KB) | 4.60 | 3.27 |
| ... the page's own re-read after the action, `POST .../view/summary` | 0.34 | 0.33 |
| The last request of the approval ended | 9.16 s after the press | 5.03 s after the press |
| The page's own re-reads while it waits | 0.21 and 0.28 | 0.25 and 0.31 |
| The pane read the closed state, with no reload | 49.0 s into the wait | 50.5 s into the wait |

**The submit request got shorter: 4.09 s to 1.30 s,** one reading each. `prompts/041` timed the
process's chained steps at about 1.2 s, so the submit is now about the size of those steps. The 2.5 s
or so that `prompts/043` could not place in the submit was the title's query.

**The dialogs:** Add Comment is drawn in under 0.2 s and Approve Plan in about 1 s, in the browser and
through sail alike.

**Opening the case:** 3.3 and 3.8 s in the browser against 4.0 to 5.4 s. `prompts/043` found the open
moving by about a second from one reading to the next, so two readings do not size the gain; its title
test put it at about 0.4 s.

**Typing 80,000** took 1.53 s on its one reading against 0.92 s. Nothing in the dialog changed; one
reading.

The other opens taken on the same load after the save, through sail, once each: the escalated case
3.45 s as `alex.analyst` and 3.79 s as `sam.supervisor`; SO-36 4.38 s. A fresh read of the main case
after it closed: 3.39 s.

**Who approved, and that it closed:** a fresh read through sail as `alex.analyst` after the wait
(`m_fresh_after_close.txt`) reads "Approved by Alex Analyst · 18:54", "Alex Analyst changed the agent's
draft: borrow 80,000, not 100,000." and the note "Closed automatically when Stock Loan Desk confirmed
the borrow of 80,000 shares, under the plan approved at 18:54."

sail files: `m_wl_*.txt`, `m_a_main_*.txt`, `m_b_addcomment_*.txt`, `m_b_back_*.txt`,
`m_c_dialog_*.txt`, `m_c_back_*.txt`.

## The browser's requests, step by step

### Step a, run 1: open TRD9DEMO01 from the watchlist

- What happened is drawn: 3.34 s after the click
- Trade details is drawn: 3.35 s after the click
- the page stopped changing 5.29 s after the click (last request activity 3.29 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.08 | 0.08 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 3.13 | 3.16 | 0 | 219674 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 3.29 | 0.00 | 0.00 | 0 | (cached) |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 3.29 | 0.00 | 0.00 | 0 | (cached) |

### Step b, run 1: open the Add Comment dialog

- the dialog frame is there: 0.16 s after the click
- the form is drawn: 0.16 s after the click
- the page stopped changing 2.13 s after the click (last request activity 0.09 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 0.06 | 0.07 | 0 | 81987 |

### Step b, run 1: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.34 s after the click (last request activity 0.19 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.16 | 0.17 | 612 | 137050 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.05 | 0.05 | 1043 | 17479 |

### Step c, run 1: press Approve Plan

- the dialog frame is there: 0.86 s after the click
- Approve and send both is drawn: 0.87 s after the click
- the page stopped changing 0.87 s after the click (last request activity 0.79 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 0.75 | 0.77 | 0 | 144032 |

### Step c, run 1: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.22 s after the click (last request activity 0.21 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 0.02 | 0.03 | 0.03 | 847 | 462 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.03 | 0.17 | 0.18 | 612 | 137041 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.06 | 0.06 | 1043 | 17479 |

### Between the runs: back to the watchlist

- the queue is drawn: 1.94 s after the click
- the page stopped changing 3.33 s after the click (last request activity 1.82 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.02 | 0.08 | 0.09 | 0 | 21841 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A | fetch | 200 | 0.03 | 1.77 | 1.79 | 0 | 176801 |

### Step a, run 2: open TRD9DEMO01 from the watchlist

- What happened is drawn: 3.83 s after the click
- Trade details is drawn: 3.83 s after the click
- the page stopped changing 4.46 s after the click (last request activity 3.77 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.01 | 0.09 | 0.09 | 0 | 21842 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 0.01 | 3.65 | 3.66 | 0 | 206656 |
| 3 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 3.76 | 0.00 | 0.00 | 0 | (cached) |
| 4 | GET /suite/rest/a/content/latest/<id>/custom/<id> | image | 200 | 3.76 | 0.00 | 0.00 | 0 | (cached) |

### Step b, run 2: open the Add Comment dialog

- the dialog frame is there: 0.13 s after the click
- the form is drawn: 0.13 s after the click
- the page stopped changing 0.42 s after the click (last request activity 0.08 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 0.07 | 0.07 | 0 | 81988 |

### Step b, run 2: close the dialog without submitting

- the dialog is gone: 0.05 s after the click
- the page stopped changing 0.34 s after the click (last request activity 0.23 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 0.02 | 0.19 | 0.21 | 612 | 137050 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 0.03 | 0.06 | 0.06 | 1043 | 17479 |

### Step c, run 2: press Approve Plan (this dialog stays open for step d)

- the dialog frame is there: 0.81 s after the click
- Approve and send both is drawn: 1.06 s after the click
- the page stopped changing 1.20 s after the click (last request activity 0.98 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | GET /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.02 | 0.95 | 0.96 | 0 | 144023 |

### Step d, part 1: type 80,000 in "Shares to borrow" and leave the field

- Why you changed it is drawn: 1.82 s after the click
- the page stopped changing 4.62 s after the click (last request activity 1.54 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 1.53 | 1.53 | 875 | 36993 |

### Step d, part 2: type the reason and leave the field

- the page stopped changing 0.12 s after the click (last request activity 0.09 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 0.09 | 0.09 | 901 | 38786 |

### Step d, part 3: press "Approve and send both"

- the dialog is gone: 5.35 s after the click
- the page reads Waiting for Stock Loan Desk: 5.35 s after the click
- the page stopped changing 5.70 s after the click (last request activity 5.03 s)

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/record/latest/<id>/actionDialog/<id> | fetch | 200 | 0.01 | 1.30 | 1.30 | 908 | 3211 |
| 2 | GET /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/record/<id>/view/summary | fetch | 200 | 1.33 | 3.21 | 3.27 | 0 | 351400 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/nav | fetch | 200 | 1.33 | 0.06 | 0.06 | 1043 | 17479 |
| 4 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 4.62 | 0.32 | 0.33 | 1386 | 136807 |
| 5 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 4.98 | 0.03 | 0.03 | 1035 | 462 |

### After it: the page left alone for 75 seconds

- the page stopped changing 50.73 s after the click (last request activity 50.36 s)
- first read "Waiting for Stock Loan Desk to confirm the borrow": 0.3 s
- first read "the case closed itself": 50.5 s
- first read "CONFIRMED": 50.5 s

| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |
|---|---|---|---|---|---|---|---|---|
| 1 | POST /suite/rest/a/logging/latest/usage/flush | fetch | 204 | 15.86 | 0.03 | 0.03 | 332 | 462 |
| 2 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 19.62 | 0.23 | 0.24 | 1047 | 136160 |
| 3 | POST /suite/rest/a/sites/latest/settlement-ops/page/p.hDGI5A/recordType/i-RyzQ/record/<id>/view/summary | fetch | 200 | 50.05 | 0.29 | 0.31 | 1047 | 147645 |
