# Browser walkthrough (Scott)

Written 2026-12-29 by the planning chat; shortened the same day on Scott's word ("67 steps dude? wtf?"). It replaces every open browser check in `TODO.md`.

**The pass below is all there is to do.** It covers each screen once and the two things nobody has seen: a button under a real chat answer, and the page changing by itself after an approval. The lettered parts under it are a reference for what each screen should look like, and `TODO.md`'s struck items point at them. Read them only when something looks off.

Words, values, links, forms and submits are not here. `prompts/037` to `prompts/042` checked those through sail as each persona.

**Brought up to date 2026-12-30 after `prompts/042`,** which built what the pass of 30 December flagged and measured five of the looks in a browser at 1440 × 800 as `alex.analyst` (`.work/p42/checks/part7_browser.txt`). Steps 2, 3, 4, 7 and 8 say what changed. **Later that day the Approve Plan dialog was given a fixed height (EXTRA_TALL) on your word,** and its button row now stays in the window (step 7). **`SO_EVIDENCE_CARD_WIDTH` was then set to "NARROW_PLUS" on your word:** two full cards a row in a window 1241 px wide or wider, one a row in a narrower one (step 3).

## The pass

Use the browser width you present at. Report by step number, and only what looks wrong.

1. **Console, your own account.** If it does not read "Ready to present on Snowflake and Databricks.", press "Prepare the demo using both" and wait for it. Steps 2 to 8 use this load, and Ready lasts about 65 minutes.
2. **Watchlist, as `alex.analyst`.** Look at the whole page. Say anything that is cut off, wraps badly, sits out of line or scrolls sideways. Leave it alone for a minute: the countdowns go down. **The panel on the right:** under the agent's name it shows two short lines, "Why" and "Appian's rule" (select the TRD9DEMO01 row to see both). From `prompts/042` the two labels are bold and dark, in sentence case, like the other small headings of the panel; say if they still do not read at a glance. Open case and Assign sit together inside the Recommended action card, Open case as the filled button. Then press "Show the 6 cleared trades", open the top one (a case the agent released) and look at that page the same way.
3. **Main case (TRD9DEMO01), as `alex.analyst`.** Look at it from top to bottom, then press "Show the detail". Same question as step 2. **Under the chevrons the page is two columns.** The pane ("NEEDS YOU", Approve Plan) is at the top right, beside the trade strip at the top left. **From `prompts/042` the strip is two lines over three cells:** line one the side letter, the name, the ticker, then the side, quantity and value (**from `prompts/045`** the name is the biggest thing on the line and "BAYN GY" sits beside it in grey: "B Bayer AG BAYN GY · BUY 340,000 shares · 18.7M EUR"); line two the two chips and the desk; then Counterparty, Fail probability and Cutoff, with bolder labels and larger values. Measured at 1440 × 800: the two cards' tops are level and the strip ends 13 px below the pane (it was 6 px before the name got bigger); each of the strip's two lines keeps one line. Say if it looks different at your width. Press "Read the agent's written assessment" under "Why this score": **from `prompts/042` it opens as rows,** each point's label ("Case facts" on the opening sentences from `prompts/045`, then "Cortex", "Seller", "Past cases") at the left in bold and its sentences at the right, one a line, with a thin line between rows. Say if it still reads as a block. **With the detail open the four evidence cards are two a row,** each row's two the same width and height and filling the row: measured at 1440 × 800 with `SO_EVIDENCE_CARD_WIDTH` at "NARROW_PLUS" (384 px each; the first row 268 px tall, the second 229). That holds in a window 1241 px wide or wider. **In a narrower window the cards are one a row;** say if you present that narrow, because the fix is a small build, not the constant ("NARROW" would give two a row from 1024 to 1396 px and leave a third of the row empty above that). "Read the reply" opens under the cards, full width. From `prompts/039`: the instrument's name in the strip and "From <table>" at the foot of the two platform cards are plain text. **At the foot, under "Trade details", the EXPOSURE IF FAIL card** has bigger type from `prompts/045`: say if it is still hard to read.
4. **The chat.** Ask "Does Diamond Trust's record back up this prediction?" An answer shows, in half a minute or so. **From `prompts/042`, directly under the chat field is a tinted strip headed "USE THIS ANSWER"** with two buttons, each with an icon: "Add to the case notes" and "Draft a note to Relationship Management", both filled in the same colour from `prompts/045`. At 1440 wide the two are one above the other, not side by side. Under the strip are a Snowflake box and a Databricks box. Say if the strip is still easy to miss. **If no button shows, stop and tell me.** (A session saw the strip and both buttons on a real answer on 2026-12-30; it pressed neither.)
5. **The note.** Press "Add to the case notes". Then press "Draft a note to Relationship Management", change a sentence and send. "What happened" gains "Alex Analyst sent a note to Relationship Management." without a refresh.
6. **A second question.** Ask "How unusual is this trade?" An answer shows in the chat, with one button under it.
7. **The approval.** Press Approve Plan. Under the title the dialog reads "Approving sends the two messages below."; **from `prompts/042` the grey line with the instrument and the case number is gone,** the right card reads "Drafted by Fail Prevention AI Agent" with the link "Edit" after it on the same line (from `prompts/045`; it was "Edit the wording"), and "Why" and "Term" are plain text until you press that link. "Needed by" is on one line and no box scrolls. **The dialog is a fixed height from 2026-12-30 (EXTRA_TALL):** the title and "Approve and send both" stay put and the two cards scroll between them. Measured at 1440 × 800 and 1100 × 850: the whole dialog is in the window at both, and nothing inside the cards scrolls. Say if the button is not in view at your window. Set 80,000, give a reason and approve. Do not touch the page. The pane turns grey, then green within about a minute, and the Resolution card reads "Accepted with a change. Borrowed 80,000, not 100,000." The chat still shows your questions.
8. **Supervisor page, as `sam.supervisor`.** Look at the whole page. Same question as step 2. Press "Whose fails run the longest?": it answers (Atlas Securities, about 9 days). Then find TRD9DEMO02 in the grid at the foot, whose first column is now the trade id (it was the case number); the ids should each fit on one line. Open it and look at it: the pane, at the top right, reads "Decide this escalation." **From `prompts/042` it carries the Record Disposition button** (for a supervisor only; as `alex.analyst` the pane on that case has no button). The same action is in the row of actions at the top of the page.

