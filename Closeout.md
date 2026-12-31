# Closeout — 2026-12-30 — prompts/046: the demo's dates follow a settlement calendar

BUILD_LOG session 42. NY is prepared on both, run 133, loaded 9:20 PM ET, main case SO-660 unapproved, escalated SO-661. Ready lasts until about 10:25 PM ET.

**In one paragraph.** The client delivery no longer lands on a weekend or a market holiday. All five parts are built and all ten checks passed. This run was loaded on 31 December (UTC), and the main case now delivers to Vertex Holdings on Monday 4 January; before the change, the same day's load delivered on New Year's Day. The Snowflake script had been run: both platforms carry the same dates on all 15 rows.

## What changed

| Part | Before | Now |
|---|---|---|
| 1 | No calendar | `SO_settlementDay`: the next or previous settlement day, skipping weekends and nine closing days of T2, the euro payment system |
| 2 | The Databricks demo rows counted plain days | They count settlement days, as Snowflake's do |
| 3 | "Next 2 cycles" was two calendar days, so a Friday missed Monday | Two settlement days, in both onward rules |
| 4 | Trade date was the day before Settles | The settlement day before Settles |
| 5 | "We recalled it yesterday and expect it back in 1 to 2 days" | "We've recalled it and expect it back in 1 to 2 days" |

## Five load days, old and new (Databricks rows, nothing written)

| Load, 15:00 UTC | Main case trades > settles, old | New | Client delivery settles, old | New |
|---|---|---|---|---|
| Wed 6 Jan 2027 | Tue 5 > Wed 6 | the same | Thu 7 Jan | the same |
| Fri 8 Jan 2027 | Thu 7 > Fri 8 | the same | **Sat 9 Jan** | Mon 11 Jan |
| Mon 11 Jan 2027 | **Sun 10** > Mon 11 | Fri 8 > Mon 11 | Tue 12 Jan | the same |
| Thu 31 Dec 2026 | Wed 30 > Thu 31 | the same | **Fri 1 Jan, closed** | Mon 4 Jan |
| Thu 25 Mar 2027 | Wed 24 > Thu 25 | the same | **Fri 26 Mar, Good Friday** | Tue 30 Mar |

The client delivery (row 13) trades on the load date in every case, old and new. The main case's matched stamp is 18:12 UTC on its trade date, so Monday's moved from Sunday 10 to Friday 8 January.

**Proven end to end by this run:** a load on Thursday 31 December, on both platforms and on the screens. It also proves the longer window, because 4 January is outside the old one.
**Proven only by the table above:** the ordinary Wednesday, the Friday, the Monday and the Thursday before Easter.

## Checks

| # | As | Check | Result |
|---|---|---|---|
| 1 | design account | The calendar's table: 12 of 12. The control, one date made wrong: 11 of 12 | Pass |
| 2 | design account | Five load times, before and after the change (table above) | Pass |
| 3 | design account | The 17 standing cases: the same onward counts with both windows, on both platforms (SO-41 1, SO-45 1, SO-51 2, the rest 0); all 17 stored remediations still returned | Pass |
| 4 | design account | Prepare using both: 15 rows on each platform with the same dates; row 13 trades 31 Dec, settles 4 Jan | Pass |
| 5 | design account | Main case held at 0.40, escalation at 0.20, three released at 0.92, 0.90 and 0.90; Ready | Pass |
| 6 | `alex.analyst`, sail | "onward on 4 Jan"; "Covers delivery to Vertex Holdings on 4 Jan."; "IT PROTECTS … 4 Jan"; the dialog's "Needed by 4 Jan 2027." Closed without submitting | Pass |
| 7 | `alex.analyst`, sail | Trade date Wed 30 Dec, Settles Thu 31 Dec; "1 in the next 2 cycles" | Pass |
| 8 | `alex.analyst`, sail | The reply has the new sentence; no "yesterday" on the page | Pass |
| 9 | `alex.analyst`, sail | SO-36: only clock-driven lines moved. The old and the new rule give it the same trade date | Pass |
| 10 | `sam.supervisor`, sail | The same delivery date in the plan | Pass |

The evidence is in `.work/p46/checks/` (`results.txt`, `source_diffs.txt` and the sail outputs).

## Objects

| Object | Version |
|---|---|
| `SO_settlementDay` | new, 1 (`_a-0000f0e2-dcf6-8000-9c71-011c48011c48_651495`) |
| `SO_demoFeedDatabricksRecords` | 2 → 3 |
| `SO_demoFeedRows` | 3 → 4 (comment and description only) |
| `SO_onwardDeliveries` | 2 → 3 |
| `SO_firstOnwardDelivery` | 3 → 4 |
| `SO_intakePlan` | 6 → 7 |
| `SO_caseMore` | 7 → 8 |

The deployed sources were read back and equal `.work/p46/`'s. No query was added. Before the change, three of the six live objects differed from the repo only in the site's versioned function name (`a!forEach_26r10`), so the session went on from the live sources, as the prompt allows.

## Worth knowing

- **The list of closing days ends in December 2028.** After that only weekends are skipped until both copies are extended, Appian's and Snowflake's.
- **As before:** a load on a weekend or a closing day still settles that same day; a load after 7 PM Eastern counts as the next day; the generated history keeps its weekend dates.

## Not verified

- **A Friday, Monday or Easter load on the screens and in Snowflake.** It needs a load on such a day. This session did not see the grid of Scott's Snowflake run; check 4 shows the script is in use.
- **Snowflake-only and Databricks-only loads.** The prompt allows one Prepare.

## Deviations

- **Checks 1 to 4 ran through `validateExpression`, not `testRule`.** It evaluates the deployed rules, writes nothing and creates no object.

## Scott's browser checklist

None. Every change is a date or a word, and sail read both.

## Rulings needed

None.

## Promotion candidates

1 found, listed; 10 carried, not exercised; none promoted.

- **Staged at gate 1:** two local variables whose names differ only by case are one variable, and the error blames the record field. Trigger: the next expression that fails that way.

## TODO changes

- **Closed:** "The main case's client delivery can fall on a weekend or a market holiday".
- **Added:** "The settlement calendar's list of closing days ends in December 2028".

## Other records

- **`.kiro/steering/project.md`,** in place: the calendar and its Snowflake twin, the onward window, the demo rows' dates, the Trade date, where the next change to the case screen starts from, and the Files line for `.work/p46/`.
- **`packet-spec.md` and `hero-trade-spec.md`** match what was built; three leftover phrases ("the day after", "the day before") now say settlement day.
- **`BUILD_PLAN.md`:** `prompts/046` done. **`BUILD_LOG.md`:** session 42, with the promotion checkpoint.
- **Scope and identity.** Dev MCP 26.9.35 as `scott.thorn@appian.com`, member of `SO Supervisors`, full scope. sail as `alex.analyst` and `sam.supervisor`. The runtime server was not called; nothing was deleted by hand.
- **Preflight flags, none new to act on:** the App Market has plugin 26.9.40 (NY runs 26.9.35). The preflight script reports an error for both personas because it reads the note beside the site stub as part of the name; both sessions are live.
- **Credits and elapsed time:** the session ran in Claude Code, so `credits.py` was not run and `CREDITS.md` is unchanged.
