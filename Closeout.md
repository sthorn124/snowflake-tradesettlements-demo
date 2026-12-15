# Closeout — 2026-12-15 — Phase 12 session 8: the agent card, chat half (`prompts/015`)

**Is the chat tray built?** Yes. `SO_caseDetail` is at version 23. At the foot of the agent card, on every case, a tray holds:
- **the chat** "Ask a follow-up", on the chat agent of the current mode;
- **"Sources for the latest answer"**, one card per platform the mode uses.

The Ask card has left the rail, which now holds Timing and Activity.

**Is the triage fix confirmed?**
- **The tool-name fault is gone.** Every Prepare ended Ready, and every one of the thirty findings in five Prepares equals the data. No run summary names `snowflake_analyst` or "the analyst tool", and the Prepare using both is back to 96 s from 156 s.
- **One condition is not met as the prompt wrote it.** No run summary names `settlement_risk_agent` by its tool name. Five of the six Snowflake-mode and both-mode summaries say it in words ("the Snowflake agent", "the Cortex agent"), and one names no tool.
- **Nothing was changed on the triage side**, by the prompt. Scott rules after one look in Agent Studio (TODO).

NY is left prepared on both: "Ready to present on Snowflake and Databricks. Loaded today at 11:40 PM by Scott Thorn." (evening of 2026-12-14 in New York; dates here are UTC).

## Scope and identity

- **The Dev MCP.** Every read, write, render, Prepare and process-variable read went through it as `scott.thorn@appian.com`. That account is in `SO Supervisors` (full scope) and `SO Demo Admins`, and not in `SO Analysts`.
- **sail personas.** Persona checks ran through sail as `alex.analyst` (`~/.sail-alex.analyst`) and `sam.supervisor` (`~/.sail-sam.supervisor`), both live after Scott logged them in mid-session. Their pages fit each account. Nothing was submitted as either.
- **Not used:** the runtime server. Snowflake and Databricks were reached only through Appian.
- **Claude Code.** The session ran in Claude Code. `credits.py` was not run, because it reads Kiro's session store, so this file has no credits line.

## Preflight

- **Connection.** The plan is real. The `appian` entry runs `lcp_mcp_server` with 232 tools: plugin 26.9.35, build `20261207-185142`, App Market up to date.
- **Drift, reported and not acted on:**
  - `reference/toolchain.md` §1 still pins build `20260930-110421`;
  - the sail pin differs;
  - the `~/.kiro` skill copies are older (2026-11-20.2) than `~/.claude`'s (2026-12-08, equal to the repo).
- **Default sail session.** The default `~/.sail` holds an expired session for `fraud.specialist`. It should be empty (core §6); it was left alone.
- **Groups**, read back as recorded: `SO Analysts` holds `alex.analyst` only; `SO Supervisors` 12 users; `SO Demo Admins` 10. Supervisors are not inside analysts.
- **Mode at start:** BOTH, with `SO_USE_DATABRICKS_AGENT` true.
- **Pre-check passed.** `SO_AskAgentSnowflake` and `SO_AskAgentBoth` exist on NY.

## Part 1: the triage fix

| Run | Mode | Status line | Time | `prompts/014` |
|---|---|---|---|---|
| 45 | Snowflake | "Ready to present on Snowflake. Loaded today at 11:28 PM by Scott Thorn." | 81 s | 77 s |
| 46 | Databricks | "Ready to present on Databricks. Loaded today at 11:30 PM by Scott Thorn." | 82 s | 77 s |
| 47 | Both | "Ready to present on Snowflake and Databricks. Loaded today at 11:34 PM by Scott Thorn." | 96 s | 156 s |
| 48 | Snowflake | "Ready to present on Snowflake. Loaded today at 11:36 PM by Scott Thorn." | 68 s | |
| 49 | Both | "Ready to present on Snowflake and Databricks. Loaded today at 11:40 PM by Scott Thorn." | 96 s | |

Runs 48 and 49 were extra. 48 was for the Snowflake hero on version 23, and 49 is the end state the prompt asks for.

