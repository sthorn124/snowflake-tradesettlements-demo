# Closeout — 2026-12-07 — Phase 6.5 session 3: the resolved case on the case screen, and four small fixes (`prompts/007`)

The session ran in Claude Code. The `credits.py` step was skipped, because `CREDITS.md` is built from Kiro's own records.

## Scope and identity

- Prompt: `prompts/007-phase65-resolved-case.md`, in one session. No mockup, by Scott's ruling of 2026-12-07.
- Every Appian call went through the Dev MCP (server `appian`, plugin 26.9.20, bundle build `20261116-162817`, about 227 tools, every design family present) as `scott.thorn@appian.com`. The reader rule printed `loggedInUser()` on every read, and every event the action models wrote names that account.
- Groups read back this session: `SO Users` holds the groups `SO Administrators`, `SO Analysts` and `SO Supervisors`. `SO Supervisors` has 12 direct users, the design account among them, and no group. `SO Analysts` has one member, `alex.analyst`. `SO Demo Admins` has 10 users and sits outside the tree. So every read below is full scope.
- No sail, by the prompt. The persona sessions on the machine are expired. Nothing was read as `alex.analyst` or `sam.supervisor`.
- The runtime server's tools were never loaded or called. One helper agent made one read-only render of the Demo Admin console under the same account.
- Preflight flags, none a gate:
  - The Dev MCP bundle (build `20261116-162817`, plugin 26.9.20) differs from the pin in `reference/toolchain.md` §1 (`20260930-110421`). The App Market has 26.9.30. Download paths: `https://ny.appiancloud.com/suite/plugins/servlet/stateless/downloads` and `https://ny.appiancloud.com/suite/plugins/servlet/stateless/dev-mcp-bundle`. Say "run the update procedure" to be walked through it.
  - sail differs from its pin. It was not used.
  - `appian-supplemental`: the Claude Code copy equals the repo copy (2026-11-10.4). The copy under `~/.kiro` is newer (2026-11-20.2). Which way to sync is Scott's call; nothing was overwritten.
  - Appian's skill under `~/.claude/skills/appian` has a different manifest from the running bundle; the copy under `~/.kiro/skills/appian` matches, and its references were the ones read (interface checklist, card, columns and side-by-side layouts, rich text, process models).
- The session pressed Prepare twice (19:06:26 and 19:15:06 UTC). Each ran the re-date.

## Where NY stands

- **Loaded run:** cases 196 (hero, Pending Analyst, score 0.60), 197 (escalation, Escalated, 0.38) and 198 (straight-through, Resolved - Straight Through, 0.88, Settled - Corrected), loaded 19:15:34 UTC (run record 17).
- **The console reads:** "Environment OK · data 50,000/50,000 · 9/9 connections" and "Status: Ready to present. Loaded today at 2:15 PM by Scott Thorn." in green, the button enabled, "Loaded now: 15 demo trades · 3 cases", nothing in red.
- **Ready ends at 20:20:40 UTC (3:20 PM Eastern)**, two hours before the hero's cutoff. After that, press Prepare before presenting.
- No throwaway object and no test case is left on NY.

## What changed, by object (versions from readback)

| Object | UUID | Version |
|---|---|---|
| `SO_caseDetail` (interface) | `_a-0000f057-1da8-8000-9c4b-011c48011c48_564319` | 14 → 15, saved 19:04:18 UTC |
| `SO_assignCase` (process model), node 3 | `0000f04e-7ef7-8000-2336-7f0000014e7a` | 13.0 → 14.0, saved 19:04:19 UTC |
| `SO Case Comment` row 49 (standing case SO-45) | record type `c8cdbb02-1f27-4a90-933b-752f65b0f617` | `commentText` only |

Not changed on NY: the watchlist, the supervisor screen, every rule and constant, every record type and group, `SO_recordDispositionCase` (it already writes `resolvedOn`), the other action models, the triage model, the agent, the 17 standing cases, the other 11 standing comments and all 14 standing events.

In the repo: `.work/SO_caseDetail.sail` is the deployed version 15 (fetched after the update and byte-identical to the file that was sent, md5 `90fb6008…`). `.work/gen/render_leaves.py` is new: it prints one saved render's text leaves with colour, size and weight. `.work/gen/zz_caseRows.sail` is the newer source of the throwaway reader rule. `.kiro/steering/project.md` has the new screen rule.

## Part 1: the case screen on a resolved case

A case is resolved when its stored status is "Resolved - Straight Through" or "Resolved - Analyst".

**The RESOLUTION card.** First card under the header row, full width, on resolved cases only. Built from the screen's own card, `SO_railFact` and its type sizes.

