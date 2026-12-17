# Closeout — 2026-12-16 — Phase 12 session 10: the short-delivery story, approval and screen (`prompts/017`)

**The approval ran end to end as `alex.analyst`.** Through sail on the main case SO-319 (prepared on both), "Approve and send" started process 536924671. The Dev MCP reads its initiator as `alex.analyst`, COMPLETED in 879 ms. A fresh read then showed:
- the status "In remediation";
- "Approved by Alex Analyst · 16 Dec 23:45", with no Approve Plan button;
- the Plan Approved entry and two "Message sent" entries under Alex Analyst.

Record Disposition with "Settled - Borrow Executed" then resolved the case, and its Resolution card read "Accepted as proposed."

**Every Prepare ended Ready.** There were four:
- Snowflake (run 56);
- Databricks (run 57);
- both (run 58);
- both again (run 59), to leave NY prepared after the persona checks used up the main case.

NY is left prepared on both: "Ready to present on Snowflake and Databricks. Loaded today at 11:46 PM by Scott Thorn." The hero is SO-322 (Pending Analyst), with SO-323 Escalated and SO-324 Resolved - Straight Through.

## Scope and identity
- **Dev MCP:** every read, write, render, process run and Prepare ran as `scott.thorn@appian.com` (`SO Supervisors`, full scope; `SO Demo Admins`).
- **sail:**
  - `sam.supervisor` (`~/.sail-sam.supervisor`), read only.
  - `alex.analyst` (`~/.sail-alex.analyst`): the approval and the disposition.
  - Both sessions were live. The start-up report printed a 500 for them; that is a defect in the report (TODO).
- **Not used:** the runtime server. Snowflake and Databricks were reached only through Appian record types.
- **Claude Code:** the session ran there, so `credits.py` was not run and no credit figure is given.
- **One pause:** the session paused once at Scott's word, after the first approval run, and resumed on "Resume".
- **Preflight drift, flagged only, none acted on:**
  - The Dev MCP bundle (`20261207-185142`, plugin 26.9.35) and sail are ahead of the pins in `reference/toolchain.md`.
  - The Appian skill manifest differs from the bundle's commit.
  - The repo's `skills/appian-supplemental/SKILL.md` differs from the Kiro-installed copy, and the repo copy is newer. Which way to sync is Scott's call.

## What changed on NY, by object
| Object | UUID | Version | Change |
|---|---|---|---|
| `SO_planForCase` (new rule) | `_a-0000f0dd-89f9-8000-9c6d-011c48011c48_642504` | 1 | The plan's words, in one home: two plan lines, the note to Stock Loan Desk, the confirmation to the seller, and the event text. Null unless the case stores a short quantity and a note and has a seller's reply |
| Event type 8 "Plan Approved" | row in `beb76989-f7f1-40f9-8be6-0a1302c68803` | — | Inserted with `insertRecordData`; no Designer step needed |
| `SO_approvePlanCaseForm` (new interface) | `_a-0000f0dd-89f9-8000-9c6d-011c48011c48_642510` | 1 | Read-only start form: "Approve Plan", Case, "On approval", the note with the AI chip and "Drafted by SO Triage Agent", the confirmation, "Approve and send" |
| `SO_approvePlanCase` (new process model) | `0001f0df-c244-8000-3159-7f0000014e7a` | 1.0 | Guard (Pending Analyst and a plan), then the two messages, status In Remediation and event 8, all under the person. Every flow is chained. Security as Record Disposition's, read back |
| Record action "Approve Plan" on `SO Settlement Case` | `eaa1f446-5db9-4d24-9199-a0bb713629f2` | record type 36 | Visible on Pending Analyst with a short quantity and a note. Not in the header's shortcuts, which read back unchanged |
| `SO_caseDetail` | `_a-0000f057-1da8-8000-9c4b-011c48011c48_564319` | 23 → 24 → **25** | The plan with the note and the button or "Approved by …"; the "Appian · Seller's reply" pane; messages in Activity (new EXT chip); the seller question first in the chat; the tooltip. 25 fixes 24's missing lineage lines |

Throwaway `zz_p17caseDetailProbe` (`…_642618`) was created and deleted on Scott's yes in the prompt. Its dependents were read first (the application only), and `getInterface` then answered 404. No other object was deleted.

Sources:
- `.work/p17/` holds the three objects as deployed.
- `.work/gen/p17_screen_patch.py` writes the screen from version 23.
- `.work/gen/p17_cardWords.py` reads a render.
- `.work/pm_SO_approvePlanCase.md` is the model's outline.

