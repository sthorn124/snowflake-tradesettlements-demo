# Phase 12, session 10: the short-delivery story, approval and screen

`prompts/016` left the main demo case (story 01, the hero) holding the seller's reply, the short quantity and the agent's draft note to stock loan, with none of it on screen. This session shows it on the case screen and builds the one action that carries the plan out. Scott does nothing before this session. No agent changes, and no script.

No mockup, by the ruling of 2026-12-07: these are additions to a built screen, in its existing patterns.

## Part 1: the plan's words, in one rule

New rule `SO_planForCase`, for one case. It returns nothing unless the case stores a short quantity and a stock-loan note. The form, the screen and the process all read it, so the words have one home. Quantities are worded by `SO_quantityDisplay`, dates read "d mmm yyyy", and the onward date comes from `SO_firstOnwardDelivery`.

| It returns | Words |
|---|---|
| Plan line 1 | "Accept partial delivery: <deliverable> of <trade quantity> settle on <settlement date>." The deliverable is the trade's quantity less the short quantity. |
| Plan line 2 | "Borrow <short quantity> to cover the onward delivery on <onward date>." |
| Note to stock loan | To "Stock Loan Desk". Subject "Borrow request: <ticker>, <short quantity>, needed by <onward date>". Body: the stored `stockLoanNote`, unchanged. |
| Confirmation to the seller | To the counterparty's ops contact name. Subject: the seller's reply's subject. Body below. |
| Event text | "Plan approved: accept partial delivery of <deliverable> and borrow <short quantity> for the onward delivery on <onward date>. Sent to Stock Loan Desk and <ops contact name>." |

```text
<ops contact name>,

Thank you. We have switched our instruction to allow partial settlement (PART), so the <deliverable> you can deliver will settle on <settlement date>.

Please deliver the remaining <short quantity> as soon as you can, and tell us when you have a firm date.

Our reference: <trade id>

Settlement Operations
```

## Part 2: the Approve Plan action

1. **An eighth event type, "Plan Approved".** If the Dev MCP cannot add it, stop and give Scott the Designer step.
2. **Process model `SO_approvePlanCase`**, input `caseId`, built as `SO_recordDispositionCase` is, with every flow chained.
   - It writes nothing unless the case exists, its status is Pending Analyst, and the rule returns a plan.
   - It writes the two messages to `SO Case Message`: kinds `STOCK_LOAN_NOTE` and `SELLER_CONFIRMATION`, `SENT`, from "Settlement Operations", `sentBy` the person, `sentOn` the time of the write.
   - It writes the Plan Approved event under the person, with the rule's text.
   - It sets the status to In Remediation. It changes nothing else on the case.
3. **Form `SO_approvePlanCaseForm`**, in the pattern of the four action forms. Everything on it is read-only.
   - Title bar "Approve Plan". "Case", as the other forms show it.
   - "On approval", then the two plan lines.
   - "To Stock Loan Desk", the AI chip with "Drafted by SO Triage Agent", then the note.
   - "To <ops contact name>", then the confirmation.
   - One button: "Approve and send".
4. **Record action "Approve Plan"** on `SO Settlement Case`. Visible when the status is Pending Analyst and the case stores a short quantity and a note. Security and dialog as Record Disposition's, read back from it. It does not join the header's shortcuts: it belongs to the plan on the card.

## Part 3: the case screen (`SO_caseDetail`)

1. **The plan, in the agent card's decision part**, under "Why held". Shown on any case the rule returns a plan for.
   - Label "The plan", then the two plan lines.
   - A link, "Read the draft note to stock loan", opens the note in place, as "Read the full assessment" does. The opened note carries the AI chip and "Drafted by SO Triage Agent · <run time>".
   - The Approve Plan action as a button, while the action is visible.
   - Once a Plan Approved event exists, the button's place reads "Approved by <first and last name> · <d mmm hh:mm>", from that event, and the link reads "Read the note sent to stock loan".
   - After the submit the page shows the new state without a manual refresh.
