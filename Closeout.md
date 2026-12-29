# Closeout — 2026-12-29 — prompts/036: a chat answer on the case screen becomes a note

`prompts/036` is on NY. Under a chat answer on the case screen there are two buttons: "Add to the case notes", and "Draft a note to <team>", which opens an editable draft with "Send and log on the case". All seven checks in the prompt passed. NY is prepared on both and read Ready (run 111, loaded 12:37 AM ET on 2026-12-29).

**Two things no session could check, and both are Scott's:**
- **Nobody has seen a button under a real answer, or a click on one.** A session cannot make the chat answer: `testInterface` holds no conversation, and sail does not list the chat field among a page's components (tried once as `alex.analyst`). The session tested the wording rule, the process, and the chat's card with a stand-in answer.
- **The four outputs on the three chat agents** (`question`, `noteTopic`, `noteSubject`, `noteBody`, from `agent/ask-agents-note.md`). Scott said on 2026-12-29 that he had made the agent changes. The Dev MCP does not return an agent's outputs, so this session did not check them. If no button shows under a real answer, they are the first thing to look at.

The session ran in Claude Code. `credits.py` was not run, so there is no credits or elapsed-time line. The context was summarized once and the work carried on from the summary.

## Scope and identity

- **Dev MCP**, as `scott.thorn@appian.com`: every read, write, render, process start and both Prepares. Group readback at preflight: `SO Users` holds the groups `SO Administrators`, `SO Analysts` and `SO Supervisors`; `SO Analysts` holds `alex.analyst` alone; `SO Supervisors` holds 12 users, `sam.supervisor` and the design account among them; `SO Demo Admins` holds 10 users. Its reads are full scope.
- **sail, as `alex.analyst`** (`~/.sail-alex.analyst`, live; `SO Analysts`, desk EQ_FLOW): read the escalated case SO-546 and opened the note on it; tried the chat once; on the main case SO-545 opened and closed every link, drove the Approve Plan dialog, and submitted one approval. The process it started (268492718) read back with `initiator` `alex.analyst`. Then two fresh reads of SO-545.
- **sail, as `sam.supervisor`** (`~/.sail-sam.supervisor`, live): one read of SO-546.
- **Not used:** the runtime server, Designer, Agent Studio, any Snowflake or Databricks path but Appian record types, any delete, any throwaway object. One subagent made four `testInterface` calls and reported what the renders held; it wrote nothing.
- **Preflight:** plan real; 20 record types listed; plugin and server 26.9.35, build `20261207-185142` against the pin `20260930-110421` (drift, reported and not acted on; the App Market has 26.9.40); sail 26.9.35; the repo's `appian-supplemental` equals the installed copy (2026-12-08). The start-up report's own sail check failed as before (standing TODO item); both personas were checked by hand. The default `~/.sail` holds an expired session for another account, not touched.
- **`git pull origin main`** at the start: fast-forward `3d32423..db2629b`.

## What changed, by object

Versions from readback. Four objects were created; nothing was deleted.

| Object | Version | What |
|---|---|---|
| `SO_chatNoteTexts` (new, `_a-0000f0e2-dcf6-8000-9c71-011c48011c48_650393`) | 1 | The case note, the team from the agent's topic, the draft's subject and body. No query |
| `SO_sendNoteCase` (new, `0001f0f0-17ee-8000-31eb-7f0000014e7a`) | 1.0 | Refuses, or stores one `SO Case Message` of kind `TEAM_NOTE`; returns `ok` and `message` |
| `SO_PM_SEND_NOTE_CASE` (new, `…_650400`) | 1 | Constant → `SO_sendNoteCase` |
| `SO_PM_ADD_COMMENT_CASE` (new, `…_650406`) | 1 | Constant → `SO_addCommentCase`, which did not change |
| `SO_caseChat` | 2 → 3 | Saves the four new outputs; the two buttons; the draft; inputs `signal` and `testAnswer` |
| `SO_caseStory` | 5 → 7 | One row per note sent to another team (7 is the description) |
| `SO_caseDetail` | 37 → 39 | A counter the chat changes, so notes and messages re-read (39 is the description) |
| `SO_caseScreenFacts` | 4 → 6 | Also returns `qty` and `messages` (6 is the description) |