- **Disposition:** the stored code.
- **Resolved by:** the first and last name of the person on the case's newest Disposition Recorded entry. Straight-through: the AI chip and "SO Triage Agent". No entry naming a person: the line is left out.
- **Resolved:** the stored `resolvedOn`, in Activity's format ("7 Dec 14:10").
- **Against cutoff:** "Resolved Xh MMm before cutoff" in green or "after cutoff" in red, from `resolvedOn` and the cutoff. The clock is not read.
- **Agent's proposal:** "Agent proposed <stored proposed remediation> at auto-release score N, releases at G." and one verdict in bold ink.
- **Note:** the note written with the disposition, under its writer's name. It also stays in Activity.

**The header and the Timing card.** The priority chip is not shown; the status chip stays. The Cutoff cell reads "Resolved" in the status colour over "cutoff 7 Dec 17:12" in the muted style. The Timing card is not shown. The agent card is unchanged.

**How the disposition note is told from an added comment.** `SO Case Comment` has no field for the kind of note. Read in `SO_recordDispositionCase`: node 5 writes the note with `author: pp!initiator` and `createdOn: now()`, and node 4 writes the Disposition Recorded event with `user: pp!initiator` and `timestamp: now()`, in the same run. The card takes as the note the newest comment whose author is the person on that event and whose `createdOn` is from 0 to 10 seconds before the event's time. Measured on four runs today (cases 191, 192, 194, 195): the note and the event carried the same second each time. On case 191 a comment added 17 seconds before the disposition was not taken as the note. **Limit:** an Add Comment followed within 10 seconds by a Record Disposition with no note, by the same person, would show as the note.

## Part 2: the four small fixes

1. **Penalty.** Under "Penalty accrual (CSDR)" a sub-line from `SO_failSide`: "Paid by us" with the figure in the warning colour as before, or "Paid by the counterparty" with the figure in plain ink. No answer from the rule: no sub-line, plain ink.
2. **Activity** does not list the Comment Added event. The event is still written (event 550 on case 191). The note shows.
3. **`SO_assignCase` node 3** writes "Assigned to <first and last name>". If the directory holds no name for the account it writes the username.
4. **SO-45.** Comment 49 was confirmed to exist, then written once by id. Its second sentence now ends "so chasing the counterparty for funding has time to complete even inside this short window."

**Standing entries that still show a username:** one. Event 113 on case 36 reads "Assigned to alex.analyst from the EQ_FLOW watchlist." It was left, as the prompt says.

## Decisions