Only if you will present in that mode:

9. **Snowflake only.** Prepare using Snowflake. The watchlist and the main case show no Databricks logo. Ask the main case's chat one question: it answers.
10. **Databricks only.** Prepare using Databricks. The watchlist and the main case show no Snowflake logo. Ask the main case's chat one question. On the Supervisor page ask Genie "What is the overall settlement fail rate?": 12.83 percent, 6,416 of 50,000. Then prepare using both.

**What the pass leaves out,** all small and all in the reference: the console's own looks (A1 to A4), Discard and an empty subject on the draft (C13, C14), a question asked after a send (C16), the audit trail's entry (C12), the escalated case's chat (E11), and the looks in Designer and Agent Studio (H1 to H3).

---

# Reference: what each screen should look like

## Part A · Console, your own account

- **A1.** Before pressing anything, read the status line. If it is amber, any time in it is your local time. *(console lines)*
- **A2.** The three Prepare buttons sit on one line. *(011)*
- **A3.** Press "Prepare the demo using both" and refresh within five seconds: "Preparing the demo. About two minutes. Refresh this page to check.", all three buttons grey, no error. *(018, 011)*
- **A4.** About two minutes later, refresh: "Ready to present on Snowflake and Databricks. Loaded today at <time> by <your name>." in green, on one line. *(011)*

## Part B · Watchlist, as `alex.analyst`

- **B1.** Neither grid scrolls sideways. *(032)*
- **B2.** The four tiles are the same height and nothing in them is cut off. *(030)*
- **B3.** The band "Latest scoring batch …" is on one line, ending "Show the 6 cleared trades". Press it: the list opens under the band and its "How it cleared" column reads well. Press "Hide the 6 cleared trades". *(025)*
- **B4.** YOUR CUTOFFS: the twelve hour blocks sit on one row, and each count and value fits its block. *(030)*
- **B5.** The line above NEEDS YOUR ACTION is on one line, with the Databricks logo before "Fail reason" and the Snowflake logo before "Trades and counterparties are read from Snowflake." *(031)*
- **B6.** Fail risk cells: "83%  Critical" on the first line and the ten-cell bar whole on the second. Held Agent cells: "Held · N" on the first line and the score bar with its gate mark whole on the second. Nothing ends in "…". *(032)*
- **B7.** Every trade id is whole on one line. No column heading breaks mid-word. The Escalated grid's first five columns line up with the grid above it. *(032)*
- **B8.** Cutoff cells: say whether the countdown and the time are on one line or two. The pink and amber tints are readable, also on the selected row. *(032, 030)*
- **B9.** Instrument cells are two lines with nothing cut off. Press "View all 9" to see the bonds, which have the longest names. *(018)*
- **B10.** The side panel is open on the top row. The Databricks logo is at "Risk profile" and the Snowflake logo after "Counterparty fail history". With B5 that makes two of each on the page. *(030, 021)*
- **B11.** Pick a row, then leave the page alone for a minute: the countdowns go down and your row stays picked. *(030)*

## Part C · Main case, as `alex.analyst`, before approving

Open TRD9DEMO01 (BAYN GY, Diamond Trust).

If a chat does not answer at all for a persona, here or in E11, F4 or G3, say so: that chat agent's security in Designer is the first thing to check. *(012)*

