# 038 · Phase 12 · Rulings and wording from the sail checks

Run this after `prompts/037` has closed out. It is small: one action's visibility, one tooltip sentence, one apostrophe, and the records. It also runs through sail the two checks `prompts/037` left for Scott's browser.

Scott's go, 2026-12-29: "give me a prompt to anser the questions and wording stuff". The answers are the planning chat's, recorded in `TODO.md` that day.

## How to work

- The checks at the end are the whole budget. No screen comparisons and no throwaway `zz` copies. One page render, in check 5.
- Read each object from NY before changing it, and confirm it equals the repo copy named below. If it does not, stop and say so.
- Pass a file path on every `updateInterface` call. Never put a whole interface source into the conversation.
- Before Part 1, read the docs for a record action's visibility and for the group-membership function you use (core §5).
- Prepare using both first, unless the console already reads Ready.

## Part 1 · Record Disposition on an escalated case is the supervisor's

Today the Record Disposition action on `SO Settlement Case` is offered on every case that is not resolved, to anyone. So an analyst can close an escalation, on a page whose pane tells him "Nothing needed from you. With the supervisor."

- **Change:** on a case whose status is Escalated, offer the action only to a member of `SO Supervisors`. Use the membership test `SO_caseNextStep` already uses for an escalated case.
- **Every other status:** as now.
- **Nothing else about the action changes:** its name, form, process and tooltip stay.
- Assign stays as it is. It is offered on New, in-triage and awaiting-review cases only, by the build's rule since September.

## Part 2 · The Value at risk tooltip in both mode

The tile's tooltip on the watchlist and on the Supervisor page starts "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here." In both mode the predictions are Databricks'.

- **In both mode only,** that first sentence becomes: "Live from Snowflake: the value of the trades Databricks flagged, read from Snowflake's trade data, not copied here."
- The note on the conversion basis follows it, as now.
- In Snowflake-only and Databricks-only mode the sentence stays word for word.
- No logo is added or moved.
- **Start from** `.work/p32/SO_analystWatchlist.sail` (version 35) and `.work/p31/SO_supervisorCommand.sail` (version 26).

## Part 3 · The chat's apostrophe

On a case whose counterparty's name ends in s, the chat's welcome reads "How does Horizon Securities's settlement fail rate compare with the rest of the book?"

- **Change:** a name ending in s takes the apostrophe alone, as the welcome's first question and `SO_planForCase` already do: "How does Horizon Securities' settlement fail rate compare with the rest of the book?"
- **The case screen is generated.** Copy `.work/gen/p36_build.py` and `.work/p36/tpl/` for this prompt and make the change there. The other five interfaces and `SO_caseScreenFacts` must come out equal to `.work/p36/`'s. Save only what changed, and put the deployed sources in `.work/p38/`.

## Part 4 · Records

**`project.md`:**

- **Known data artifacts, the entry on SO-45.** Replace its talk-track sentence with: "**Talk track:** a supervisor may take a case. To show reassigning, open Assign on a case awaiting review (SO-36, SO-44 or SO-47). Assign is not offered once a case is in remediation or escalated."
- **Working style, under "Record actions live in the record header".** Add one short table: which status offers which action, after Part 1. Write it from a readback of the record type's five actions, not from the log.
- **Build parameters, Security groups.** Add that `SO Administrators` is also a member of `SO Users` (read back 2026-12-28).
- **Files in this repo, the line on `browser-walkthrough.md`.** It is now a short pass with a reference under it, and the ruling on Assign is no longer open.

**`TODO.md`:** close the items Parts 1 to 3 settle, and the two on Assign and on `SO Administrators`.

## Checks

As the design account unless a persona is named. If a persona's sail session is not live, say so and skip its checks.

1. **Readback:** the Record Disposition action's visibility as stored, and no error from the record type's validation.
2. **Who is offered Record Disposition,** through sail. A visibility expression that throws hides its action and reports nothing, so read both sides.
   - As `alex.analyst`, the escalated demo case (TRD9DEMO02): the header offers Add Comment and **not** Record Disposition.
   - As `sam.supervisor`, the same case: Record Disposition and Add Comment.
   - As `alex.analyst`, the main case (TRD9DEMO01): Record Disposition, Assign, Escalate and Add Comment, as before.
   - As `alex.analyst`, standing case SO-38 (in remediation): Record Disposition is still offered. Do not press it.
3. **Assign, as `alex.analyst` through sail, on the main case:** assign it to Alex Analyst. "Full audit trail" gains "Assigned to Alex Analyst".
4. **The tooltip,** from sail's stored page data: the new sentence on the watchlist as `alex.analyst` and on the Supervisor page as `sam.supervisor`, each followed by the basis note. For the one-platform modes, show from the two sources' diffs that their sentences did not change. No extra Prepare for this.
5. **The apostrophe.** One render of the escalated demo case: the chat's welcome holds "How does Horizon Securities' settlement fail rate compare with the rest of the book?" and no "Securities's". sail does not list the chat, so this is the render.
6. **The two record pages behind the evidence links,** which `prompts/037` could not read.
   - As `alex.analyst` through sail, on the main case with the evidence detail open: follow "Diamond Trust", then its Summary tab. Go back and do the same for "Prediction TRD9DEMO01".
   - Read from the two record types what their summary view is.
   - Say in plain words what each page shows under its title. **Fix nothing.** A blank page is a finding with its own `TODO.md` item.
7. **The generator:** the five other pieces and the facts rule equal `.work/p36/`'s.

The assignment of check 3 is on this run's main case. Scott's pass starts with a Prepare of his own, which clears it.

## Scott's browser checklist

`browser-walkthrough.md`, "The pass": ten steps, the last two only for a one-platform showing. In Part I of that file, strike I2 when check 3 passes, and I1 when check 6 says what the pages show.
