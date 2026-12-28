# 033 · Phase 12 · The case screen's second layout

Scott approved `mockups/case_screen_v2.html` on 2026-12-28: "yea, let's build it all ... this is a better starting point and we can edit from there." This prompt builds frames A, D and E of that file. Frames B and C are the next two prompts. Build nothing from them here.

The mockup is the layout. Where this prompt gives words, use this prompt's words. Its coloured dots stand for the logos the screen already draws.

## How to work

Scott looks at this in his browser and edits from there. So:

- No before-and-after comparisons, no logo counts, no throwaway `zz` copies to open closed sections.
- A piece with a closed section takes an optional input that opens it on load. Render each new interface once, on the main case, with that input set, so the open branches are the ones evaluated. Render `SO_caseDetail` on three cases of the current run: the main case, a standing case held for review, and a case the agent released. One persona read at the end (last section). That is the whole budget unless something errors.
- Never put a whole interface source into the conversation. Work on the files in `.work/` with a script and read only the line ranges you need. The deployed screen is `.work/p32/SO_caseDetail.sail` (3,167 lines). Its sections: local variables to line 1111; header row 1133; strip 1326; Resolution card 1405; agent card 1534 (WHAT HAPPENED 1597, the decision 1678, what the agent checked 1905, the chat 2290); the lower cards 2515 to 2997; Timing 2998; Activity 3059.

## Part 1 · Split the screen into pieces

Every save of `SO_caseDetail` sends all of it. Split it into five new interfaces:

| New interface | Holds |
|---|---|
| `SO_casePlanCard` | Part 3 |
| `SO_caseEvidence` | Part 4 |
| `SO_caseStory` | Part 5 |
| `SO_caseChat` | Part 6 |
| `SO_caseMore` | Part 7 |

- `SO_caseDetail` stays the record's summary view with the same inputs. It keeps the reads of the case, its events, notes and messages, the page clock, the header row, the strip and the Resolution card. It passes each piece what it needs as inputs.
- A piece runs no query for anything that changes while the page is open: the case, its events, notes, messages, the clock. Those come from `SO_caseDetail`, which already refreshes them (appian-supplemental, `sail/rule-query-stale-in-page`).
- Move a section's local variables into its piece when only that piece reads them.
- The agent card, the chat tray, the Timing card and the Activity card leave `SO_caseDetail`.

## Part 2 · The page

Top to bottom: the header row, the next-step strip, the Resolution card (resolved cases, unchanged), then two columns, the left twice as wide as the right.

- Left: `SO_casePlanCard`, `SO_caseEvidence`, the list of past cases where it opens today, `SO_caseMore`.
- Right: `SO_caseStory`, `SO_caseChat`.

**The header row has four cells.**

1. Identity, as now, with "desk <desk>" in the muted style after the chips.
2. "Counterparty": the counterparty's name. Under it "the seller" on a BUY, "the buyer" on a SELL.
3. "Fail probability", as now. Under it "predicted: <fail reason label, lower-cased>".
4. "Cutoff", as now. On an open case whose cutoff is ahead, the line under it ends "· confirmation takes <lag>, fits" or "· confirmation takes <lag>, does not fit", from the values the Timing card used. A resolved or past-cutoff case shows what it shows today.

The Predicted reason, Value at stake and Auto-release cells are gone.

**The strip.** One change, in `SO_caseNextStep`. In the APPROVE_PLAN state the detail reads "About <borrow cost> of borrow cost protects our <onward value> delivery to <client>." On the main case: "About 372 EUR of borrow cost protects our 18.8M EUR delivery to Vertex Holdings." The screen passes the figures as facts. When one is missing, keep today's sentence. Add the row to the rule's truth table.

## Part 3 · `SO_casePlanCard`

A card with the `#2322F0` bar on top. Type sizes follow the mockup: LARGE for the title, LARGE_PLUS for the three figures. Like the agent card before it, this card is an exception to the rail type rule.

**First line.** As the agent card's first line today: the Appian logo, "Appian agent", the AI chip, the agent's name and run time, and the lane tag on the right. Once a Plan Approved event exists, the tag reads "Approved by <first and last name> · <hh:mm>" in the green tint (`#E3F3EE` on `#115C49`).

**On a case with a plan** (`SO_planForCase` returns one):

- Title: "The plan".
- Lead: "The seller is <short quantity> short, and we deliver all <onward quantity> onward on <onward date, d mmm>." Main case: "The seller is 100,000 shares short, and we deliver all 340,000 onward on 29 Dec."
- Two rows, each a bordered card: a number in a filled `#2322F0` circle, what the step is, and what approving sends.
  1. "Accept the partial delivery" / "<deliverable> of <trade quantity> shares settle on <d mmm yyyy>." Sends: "APPROVING SENDS" / "Our acceptance to <the seller's ops contact>" / "Standard reply · Read it".
  2. "Borrow the other <short quantity, no unit>" / "Covers our delivery to <client> on <d mmm yyyy>." Sends: "APPROVING SENDS" / "A borrow request to Stock Loan Desk" / the AI chip, "Drafted by the agent · Read it".
  "Read it" opens that message's subject and body in place under its row and then reads "Hide it". Closed on load.
