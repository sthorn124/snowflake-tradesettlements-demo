# The chat agents: four outputs for a note (sheet for `prompts/036`)

**DRAFT, 2026-12-28. Not applied.** Written by the planning chat while `prompts/034b` and `prompts/035` run. Apply it only after Scott has agreed the design of `prompts/036`.

`prompts/036` puts two buttons under a chat answer on the case screen: "Add to the case notes" and "Draft a note to <team>". The page can only read what a chat agent returns as outputs, so each of the three chat agents needs four more.

The three agents: `SO_AskAgentSnowflake`, `SO_AskAgentDatabricks`, `SO_AskAgentBoth`. The steps are the same on each.

## Step 1 · Add four outputs

All four are Text. The names are case-sensitive.

| Name | Description to paste |
|---|---|
| `question` | The person's latest message, word for word. |
| `noteTopic` | What the answer is mainly about, as exactly one of: COUNTERPARTY_RECORD, CLIENT_DELIVERY, OUR_FUNDING, COUNTERPARTY_CREDIT, BOOKING_ERROR, NONE. |
| `noteSubject` | A subject line of at most 90 characters for a note about the answer. Exactly "none" when noteTopic is NONE. |
| `noteBody` | One or two sentences that state what the data shows, with its figures. Exactly "none" when noteTopic is NONE. |

Leave the outputs each agent already has (`snowflakeFinding`, `databricksFinding`).

## Step 2 · Paste this section at the very end of the instructions

The same text for all three agents. Paste it after the last line of the instructions and change nothing above it.

```text
### Note outputs
Set four more outputs on every message, before you reply. The page uses them to offer the person a note about your answer. The person does not see them unless they ask for the note.
- question: the person's latest message, word for word.
- noteTopic: what your answer is mainly about. Write exactly one of these words.
  - COUNTERPARTY_RECORD: a counterparty's record with us, meaning its settlement fails, its fail rate or how late its fails run.
  - CLIENT_DELIVERY: a delivery we owe to a client that depends on this trade.
  - OUR_FUNDING: our own cash or funding for a purchase.
  - COUNTERPARTY_CREDIT: whether a counterparty will perform at all, such as its counterparty default fails.
  - BOOKING_ERROR: booking or instruction errors, such as operational error fails.
  - NONE: anything else, and every message where no tool returned data.
  When the answer covers a counterparty's record together with something else, write COUNTERPARTY_RECORD. An answer about this trade's size or its risk tier alone is NONE.
- noteSubject: one line of at most 90 characters that names who or what the answer is about and its key figures, for example "Diamond Trust: 87 fails for insufficient securities, 8.1 days late on average". Write exactly "none" when noteTopic is NONE.
- noteBody: one or two sentences that state what the data shows, written for a reader outside the settlements desk, for example "Diamond Trust has failed 228 settlements with us, 87 of them for insufficient securities. Those ran 8.1 days late on average." Every figure comes from a tool's answer to this message. No greeting, no request and no sign-off, because the page adds those. Write exactly "none" when noteTopic is NONE.
```

## Step 3 · Test each agent in its own chat test

1. Ask: "How many settlement fails has Diamond Trust had, and how many were for insufficient securities?"
   - `noteTopic` should be COUNTERPARTY_RECORD.
   - `noteSubject` and `noteBody` should carry 228 and 87.
   - `question` should be the question as typed.
2. Ask: "What is the overall settlement fail rate?"
   - `noteTopic` should be NONE, and `noteSubject` and `noteBody` should each be "none".

The answers in the chat itself should read as they did before.

## What the page does with them

For the record, so the sheet and the screen stay in step. `prompts/036` holds the detail.

- **"Add to the case notes"** stores one note on the case, under the analyst's name: the question, then what each platform answered.
- **"Draft a note to <team>"** opens a draft. An Appian rule picks the team from `noteTopic`. The subject is `noteSubject`. The body is `noteBody`, then a line about the case from stored values, then the team's standard request. The analyst edits it and sends it, and it is logged on the case.
- **NONE** shows the first button only.
