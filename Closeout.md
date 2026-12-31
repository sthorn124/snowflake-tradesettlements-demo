# Closeout — 2026-12-30 — the ticker dropped from the case's record title, on Scott's ruling; the dialogs and the approval measured again

BUILD_LOG session 40. NY is prepared on both, run 131, loaded 6:56 PM ET, main case SO-650 unapproved, escalated SO-651.

**In one paragraph.** The title of `SO Settlement Case` is now the trade id and the case number ("TRD9DEMO01  ·  Case SO-650"), built from the case's own fields, with no query. Measured the way `prompts/043` did: the Approve Plan dialog is drawn in about 1 s where it took 3.4 to 5.1 s, Add Comment in under 0.2 s where it took 2.4 to 4.8 s, and an approval reaches "Waiting for Stock Loan Desk" in 5.35 s where it took 9.37 s. **The submit request got shorter: 4.09 s to 1.30 s.** Four pages read through sail before and after differ in the title and the Cutoff countdown only.

## The seven steps

| # | Step | Result |
|---|---|---|
| 1 | Read the title from NY; stop if it differs from `.work/p43/title_asis.sail` | Equal (record type version 45). No versioned function name is in it |
| 2 | Before the save, read four pages through sail | Kept: the main case SO-645, the escalated case SO-646 and SO-36 as `alex.analyst`; SO-646 as `sam.supervisor` (`.work/p44/checks/t0_*`) |
| 3 | Save the title without the ticker, with the new comment | Saved: version 46. The deployed title is `.work/p44/SO_SettlementCase_title.sail` |
| 4 | Read the title back; read the five actions back | The title equals the saved source and holds no query. Approve Plan's dialog EXTRA_TALL, the other four AUTO, all five MEDIUM_PLUS |
| 5 | Read the four pages again | They differ from step 2 in the title and the Cutoff countdown, one minute on. sail also names each page's in-place links by the title ("➤ <title> / Show the detail"), so those names changed with it. No other line (`t_compare.txt`) |
| 6 | Measure | Below |
| 7 | One table | Below |

## The table

Browser: as `alex.analyst`, 1440 × 800, seconds from the press until the named thing is drawn. sail: as `alex.analyst`, wall time of the command. Main case of run 130 (SO-645). Every reading; none averaged. The middle column is `prompts/043`'s "after" column, taken about half an hour earlier the same evening.

| Step | `prompts/043` "after", ticker in the title | Now, no ticker |
|---|---|---|
| Open the case from the watchlist, sail | 4.59 / 4.35 / 4.77, 7.78, 4.50 / 4.84 / 4.01 | 4.54 / 3.51 / 4.24 |
| Open the case from the watchlist, browser | 5.35 / 4.95, 5.41 / 3.98 | 3.34 / 3.83 |
| ... its request, `GET .../view/summary` | 5.02 / 4.81, 4.93 / 3.83 | 3.16 / 3.66 |
| **Open Add Comment, sail** | 2.72 / 4.77 / 2.43 | **0.17 / 0.18 / 0.17** |
| **Open Add Comment, browser** | 3.12 / 3.16 | **0.16 / 0.13** |
| ... its request, `GET .../actionDialog/<id>` | 2.94 / 3.01 | 0.07 / 0.07 |
| **Open Approve Plan, sail** | 3.91 / 3.80 / 3.38, 4.05, 3.93 / 3.84 / 4.10 | **1.04 / 1.18 / 0.94** |
| **Open Approve Plan, browser** | 4.15 / 4.14, 4.64 / 5.13 | **0.87 / 1.06** |
| ... its request, `GET .../actionDialog/<id>` | 3.72 / 3.63, 4.48 / 4.63 | 0.77 / 0.97 |
| Type 80,000 and leave the field, browser | 0.92 | 1.53 |
| Type the reason and leave the field, browser | 0.08 | 0.09 |
| **"Approve and send both" until "Waiting for Stock Loan Desk", browser** | **9.37** | **5.35** |
| **... the submit, `POST .../actionDialog/<id>`** | **4.09** | **1.30** |
| ... the whole record view again, `GET .../view/summary` | 4.60 | 3.27 |
| ... the page's own re-read, `POST .../view/summary` | 0.34 | 0.33 |

**Did the submit request get shorter? Yes: 4.09 s to 1.30 s,** one reading each. `prompts/041` timed the process's chained steps at about 1.2 s, so the submit is now about the size of those steps, and the 2.5 s or so that `prompts/043` could not place in it was the title's query.

**How much to read into the rest.** The dialogs are solid: five readings each way, browser and sail agreeing. The approval is one reading. The opens of the case are two browser readings against a spread of about a second, so they do not size the gain; `prompts/043`'s title test put it at about 0.4 s. Typing 80,000 took 1.53 s on its one reading against 0.92 s; nothing in the dialog changed.

