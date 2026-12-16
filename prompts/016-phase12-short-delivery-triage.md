# Phase 12, session 9: the short-delivery story, triage half

Scott gave the go on 2026-12-16 (`BUILD_PLAN.md`, Phase 12, "The short-delivery story"). The main demo case (story 01, the hero) becomes a Bayer purchase whose seller comes up short on shares we have already sold on. Appian asks the seller to confirm delivery, the seller replies in free text, and the triage agent reads the reply. This session builds everything up to what triage stores. The next prompt builds the Approve plan action and the screen.

Before this session Scott did two things:

- Ran `snowflake/simulate-reset-procedures.sql`, `snowflake/verification-summary.sql` and `databricks/bayer-isin.sql`.
- Changed the three triage agents in Agent Studio from `agent/triage-seller-reply.md`: new instructions and three new outputs, `sellerFinding` (Text), `shortQuantity` (Integer) and `stockLoanNote` (Text).

## Part 0: check Scott's steps landed

1. Read instrument `INS0057` through `SO Instrument` and `SO Databricks Instrument`. Both must show ISIN `DE000BAY0017`, an equity in EUR. If either does not, stop and say so.
2. Read Diamond Trust's (`CP0023`) failed settlements for insufficient securities through both settlement history record types. Report the count and the average days late to one decimal place.
3. Save `SO_caseContext` for the 17 standing cases, for check 1.

## Part 1: the two changed demo trades, on the Appian side

`packet-spec.md` gives both rows (its 2026-12-16 block, §2, §5 and §6). Snowflake's procedure already holds them.

1. `SO_demoFeedRows`: row 01 is Bayer and row 13 is our onward sale.
2. `SO_demoFeedDatabricksRecords`: row 13 trades on the run date, settles the day after, and is matched 51 minutes before the load, never before the start of the run date. The other fourteen rows keep their dates.

## Part 2: the messages

1. **Record type `SO Case Message`**, in Appian's database, built as `SO Case Comment` is: the same relationship to the case and the same security, both read back from it first.

   | Field | Holds |
   |---|---|
   | `caseId` | the case |
   | `kind` | `DELIVERY_REQUEST`, `SELLER_REPLY`, `STOCK_LOAN_NOTE` or `SELLER_CONFIRMATION` |
   | `direction` | `SENT` or `RECEIVED` |
   | `fromName`, `toName` | text |
   | `subject` | text |
   | `body` | text, 4000 characters, proved by one write of that length |
   | `sentOn` | set by the writer, as a comment's `createdOn` is |
   | `sentBy` | the person whose action sent it; empty when a process sent it or it was received |

   If the Dev MCP cannot create it or set its security, stop and give Scott the Designer steps.

2. **New rule `SO_deliveryRequestText`**, for one case. It returns a subject and a body when the fail is the seller's shortfall: `insufficient_securities` and `SO_failSide` says "theirs". Otherwise it returns nothing. Every value comes from the case's trade, instrument and counterparty through `SO_dataRef`. The quantity is worded by `SO_quantityDisplay`.

   Subject: `Delivery confirmation: <ticker>, <quantity>, settling <d mmm yyyy>`

   ```text
   <counterparty's ops contact name>,

   Please confirm that you will deliver in full on the trade below.

   We buy from you: <quantity> of <instrument name> (<ticker>, ISIN <ISIN>)
   Value: <notional> <currency>
   Settling: <d mmm yyyy> at <settlement venue>
   Our reference: <trade id>

   If you cannot deliver in full, tell us how many you can deliver and when you expect the rest.

   Settlement Operations
   ```

3. **`SO_intakePlan`:** story 01 gains `sellerReply`, and each `toCreate` row carries its story's. Stories 02 and 03 have none. The text, one paragraph:

   ```text
   Hi, on your BAYN GY purchase settling today: we can deliver 240k of the 340k. The other 100k is out on loan. We recalled it yesterday and expect it back in 1 to 2 days, but I can't give you a firm date. Your instruction is NPAR, so as it stands nothing settles today. Can you switch it to PART so the 240k goes? We'll deliver the balance as soon as the recall lands. Thanks, Wei Ling, Diamond Trust Settlements
   ```

4. **`SO_intakeRun`:** after a case is written and before its triage starts, write its messages.
   - The request, when the rule returns one: `SENT`, from "Settlement Operations" to the counterparty's ops contact name.
   - Then the reply, when the story has one and a request was written: `RECEIVED`, the names swapped, subject "RE: " and the request's subject.
   - `sentOn` is the time of each write. Do not back-date either.

## Part 3: triage reads the reply

1. **New rule `SO_firstOnwardDelivery`**, beside `SO_onwardDeliveries`, with its inputs and its filters. It returns the earliest onward settlement date and the quantity settling on it. `SO_onwardDeliveries` is not changed.
2. **`SO_caseContext`:** a case with a `SELLER_REPLY` message gets one more line, last. Every other case's text stays the same, character for character.

   `SELLER REPLY: from <fromName> on our purchase of <trade quantity> shares settling <yyyy-mm-dd>; we deliver <onward quantity> of these shares onward on <yyyy-mm-dd>. The message: "<body, line breaks as spaces>"`

   With no onward delivery, leave out the clause from the semicolon to the full stop.
