# Closeout — 2026-12-28 — prompts/034b: layout fixes to the case screen from Scott's browser review, and the agent is "Fail Prevention AI Agent"

The six layout fixes of `prompts/034b` are on NY, and the agent's name on every screen is "Fail Prevention AI Agent". All seven checks in the prompt passed. NY is prepared on both and read Ready (run 107, loaded 11:09 PM ET; main case SO-530). What is left is Scott's browser checklist: a session sees parameters and words, never a shape. `prompts/035` was not started.

The session ran in Claude Code. `credits.py` was not run, so there is no credits or elapsed-time line. The context was summarized once and the work carried on from the summary.

## Scope and identity

- **Dev MCP**, as `scott.thorn@appian.com`: every read, write, render, process read and the Prepare. Read back at close-out: a member of `SO Supervisors` (so its reads are full scope); `sam.supervisor` is a member and `alex.analyst` is not. The full group readback of the preflight (nesting, `SO Demo Admins`) was not made this session.
- **sail, as `alex.analyst`** (`~/.sail-alex.analyst`, live; `SO Analysts`, desk EQ_FLOW): read the watchlist and the main case SO-525, opened the Approve Plan dialog and submitted it. One write. The process it started (536925899) read back with `initiator` `alex.analyst`.
- **sail, as `sam.supervisor`** (`~/.sail-sam.supervisor`, live): listed the site's pages, read the watchlist and the escalated case SO-526. No write.
- **Not used:** the runtime server, Designer, Agent Studio, any Snowflake or Databricks path but Appian record types, any delete, a subagent.
- **Prompt:** `prompts/034b-phase12-case-screen-layout-fixes.md`, run message "Agent name: Fail Prevention AI Agent". `git pull origin main` brought `HEAD` from `69a936d` to `ad96d0d`.
- **Preflight:** plan real; design surface present; plugin 26.9.35, build `20261207-185142`, against the pin `20260930-110421` (drift, reported, not acted on; the tool says the App Market has 26.9.40); the repo's `appian-supplemental` equals the installed copy (2026-12-08); both persona sessions live; the default `~/.sail` holds an expired `fraud.specialist` session, not touched. Data mode BOTH. A Prepare had run that day (run 106).
- **Read before the layout edits:** appian-supplemental `SKILL.md` and `references/interfaces.md`; the pack's `SKILL.md`, `columns-layout-instructions.md` and `sidebyside-layout-instructions.md`; the 26.12 docs for `a!recordActionField`, `a!columnsLayout`, `a!columnLayout`, Card Group Layout and `a!richTextDisplayField`. Not read: the supplemental's `references/expressions.md`, the pack's `card-layout-instructions.md` and `interface-generation-checklist.md`.

## What changed on NY

Versions are from readback at close-out. Nothing was created or deleted.

| Object | Version | What |
|---|---|---|
| `SO_AGENT_DISPLAY_NAME` | 1 → 2 | "Fail Prevention AI Agent" (it was "Trade Settlement AI Agent") |
| `SO_planForCase` | 6 → 7 | The two step lines without a year; the borrow-cost tile's line as two lines |
| `SO_caseEvidence` | 3 → 4 | Appian's cards first; open rows; the counterparty on the history headline |
| `SO_casePlanCard` | 4 → 5 | The score row as two columns |
| `SO_caseDetail` | 34 → 35 | The action pane's button under its sentence |

The four sources read back equal to `.work/p34b/`. `SO_caseStory`, `SO_caseChat`, `SO_caseMore` and `SO_caseScreenFacts` were not saved: the new generator wrote them equal to `prompts/034`'s, and they show the new name because they read the constant.

Data: one approval on SO-525 as `alex.analyst`, then a Prepare using both, which replaced run 106 with run 107.

## How the screen reads now

- **The name.** "Fail Prevention AI Agent" in the agent card's header, in the sentences of "What happened", in the chat's title ("Ask the Fail Prevention AI Agent") and in the dialog ("Drafted by Fail Prevention AI Agent"). Stored event text and the past cases' "SO Triage Agent" are unchanged.
- **The action pane.** The three lines, then the button as the pane's last item, aligned to the start: Approve Plan or Record Disposition, the same field for both. A pane with no action is the three lines alone.
- **The score row.** An `a!columnsLayout` of two columns, 2X and 1X, tops aligned, stacked on a phone. Left: the label; one row with the score and, beside it, the bar with "releases on its own at 80" under it; then "Why this score: …" across the box. Right: "APPIAN'S RULE", the headline, the sentence. It is columns because a card group's cards stop at a maximum width and left the right of the card empty. Columns do not level the two boxes' heights.
- **The plan's halves.** "240,000 of 340,000 shares settle on 29 Dec." and "Covers delivery to Vertex Holdings on 30 Dec." The dialog, the messages and the event text keep "29 Dec 2026".
- **The borrow-cost tile.** "~372 EUR", then "100,000 shares at 30 bps a year," and under it "over those 8.1 days", before and after the case is resolved.
- **The evidence.** Closed and open, in the order seller's reply, past cases, counterparty history, risk drivers. Open: four cards are two rows of two (Appian's, then the platforms'); three or two are one row. The history card reads "228" and "settlement fails for Diamond Trust"; the stored finding is unchanged.

## Checks

All as the design account unless a persona is named. One evaluation or render each. Printed results: `.work/p34b/checks/`.

