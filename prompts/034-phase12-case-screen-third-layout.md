# 034 · Phase 12 · The case screen's third layout

Scott reviewed the screen `prompts/033` built ("this is meaningful progress") and asked for changes. `mockups/case_screen_v3.html` holds them. He approved it on 2026-12-28: "yes to 1, 3, and 4. compact row is good for 2." Those are four rulings:

1. The agent's card says "confidence" where it says "auto-release score" today.
2. The evidence is a compact row with "Show the detail".
3. The agent's name on screens is "Trade Settlement AI Agent".
4. The case stores the agent's own sentence on its score, in one new field.

The mockup is the layout. Where this prompt gives words, use this prompt's words. Its coloured dots stand for the logos the screen already draws. Every figure on the screen stays as it is: this prompt moves and relabels, and adds one stored sentence.

## How to work

Scott looks at this in his browser. So:

- No before-and-after comparisons, no logo counts, no throwaway `zz` copies.
- The render budget is the section "Checks". Nothing beyond it unless something errors.
- Never put a whole interface source into the conversation. The six interfaces are generated from the templates in `.work/p33/tpl/` by `.work/gen/p33_build.py`. Copy both to `.work/p34/` and a new generator, change the templates, and read only the line ranges you need. The deployed sources go in `.work/p34/`.
- Before any layout edit, read the docs for the parameters you set (core §5): `a!cardLayout` (`style`, the decorative bar), `a!imageField` (`size`), `a!sideBySideItem` (`width`), `a!agentChatField` (`height`, `showBorder`).

## Part 1 · What triage stores

**One new field.** `scoreReason` on `SO Settlement Case`, EXTRA_LONG_TEXT (a Text field fails on this table's row size; `project.md`, the seller-reply fields). Lane writes 20, 30 and 40 of `SO_triageCase` store `pv!scoreReason` in it, trimmed, on every case. Generate the three Records expressions from `.work/gen/p16_lane_seller.py`: first read each node's expression back and confirm the generator still reproduces it, then add the field. No Dev MCP write touches nodes 16, 17 or 18: read all three back after the writes and confirm their inputs and outputs are as they were.

**`SO_decisionReason` gives Appian's rule on every case.** Today it returns the agent's sentence on an ordinary case. From now it returns the rule that put the case in its lane, and the agent's sentence lives in `scoreReason`. G is the gate as `SO_autoReleaseDisplay` prints it.

| Case | Sentence |
|---|---|
| Held, the plan includes a borrow | "A plan that includes a borrow always needs a person, whatever the score." |
| Held, score under the gate | "A score under G goes to a person." |
| Held, score at or above the gate | unchanged (the two sentences it has) |
| Released | "A score of G or more releases on its own." |
| Escalated, window gone | unchanged |
| Escalated, counterparty default | unchanged |
| Escalated on the agent's own flag | "The agent flagged this case for the supervisor." |

Keep the `scoreReason` input so the nodes' calls still validate; the rule no longer reads it. Node 43's event text does not change.

`SO_caseDetail` reads the new field with the case row, and `SO_caseScreenFacts` hands it to the pieces.

## Part 2 · The name

One constant, `SO_AGENT_DISPLAY_NAME`, Text, "Trade Settlement AI Agent". Every screen that names the agent reads it:

- the agent card's header (Part 4);
- "What happened", its three sentences that say "The Appian agent": "The Trade Settlement AI Agent read the reply, checked <N> sources and proposed the plan." (the count as today), "The Trade Settlement AI Agent assessed the case and proposed the fix.", "The Trade Settlement AI Agent released it. No analyst touched it.";
- the chat's title: "Ask the Trade Settlement AI Agent";
- the Resolution card's "Resolved by" line;
- every "Drafted by SO Triage Agent" (the plan card's message views, the audit trail's, `SO_approvePlanCaseForm`);
- the AI line of `SO_watchlistPreviewRail`.

Leave alone: stored event text, the `closedBy` of past cases, and lower-case "the agent" inside a sentence.

## Part 3 · The page (`SO_caseDetail`)

Top to bottom:

1. **The chevrons**, alone in their card: the `a!milestoneField` as it is, nothing under it.
2. **The header row**, unchanged.
3. **The action pane**, a new card. It shows what the strip's line shows today, from `SO_caseNextStep`, larger:
   - The card's fill and its bar on the left follow the rule's tag: "Needs you" `#FDF1EF` with `#B3261E`; "Nothing needed from you" and "In progress" `#F3F5F8` with `#8793A3`; "Closed" `#E9F6F1` with `#17715B`.
   - Three lines: the tag's words in capitals (SMALL bold, the tag's text colour); the headline (LARGE bold `#1B2330`); the detail (MEDIUM `#454F5C`), left out when empty.
   - The action button sits directly beside those lines, not at the far right: a side-by-side with both items on `MINIMIZE` and the button aligned to the start. The two actions and their settings are today's.