- The five sources read back equal to `.work/p36/`. `SO_casePlanCard`, `SO_caseEvidence` and `SO_caseMore` came out of the generator equal to `prompts/035`'s and were not saved.
- `SO_sendNoteCase`'s security, read back: administrator `SO Administrators`; viewer `SO Users`, `SO Supervisors`, `SO Analysts`, as `SO_approvePlanCase`.
- The `SO Case Message` record type, `SO_addCommentCase`, `SO_approvePlanCase` and the three chat agents were not changed by this session.

## How it works

- **The chat agent** hands back, beside its findings, the person's question, a topic (one of five, or NONE), a subject and one or two sentences with the figures.
- **`SO_chatNoteTexts`** turns those into the two texts.
  - The case note: 'Asked the Fail Prevention AI Agent: "<question>"', then one line per platform that answered.
  - The team, from the topic: COUNTERPARTY_RECORD → Relationship Management; CLIENT_DELIVERY → Client Service; OUR_FUNDING → Treasury Funding Desk; COUNTERPARTY_CREDIT → Credit Risk; BOOKING_ERROR → Trade Support (<desk>). NONE, an unknown topic or no sentences: no team, and only the first button shows.
  - The draft's body: the agent's sentences; a line about the case composed by Appian from the page's values, with the plan's lead when the case has a plan; the team's standard request.
- **"Add to the case notes"** starts the existing `SO_addCommentCase` with the case note, so it is a comment under the person's name. The button is then disabled until the next answer, and a line reads "Added to the case notes at <hh:mm>."
- **"Draft a note to <team>"** opens the draft: To and why that team, a Subject field, the body, "Send and log on the case" and "Discard".
- **Send** starts `SO_sendNoteCase` and waits for it. The process refuses a missing case, a team not in the table, an empty subject or body, a subject over 255 characters and a body over 4,000, and then writes nothing. Otherwise it stores one message: `TEAM_NOTE`, sent, from "Settlement Operations", to the team, by the person. No status change, no event, no reply. On success the draft closes and a line reads "Sent to <team> at <hh:mm> and logged on the case."; otherwise the draft stays open with "The note was not sent." and the process's sentence.
- **The page** re-reads its notes and messages when the chat changes a counter after an add or a send. "What happened" gains a row, "<Person> sent a note to <team>." with "Read"; the audit trail lists the message and the note.
- The case screen is generated by `.work/gen/p36_build.py` from the templates in `.work/p36/tpl/`. The next change to the case screen starts from `.work/p36/`.

## Verified

As the design account unless a persona is named. Printed results are in `.work/p36/checks/`.

1. **`SO_chatNoteTexts`:** a truth table of 15 rows through `validateExpression`, all pass; a control with one expectation wrong failed (`1:P 2:F`).
2. **`SO_sendNoteCase` on the escalated case SO-546:**
   - a valid note stored and read back field by field (id 170: `TEAM_NOTE`, SENT, to Relationship Management, the subject, three paragraphs, `sentBy` the design account);
   - an unknown team, a body of three spaces and a body of 4,001 characters each answered `ok` false with its sentence, and the case still held one `TEAM_NOTE`;
   - a case id that does not exist answered "Case SO-999999 was not found.", with the write never run;
   - `SO_addCommentCase` with a case note stored a comment under the design account's name.
