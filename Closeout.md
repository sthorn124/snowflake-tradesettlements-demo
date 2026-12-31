# Closeout — 2026-12-30 — prompts/045: what Scott flagged in his browser that evening

BUILD_LOG session 41. NY is prepared on both, run 132, loaded 8:43 PM ET, main case SO-655 unapproved, escalated SO-656. Ready lasts until about 9:48 PM ET.

**In one paragraph.** All five changes to the case screen are built and every check passed. One of the prompt's two fallbacks was taken: at LARGE the instrument's name pushed the trade strip 20.6 px below the "Needs you" pane, so the name is one size smaller (MEDIUM_PLUS) and the strip ends 13.4 px below. That is still 1.4 px over the prompt's 12 px limit; the prompt allows nothing further, so it is left for Scott's eye.

## The five changes

| Part | What Scott asked | What the screen shows now |
|---|---|---|
| 1 | The ticker is nowhere, and the name needs to stick out | "B  Bayer AG  BAYN GY  ·  BUY 340,000 shares  ·  18.7M EUR": the name biggest, in bold ink; the ticker in bold grey; the rest in dark grey |
| 2 | The first three lines of the assessment have no label | They are one row labelled "Case facts", one sentence a line. The label is display only; the stored text is unchanged |
| 3 | Both chat buttons the same color | Both solid |
| 4 | "Edit the wording" is too long | "Edit", on one line with "Drafted by Fail Prevention AI Agent" |
| 5 | Use the space under "Exposure if fail" to make it legible | Each item is a label, a large figure and a line, with a thin line between items. "Onward deliveries" reads "1 in the next 2 cycles" / "A fail on this trade may cascade.", or "None in the next 2 cycles" / "A fail stays contained to this settlement." |

## Measured in a browser (Part 6)

As `alex.analyst`, 1440 × 800, main case. No password was typed.

| Look | Result |
|---|---|
| Strip, name at LARGE | One line; the strip ends 20.6 px below the pane. Over 12 px, so the fallback was taken |
| Strip, name at MEDIUM_PLUS (as deployed) | One line; 13.4 px below. It was 6 px before this prompt |
| Trade details | The exposure card is 340.4 px tall, the card beside it 344.5; it ends 4.1 px above. Every figure on one line. No fallback |
| Dialog | "Drafted by Fail Prevention AI Agent" and "Edit" on one line |

## Checks

| # | As | Check | Result |
|---|---|---|---|
| 1 | `alex.analyst`, sail | Main case, line one as worded; every other strip line as before | Pass |
| 2 | `alex.analyst`, sail | Assessment rows: "Case facts" (3 sentences), "Cortex", "Seller", "Past cases". Joined without "Case facts" they equal the stored 851 characters | Pass |
| 3 | `alex.analyst`, sail | SO-36: one row, "Case facts", 4 sentences, equal to the stored 660 characters | Pass |
| 4 | `alex.analyst`, sail | Exposure card on the main case, all three items | Pass |
| 5 | `alex.analyst`, sail | A case with no onward deliveries: SO-36. Also SO-656 as `sam.supervisor` | Pass |
| 6 | `alex.analyst`, sail | "Edit" turns Why and Term into fields; Reset turns them back; left without submitting | Pass |
| 7 | `sam.supervisor`, sail | SO-656: "B  British American Tobacco PLC  BATS LN  ·  BUY 640,000 shares  ·  19.6M GBP" | Pass |
| 8 | design account, render | `SO_caseChat` with a stand-in answer: both buttons SOLID | Pass |
| 9 | design account | The console's state is Ready; the main case is not approved | Pass |

After the name's size changed, the main case and the escalated case were read again: only the Cutoff countdown differs. The evidence is in `.work/p45/checks/` (`results.txt`, `part6_browser.txt`, `source_diffs.txt` and the sail outputs).

## What changed, by object

| Object | Version | Change |
|---|---|---|
| `SO_caseDetail` | 46 → 48 | The strip's line one (47 had the name at LARGE) |
| `SO_casePlanCard` | 10 → 11 | The "Case facts" row |
| `SO_caseChat` | 7 → 8 | The second button SOLID |
| `SO_approvePlanCaseForm` | 8 → 9 | The link "Edit" |
| `SO_caseMore` | 5 → 7 | The exposure card (7 is the description only) |

The deployed sources were read back and equal `.work/p45/`'s. No query was added. `SO_planForCase` did not change.

## Worth knowing

- **Two solid buttons** go against Appian's own design guidance (one solid button on an interface). Scott's ruling wins; it is noted in `project.md`.
- **The onward line's color** (dark grey, as the other lines) is the session's choice; the prompt names the figure's colors only.
- **The automated Chrome was held by an earlier session's process.** Scott closed its window, which did not free it, and then approved ending that one process. The browser this session opened was closed at the end.

## Not verified

- **The two buttons on a real chat answer.** The prompt asked for the render.
- **The exposure card's height for a supervisor.** A supervisor sees one more line at its foot ("Diamond Trust's 87 past fails …"), so the card may end below the one beside it. The browser is signed in as `alex.analyst`, who does not see that line.
- **Other window sizes,** and Snowflake-only or Databricks-only loads (nothing changed reads the mode).

## Deviations

- **80,000 was typed in the dialog before Reset** (check 6): the Reset link shows only once something differs from the draft. Nothing was submitted.
- **One Prepare at the start:** the main case left by the last session had been approved.

## Scott's browser checklist

As `alex.analyst`, main case TRD9DEMO01. Press Prepare first if the console does not read Ready.

1. **The strip:** the name stands out, "BAYN GY" beside it reads well, and the box is still close enough to level with "Needs you" (13 px lower; it was 6).
2. **Trade details:** the EXPOSURE IF FAIL card is easy to read.
3. **The chat:** ask "Does Diamond Trust's record back up this prediction?" The two buttons under "USE THIS ANSWER" are the same color.
4. **As `sam.supervisor` or your own account,** the same exposure card with its extra last line: say if it hangs well below the card beside it.

## Rulings needed

None. If 13 px looks out of line, the next step is the name at MEDIUM, told apart by weight and color only.

## Promotion candidates

1 found, listed; 9 carried, not exercised; none promoted.

- **Staged at gate 1:** a Playwright MCP browser profile stays locked by a Chrome process that has no window left (macOS). Trigger: the next session that finds the profile held.

## TODO changes

- **Closed:** "What Scott flagged in his browser on the evening of 2026-12-30".
- **Added:** "Scott's looks after `prompts/045`".

## Other records

- **`.kiro/steering/project.md`,** in place: the strip's line one and its measured gap, the "Case facts" row, the two buttons, the "Edit" link, the exposure card and its type (outside the rail type rule by Scott's ruling of 2026-12-30), where the next change to the case screen starts from, and the Files line for `.work/p45/`.
- **`browser-walkthrough.md`:** steps 3, 4 and 7 and reference C18.
- **`BUILD_PLAN.md`:** `prompts/045` done; one open line for Scott's looks.
- **`BUILD_LOG.md`:** session 41, with the promotion checkpoint.
- **Scope and identity.** Dev MCP 26.9.35 as `scott.thorn@appian.com`, member of `SO Supervisors`, full scope. sail 26.9.35 as `alex.analyst` and `sam.supervisor`. The browser as `alex.analyst`. The runtime server was not called; nothing was deleted by hand.
- **Credits and elapsed time:** the session ran in Claude Code, so `credits.py` was not run and `CREDITS.md` is unchanged.