4. **The Resolution card** on a resolved case. Its proposal sentence now reads "Agent proposed <remediation> at confidence N of 100; G or more releases on its own." The verdict after it is unchanged.
5. **Two columns**, 2X and 1X. Left: `SO_casePlanCard`. Right: `SO_caseStory`, then `SO_caseChat`.
6. **Trade details**, `SO_caseMore`, full width (Part 7).

## Part 4 · The agent's card (`SO_casePlanCard`)

A card with the `#2322F0` top bar. Top to bottom:

**Header.** The Appian logo as an image about the height of the name (an `a!imageField` beside the name, where the inline icon is today; pick its smallest `size` that is clearly larger than the inline icon; behind `SO_MARK_USE_LOGO` as today). The name, LARGE bold. On the right, SMALL `#6E7885`: "assessed this case <d mmm hh:mm>". No AI chip, no second name, no lane tag: the name and the run time are the AI attribution now. A thin line under the header.

**The score row.** Two cards side by side, equal width.

- **Left**, fill `#F5F7FA`:
  - "THE AGENT'S CONFIDENCE IN THIS PLAN" (SMALL bold `#6E7885`); "…IN THIS FIX" on a case with no plan.
  - The score, LARGE_PLUS bold in its lane colour, then " of 100" (STANDARD bold `#454F5C`).
  - Today's ten-cell bar with the gate mark, and under it "releases on its own at G" (SMALL `#6E7885`).
  - "**Why this score:** <stored `scoreReason`>" (STANDARD). Left out when the case stores none.
- **Right**, "APPIAN'S RULE" (SMALL bold), a headline (MEDIUM_PLUS bold) and the stored `decisionReason` (STANDARD). The lane is the one `SO_autoReleaseDisplay` gives; do not work it out again.

  | Lane | Headline | Fill, label, headline, sentence |
  |---|---|---|
  | Held, `SO_planForCase` returns a plan | "Held for your approval" | `#FBF0DC`, `#7A5A1E`, `#6B3F00`, `#6B4E16` |
  | Held, no plan | "Held for your review" | the same |
  | Released | "Released with no analyst" | `#E3F3EE`, `#2F6B5B`, `#115C49`, `#2F6B5B` |
  | Escalated | "Escalated to the supervisor" | `#FBEDEA`, `#7A3A32`, `#8E1F18`, `#7A3A32` |

  - A standing case stores no `decisionReason`: the sentence is `SO_autoReleaseDisplay`'s `laneNote` where it has one, and otherwise left out.
- **Once a person has acted.** With a Plan Approved event the right card is the released card's green and its headline reads "Approved by <first and last name> · <hh:mm>"; the left card's score and bar turn `#6E7885`. On a case with status Resolved - Analyst and no approval, both cards are `#F5F7FA` with `#6E7885` text.
- An unscored case shows what it shows today under the new header.

**The plan**, on a case with a plan.

- "The plan" (LARGE bold), then on the same line "one approval does both" (MEDIUM bold `#2322F0`). The lead sentence as today.
- The two steps become two bordered cards side by side with no numbers, and a "+" (LARGE bold `#2322F0`) in a narrow column between them. Each card: the step's title (MEDIUM bold), its line, a thin line, "APPROVING SENDS", what is sent, and the "Read it" line, all as today. "Read it" opens the message inside its own card.
- Under the pair, SMALL `#6E7885`: "Both messages go out the moment you approve."
- After Plan Approved: a green check (`#17715B`) before each title, the "SENT" and "CONFIRMED" lines as today, and no line under the pair.
- The three figures, unchanged.

**A case with no plan** keeps today's title, lead, one bordered row and two figures.

**The evidence**, Part 5, inside this card under a thin line. The foot with "Why held", the score, the bar and "Read the full assessment" is gone: its parts are in the score row and in Part 5.

## Part 5 · The evidence (`SO_caseEvidence`)

`SO_casePlanCard` calls it as its last part. `SO_caseDetail` no longer calls it.

- **Heading line:** "WHAT THE SCORE AND THE PLAN ARE BASED ON" (SMALL bold `#6E7885`; "…THE SCORE AND THE FIX…" with no plan), then "<N> answers, gathered at <hh:mm>" (SMALL `#6E7885`), and on the right the link "Show the detail" / "Hide the detail". Closed on load.
- **Closed:** one row of small cards, one per source, equal widths, in today's order. Each has a top bar in its source's colour and three things: the source line (logo, name in bold, " · " and the product; SMALL); the headline today's card shows, its leading figure at MEDIUM_PLUS and the rest in STANDARD bold; today's tag.
- **Open:** today's full cards, two per row, in place of the row. Under them a link, "Read the agent's written assessment" / "Hide the written assessment", which opens the stored assessment in place. The list of past cases opens under the cards as today.
- A scored case that stores no findings shows no evidence. On such a case the assessment link sits alone at the foot of the agent's card.
- Which platform each card names, and the one-platform rule, are unchanged.