3. **`SO_caseChat` with a stand-in answer, three renders, no error:** two buttons, the second "Draft a note to Relationship Management"; with the draft open, the To line, "Owns the relationship and raises it at the service review.", the subject and three paragraphs; with topic NONE, "Add to the case notes" alone.
4. **The page on SO-546:** no error; "What happened" holds "00:31 USR Scott Thorn sent a note to Relationship Management." with "Read". `SO_caseStory` with everything open: the note under its row, and the audit trail lists "Note · Scott Thorn" and "Message sent · Scott Thorn · To Relationship Management: <subject>".
5. **Personas through sail:** as `alex.analyst` the row shows and "Read" opened the note; the chat cannot be driven through sail. As `sam.supervisor` the row shows.
6. **As `alex.analyst` through sail on the main case SO-545:**
   - every link opened its content and closed again: "Read it" on both plan halves, "Show the detail", "Read the reply", "See the 14 cases", "Read the agent's written assessment", "Full audit trail";
   - the dialog: 80,000 changed the second line, the subject and the "Borrow" line and showed "Why you changed it"; Reset put 100,000 back and removed the reason field; 100,001 read "Enter a whole number from 1 to 100,000.";
   - an approval that changed only the "Why" line, with a reason: the event starts "Plan approved with the borrow request edited:", "What happened" reads "Alex Analyst approved the plan and edited the borrow request.", the borrow half reads "Alex Analyst edited the borrow request." with the reason, and 72 seconds after the start the case had closed itself and the Resolution card read "Accepted with a change." with no "Borrowed" sentence.
7. **Prepare using both:** run 111, READY, "Ready to present on Snowflake and Databricks. Loaded today at 12:37 AM by Scott Thorn." Main case SO-550, escalation SO-551, released SO-552 to SO-554. Read through `SO_demoRunState`, not from the console page. The test note and the approval went with run 110's cases.

## Not verified

- A real chat answer, and every click after it: both buttons, both confirmation lines, both failure lines, Discard, a second answer clearing the draft. The two process starts in the buttons were accepted when saved and have never run from the screen.
- The four outputs on the chat agents.
- The page showing a note without a refresh: nothing clicked a button, so nothing changed the counter.
- The draft's required check and character limits in a browser. The render showed neither on the two fields. The process refuses an empty subject or body and a long body whatever the fields do.
- A persona starting either process from the chat: every start was the design account's.
- A note sent between two steps of "What happened"; a note to Trade Support; the chat in a one-platform mode.
- Geometry: the buttons and the draft inside the chat's card.
- An open page updating itself after the approval of check 6: both reads were fresh fetches.
- The new run's cases (SO-550 to SO-554) were not rendered.

## Browser checklist (Scott)

NY is prepared on both, run 111, loaded 12:37 AM ET. **The main case's cutoff is about three hours after that load, so by morning the console will not say "Ready to present": press Prepare using both first. The case ids will change.** As `alex.analyst`, on the main case, in both mode:

1. Ask "Does Diamond Trust's record back up this prediction?". Under the two platform boxes, two buttons appear: "Add to the case notes" and "Draft a note to Relationship Management". If none shows, check the four outputs on `SO_AskAgentBoth`.
2. "Add to the case notes": "Added to the case notes at <time>." appears, the button greys out, and "Full audit trail" shows a Note under Alex's name with the question and both answers.
3. "Draft a note to Relationship Management": the draft opens with a subject and three paragraphs, and the figures match the answer.
4. Edit a sentence and press "Send and log on the case": the draft closes, "Sent to Relationship Management at <time> and logged on the case." appears, and "What happened" gains "Alex Analyst sent a note to Relationship Management." without a refresh. "Read" shows the note as edited.
5. "Discard" closes a draft and writes nothing.
6. Ask "How unusual is this trade?": only "Add to the case notes" shows.
7. Ask a second question after sending: the buttons come back for the new answer, and both confirmation lines are gone.
8. The buttons and the draft fit inside the chat's card, with nothing cut off.
9. Clear the subject or the body and press Send: the field asks for it and nothing is sent.

