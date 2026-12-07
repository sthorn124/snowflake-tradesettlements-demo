# Phase 6.5, session 3: the resolved case, and four small fixes

This is the last session of Phase 6.5. Everything is on the case screen (`SO_caseDetail`), plus one process model and one data fix.

There is no mockup, by Scott's ruling. The deployed case screen is the design. Build each new element from what is already on it: its cards, `SO_railFact`, its colours, and the type sizes in `.kiro/steering/project.md`, Working style.

Read the deployed source of an object before changing it. No sail: every check runs through the Dev MCP as the design account, and says so. Probes go on a throwaway copy whose name starts `zz`, never on the live object.

Scott's yes, given here: delete the `zz` design objects this session created, and any case this session created under the session tag `ZZ-P007` with its comments and events. Nothing else.

## Ruled by Scott

Do not ask about these again.

- No mockup for this session (2026-12-07).
- The watchlist does not change. The "Missed cutoff" row is dropped from the plan (2026-12-07).
- The case screen does not show the Comment Added entry. A person's Escalate keeps its two entries (2026-11-13).
- "Assigned to …" shows the assignee's first and last name (2026-11-13).
- The penalty figure says who pays, and has the warning colour only when the fail is ours (2026-11-13).
- Standing case SO-45's assessment sentence is rewritten (2026-12-07).

## Part 1: The case screen on a resolved case

A case is resolved when its status is "Resolved - Straight Through" or "Resolved - Analyst". An open case looks as it does today, apart from Part 2.

### 1. A new card: RESOLUTION

The first card under the header row, full width, shown only on a resolved case. Label and value pairs in the screen's existing style:

- **Disposition:** the stored code.
- **Resolved by:** the first and last name of the person on the case's Disposition Recorded entry. On a straight-through case: "SO Triage Agent", with the AI chip the agent card uses. If no entry names a person, leave the line off.
- **Resolved:** the stored `resolvedOn`, in the format Activity uses.
- **Against cutoff:** "Resolved Xh Ym before cutoff" in the screen's green, or "Resolved Xh Ym after cutoff" in its red. Computed from `resolvedOn` and the cutoff, never from the clock.
- **Agent's proposal:** "Agent proposed <stored proposed remediation> at auto-release score N, releases at G." N and G as `SO_autoReleaseDisplay` gives them. Then one verdict:
  - straight-through: "Released by the agent without analyst review."
  - resolved by a person, and the disposition is the straight-through code `SO_remediationForCase` returns for the case: "Accepted as proposed."
  - resolved by a person, with a different code: "Different outcome chosen."
  - no verdict when the rule has no code for the case, when the text the rule returns is not the text the case stores, or when the case has no score.
- **Note:** the note written with the disposition, under its writer's name. Read `SO_recordDispositionCase` to see how to tell that note from an added comment, and say how in the close-out. No note: leave the line off. The note also stays in Activity.

If Record Disposition does not write `resolvedOn`, add it to that model's write of the case and say so. Do not read the time from anywhere else.

### 2. The header and the Timing card

- The priority chip ("Urgent", "High" or "Standard") is not shown. The status chip stays.
- The header's Cutoff cell reads "Resolved" in the status colour, with "cutoff <time>" under it in the muted style. No countdown, no "Past cutoff", no red or amber, whatever the clock says.
- The Timing card is not shown. The RESOLUTION card carries the timing.
- The agent card does not change. Its reasoning stays as history.

## Part 2: Four small fixes

1. **Who pays the penalty.** In the EXPOSURE IF FAIL card, on every case, "Penalty accrual (CSDR)" takes a sub-line from `SO_failSide`:
   - "ours": "Paid by us", warning colour as today.
   - "theirs": "Paid by the counterparty", plain ink.
   - no answer: no sub-line, plain ink.
   The amount does not change.
2. **Comment Added.** In Activity, an entry of the type Comment Added is not shown. The note written with it is. The event is still written, and nothing is deleted.
3. **Assignee's name.** `SO_assignCase` writes "Assigned to <first and last name>" for new entries. Standing entries are left as they are; list any that still show a username.
4. **SO-45.** Standing case 45, comment 49. One sentence gets a new ending. From "so a treasury chase has time to complete even inside this short window." to "so chasing the counterparty for funding has time to complete even inside this short window." One write by id, after confirming the comment exists. Read the whole comment back.

## Verification, as the design account

- **Hero, resolved by a person.** Record a disposition of Settled - Partial Release with a note on the hero. The RESOLUTION card shows the disposition, the account's name, the time, "Resolved Xh Ym before cutoff", the agent's proposal with "Accepted as proposed.", and the note. The header reads "Resolved" with no countdown and no priority chip. There is no Timing card. The note is also in Activity.
- **The other verdict.** Show "Different outcome chosen." on a second case or a second run, and say how.
- **Straight-through story** (IFX GY / Rosewood Trust): "SO Triage Agent", "Released by the agent without analyst review.", no note line.
- **Penalty.** Hero: "Paid by the counterparty", plain. Straight-through story: "Paid by us", warning colour.
- **Standing resolved cases** 41, 42 and 50: report what each card shows. Nothing errors, and a line with no data is left off.
- **An open case** renders as before this session apart from the penalty sub-line and colour. Compare the two renders leaf by leaf.
- **Activity.** After Add Comment the screen shows the note and no Comment Added entry. After a person's Escalate it shows both entries. After Assign the entry shows the name.
- **SO-45.** The comment reads back with the new ending and no other change.
- Finish on a fresh Prepare. The console reads "Ready to present".

What each persona should see. A session cannot check these without sail, so they are Scott's:

- `alex.analyst`: the RESOLUTION card on her desk's resolved cases. The watchlist is unchanged.
- `sam.supervisor`: the Supervisor page is unchanged. SO-45's assessment and its stored remediation agree.

## Operator's browser checklist (Scott)

1. Demo Admin: press Prepare the demo and wait for "Ready to present".
2. Open the SAP GY / Diamond Trust case. The penalty figure says "Paid by the counterparty" and is not amber.
3. Add Comment, type a line, submit. Activity shows your note and no "Comment Added" entry.
4. Assign the case to anyone. The new Activity entry shows the person's name, not a username.
5. Record Disposition, choose Settled - Partial Release, type a note, submit. Do not refresh. The RESOLUTION card is at the top: your name, the time, "Resolved … before cutoff", "Accepted as proposed.", your note. The header reads "Resolved", with no countdown and no "Urgent" chip. There is no Timing card.
6. Cases page: open the IFX GY / Rosewood Trust case. The card says "SO Triage Agent" and "Released by the agent without analyst review." Its penalty figure says "Paid by us" and is amber.
7. As `sam.supervisor`: open the FX case SO-45. The agent's text says "so chasing the counterparty for funding has time to complete even inside this short window."
8. Look at the new card at your usual zoom: nothing wraps badly or is cut off.
9. Demo Admin: press Prepare the demo again.

## Close-out

Core §10. Write the new screen rule into `.kiro/steering/project.md`: what a resolved case shows.