## Part 6 · The chat (`SO_caseChat`)

- One card with the `#2322F0` top bar holds the chat and its platform boxes.
- The chat: title "Ask the Trade Settlement AI Agent", height `MEDIUM`, its own border off. The welcome text, the agents, the input and `outputsSaveInto` are today's.
- Under it, inside the same card and only once a platform has answered the latest question or failed to: "WHERE THE LAST ANSWER CAME FROM · <HH:mm>" (SMALL bold `#6E7885`), then today's box per platform. Each box has a bar on its left in the platform's colour and "Live" or "No answer" on the right; the time is in the heading now.

## Part 7 · Trade details (`SO_caseMore`)

- Always open. The "More on this trade … Show" line is gone. A heading, "Trade details" (MEDIUM_PLUS bold), then the three cards.
- TRADE & COUNTERPARTY (3X) and EXPOSURE IF FAIL (2X) side by side; the recent fails card full width under them. Their contents are today's, except the exposure card.
- **The exposure card says which delivery each penalty is on.** Its items sit one under another:
  1. "Each day this trade settles late" (was "Penalty accrual (CSDR)"): today's figure, then "CSDR-style penalty, paid by us", "… paid by the seller" or "… paid by the buyer" (the counterparty by its side of the trade, as the header names it).
  2. On a case where `SO_failSide` says the fail is theirs and `SO_planForCase` returns a plan: "If we then deliver late to <client>", the plan's first figure in red, then "paid by us, " and the rule's days line. On every other case: "Expected penalty" as today.
  3. "Onward deliveries" and the foot line, as today.

## Records

- `project.md` holds the current state. Rewrite the bullets "THE CASE SCREEN" and "THE NEXT-STEP STRIP" so they describe the screen as it now stands: the page order, the action pane, the agent's card, the evidence row, the chat card, Trade details. Change the lines elsewhere that this prompt makes untrue: the display rule on "confidence" (the case screen's agent card and Resolution card say "confidence"; the watchlist, its panel and the events processes write keep "auto-release score" until a prompt changes them), what `decisionReason` holds, the new field, the name constant, the type exceptions, the mockup list. Add no dated history of this change there and no "From `prompts/034`" sentence under "Files in this repo". The build log entry carries the history.
- `TODO.md`: close the item "The case screen's third layout"; add Scott's browser checklist below as an item; add an item for Scott to rule on "confidence" on the watchlist, its panel and the event text.
- Close out per core §10. Leave NY prepared on both and Ready.

## Checks

This is the whole budget.

1. **`SO_decisionReason`**: a truth table through `validateExpression`, one row per line of Part 1's table, and a control with one expectation wrong that fails.
2. **Prepare on both.** Read the five demo cases' stored `scoreReason` and `decisionReason` in one read and report them.
3. **Renders, as the design account, no error:** `SO_casePlanCard` once on the main case with its closed sections open; `SO_caseMore` once on the main case; `SO_caseDetail` once each on the main case, a released case, the escalated case and standing case SO-44.
4. **After approval.** Approve the plan on the main case: through sail as `alex.analyst` when his session is live, otherwise `SO_approvePlanCase` through `testProcessModel`, and say which. Render `SO_caseDetail` once inside 45 seconds and once after 60. Report the action pane's words, the right card of the score row, and each plan card's "SENT" and "CONFIRMED" lines, both times.
5. **Prepare on both again**, so NY is left Ready with a fresh main case.
6. **One persona read**, when `alex.analyst` has a live sail session: the main case shows the action pane with Approve Plan, the name, the score row and the row of four tiles; the watchlist's panel shows the new name. With no live session, say so and skip it.

**Scott's browser checklist** (not the session's):

1. Main case as Alex: the action pane stands out and its button sits beside the sentence. Nothing is cut off or scrolls sideways.
2. The agent's card: the logo and name read clearly; the two score cards sit side by side; the plan's two halves sit side by side with the "+" between them.
3. "Show the detail" opens the four cards and the written assessment, and "Hide the detail" brings the row back.
4. Ask a question: the answer is not cut off, and the platform boxes appear inside the chat's card.
5. Approve Plan: the pane turns grey, then green about 45 seconds later, without a refresh.
6. Trade details at the foot: three cards, and the exposure card names which delivery each penalty is on.
7. A released case, the escalated case and a standing held case each read sensibly.
8. Prepared on Snowflake only: no Databricks name or logo anywhere on the case.