Untouched, as the prompt ruled:
- `SO_triageCase`;
- the agents;
- the watchlist;
- the Supervisor page;
- `SO_resetRun`;
- every rule `prompts/016` built;
- the 17 standing cases.

## The plan's words (check 1)
Only the main case returns a plan. SO-311 (escalated), SO-312 (straight-through) and standing cases 36, 38 and 42 return null. On SO-310:
- "Accept partial delivery: 240,000 of 340,000 shares settle on 16 Dec 2026."
- "Borrow 100,000 shares to cover the onward delivery on 17 Dec 2026."
- **Note:** to "Stock Loan Desk", subject "Borrow request: BAYN GY, 100,000 shares, needed by 17 Dec 2026", body the stored note unchanged.
- **Confirmation:** to "Diamond Trust Settlements", subject "RE: Delivery confirmation: BAYN GY, 340,000 shares, settling 16 Dec 2026". The body is the prompt's text, with 240,000 shares, 16 Dec 2026, 100,000 shares and TRD9DEMO01.
- **Event text:** "Plan approved: accept partial delivery of 240,000 shares and borrow 100,000 shares for the onward delivery on 17 Dec 2026. Sent to Stock Loan Desk and Diamond Trust Settlements."

Each quantity, date, ticker and name equals the data. Later loads give the same words with 17 Dec and 18 Dec.

## Checks
- **Check 2, the guard:**
  - The approval ran on SO-311 (Escalated) and on standing case 36. Both ended with `plan` null.
  - Each case's status, messages (0) and events (3) read the same before and after, and no Plan Approved event existed.
  - One positive run as the design account on SO-310 wrote both messages, the status and event 8, all read back.
- **Check 3, the three Prepares.** Each main case was rendered as the design account with no error:

| Run | Mode | Main case | Panes | The other platform named |
|---|---|---|---|---|
| 56 | Snowflake | SO-313, score 55 | Appian · Seller's reply; Snowflake · Cortex Agent | nowhere |
| 57 | Databricks | SO-316, score 60 | Appian · Seller's reply; Databricks · Genie | nowhere |
| 58 | Both | SO-319, score 55 | Appian · Seller's reply; Snowflake · Cortex Agent; Databricks · Genie | — |

  **The card on SO-319, top to bottom:**
  - **Header:** "Appian agent", "AI", "SO Triage Agent · 16 Dec 23:43", "Held for review".
  - **Remediation and score:**
    - "Proposed remediation": "Arrange cover borrow for onward deliveries / accept partial delivery".
    - "Auto-release score 55 releases at 80".
    - "Why this fix": "The seller is short and 1 onward delivery depends on this trade."
    - "Why held": "The plan includes a borrow, which a person approves."
  - **The plan:** "The plan", then:
    - "Accept partial delivery: 240,000 of 340,000 shares settle on 17 Dec 2026."
    - "Borrow 100,000 shares to cover the onward delivery on 18 Dec 2026."
    - "Read the draft note to stock loan", the Approve Plan button, then "Read the full assessment".
  - **Evidence at triage, three panes:**
    - "Appian · Seller's reply": "240,000 of 340,000 shares will be delivered", then "100,000 short: out on loan and recalled yesterday. Expected back in 1 to 2 days, not firm. The seller asks us to switch our instruction from NPAR to PART." Lineage: "LINEAGE · read by the Appian agent", "Message from Diamond Trust Settlements · 16 Dec 23:42", "→ Read the message".
    - "Snowflake · Cortex Agent": "228 settlement fails", then "87 for insufficient securities, Diamond Trust's most common reason. Those ran 8.1 days late on average."
    - "Databricks · Genie": "Counterparty risk is the top driver", then "Trade size is second. Scored Critical at 83%."
  - **Sources and chat:**
    - "Sources for the latest answer", both cards "Standing by".
    - The chat's three questions, starting with "How late has Diamond Trust delivered when it was short of shares?"
- **Check 4, the other cases:**
  - Escalated and straight-through cases in all three modes show no plan, no seller pane, no message entry and no button.
  - Against version 23 renders of SO-311, SO-312, standing 36 (open) and standing 42 (resolved), the only change is the tooltip, "The fail reason this case was opened with."
  - The other differences are the clock moving between renders.
- **Check 5:** not triggered. Every main case had a plan.

## Persona checks through sail (prepared on both, run 58)
- **`sam.supervisor`, reading only:**
  - SO-319 shows the plan, the seller pane and "⤴ Approve Plan".
  - SO-320 (escalated) and SO-321 (straight-through) show none of the three.
  - The Supervisor page loads.
