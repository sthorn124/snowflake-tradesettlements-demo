# SO_sendNoteCase — outline (as created 2026-12-29, `prompts/036`)

Process model `0001f0f0-17ee-8000-31eb-7f0000014e7a` (Designer id 8954), in the folder of the record actions' models (`5f7c8683-5e88-4782-b217-7978c6321f0e`), alert group `SO Administrators`. Constant `cons!SO_PM_SEND_NOTE_CASE` (`_a-0000f0e2-dcf6-8000-9c71-011c48011c48_650400`).

**What it is for.** The case screen's chat can turn an answer into a note to another team. `SO_caseChat`'s "Send and log on the case" button starts this model synchronously with what the draft's fields hold, and reads `pv!ok` and `pv!message` back, as the console's Prepare buttons read `SO_prepareRun`'s. It has no start form and no record action.

Security, read back: administrator `SO Administrators`; viewer `SO Users`, `SO Supervisors`, `SO Analysts` (the role map of `SO_approvePlanCase` and `SO_addCommentCase`). The page needs viewer to read the two variables back.

## Process variables
- `caseId` (Integer), `toName`, `subject`, `body` (Text): parameters, none required, so a start with one missing answers with a sentence and not a start error
- `ok` (Boolean), `message` (Text): what the page reads
- `check` (Text): "OK", or the sentence saying why the note cannot be sent (node 3)
- `errMsg` (Boolean), `errMsgMsg` (Text): the write's error flag and message

## Nodes (every connection activity-chained)
| # | Type | Name | What it does |
|---|---|---|---|
| 1 | Start | Start | |
| 3 | Script task | Check the note | One query of the case (its desk) and one answer into `pv!check`. The teams are `rule!SO_chatNoteTexts(agentName: null, desk: <the case's desk>).teams`: the table's five, with the desk in "Trade Support (<desk>)". In this order: no such case → "Case SO-<id> was not found."; `toName` (trimmed) not one of the teams → "<toName> is not a team a note can be sent to." (empty: "The note names no team."); empty subject → "The note has no subject."; subject over 255 characters → "The subject is longer than 255 characters."; empty body → "The note has no body."; body over 4,000 characters → "The body is <n> characters; a note holds 4,000 at most."; otherwise "OK" |
| 4 | XOR | Note can be sent? | `pv!check = "OK"` → 5 ("send"); otherwise → 8 ("refuse - write nothing") |
| 5 | Write Records (`SO Case Message`) | Write the note | One row: `caseId`, kind `TEAM_NOTE`, direction `SENT`, `fromName` "Settlement Operations", `toName` and `subject` trimmed, `body` as given, `sentOn` now(), `sentBy` pp!initiator. Does not pause on error; error flag and message to `pv!errMsg`, `pv!errMsgMsg` |
| 6 | XOR | Stored? | No error → 7; otherwise → 9 |
| 7 | Script task | Report: sent | `ok` true; `message` "Sent to <toName> and logged on case SO-<id>." |
| 8 | Script task | Refuse | `ok` false; `message` = `pv!check` |
| 9 | Script task | Report: not stored | `ok` false; `message` "The note could not be stored. <the write's error>" |
| 2 | End | End | Terminate event |

Nothing else is written: no status change, no event, no reply. Every node runs as the initiator.

## Notes
- The subject limit of 255 is this model's own, not the prompt's: the subject column's width is not measured, and the chat agents' subject is 90 characters at most.
- Between node 3 and node 5 a Prepare could delete the case; the note would then be stored on a case that no longer exists, and nothing can read it (`SO Case Message` is readable only through its case). Not guarded: the window is under a second.

## Measured
See `BUILD_LOG.md`, 2026-12-29 (`prompts/036` check 2).
