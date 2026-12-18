# Phase 12, session 20: the case screen says what each box is, and the approval dialog reads as two messages

From Scott's click-through of the main case, 2026-12-17:

- "why is there a seller's reply? reply to what? after looking at the 4 boxes, i realized it's the evidence for the appian triage agent, but it wasn't really clear that those 4 things were informing the agent's recommendation."
- On the Approve Plan dialog: "it's flat and incredibly hard to interpret what's happening here. two separate emails? one long one?"
- On the chat: the suggested question "didn't trigger a response from databricks", and "the chat box is too long".

The approved design for Parts 2 and 3 is `mockups/approve_plan_form.html` (Scott, 2026-12-17: "yes. that mockup is much better."). Run this after `prompts/026`. No script. Scott changes one chat agent himself (Part 5); this session does not wait for it.

## Part 1: the evidence block says what it is

In `SO_caseDetail`, on every case that shows evidence:

- **The heading** "Evidence at triage" becomes "What the agent checked" in ink (`#1B2330`), followed in the muted style by " · N sources · <the agent's run time, as on the card's first line>". N is the number of panes shown.
- **Each pane's small label,** which today repeats the pane's title, becomes the question the pane answers:
  - past cases: "How did cases like this end before?"
  - counterparty history: "How has this counterparty failed before?"
  - risk drivers: "Why did the model flag this trade?"
- Pane titles, findings, lineage boxes and the order stay as they are. The seller's pane is Part 2.

## Part 2: the seller's pane shows the exchange

Frame A of the mockup. On a case that has the pane:

- **Title:** "Appian · Delivery check with the seller".
- **First box, our request** (the case's DELIVERY_REQUEST message): the SYS chip, "We asked" in bold, " · <its sent time> · sent automatically when the case opened"; under it the message's stored subject; then "→ Read our request", which opens its body in place and reads "Hide our request" while open.
- **Second box, the reply:** the EXT chip, "<the reply's sender> replied" in bold, " · <its sent time>"; the finding's headline and detail as now; then "→ Read the reply" and "Hide the reply".
- **Foot line,** muted: "The Appian agent read the reply and built the plan from it." On a case with no plan: "The Appian agent read the reply."
- The pane's lineage box goes: the two boxes now say what it said.

## Part 3: the Approve Plan dialog

Frame B of the mockup, in `SO_approvePlanCaseForm`. The process is not changed, and every word of both messages still comes from `SO_planForCase`.

- **Title** "Approve the plan". Under it, muted: "<instrument name> · <BUY or SELL> <quantity> · <counterparty> · SO-<id>". Then: "Approving does two things. Each one sends one message."
- **Two cards side by side,** each with the Appian-blue top bar:
  1. A "1", then the plan's first line. "SENDS THIS REPLY TO THE SELLER". Tags "External" (the EXT chip's colours) and "Standard reply" (slate). "To" and "Subject" as label and value. The confirmation's body in a white bordered card.
  2. A "2", then the plan's second line. "SENDS THIS REQUEST TO STOCK LOAN". Tags "Internal" (slate), the AI chip, and "Drafted by SO Triage Agent". "To" and "Subject". The note's body as label and value rows: split each line at its first ": ". A line with no label shows whole.
- **Foot,** muted: "Both are sent when you approve and logged under your name. The case closes itself when Stock Loan Desk confirms the borrow." This differs from the mockup's sentence, which predates `prompts/026`.
- **Button:** "Approve and send both".

## Part 4: one date format in the note

The borrow request says "2026-12-19" beside "19 Dec 2026". The agents write dates as `SO_caseContext` gives them, so change the two dates on its SELLER REPLY line to the form "19 Dec 2026". Nothing else in the rule.

## Part 5: the chat

- **Height:** `SHORT_PLUS` on all three chat fields, down from `MEDIUM`.
- **The context line** gains ", fail reason <the display label, lower-cased>" after the desk.
- **In both mode, a new first suggested question** on every case: "Does <counterparty>'s record back up this prediction?" The other suggestions follow as now. Snowflake mode and Databricks mode keep their lists.
- **Scott's part, outside this session:** `agent/ask-agents.md` section 3 has one more exception for that question, so `SO_AskAgentBoth` asks Genie for the prediction and Snowflake's agent for the record. Until he pastes it, the question is answered from Databricks alone.

## Part 6: the score bar fits

The agent card's score bar has 20 cells and is cut off with "…" in a window 1,260 px wide, where about 17 glyphs fit. Give it 10 cells of 10 points with the gate mark after the eighth, filled to the score divided by 10 and rounded down. The number beside it is unchanged.

## Rules

- No Dev MCP write touches nodes 16, 17 or 18 of `SO_triageCase`. This session does not change that model, `SO_approvePlanCase`, the agents or the standing cases.
- Keep everything `prompts/026` built: the next-step strip, the button's place, the refresh.
- Consult the docs before the layout edits (columns in a dialog, the tag and stamp components).
- No new platform logo anywhere.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record the pane, the dialog, the chat and the bar in `project.md`. End with NY prepared on both.

## Checks

1. **Part 4, three Prepares: Snowflake, Databricks, both.** In each, the main case's stored note reads "Needed by: 19 Dec 2026." and holds no "2026-12". The five stories land as before: held, escalated, three released. The 17 standing cases' context equals a copy taken before the change.
2. **The evidence block,** on the main case in each mode and on the escalated case: the heading with the right N, and each label as Part 1 gives it. In a one-platform mode the other platform's name appears nowhere on the screen.
3. **The seller's pane:** both boxes, the request's subject equal to the stored message, both links opening and closing, as the design account.
4. **The dialog:** rendered for the main case, every word of both messages equal to what the old form showed, in the new order. For a case with no plan the button is disabled as before.
5. **Against renders saved before the change:** on the main case only the evidence heading and labels, the seller's pane, the chat's height and welcome, and the score bar changed. On a standing case only the chat's height, its welcome in both mode, and the bar.
6. **The chat's welcome** in each mode: both mode lists the new question first; the other two modes read as before.
7. **Case screen server time,** three reads before and three after.

## Verification

Through sail, where a live session exists. Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the main case shows "What the agent checked · 4 sources", the pane "Appian · Delivery check with the seller" with "We asked" above "<sender> replied", and he opens "Read our request". From the strip he opens the dialog: it reads "Approve the plan", two cards, "Approve and send both". He cancels.
- **`sam.supervisor`:** the same case reads the same.

Scott's browser list:

1. The dialog's two cards sit side by side, and nothing in either is cut off.
2. The chat is about as tall as the two source cards beside it.
3. The score bar shows whole, with the gate mark, and no "…".
4. After pasting section 3 of `agent/ask-agents.md` into `SO_AskAgentBoth`: the new first question lights both source cards and the answer shows in the chat.

Close out as core §10 says. Say first whether the note's dates read "19 Dec 2026" in all three modes.