- After a Plan Approved event: each number becomes a white check on `#17715B`. "APPROVING SENDS" becomes "SENT <hh:mm>", the message's own time. Row 2, until Stock Loan Desk answers, ends "Waiting for Stock Loan Desk · Read it". After it answers: "SENT <hh:mm> · CONFIRMED <hh:mm>" / "Stock Loan Desk confirmed the borrow" / "<fee> bps a year · Read both", which opens the request and the reply.
- Three figures side by side. Leave out one whose figure is missing.

  | Label | Figure | Line under it | Fill, figure, text |
  |---|---|---|---|
  | IF THE ONWARD DELIVERY FAILS | ~15.2K EUR | penalty, paid by us, at <counterparty>'s usual <N> days late | `#FBEDEA`, `#8E1F18`, `#7A3A32` |
  | THE BORROW COSTS | ~372 EUR | <fee> bps a year over those <N> days | `#E3F3EE`, `#115C49`, `#2F6B5B` |
  | IT PROTECTS | 18.8M EUR | <onward quantity> to <client>, <d mmm> | `#E9F0F8`, `#1F3D63`, `#3D5876` |

  On the book's average the first line ends "at the book's usual <N> days late". On a resolved case the labels read "PENALTY AVOIDED" (in the green of the second tile), "THE BORROW COST" and "IT PROTECTED".
- `SO_planForCase` is the one home for the plan's words. It returns whole sentences today. Add outputs for the pieces this card needs (the step titles and lines, the lead, each figure and its line) and keep every existing output.

**On a case with no plan:**