Also seen, not asked for: left alone after the approval, the page re-read itself in 0.25 and 0.31 s and turned to the closed state with no reload, 50.5 s into the wait. A fresh read through sail as `alex.analyst` then showed "Approved by Alex Analyst · 18:54", "Alex Analyst changed the agent's draft: borrow 80,000, not 100,000." and the close note naming 80,000 shares. That read is also what confirms the browser's account.

Every request of every step: `.work/p44/checks/browser_title.md`.

## What changed, by object

| Object | Version | Change |
|---|---|---|
| `SO Settlement Case` record type | 45 → 46 | The title only: "<trade id>  ·  Case SO-<n>" from the case's own `tradeID` and `caseID`. The ticker, its `SO_dataRef` call and its query are gone. The comment says it is the title from 2026-12-30 by Scott's ruling, and that the ticker's query ran every time a dialog opened |

Nothing else was saved. No interface, rule or process model changed.

## Limits, as kept

- **Prepares:** one, the last (two allowed). Steps 2 to 6 ran on the load `prompts/043` left.
- **The browser** was still signed in as `alex.analyst`; no password was typed and you were not asked.
- **No throwaway object.** No write to any node of `SO_approvePlanCase`. No delete. The runtime server was not called.
- **Nothing in the repo** holds a hostname, cookie, header, token or screenshot; the raw recording stays outside it.

## Deviations

- **The deployed title is a new file,** `.work/p44/SO_SettlementCase_title.sail`, carrying the comment you asked for. `.work/p43/title_test_noquery.sail` is left as the record of the earlier test; the two differ in the comment only.
- **The page was left alone for 75 s after the approval,** to see it still close by itself.
- **The title's read-back went through a helper agent** that wrote the expression to a file; I made the comparison myself.

## Not verified

- **Assign, Escalate and Record Disposition:** not opened. They share the title, and their forms are start forms like Add Comment's.
- **The browser tab's text as a person sees it.** The browser reported the page title "TRD9DEMO01 · Case SO-645 - Settlement Operations".
- **Snowflake-only and Databricks-only loads.** The title no longer depends on the mode.
- **An approval through sail** after the change: one approval was asked for, in the browser.
- **Your own browser.**

## Scott's browser checklist

As `alex.analyst`. Press Prepare first if the console does not read Ready (run 131 stops reading Ready about 8:00 PM ET).

1. **The main case's title** reads "TRD9DEMO01  ·  Case SO-650", with no ticker, and the browser tab starts with the same words.
2. **Press Approve Plan:** seconds until the dialog is drawn. It was 8.5 s for you. Here it is now about 1 s.
3. **Type 80,000 and a reason, press "Approve and send both":** seconds until the pane reads "Waiting for Stock Loan Desk". It was 13 s for you. Here it is now 5.4 s.
4. **Leave the page alone:** the pane turns to the closed state by itself in about a minute.
5. **If either is still several seconds above those:** the Network tab of your browser's developer tools shows which request it is.

The seven looks after `prompts/042` are still owed (`TODO.md`, "Scott's looks after `prompts/042`").

## Rulings needed

None. What is left of a second or more on the case screen is the page open (3.2 to 3.7 s here, paid twice in an approval) and the watchlist (1.8 s); both are in `TODO.md`, reported and not built.

## Promotion candidates

0 new; 1 trigger fired and re-staged with more evidence; 8 carried, not exercised; none promoted.

- **Re-staged at gate 1:** a record type's title expression is evaluated every time one of its record actions opens in a dialog. Now measured on two forms with the title deployed for good, and, on one pair of readings, on the submit as well. Still one record type and one site.

## TODO changes

- **Closed:** "Scott's ruling: does the ticker leave the case's record title?".
- **Changed:** "What still takes a second or more on the case screen" (the figures after the ruling); "Scott's two stopwatch readings after `prompts/043`" (what the session's browser reads now; NY's state); "Scott's looks after `prompts/042`" (NY's state); "The case screen takes 3 to 5 seconds to open on the main case" (the opens after the ruling).

## Other records

- **`.kiro/steering/project.md`,** in place: the title's paragraph under "What the page reads once" now states what the title is, why, and the figures; the list of who reads through `SO_dataRef` no longer names the record title; the Files line for `.work/p44/`.
- **`browser-walkthrough.md`:** read for every mention of a title; it quotes no record title, so nothing was changed.
- **`BUILD_PLAN.md`:** the ruling's line marked done; one open line for what still takes a second or more.
- **`BUILD_LOG.md`:** session 40, with the promotion checkpoint.
- **Scope and identity.** Dev MCP 26.9.35 as `scott.thorn@appian.com`, member of `SO Supervisors`, full scope. sail 26.9.35 as `alex.analyst` and as `sam.supervisor`, each named beside its reading. The browser as `alex.analyst`.
- **Credits and elapsed time:** the session ran in Claude Code, so `credits.py` was not run and `CREDITS.md` is unchanged.