- **`alex.analyst`, on SO-319:**
  - **The plan:** the two lines read as check 1.
  - **The draft note** opens under "Drafted by SO Triage Agent · 16 Dec 23:43". It has its four labelled lines: Borrow, Why, Needed by (2026-12-18), and Term (87 fails, 8.1 days late).
  - **The seller pane's headline:** "240,000 of 340,000 shares will be delivered".
  - **Activity:** "Message received" (Wei Ling's reply) and "Message sent" (the request) each open in full.
  - **The approval:**
    - Approve Plan opens the form with both messages, and "Approve and send" submits.
    - A fresh read shows "In remediation", "Approved by Alex Analyst", no button, and "Plan Approved" above the two new "Message sent" entries under Alex Analyst.
    - The header offers Record Disposition, Escalate and Add Comment.
  - **The disposition:**
    - Record Disposition with "Settled - Borrow Executed" resolves the case.
    - The Resolution card shows "Resolved by Alex Analyst" and "Resolved 3h 01m before cutoff".
    - It ends "Agent proposed Arrange cover borrow for onward deliveries / accept partial delivery at auto-release score 55, releases at 80. Accepted as proposed."
  - **The initiator:** read through the Dev MCP, the approval's initiator is `alex.analyst`.

## Departures from the prompt
- **The headline has no full stop.** The persona check quotes it as "240,000 of 340,000 shares will be delivered." The screen drops the full stop, as it does for every finding on the card.
- **`SO_planForCase` also requires a seller's reply message,** because the confirmation's subject is the reply's.
- **Plan line 1** reads "240,000 of 340,000 shares", so the word "shares" appears once.

## Found, not fixed (in TODO)
- **`SO_demoRunState` failed once during run 59**, a few seconds after the press. The error was a `wherecontains` type error in `SO_intakePlan` line 136; 70 s later the same read worked.
  - Probable cause, read from the source and not measured: in BOTH mode, the predictions are found before the trades.
  - A console loaded in that window would show an error.
  - `SO_intakePlan` is a `prompts/016` rule, so it was left unchanged.
- **On a resolved case, the "Broker confirmation lag" colour follows the live clock.** This predates the session.
- **The start-up report sends sail the whole Persona site stub cell as the site name,** so every live persona reports a 500.
- **The Approve Plan button's tooltip is the action's long description.** This is in the browser checks.

## Not verified
- **Geometry and the chat's answer:** browser only (list below).
- **An approval as a persona in one-platform mode:** not run. The process reads no platform.
- **Prepare times:** not measured.

## Scott's browser checklist (`TODO.md`, "Browser checks of `prompts/017`")
1. Both mode, as `alex.analyst`, on the main case:
   - The three panes sit in one row, Appian · Seller's reply first, and nothing is cut off.
   - In one-platform mode, the two panes sit side by side.
2. The Approve Plan dialog:
   - It reads well.
   - Hover the button first: say whether its tooltip should be shorter.
   - After "Approve and send", the page shows "Approved by …" without a refresh.
3. The chat: ask "How late has Diamond Trust delivered when it was short of shares?" and say:
   - whether an answer shows in the chat;
   - whether the source card turns "Live · <time>".
4. Activity in the rail, with the reply and the stock-loan note opened:
   - each body wraps inside the rail;
   - the note says "Drafted by SO Triage Agent".

Step 2 uses up the main case, so press "Prepare the demo using both" afterwards.

## Promotion candidates
Promotion candidates: 2 found; staged in BUILD_LOG, none promoted.
- `createProcessModel` refuses a model whose end node does not terminate. The fix is `"eventProducers": [{"type": "TERMINATE"}]`.
- In a nested `a!forEach`, `fv!item` is the innermost loop's item. Bind the outer item to a local first.

## TODO changes
- **Added:**
  - "Browser checks of `prompts/017`";
  - "`SO_demoRunState` can fail for a few seconds during a Prepare using both";
  - "A resolved case's "Broker confirmation lag" colour follows the live clock";
  - "The start-up report's persona check passes the whole site cell to sail".
- **Closed:** "The case screen's "Predicted reason" tooltip names a platform the value does not come from".
- **Amended:** "Design the story that answers Mike Beckley's main complaint". Its next step is the planning chat's evaluation of this close-out.

## `BUILD_PLAN.md` changes
- **Phase 12, the short-delivery story:** "Build session 2 (`prompts/017-…`)" is ✅ 2026-12-16.
- **Added:** a line for Scott's browser checks of `prompts/017`.
- **Still open:** the four documents' rewrite of the main case's beat.

`project.md` records the Approve Plan action, the card's additions, the messages Activity shows, and the new files.

## Credits and elapsed time
The session ran in Claude Code, so `credits.py` was not run. `CREDITS.md` is built from Kiro's records.