- Title: "The agent's proposal". On a case the agent released, "The fix".
- Lead: `SO_fixReason`'s sentence. Left out when the rule returns none.
- In place of the two rows: one bordered row with the stored proposed remediation in MEDIUM bold.
- Two figures, each left out when the case has none: "IF IT FAILS", the expected penalty, with "<paid by us | paid by the counterparty>, <`SO_usualDaysLate`'s line>" (the red tile's colours when we pay, `#F5F7FA` with ink when the counterparty pays); and "EACH DAY LATE", the daily accrual, with "CSDR-style accrual". On a resolved case the first label reads "PENALTY AVOIDED" in green.
- An unscored case shows the first line and "Triage has not run on this case yet." and nothing else.

**Foot of the card, every scored case.** A thin line, then:

- the stored decision reason under today's label ("Why held", "Why released", "Why escalated"), as stored;
- "Auto-release score <N>", the ten-cell bar with the gate mark, "releases at <G>", and on the right "Read the full assessment", which opens the stored assessment in place as today.

Gone: the "Proposed remediation" heading with the rule's wording in large type, the "Why this fix" row, the "What it protects" sentences, the large score, and "Approved by" under the plan.

## Part 4 · `SO_caseEvidence`

Shown where the evidence shows today (a scored case that stores findings). Always open.

- Heading: "What the agent checked" (MEDIUM_PLUS bold), then in the muted style "<N> answers, gathered at <agent run hh:mm>, before it proposed the <plan | fix>".
- One card per source, two per row, in this order: the seller's reply, the counterparty's history, past cases, the risk drivers. The platform, product name and logo on a platform card follow the stored `triageDataMode`, as today. In SNOWFLAKE or DATABRICKS mode the history and the drivers are two cards, both with that platform's heading.
- Each card, top to bottom:
  - the source as today ("Appian · Seller's reply", "Snowflake · Cortex Agent"), and on the right a tag, `#ECECFF` on `#2322F0`;
  - the question, SMALL bold muted, as today;
  - the finding's headline with its figure at MEDIUM_PLUS, and the detail under it, as today;
  - a thin line, then where it came from on the left and one link on the right.

  | Source | Tag | Where from | Link |
  |---|---|---|---|
  | Seller's reply | "Sets the quantities" on a case with a plan; no tag otherwise | "<sender>'s reply, <hh:mm>" | "Read the reply": opens the request and the reply in place |
  | Counterparty history | "Sizes the risk" | "From <the settlement history table's name on that platform>" | the counterparty's record, as today |
  | Past cases | "Backs the borrow" on a case with a plan; "Track record" otherwise | "This desk's closed cases" | "See the <N> cases": opens the list, as today |
  | Risk drivers | "Why it was flagged" | "From <the predictions table's name on that platform>" | the prediction's record, as today |

The tags are fixed words per source. The findings are the stored ones, unchanged. The "Where from: asked of ..." lines are gone.

## Part 5 · `SO_caseStory`

A card titled "What happened". One row per step, oldest first: the time ("hh:mm"), a chip, a sentence. Chips are Activity's: SYS, EXT, AI, USR. A row whose fact is missing is left out.

1. SYS · "Case opened. <platform> scored the trade <N>% likely to fail." As built.
2. SYS · "We asked <seller's ops contact> to confirm delivery. Sent automatically." + "Read"
3. EXT · "<sender> replied: <first two sentences of the stored seller finding>" + "Read"
4. AI · "The Appian agent read the reply, checked <N> sources and proposed the plan." Without a reply or a plan: "The Appian agent assessed the case and proposed the fix."
5. AI · on a released case: "The Appian agent released it. No analyst touched it." On a case triage escalated: "Escalated to the supervisor. <stored decision reason>"
6. USR · "<Name> approved the plan. Two messages went out: our acceptance to <seller's ops contact> and the borrow request to Stock Loan Desk." + "Read both". From the Plan Approved event.
7. EXT · "Stock Loan Desk confirmed the borrow." + "Read". From the STOCK_LOAN_REPLY message.
8. On a resolved case: SYS · "The case closed itself as <disposition>." when `SO_caseNextStep`'s state is CLOSED_BY_STOCK_LOAN; USR · "<Name> recorded <disposition>." when a person did.
9. On an open case, a last row on `#FFF7F6` with "Now" for the time, the chip "YOU" when the strip's tag is "Needs you", and one bold sentence by the strip's state: APPROVE_PLAN "Waiting for your approval."; DECIDE, IN_REMEDIATION and CONFIRMED_OPEN "Waiting for you to record the disposition."; WAITING_STOCK_LOAN and CLOSING "Waiting for Stock Loan Desk."; ESCALATED "With the supervisor.", or "Waiting for your decision." for a member of `SO Supervisors`; ASSESSING "The agent is assessing the case."

"Read" opens that message in place under its row. Under the rows: "Full audit trail", which opens today's Activity list under it, unchanged, and then reads "Hide the audit trail". Closed on load.

## Part 6 · `SO_caseChat`

Today's chat with nothing changed in how it runs: the three chat fields by `SO_triageAgentMode()`, their inputs, the welcome text and `outputsSaveInto`.

- Title "Ask the agent". Height as now.
- The platform cards go under the chat and show only once that platform has answered ("Live · hh:mm") or failed to ("No answer · hh:mm"). No "Standing by" cards.
- The chat stays in a column or a card. The docs do not allow it in a side-by-side layout.

**Clickable questions.** Scott: "you absolutely can put clickable questions into the chat...we have built it before." The 26.12 docs describe one way: after an answer the chat shows buttons for a next step, and pressing one sends its label. Before the first message they describe only `welcomeMessage`. Look in docs-search and for a working example on NY (core §3). If the three suggested questions can show as buttons before the first message, build that and take them out of the welcome text. If not, leave the welcome text as it is and say in the close-out what you tried.

## Part 7 · `SO_caseMore`

The three lower cards (trade and counterparty, exposure if fail, recent settlement fails), moved as they are. Above them one line in the muted style: "More on this trade · trade and counterparty, exposure, <counterparty>'s recent fails", then "Show", which reads "Hide" while open. Closed on load.

## Records

- `project.md` holds the current state. Rewrite the bullet "THE AGENT CARD" as the case screen as it now stands: keep every line on what triage stores, `SO_decisionReason`, `SO_fixReason`, the chat agents and the process nodes; replace the lines on the old card's layout, WHAT HAPPENED, the panes, the collapsed line and the chat tray. Change the lines elsewhere that this prompt makes untrue (the header's cells, the Timing card, where Activity sits, the rail type rule's exceptions). Add no dated history of this change there, and no "From `prompts/033`" sentence under "Files in this repo". The build log entry carries both.
- Close out per core §10. Leave NY prepared on both.

## Checks

**One persona read.** As `alex.analyst` through sail, open the main case of the run. The page renders with the plan card and its three figures, the four sources, "What happened" ending in "Waiting for your approval.", and the chat. Report what he sees for the three figures.

**Scott's browser checklist** (not the session's):

1. Main case as Alex: the plan card, the four sources and "What happened" fit without anything cut off or scrolling sideways. The two columns end at about the same height.
2. "Read it" on each step, "Read" in What happened, "Read the reply", "See the 14 cases", "More on this trade" and "Full audit trail" each open and close.
3. Ask a question: the chat answers and the platform cards appear under it.
4. Approve Plan: the tag turns to "Approved by ...", the steps show "SENT", and about 45 seconds later the page shows the confirmation and the close without a refresh.
5. A standing held case, the escalated case and a released case each read sensibly with "The agent's proposal" or "The fix".
6. Prepared on Snowflake only: no Databricks name or logo anywhere on the case.
