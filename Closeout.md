# Closeout — 2026-12-28 — prompts/033: the case screen's second layout, split into five interfaces

The session ran in Claude Code, so `credits.py` was not run and this file has no credits line. The session's context was summarized and the work carried on from the summary.

## Scope and identity

- **Prompt:** `prompts/033-phase12-case-screen-second-layout.md`. `git pull origin main` brought `HEAD` from `3324471` to `fdcd164`.
- **Dev MCP** as `scott.thorn@appian.com` (`SO Users`, `SO Supervisors`, `SO Demo Admins`; not `SO Analysts`): every read, write, render, process run and both Prepares. Full-scope reads.
- **sail:** one liveness check for `alex.analyst`, which answered "Authentication failed" (401). No live session for `alex.analyst`, so the one persona read was skipped; run the login. No other identity stood in.
- **A subagent** rendered four of the five pieces with `testInterface` and nothing else, as the same design account.
- **Not used:** the runtime server, Designer, Agent Studio, any delete, any Snowflake or Databricks path except Appian record types.
- **Preflight:** plan real; design surface present (20 record types on the application); identity read back. Plugin 26.9.35 (`20261207-185142`); 26.9.40 is on the App Market. The bundle's build stamp, the sail pin and the Appian skill's manifest differ from their pins, as in earlier sessions. Every persona sail session was expired; the default `~/.sail` holds an expired session for `fraud.specialist`, not touched.
- **Read:** appian-supplemental `references/interfaces.md` and the relevant entries of `references/expressions.md`; the pack's `references/interfaces.md`, `references/expression-rules.md` and the start of `layouts/columns-layout-instructions.md`; docs-search for `a!cardLayout`, `a!stampField`, `a!horizontalLine` and `a!agentChatField`.

## What changed, by object

| Object | Version | What |
|---|---|---|
| `SO_caseDetail` | 32 → 33 | The reads, a four-cell header, the strip, the Resolution card, and two columns of the five pieces. Same input (`caseId`). 3,167 lines → 755. |
| `SO_caseScreenFacts` (rule, new, `…_650170`) | 1 | One map of the values two or more pieces show. |
| `SO_casePlanCard` (new, `…_650200`) | 2 | The agent's plan or proposal, its figures, and the foot with the score. |
| `SO_caseEvidence` (new, `…_650188`) | 1 | "What the agent checked": one card per source, two per row, and the list of past cases. |
| `SO_caseStory` (new, `…_650194`) | 1 | "What happened", and the full audit trail behind a link. |
| `SO_caseChat` (new, `…_650176`) | 1 | "Ask the agent", with a platform card under it once that platform has answered. |
| `SO_caseMore` (new, `…_650182`) | 1 | The three lower cards behind "Show". |
| `SO_planForCase` | 4 → 5 (6 the description) | New outputs: the lead, the two steps' words, the three figures, and the strip's figures. Earlier outputs unchanged. |
| `SO_caseNextStep` | 4 → 5 (6 the description) | On a plan awaiting approval the detail reads "About 372 EUR of borrow cost protects our 18.8M EUR delivery to Vertex Holdings." |

Frames B and C of the mockup were not built. Nothing was deleted. No process model, record type or agent changed.

## How it works

- **The page:** header row; next-step strip; the Resolution card on a resolved case; then two columns, the left twice the right. Left: plan card, evidence, "More on this trade". Right: "What happened", the chat.
- **The header** has four cells: identity with "desk <desk>"; the counterparty with "the seller" or "the buyer"; fail probability with "predicted: <reason>"; the cutoff, and on an open case "<time> · confirmation takes <lag>, fits" or "does not fit". The Predicted reason, Value at stake and Auto-release cells and the Timing card are gone.
- **Who reads what:** `SO_caseDetail` reads the case, its events, notes, messages and the page clock, and passes them to `SO_caseScreenFacts`. Each piece takes the map that rule returns. No piece queries any of those five, so nothing goes stale on an open page. Each piece with a closed section takes an optional `openAll`, which opens it on load for a test.
- **Generated:** `.work/gen/p33_build.py` writes the six interfaces and the facts rule from the templates in `.work/p33/tpl/` and the version-32 source. It places each old definition in the one piece that reads it, or in the facts rule when two do, and refuses an undefined, doubled or unused local.
- Every word each piece shows is in `project.md`, "The case screen".

## Verified (design account, full scope)