3. **`SO Settlement Case`:** three fields, `sellerFinding` (text, 4000), `shortQuantity` (whole number) and `stockLoanNote` (text, 4000).
4. **`SO_triageCase`:** three variables with the same names and types.
5. **Stop.** Ask Scott to map the three new outputs to those variables in Designer, on nodes 16, 17 and 18. When he says it is done, read the three nodes back. Each must hold its input and eleven outputs.
6. **The lane writes (20, 30, 40) store the three fields**, through one new rule that checks the agent's reading:
   - `sellerFinding` is stored when the case has a seller reply and the agent's text is not "none".
   - `shortQuantity` is stored when it is above zero and below the trade's quantity.
   - `stockLoanNote` is stored when the short quantity passed and the agent's text is not "none".
7. **A plan that includes a borrow is approved by a person.** The test is the straight-through code "Settled - Borrow Executed".
   - `SO_triageLane`: such a case is never STRAIGHT_THROUGH. Escalation still comes first.
   - `SO_decisionReason`: such a case in the analyst lane reads "The plan includes a borrow, which a person approves.", whatever it scored.
   - Node 43: its entry gives the same reason in its existing "; held because …" form, whatever the score.
   - Test the rule by breaking it: a score of 0.95 with that code is ANALYST, the same score with "Settled - Corrected" is STRAIGHT_THROUGH, and a breached window with that code is ESCALATE.

## Rules

- Never write node 16, 17 or 18. Read all three back after every write to the model.
- Do not change an agent, `SO_caseDetail`, the watchlist, the Supervisor page, `SO_remediationForReason`, `SO_fixReason` or `SO_resetRun`. A reset leaves a run's messages stored and unreadable, as it leaves comments (`project.md`, Demo Admin site).
- The 17 standing cases are not edited. No script for Snowflake or Databricks.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. The 17 standing cases' `SO_caseContext` equals Part 0's copy.
2. Prepare using Snowflake, then Databricks, then both. Each must end "Ready to present on …". Report each time beside 68 to 96 seconds.
3. After each Prepare, the trades: rows 01 and 13 equal `packet-spec.md` on each platform loaded. If Snowflake's row 01 is still SAP, the procedures were not replaced: stop.
4. After each Prepare, the main case:
   - Two messages, the request then the reply. Report both word for word. The request's quantity, value, date and ISIN equal the trade's. The reply's ticker and its 340k equal the trade's.
   - `SO_onwardDeliveries` returns 1, and the context ends with the SELLER REPLY line.
   - Status Pending Analyst, remediation "Arrange cover borrow for onward deliveries / accept partial delivery", and the borrow sentence as `decisionReason`.
   - `shortQuantity` is 100000. `sellerFinding` begins "240,000 of 340,000 shares will be delivered." `stockLoanNote` has its four labelled lines, and its quantity, ISIN and onward date equal the data. Its Term line's figures equal Part 0's.
   - Report the three fields word for word, in every mode.
5. After each Prepare, all three cases: the history finding's counts and its average days late equal that mode's data.
6. After each Prepare, the other two cases: no message, the three new fields empty, the same lanes as before.
7. Render the main case's screen as the design account and list the agent card's words. Report anything that reads wrong with the longer history finding. Do not fix the screen here.
8. If the agent misreads the reply, or a story lands in the wrong lane, change nothing. Report the context, the assessment and the fields word for word.

## Verification

Run the persona checks through sail where the start-up report shows a live session for that persona. Otherwise they join Scott's list.

- **`alex.analyst`, prepared on both:**
  - The watchlist lists the main case as BAYN GY.
  - Its case screen shows Bayer AG, ISIN DE000BAY0017 and 340,000 shares.
  - The agent card reads "Held for review" and proposes "Arrange cover borrow for onward deliveries / accept partial delivery".
  - "Why this fix" reads "The seller is short and 1 onward delivery depends on this trade."
  - "Why held" reads "The plan includes a borrow, which a person approves."
  - The header offers the same four actions as before. The screen shows no message yet: that is the next prompt.
- **`sam.supervisor`, prepared on both:**
  - The escalated case still reads "Why escalated" with the confirmation sentence.
  - The straight-through case still reads "Why released".
  - The Supervisor page loads.

Scott's browser list:

1. Designer: `SO_triageCase` opens, and each agent step shows eleven outputs.
2. Agent Studio, Monitor, one run of the main case: the input ends with the SELLER REPLY line, and the three new outputs are filled.
3. The main case's screen: the history finding's extra sentence is not cut off.

Close out as core §10 says. Say first whether all three Prepares ended Ready, and whether the agent read 100,000 short in every mode.