| # | Check | Result |
|---|---|---|
| 1 | `SO_planForCase` on the main case, before (6) and after (7) | 64 outputs; 4 changed as Parts 4 and 5 say; 60 equal |
| 2 | The page on the main case SO-525 | No error. The name in the header, the story and the chat's title, the old name nowhere. The pane's record action field after the lines, no side-by-side. The score row a columns layout of two (2X, 1X). The closed row in the new order with "settlement fails for Diamond Trust" |
| 3 | `SO_caseEvidence`, detail open | SO-525: two rows of two in the new order. SO-526 (escalated): three cards in one row. No error on either |
| 4 | The page on a released case (SO-527) and a held standing case (SO-44) | No error on either. SO-527: a green pane with no button. SO-44: the lines, then Record Disposition |
| 5 | Personas through sail | As `alex.analyst`: the main case shows the name; Approve Plan opened the dialog (not submitted there). As `sam.supervisor`: the escalated case opened and shows the name |
| 6 | After approval, as `alex.analyst` through sail (process 536925899, 53.1 s) | About 5 s after: no error, grey pane "Waiting for Stock Loan Desk to confirm the borrow.", no button. 70 s after: no error, green pane "…the case closed itself as Settled - Borrow Executed.", no button, "Approved by Alex Analyst · 23:07", the tile's two lines under "THE BORROW COST" |
| 7 | Prepare using both | Run 107, pressed 11:08 PM ET. Read through `SO_demoRunState` about two minutes later: "Ready to present on Snowflake and Databricks. Loaded today at 11:09 PM by Scott Thorn." SO-530 Pending Analyst (main), SO-531 Escalated, SO-532 to SO-534 released |

Check 7 read the state through the rule the console reads, not the console page.

## Not verified

- **Geometry, all of it:** where the button sits, whether the two boxes fill the card and end about level, the bar on one line, each plan line on one line, the tiles' heights, the name on one line. Scott's checklist, below.
- **The open page updating itself** after an approval: the two renders were fresh evaluations.
- **The new run's cases** (SO-530 to SO-534) were not rendered; checks 1 to 6 ran on run 106, as the prompt says.
- **A phone or narrow window; a one-platform run; a case a person resolved without an approval; a standing New case; Record Disposition's dialog opened from the pane.**

## Scott's browser checklist

As `alex.analyst`, on the main case (TRD9DEMO01) of run 107. **Its cutoff is about three hours after the 11:09 PM load, so if the console no longer says "Ready to present", press Prepare using both first.** The full wording is in `TODO.md`.

1. The Approve Plan button sits under the pane's sentence at the left edge, and nothing floats.
2. The confidence box and the rule box together fill the card's width. The bar is on one line. Their bottoms are within about a line of each other.
3. Under "The plan", each half's line is one line, and the two halves are the same height.
4. The three tiles each have two lines of small text and are the same height.
5. The closed evidence row reads Appian, Appian, Snowflake, Databricks. "settlement fails for Diamond Trust" takes two lines.
6. "Show the detail": the two Appian cards share the first row, and Snowflake and Databricks share the second.
7. The agent's name fits on one line in the card's header and in the chat's title.
8. After Approve Plan: the pane turns grey and then green by itself, and the score row reads "Approved by Alex Analyst".

Five checks of `prompts/034` that this prompt did not replace are still owed and are a second item in `TODO.md`: the Read links, a chat answer, Trade details, the other cases, a Snowflake-only run.

## Deviations from the prompt

- **The bar has no `preventWrapping`.** The prompt asks for its eleven glyphs on one line. The docs say not to use `preventWrapping` in a side-by-side with a `MINIMIZE` item, and it cuts text off with an ellipsis when it does not fit. The bar is one paragraph in the wider box, so one line is by width: check 2 of the browser list. If it breaks, say so and it is a one-line change.
- **The space above the pane's button** (a standard margin under the lines) is not in the prompt.
- **The descriptions** of `SO_planForCase` and the three interfaces were updated with the change.
- **The full group readback** of the preflight was not made.

## Findings

- **`prompts/034` built the score row as a card group against an entry the supplemental skill already holds** (`sail/cardgroup-levels-heights`: a few narrow cards do not fill a wide row; use columns). The mockup asked for two boxes of equal height, and only a card group levels heights.
- **The 26.12 docs now state the limit** (Card Group Layout, `fillContainer`: cards that cannot fill the container at their maximum width "render at their fixed width. The remaining space stays empty").
- **As `sam.supervisor` the escalated case's red pane has no button:** the rule gives that state no action, and Record Disposition is in the header. It was so before this session.

## Promotion candidates

Promotion candidates: 1 new, staged; 6 staged carried; none promoted.

- **New, staged:** an amendment to `sail/cardgroup-levels-heights`: the two-card case seen on 26.9.35, the 26.12 docs citation, and weighted columns as the working form. The widths are Scott's observation, not a session's measurement. Trigger: his browser check 2.

## Records

- **`project.md`:** the case screen's entries changed in place: the name, the pane's button, the score row and why it is columns, the two step lines, the cost line, the evidence's order and headline, the generator and `.work/p34b/`.
- **`BUILD_LOG.md`:** session 28, with the promotion checkpoint current through it.
- **`BUILD_PLAN.md`:** the `prompts/034b` item marked done, with its browser checks under it; the checks of `prompts/034` struck and the five still owed listed.
- **`TODO.md`:** see the line below.
- **Files:** `.work/gen/p34b_build.py`, `.work/gen/p34b_pageCheck.py`, `.work/p34b/` (sources, templates, the four live sources read before the change, `checks/`). `prompts/035` starts from `.work/p34b/`.

TODO changes: closed "Scott's browser review of the third layout: `prompts/034b`"; struck "Browser checks of `prompts/034`"; added "Browser checks of `prompts/034b`" (eight checks, run 107) and "Browser checks of `prompts/034` that `prompts/034b` did not replace" (five checks).