- **All nine sources read back byte for byte equal** to the files in `.work/p33/`.
- **`SO_caseNextStep`:** truth table of 14 rows passes; the control with one wrong expectation fails.
- **Each piece rendered once on the main case (SO-510) with its closed sections open, no error.** The plan card's three figures: **~15.2K EUR** ("penalty, paid by us, at Diamond Trust's usual 8.1 days late"), **~372 EUR** ("30 bps a year over those 8.1 days"), **18.8M EUR** ("340,000 shares to Vertex Holdings, 29 Dec"). The evidence showed four cards and "4 answers, gathered at 17:04, before it proposed the plan". "What happened" had four rows and ended "Now · YOU · Waiting for your approval."
- **The page rendered on three cases, no error:** the main case (SO-510), a standing held case (SO-44: "The agent's proposal", "Treasury funding chase", "confirmation takes 3h 29m, does not fit") and a released case (SO-512: "The fix", "PENALTY AVOIDED ~630 EUR", "The Appian agent released it. No analyst touched it.").
- **NY is prepared on both:** run 104, "Ready to present on Snowflake and Databricks. Loaded today at 5:31 PM by Scott Thorn." Main case SO-515, escalation SO-516, released SO-517, SO-518 and SO-519.

## Not verified, and why

- **The persona read as `alex.analyst`:** no live sail session. What he sees for the three figures is not known; the figures above are the design account's.
- **Everything after an approval** (the "Approved by" tag, "SENT", "CONFIRMED", the later rows of "What happened", the resolved labels on a plan): no case was approved and the prompt's budget has no such render. These branches were saved and never evaluated.
- **An escalated case, an unscored case, a Snowflake-only or Databricks-only case:** not rendered, by the budget.
- **The chat answering, every click, and all geometry:** browser only.

## Browser checklist for Scott

In `TODO.md`, "Browser checks of `prompts/033`". As `alex.analyst`, on run 104 (press Prepare using both first if the console no longer says Ready):

1. The main case fits your width with nothing cut off and no sideways scroll; the plan card's three figures sit side by side; the two columns end about level.
2. Every "Read", "Read it", "Show", "See the 14 cases" and "Full audit trail" link opens and closes its section.
3. The chat answers a suggested question, and a Snowflake card and a Databricks card appear under it afterwards, not before.
4. Approve Plan: the tag turns to "Approved by Alex Analyst · hh:mm", both steps read "SENT hh:mm", and about 45 seconds later the confirmation and the close arrive without a refresh.
5. A standing held case, the escalated case (also as `sam.supervisor`), a released case and a New case read sensibly.
6. A Snowflake-only Prepare shows no Databricks name or logo anywhere on the case screen.

## Deviations from the prompt

- **A sixth object, the rule `SO_caseScreenFacts`.** The prompt names five interfaces; the rule is how each piece is passed what it needs without five calls of twenty inputs.
- **Clickable questions were not built.** `a!agentChatField` refuses `suggestedQuestions`. The clickable questions built on NY before are on `a!dataFabricChatField` (`CPO_leadPortfolioDashboard`), the records chat, which runs no agent. The questions stayed in the welcome text. A ruling is in `TODO.md`.
- **The list of past cases lives at the foot of `SO_caseEvidence`,** not as a separate item of the page; it opens in the same place.
- **The lead says "all" only when the onward quantity is at least the trade's.**
- **On a resolved case with a plan the first figure's line drops "penalty, paid by us,".**
- **"EACH DAY LATE" shows "~161 GBP",** without "/ day". Fixing it after the first render cost one page render beyond the budget.
- **Four piece renders went through a subagent,** to keep their trees out of the session's context.

## Findings

- **NY is on Appian 26.12 and refuses `round(` and `todecimal(`** in new expressions; `round_26r11` and `todecimal_26r9` work. The live sources had already been rewritten by the site's upgrade, so the session built from them and not from the repo's older copies.
- **A description-only `updateExpressionRule` returns the whole expression** unless `expressionFilePath` is passed.

## Promotion candidates

Promotion candidates: 2 new, both staged at gate 1 in `BUILD_LOG.md` (the 26.12 versioned function names; `a!agentChatField` takes no suggested questions); 2 staged carried, neither trigger fired; none promoted. The promotion checkpoint is current through this session's entry.

## TODO changes

- **Added:** "Browser checks of `prompts/033`"; "The persona read of `prompts/033` is owed"; "Clickable suggested questions in the case screen's chat: a ruling is needed"; a Done line for `prompts/033`.
- **Annotated:** "Browser checks of `prompts/032`" (its case-screen checks are replaced); the review-session item (frames A, D and E built).

## BUILD_PLAN.md changes

- `prompts/033` marked done, with Scott's browser checks and the owed persona read under it.
- Added: frame B (`prompts/034`, not written), frame C (`prompts/035`, not written), and the ruling on clickable questions.

## project.md changes

- "THE AGENT CARD" is rewritten as "THE CASE SCREEN": the page, who reads what, the header's four cells, and each of the five pieces word for word. The lines on what triage stores, `SO_decisionReason`, `SO_fixReason`, the chat agents and the process nodes are kept.
- Lines made untrue elsewhere were changed: the rail type rule's exceptions, the Resolution card's place, the Timing card, the Approve Plan action's card lines, the strip's sentence and facts, where the logos are, and the `mockups/` line.