2. **A third evidence pane, "Appian · Seller's reply"**, on a case that stores `sellerFinding`. It is the first pane in the row, before the platform panes, with the card's own bar colour and no logo.
   - The finding is labelled "Seller's reply" and parsed as the other findings are: first sentence the headline, leading figure large, the rest the detail line.
   - Lineage box: "LINEAGE · read by the Appian agent", then "Message from <fromName> · <d mmm hh:mm>", then a link, "Read the message", which opens the reply's body in place.
3. **Messages are Activity entries**, in time order with the events and notes. Each has a "Read message" link that opens its body under the entry. An opened stock-loan note also says "Drafted by SO Triage Agent".

   | Message | Chip | Title | Line under it |
   |---|---|---|---|
   | Sent by a process | SYS | Message sent | "To <toName>: <subject>" |
   | Received | EXT, a new neutral chip | Message received | "From <fromName>: <subject>" |
   | Sent by a person | USR, with the name | Message sent | "To <toName>: <subject>" |

   The Plan Approved entry sits above the two messages it sent.
4. **The chat's suggested questions**, on a case that stores `sellerFinding`: "How late has <counterparty> delivered when it was short of shares?" comes first, then the two that lead today. Other cases keep their three.
5. **The "Predicted reason" tooltip** reads "The fail reason this case was opened with." It names no platform: the value is the case's own.

## Rules

- No write to `SO_triageCase`. Do not change an agent, the watchlist, the Supervisor page, `SO_resetRun` or any rule `prompts/016` built.
- Docs search before the layout work and before placing the action on the card (core §5).
- The 17 standing cases are not edited.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. `SO_planForCase` on the three demo cases and three standing cases: only the main case returns a plan. Its quantities, dates, ticker and names equal the data. Report its words in full.
2. Break the guard: start `SO_approvePlanCase` on the escalated demo case and on a standing case. Neither run writes a message, an event or a status.
3. Prepare using Snowflake, then Databricks, then both. After each, render the main case as the design account and list the card's words. Snowflake and Databricks mode show two panes and name the other platform nowhere. Both mode shows three.
4. The other two demo cases, one open standing case and one resolved standing case: no plan, no seller pane, no message entry. Apart from the tooltip, each renders as version 23 did.
5. If a Prepare's main case has no plan, change nothing. Report the three stored fields word for word.

## Verification

Run the persona checks through sail where the start-up report shows a live session for that persona. Otherwise they join Scott's list. Run `sam.supervisor`'s first: `alex.analyst`'s use up the main case.

- **`sam.supervisor`, prepared on both, reading only:**
  - The main case shows the plan, the seller pane and the Approve Plan button.
  - The escalated and straight-through cases show none of the three.
  - The Supervisor page loads.
- **`alex.analyst`, prepared on both, on the main case:**
  - The plan's two lines read as check 1 reported them. The draft note opens with its four labelled lines.
  - The seller pane's headline is "240,000 of 340,000 shares will be delivered."
  - Activity lists "Message sent" for the request and "Message received" for the reply, and each opens.
  - Approve Plan opens the form with both messages. "Approve and send" submits.
  - A fresh read shows status "In remediation", "Approved by Alex Analyst", and no button.
  - Activity now lists Plan Approved and two "Message sent" entries under Alex Analyst.
  - The header offers Record Disposition, Escalate and Add Comment.
  - Record Disposition with "Settled - Borrow Executed" resolves the case, and the Resolution card reads "Accepted as proposed."
  - Read the approval's process through the Dev MCP: its initiator is `alex.analyst`.

Scott's browser list:

1. Both mode: the three panes sit in one row and nothing is cut off.
2. The Approve Plan dialog reads well, and the page shows the new state after it closes.
3. The chat: ask the first suggested question on the main case. Say whether an answer shows in the chat and whether the source card fills.
4. Activity in the rail with a message opened.

Close out as core §10 says. Say first whether the approval ran end to end as `alex.analyst`, and whether every Prepare ended Ready.