**The findings.** All thirty equal the data:
- **History:** Diamond Trust 228 / 87, Horizon Securities 227 / 70, Rosewood Trust 49 / 13 (FAILED rows through the mode's settlement-history record type).
- **Drivers:** the demo trades' factors and tiers (83%, 81%, 72%).
- **Lanes:** every story in its scripted lane, `triageDataMode` equal to the run's mode, no "unavailable".

**The nine run summaries of runs 45 to 47:**
- **Snowflake and both mode:**
  - SO-280: "I asked the Snowflake agent both questions once"
  - SO-281: "I made two Cortex lookups"
  - SO-282: "I queried the Snowflake agent twice"
  - SO-286: "I called the Cortex agent, the Genie tool (polled to completion) and the remediation rule once each"
  - SO-288: "I called the Cortex history lookup, the Genie risk-factor lookup and propose_remediation once each"
- **SO-287 names no tool:** "SO-287 (TRD9DEMO02) is assessed and escalated to an analyst with confidence 0.3. The proposed remediation is a Treasury funding chase at HIGH urgency. The broker confirmation lag (26.07h) is longer than the 2 hours left to cutoff, so the fix can't finish in time. The counterparty, Horizon Securities, is also high risk with a materially elevated fail rate."
  - Its stored fields: `decisionReason` "Confirmation takes 26.0h and 2.4h were left to cutoff."; `historyFinding` "227 settlement fails. 70 for funding gap."; `driversFinding` "Counterparty risk is the top driver. Slow confirmation is second. Scored Critical at 81%."; `triageDataMode` "BOTH".
- **Databricks mode:** all three say Genie was asked once.
- **No summary** contains `snowflake_analyst`, "the analyst tool" or `settlement_risk_agent`.
- **Which tool an agent holds is not readable over the Dev MCP:** `getAgent` answered HTTP 401.

## What changed, by object

- **`SO_caseDetail`** (`_a-0000f057-1da8-8000-9c4b-011c48011c48_564319`), version 21 → 22 → 23, generated by `.work/gen/p15_tray_patch.py`:
  - **The chat**, on the left (3X). The agent follows `SO_triageAgentMode()`: `SO_AskAgentSnowflake`, `SO_AskAgentDatabricks` or `SO_AskAgentBoth`. Title "Ask a follow-up"; placeholder "Your question"; no session picker; height MEDIUM.
    - Context: "For context, the case in front of me is trade … , risk tier <tier>, fail probability <N>%."
    - Welcome: "Ask your own question, or try one of these:", then "How unusual is this trade?" and the old Ask card's first two questions.
    - `outputsSaveInto` keeps `snowflakeFinding`, `databricksFinding` and the time in page variables.
  - **The source cards**, on the right (2X), Snowflake first: a `#29B5E8` or `#FF3621` top bar and the mark with "Snowflake · Cortex Agent" or "Databricks · Genie". Their states:
    - "Standing by" (slate);
    - "No answer · HH:mm" (amber), "<Platform> did not return an answer to this question.";
    - "Live · HH:mm" (green): one finding per line, with the label, a large figure, the rest bold and the detail under it, then "LINEAGE · asked of the Cortex agent" or "asked of Genie".

    No table and no record link: a departure from the mockup, by the planning chat's ruling, logged.
  - **The rail.** The Ask card is removed, so the rail holds Timing and Activity.
  - **Version 23** shows a line with no label or no figure whole, as written. Version 22 had split off its label and dropped its full stop, which check 3 caught.
- **`SO_askPanel`**: not changed. The supervisor page is its only caller now.
- **No Appian logo**: SO Artifacts holds no "SO Appian logo", so no constant was made.
- **`SO Snowflake MCP` and `SO Databricks MCP`**: both read back with viewer `SO Users`. No change.
- **Deleted, on Scott's yes in the prompt:**
  - `zz_p15caseRead` (rule);
  - `zz_p15caseDetailProbe` (interface);
  - `zz_SO_chatProbe` (Scott's interface of 2026-12-14).

  Dependents were read first (the application only), and each read back 404 after the delete.
- **No write to `SO_triageCase`.**
- **Repo:**
  - `.work/p12new/SO_caseDetail.sail` (version 23);
  - `.work/gen/p15_tray_patch.py`, `.work/gen/p15_trayCheck.py`;
  - `BUILD_LOG.md`, `TODO.md`, `BUILD_PLAN.md`;
  - `.kiro/steering/project.md`: the agent card section, the Ask panel's callers, the files list.

## Verified

- **Check 2, the hero after a Prepare** (design account, `error: null`):
  - **Databricks** (SO-283): the Databricks chat agent and one "Databricks · Genie" card, "Standing by". "Snowflake", "Cortex", the Snowflake icon, its colour and the other agents' ids appear nowhere in the render.
  - **Both** (SO-286): the both agent, and two "Standing by" cards with their two bodies.
  - **Snowflake** (SO-289, version 23): the Snowflake chat agent and one "Snowflake · Cortex Agent" card. "Databricks", "Genie", the cubes icon, `#FF3621` and the other ids appear nowhere.
- **Check 3, the probe** (forced page variables, case 36):
  - a one-line finding and a two-line finding, "Live · 15:05";
  - "unavailable", "No answer · 15:05" in amber with the sentence;
  - "none", "Standing by";
  - a line with no label and a labelled line with no figure, each shown whole after version 23.

  The clock is 24-hour (20:05 UTC showed 15:05). Before the update, the deployed source equalled version 22 byte for byte.
- **Check 4, standing cases:** each shows the tray.
  - 36, "Awaiting review";
  - 42, "Resolved · analyst" (the rail holds Activity alone, as on any resolved case);
  - 37, "New", "Not yet scored".
- **Check 5, Diamond Trust, through the record types:**
  - **Snowflake:** 1,014 trades, one of them the demo hero then loaded, so 1,013 baseline; 1,013 settlement-history rows; 228 FAILED; stored fail rate 0.1989.
  - **Databricks:** 1,013, 1,013, 228, 0.1989.
  - **So the chat's "1,014" of 2026-12-14 counted the demo hero.** Over the whole history the rate is 228 / 1,013 = 22.5%, against the stored 19.89%.
- **Personas through sail, on run 49:**
  - **As `alex.analyst`, the hero (SO-292):**
    - the tray at the foot of the agent card: a chat widget bound to `SO_AskAgentBoth` (title, placeholder and height as built) and two "Standing by" cards;
    - the rail lists Timing then Activity and no Ask card;
    - Record Disposition opens from the header. It was not submitted.
  - **As `sam.supervisor`:**
    - the escalated case SO-293 shows the tray, with "Why escalated" and the breached window;
    - the Supervisor page's "ASK ACROSS THE BOOK" is as before: the Snowflake blurb, three chips, the field and "Ask".

## Not verified, and why

- **A real chat answer.** No conversation was held, so the cards' Live and No answer states were seen only with forced values. Whether a persona can run a chat agent, how long an answer takes, and the geometry are browser checks.
- **Which Snowflake tool each triage agent holds.** The Dev MCP cannot read an agent.

## Browser checklist (Scott; also in `TODO.md`)

NY is prepared on both.
1. **The hero as `alex.analyst`:** the tray at the foot of the agent card, the chat "Ask a follow-up" with three questions, and two "Standing by" cards.
2. **Ask "How unusual is this trade?":** when the answer finishes, the cards read "Live · <time>" with the figures large and a lineage line. Note the seconds it takes.
3. **A second question:** the cards show its findings.
4. **Refresh:** both cards read "Standing by" again.
5. **Prepare using Snowflake:** one "Snowflake · Cortex Agent" card, and Databricks named nowhere, answer included.
6. **Prepare using Databricks:** one "Databricks · Genie" card, and Snowflake named nowhere.
7. **As `sam.supervisor`:** the escalated case shows the tray, and the Supervisor page's Ask box answers as before.

Geometry: the chat left and the cards right; nothing cut off; the rail without a gap where Ask was.

## Rulings needed

- **`settlement_risk_agent` in the run summaries.** In Agent Studio, check that the Snowflake tool on `SO_TriageAgent` and `SO_TriageAgentBoth` is `settlement_risk_agent` and that `trade_settlement_analyst` is on neither. Then rule whether the summaries' words are enough.
- **Diamond Trust's two rates** (22.5% over the whole history, 19.89% stored). The planning chat's proposal is a Known data artifact with one line for the room, and it is still Scott's to rule.

## Findings

- **`isChatAgent: false` on all three chat agents.** `a!agentChatField` renders it for each, in the render and in sail's YAML. Not interpreted.
- **sail's listing leaves out a chat field and tag text.** They are only in its stored YAML (staged below).

## Promotion candidates

Promotion candidates: 1 new, staged; 1 re-staged; none promoted.
- **Staged (gate 1):** sail's listing prints nothing for an agent chat field or for a tag's text; read the stored YAML. *Trigger: the next sail check of a page with tags or a chat field.*
- **Re-staged:** an agent told about a tool it does not hold substitutes or gives up. It no longer does, but what Scott changed is not recorded. *Trigger: Scott says what he changed.*
- **For the Kiro workspace copy of appian-supplemental:** `getAgent` answered HTTP 401 on 26.9.35, so the limit `getAiSkill/native-api-401` holds. Its version goes from 26.9.20 to 26.9.35. The repo copy was not edited.

## TODO changes

- **Added:** "Browser checks of `prompts/015`, the chat tray" and "No triage run summary names `settlement_risk_agent` by its tool name".
- **Closed:**
  - "Build the chat agents … then run `prompts/015`";
  - "`SO_TriageAgentBoth` is told about a tool named `snowflake_analyst`";
  - "Delete `zz_SO_chatProbe`".
- **Amended:** "Browser checks of `prompts/014`" (5), because the rail no longer holds Ask, and the 228 / 1,014 item, with check 5's numbers.

## `BUILD_PLAN.md` changes

- The agent card's chat half is marked ✅ 2026-12-15.
- Added an open item for Scott's browser checks of the chat.

## Credits and elapsed time

The session ran in Claude Code; `credits.py` was not run.