- **C1.** The seven chevrons sit on one row and no step's words are cut off. *(026)*
- **C2.** The Approve Plan button sits under the sentence at the left edge. Hover it: say whether its tooltip is too long. *(034b, 017)*
- **C3.** In the agent's card, the Appian logo is a sensible size and "Fail Prevention AI Agent" is on one line. *(034b, 020)*
- **C4.** The confidence box and the rule box fill the card's width, the confidence box about twice as wide. The bar is on one line beside the score. The two boxes end about level. *(034b)*
- **C5.** Under "The plan", each half's line is one line and the two halves are the same height. *(034b)*
- **C6.** The three money boxes each have two lines of small text and are the same height. *(034b)*
- **C7.** The evidence row reads Appian, Appian, Snowflake, Databricks. "settlement fails for Diamond Trust" takes two lines under "228". *(034b)*
- **C8.** "Show the detail": Appian's two cards share the first row, Snowflake and Databricks the second. "See the 14 cases": the list reads easily and its Note column wraps sensibly. Then "Hide the detail". *(034b, 022)*
- **C9.** In "What happened", press "Read" on Diamond Trust's reply: the message wraps inside the card. *(017)*
- **C10.** The chat, before any question: "Ask the Fail Prevention AI Agent" is on one line, the suggested questions can all be read without scrolling inside the box, and there is no Snowflake or Databricks box under it. *(034b, 027, 034)*
- **C11.** Ask "Does Diamond Trust's record back up this prediction?" and count the seconds. The answer shows in the chat and is not cut off. Under it, inside the chat's card: "WHERE THE LAST ANSWER CAME FROM", a Snowflake box and a Databricks box, each with its coloured bar and "Live". Under them, two buttons: "Add to the case notes" and "Draft a note to Relationship Management". **If no button shows, stop and tell me:** the four outputs on the both-mode chat agent are the first thing to check. *(034, 036, 015)*
- **C12.** Press "Add to the case notes": "Added to the case notes at <time>." appears and the button greys out. "Full audit trail" shows a Note under Alex Analyst with the question and both answers. *(036)*
- **C13.** Press "Draft a note to Relationship Management": a subject and three paragraphs, with figures that match the answer, all inside the chat's card. Press "Discard": it closes. *(036)*
- **C14.** Open the draft again, clear the subject and press "Send and log on the case": it asks for a subject and nothing is sent. *(036)*
- **C15.** Put the subject back, change a sentence and send: the draft closes, "Sent to Relationship Management at <time> and logged on the case." appears, and "What happened" gains "Alex Analyst sent a note to Relationship Management." without a refresh. Its "Read" shows your changed sentence. *(036)*
- **C16.** Ask "How late has Diamond Trust delivered when it was short of shares?": an answer shows, the two buttons come back, and both confirmation lines are gone. *(036, 017)*
- **C17.** Ask "How unusual is this trade?": an answer shows in the chat, and only "Add to the case notes" shows under it. On 15 December this question filled the source box and showed no reply. *(036, 015)*
- **C18.** "Trade details" at the foot: two cards side by side, the recent fails full width under them, nothing cut off. In EXPOSURE IF FAIL each item is a label, a big figure and a line, with a thin line between items; on the main case the last is "Onward deliveries", "1 in the next 2 cycles", "A fail on this trade may cascade." *(034, 045)*

## Part D · Approve with a change, as `alex.analyst`

- **D1.** Open Approve Plan: the two cards sit side by side and nothing is cut off. *(035, 027)*
- **D2.** Set "Shares to borrow" to 80,000, type a reason, press "Approve and send both".
- **D3.** Do not refresh. The pane turns grey: "Waiting for Stock Loan Desk to confirm the borrow." The rule box turns green: "Approved by Alex Analyst · hh:mm". The borrow half reads "Borrow 80,000 of the 100,000 short", with your change and your reason under it. *(034b, 035)*
- **D4.** About 45 seconds later, still without a refresh: the pane is green and says the case closed itself as Settled - Borrow Executed, the middle money box reads "THE BORROW COST", and the Resolution card reads "Accepted with a change. Borrowed 80,000, not 100,000." If the page does not change by itself, say where it stuck. *(034b, 035, 027)*
- **D5.** In "What happened", your note's row sits before the approval row. The chat still shows your three questions and their answers. *(036, 026)*
- **D6.** The Resolution card reads cleanly: nothing wraps badly or is cut off. *(007)*

## Part E · Supervisor page, as `sam.supervisor`

The main case is now closed, so the figures are the after-close ones.