Still open from earlier prompts (`TODO.md`): all eight checks of `prompts/034b`; of `prompts/034`, the chat inside its card, Trade details, the other cases and a Snowflake-only run; of `prompts/035`, the dialog's two cards side by side, the change on the case screen, the close on an open page, a fresh case approved as written and the watchlist's panel.

## Deviations from the prompt

- A limit of 255 characters on the subject, in the process and on the field. The prompt limits the body only.
- Wordings the prompt does not give: "The note was not added."; "A note was sent to <team>." where a message names no sender; "The note names no team."; "The note could not be stored. <error>".
- The case note is cut at 4,000 characters with " …".
- `SO_chatNoteTexts` also returns `answered`, `request` and `teams`; a second constant, `SO_PM_ADD_COMMENT_CASE`; `SO_caseScreenFacts` returns two more values.
- Check 1's control is two rows, not the whole table.
- In check 6 one press landed on another link, because sail renumbers unnamed links. Every link in the prompt's list was still opened and closed.
- The pack's `references/process-models.md` was not read before the process model was created; the model was built from `SO_addCommentCase` and `SO_approvePlanCase` as read from NY.
- Two Prepares: the first before the checks, because the run at the start was loaded before that day.

## Rulings needed (Scott)

- The session's wordings and the 255-character subject limit, above.
- The reason-only event text, "Plan approved with the borrow request edited: …", carried from `prompts/035`. It ran on NY for the first time in check 6.
- Whether "i made the agent changes" covered the four outputs on all three agents. Step 1 of the checklist answers it.

## Findings

- `=` between one text and a list of text gives one Boolean and compares the text with the whole list written as text: `"a" = {"a", "b"}` is false, `"a; b" = {"a", "b"}` is true, and `1 = {1, 2}` is `true; false`. `contains(list, text)` does what was meant. This is the cause of a defect session 29 found and could not explain.
- sail does not list an agent chat field among a page's components.
- sail names a link by its text only while the text is unique on the page; the numbers of the unnamed ones move.
- `testInterface` took a Map input as a JSON object.
- A field in a validation group renders `required` false in `testInterface`'s tree.

## Promotion candidates

5 new (4 staged, 1 discarded); 1 carried candidate's trigger fired and was ruled and re-staged at gate 5 (a text compared with a list: measured with controls, not promoted here because the skill's source of truth is the Kiro workspace and no docs page was looked up); 8 staged carried; none promoted. Details in `BUILD_LOG.md`, 2026-12-29 session 30. Promotion checkpoint: current through that entry.

## TODO changes

- **Closed:** "`prompts/036`, a chat answer becomes a note: three design calls".
- **Struck as covered by check 6 through sail:** the links in "Browser checks of `prompts/034` that `prompts/034b` did not replace"; items 2, 3 and 4 of "Browser checks of `prompts/035`". No check of `prompts/034b` was covered: all eight are geometry or an open page updating itself.
- **Changed:** "Three things `prompts/035` left" (the reason-only event text has now run); "Four outputs on each chat agent" (`prompts/036` ran on Scott's word; no session can check them).
- **Added:** "Browser checks of `prompts/036`"; "Things `prompts/036` left that nobody has ruled on or measured" (six).

## BUILD_PLAN changes

- Phase 12, Frame C: ✅ 2026-12-29, with two open sub-items (Scott's browser checks of `prompts/036`; the things it left unruled or unmeasured).
- The open browser-check lines of `prompts/034` and `prompts/035` mark what check 6 covered.

## Files

- `.work/p36/`: the six interfaces, `SO_caseScreenFacts` and `SO_chatNoteTexts` as deployed, the templates, and `checks/`.
- `.work/gen/p36_build.py`, `p36_chatNoteTable.sailt`, `p36_noteRead.sailt`; `.work/pm_SO_sendNoteCase.md`.
- `.kiro/steering/project.md`: the `SO Case Message` entry, a new entry "A chat answer becomes a note", and the case screen's entries for `SO_caseChat`, `SO_caseStory`, the page's refresh and the generator, changed in place.