- **"cutoff <time>" carries its date** ("cutoff 7 Dec 17:12", Activity's format). `SO_cutoffDisplay`'s own time text marks the next day as "+1", and that mark is relative to today, which a resolved case must not read.
- **The header's bar takes the status colour on a resolved case.** It was the cutoff band's colour, which goes red or amber with the clock.
- **The straight-through verdict is read from the stored status and needs only a score.** The two conditions "the rule has no code" and "the rule's text is not the stored text" are applied to cases a person resolved. This is a reading of the prompt.
- **The penalty line is built on the screen, not through `SO_railFact`'s inline sub-text**, because the prompt asks for a sub-line. The Ops contact line on the same card is built the same way. "Paid by the counterparty" is in the screen's secondary ink (`#454F5C`).
- **The verdict is bold ink with no colour.** The screen's rule is that emphasis is weight, and only "Against cutoff" carries a semantic colour on the card.
- **A line with nothing to show is left out and the others close up**, so the card has no gap.
- **"Different outcome chosen." was shown on a second case of the same run:** the escalation story, case 192, dispositioned "Failed - Penalty Accrued" where the rule's straight-through code is "Settled - Funding Received".
- **Two throwaway cases under `ZZ-P007`** (194 and 195, on standing trades TRD030639 and TRD026551) were created with a cutoff of 12:00 UTC today, so that a disposition would land after the cutoff. Case 195 was given `counterparty_default`, the reason with no straight-through code, and triaged. Both are deleted.
- **`TODO.md`'s `SO_riskTierDisplay` item for the case screen was not taken.** It is not in the prompt.

## Verified, as `scott.thorn@appian.com` (full scope), through the Dev MCP

Every render below is `SO_caseDetail` through `testInterface` with `diagnostics.error: null`. Times on screen are the design account's, UTC−5.

**Before the live update, on a throwaway copy with the same source** (`zz_SO_caseDetail_007`, byte-identical to what was then deployed):

- **Open case, leaf by leaf.** Case 36 rendered on live version 14 and on the copy at the same moment: 3,810 leaves against 3,818; 0 changed, 0 removed, 8 added. All eight belong to one new item, "Paid by us" in the warning colour.
- Cases 188 and 190 of the earlier run, and standing cases 41, 42 and 50, read as they do below.

**On the live version 15** (read back byte-identical to the file sent):

- **Hero resolved by a person (case 191).** After Record Disposition, Settled - Partial Release, with a note:
  - Chips: "Resolved · analyst" only. No "Urgent".
  - Cutoff cell: "Resolved" in green over "cutoff 7 Dec 17:12". No countdown.
  - RESOLUTION: "Settled - Partial Release"; "Scott Thorn"; "7 Dec 14:10"; "Resolved 3h 01m before cutoff" in green; "Agent proposed Accept partial delivery / chase counterparty at auto-release score 72, releases at 80." then " Accepted as proposed."; Note, "Scott Thorn", "Accepted 60% partial delivery from Diamond Trust; balance chased for tomorrow's first cycle."
  - No Timing card. The note is also an entry in Activity.
  - Rows read back: status Resolved - Analyst, `resolvedOn` 19:10:48 UTC, cutoff 22:12:02 UTC, comment 207 and event 552 both at 19:10:48.
- **The other verdict (case 192).** "Failed - Penalty Accrued"; "Agent proposed Treasury funding chase at auto-release score 42, releases at 80." then " Different outcome chosen."; the note under "Scott Thorn".
- **Straight-through (case 198, IFX GY / Rosewood Trust, the final run).** "Resolved · straight through"; Resolved by: the AI chip and "SO Triage Agent"; "7 Dec 14:16"; "Resolved 8h 59m before cutoff"; "Agent proposed Correct & resubmit at auto-release score 88, releases at 80." then " Released by the agent without analyst review."; no Note line; no Timing card.
- **Penalty.**
  - Hero, open (cases 191 and 196): "~1.9K EUR / day" in plain ink, "Paid by the counterparty".
  - Straight-through (case 198): "~63.48 EUR / day" in the warning colour, "Paid by us" in the same colour.
  - Case 192 (a funding gap on a BUY): "Paid by us" in the warning colour.
- **Standing resolved cases.** None errors.
  - 41: Settled - Corrected; Alex Analyst; 7 Dec 13:45; "Resolved 14h 45m before cutoff"; "Agent proposed Correct & resubmit at auto-release score 62, releases at 80." "Accepted as proposed."; no note; "Paid by us".
  - 42: Settled - Borrow Executed; Alex Analyst; 7 Dec 13:45; "Resolved 16h 45m before cutoff"; "Agent proposed Arrange cover borrow / partial release at auto-release score 58, releases at 80." "Accepted as proposed."; no note; "Paid by us".
  - 50: Settled - Borrow Executed; the AI chip and "SO Triage Agent"; 7 Dec 13:45; "Resolved 13h 15m before cutoff"; "… at auto-release score 86, releases at 80." "Released by the agent without analyst review."; no note; "Paid by us".
- **Resolved after the cutoff (case 194, `ZZ-P007`, never triaged).** "Resolved 7h 12m after cutoff" in red. No proposal line, because the case stores no remediation. The note shows. The header's Auto-release cell reads "Not yet scored".
- **A reason with no straight-through code (case 195, `ZZ-P007`, `counterparty_default`).** "Agent proposed Credit-risk escalation at auto-release score 92, releases at 80." and no verdict. "Resolved 7h 14m after cutoff" in red. Penalty in plain ink, "Paid by the counterparty".
- **Activity.**
  - After Add Comment on case 191: a "Note" entry under Scott Thorn with the text, and no Comment Added entry.
  - After Assign on case 191: "Assigned" over "Assigned to Alex Analyst". The process variable read the same.
  - After a person's Escalate on case 193: "Escalated" over "Escalated: <reason>", and a "Note" with the reason. Both entries.
- **An open case still has its Timing card, its countdown and its priority chip** (cases 191 and 196 before the disposition, case 193).
- **No case id:** the "This case is not available to you." card, error null.
- **SO-45, comment 49.**
  - Before: 504 characters, author empty, equal to the transcription character for character, the old sentence present once.
  - After: 524 characters, equal to the old text with only that sentence ending swapped, the old ending present 0 times and the new one once, author still empty, `createdOn` unchanged.
  - The whole comment now reads: "TRD005533 is a sell of GBP/SEK 1-Month Forward at 101.3M GBP notional, predicted to fail on a funding gap at 81% probability. Broker confirmation lag is 0.5 hours against roughly 3.0 hours remaining to cutoff, so chasing the counterparty for funding has time to complete even inside this short window. Eagle Rock Capital is high risk tier at a 20.3% twelve-month fail rate against the 9.2% book average, and the notional is large for the desk; those two facts, not the timing, are what hold this back from automatic release."
- **Cleanup.**
  - `ZZ-P007`: events 555 to 560 and comments 210 to 212 were deleted first and read as absent while cases 194 and 195 still existed. Then the two cases, which read back NOT FOUND.
  - The three throwaway design objects each return HTTP 404: `zz_SO_caseDetail_007` (`…_636622`), `zz_SO_p007_rows` (`…_636616`), `zz_SO_p007_cmp` (`…_636642`).
- **The final Prepare** (19:15:06 UTC, run record 17): `SO_demoRunState` read READY and the console rendered as under "Where NY stands".

## Not verified

- **What `alex.analyst` and `sam.supervisor` see.** No sail. Every read and render is the design account's.
- **Geometry:** whether the card's lines wrap or are cut off, the width of its columns, the AI chip beside "SO Triage Agent". The renders carry no geometry.
- **The forms and the page after a submit.** The four actions were started through `testProcessModel`, not from the record header. That the card appears without a refresh after Record Disposition is step 5 of the browser checklist.
- **An open case whose fail is the counterparty's, leaf by leaf against version 14.** The comparison was on case 36, where the fail is ours. The hero was read on version 15 (figure in plain ink, the sub-line) but not compared leaf by leaf.
- **Three branches of the card were not reached:** a person-resolved case with no Disposition Recorded entry naming a person; a case whose stored remediation differs from what the rule returns now; a scored case with no stored remediation. No row on NY is in any of those states.
- **The username fallback in `SO_assignCase`.** Every account tried has a name.

## Findings

- **On the first Prepare of the session the straight-through story was held.** Case 193 came back from the agent with a score of 0 and an empty assessment (comment 205 has no text). Its entry reads "Held for analyst review: auto-release score 0, releases at 80 — proposed Correct & resubmit." The console said "Not ready. The straight-through case is Awaiting review, not Resolved · straight through. Prepare the demo again." The next Prepare scored the same story 0.88 and released it. One draw. The process instance was not read. Nothing this session changed is on the triage path.
- **The header's Auto-release cell is unchanged on a resolved case.** On a case a person resolved it still reads "Held for review" in amber, beside the green "Resolved". The prompt changes the Cutoff cell and the priority chip only.
- **"Against cutoff" is green whenever the resolution precedes the cutoff, whatever the code.** Case 192 read "Failed - Penalty Accrued" beside "Resolved 2h 25m before cutoff" in green. That pairing was made by the test; the line is built as the prompt says.
- **`testProcessModel` took a Date and Time input** ("2026-12-07 12:00:00") and stored it as 12:00 UTC. An older note in the log says the cutoff could not be passed that way.
- **`testProcessModel` on `SO_triageCase` returned a transport timeout while the run completed.** The rows showed the triage had finished. It was not run again. The supplemental already records this.
- **The Prepare left the earlier run's comments in the table, hidden**, as before. The open Reset item in `TODO.md` carries it.

## Rulings needed

1. **The Auto-release cell on a resolved case.** It still reads "Held for review" in amber on a case a person resolved. Leave it, or mute it on resolved cases. Nothing is changed until Scott says.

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

## Promotion candidates

Promotion candidates: 1 found; none promoted; 1 listed.

- **Staged, gate 1 (one observation):** `testProcessModel` accepts a Date and Time process parameter as "yyyy-MM-dd HH:mm:ss" and the value is taken as UTC. Trigger: the next process started through `testProcessModel` with a date-and-time parameter, on any build.
- **Unchanged, staged:** `testRule` honours `maxResponseSizeBytes`; a node input expression is stored with or without a leading "=".
- **Unchanged, ruled and waiting for the template repo:** the two candidates of 2026-11-13 (an agent's rule tool takes its inputs from the rule as it stands; a record action's page is released when its activity chain ends).

## TODO changes

TODO changes: closed the SO-45 item and the two session 1 items (two Activity entries for one act; the assignee's username). Added a section for this session: the browser checks owed (nine steps), the ruling on the Auto-release cell, the agent run that returned nothing, the three branches not reached, and the limit of finding the disposition note by time. Added today's versions to the open item on the Dev MCP pins.

## BUILD_PLAN changes

- Order, item 3: session 3 recorded as built, with what is left in Phase 6.5 (the Documents list and the hero-story line).
- Phase 6.5, Resolution panel: all five items ticked, 2026-12-07.
- Phase 6.5, Found in session 1: the three open items ticked (two Activity entries for one act, the Comment Added body, the assignee's username).
- Candidates after Phase 11: the Phase 6.5 build struck through as built.