- **E1.** On the left, the green card ("$230.7K") and under it the fails prevented card ("190"). Together they end about level with the straight-through card on the right. Nothing is cut off. *(029, 028)*
- **E2.** Each of the two bars of 32 blocks sits on one line. *(029, 028)*
- **E3.** In the straight-through card the gauge is whole ("63%", "target 60"), and the four weekly figures with their arrows sit on one row beside it. *(028)*
- **E4.** The four tiles are the same height. The escalations tile is solid red with "PAST SLA". *(028)*
- **E5.** CUTOFF RUNWAY: the twelve blocks sit on one row and each value fits its block. *(028, 031)*
- **E6.** The left column does not end in white space beside the right column. *(028, gate C)*
- **E7.** In "Open fails by predicted reason" and "Analyst queues" the bars line up as bars. None wraps or ends in "…". *(gate C)*
- **E8.** "Ask across the book" has the Snowflake logo on its title, and none of its three question buttons is cut off. Press "Whose fails run the longest?": the answer names Atlas Securities at about 9 days late. *(chip labels, 021)*
- **E9.** The "predicted reasons" tag carries the Databricks logo. Those two are the only logos on the page. *(021)*
- **E10.** The Escalations grid at the foot is easy to reach. *(gate C)*
- **E11.** Open the escalated case (TRD9DEMO02): the pane is red, "Decide this escalation." Ask its chat one question: it answers. *(015)*

## Part F · Snowflake only

- **F1.** Console, your own account. If more than 65 minutes have passed since A3, the line is amber: "Not ready. The hero case has under two hours to cutoff. Prepare the demo again." Press "Prepare the demo using Snowflake" and wait for "Ready to present on Snowflake." *(console lines, 011)*
- **F2.** As `alex.analyst`, the watchlist: its two logos are both Snowflake's. *(021)*
- **F3.** The main case: no Databricks logo anywhere, also with "Show the detail" open. *(034)*
- **F4.** Ask the chat one question: one box under the answer, "Snowflake · Cortex Agent", and the answer does not mention Databricks. *(034, 015)*
- **F5.** As `sam.supervisor`, the Supervisor page: "Ask across the book" has its blue bar and question buttons, and there is no Databricks logo on the page. *(012)*

## Part G · Databricks only

- **G1.** Console: press "Prepare the demo using Databricks" and wait for "Ready to present on Databricks." *(011)*
- **G2.** As `alex.analyst`, the watchlist and the main case: each Databricks logo is the size the Snowflake logo was and sits on its line. There is no Snowflake logo anywhere, also with "Show the detail" open. *(012, 011)*
- **G3.** Ask the main case's chat "How does Diamond Trust's settlement fail rate compare with the rest of the book?": an answer shows, with one box under it, "Databricks · Genie", and no mention of Snowflake. Note every rate the answer gives: the scripts read two off the screen, and Genie may show three. *(015, 012)*
- **G4.** As `sam.supervisor`, the Supervisor page: the Ask panel has an orange-red bar and a chat titled "Ask Genie", with its three questions as lines of text and no buttons. *(012)*
- **G5.** Ask it "What is the overall settlement fail rate?": 12.83 percent, 6,416 of 50,000. A count of 50,015 is a fail. *(Genie fail rate, 012)*
- **G6.** Ask it "Which counterparties' settlement fails run the most days late on average?": say what Genie answers. *(021)*
- **G7.** Console: press "Prepare the demo using both" and leave it there.

## Part H · Optional, in Designer and Agent Studio

- **H1.** Designer: `SO_triageCase` opens and no step is drawn as a broken image. *(013)*
- **H2.** Agent Studio, Monitor, a run of the Databricks triage agent: a Genie tool call comes before `propose_remediation`. *(013)*
- **H3.** Agent Studio, Monitor, a main-case run: the input ends with a line beginning "SELLER REPLY:", and the three seller outputs are filled. *(016)*

## Part I · Added by `prompts/037`

- ~~**I1.** What the two record pages behind the evidence links show ("Diamond Trust", "Prediction TRD9DEMO01").~~ **Struck 2026-12-29:** `prompts/038` check 6 read both through sail as `alex.analyst`. Each page holds its title and the tabs Summary and Related Actions, and nothing under them: the record types' Summary view has an empty interface. ~~Do not follow those two links in front of a client until the `TODO.md` item on them is ruled.~~ **The links were taken off by `prompts/039` (2026-12-29, Scott's ruling: "Remove the links").** The instrument's name in the header, the counterparty's name and the trade ids in Trade details are plain text, and the two platform evidence cards end with "From <table>" alone. One more look in step 3 of the pass: those places read cleanly as plain text and nothing is out of line.
- ~~**I2.** "Assigned to Alex Analyst" in the audit trail after an Assign on the main case.~~ **Struck 2026-12-29:** `prompts/038` check 3 ran it through sail as `alex.analyst` on SO-575 (process 54202): "Full audit trail" gained "Assigned 29 Dec 15:52 · Alex Analyst / Assigned to Alex Analyst".
