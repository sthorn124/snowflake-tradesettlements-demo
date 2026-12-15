# Phase 12, session 8: the agent card, chat half

The second of the two prompts for the agent card (`mockups/case_ask_area.html`; `project.md`, Working style, "The agent card"). Part 1 confirms a fix to the triage agents. Part 2 builds part 4 of the card: the follow-up chat and the sources of its latest answer.

Before this session Scott built the chat agents in Agent Studio from `agent/ask-agents.md`. Check with `listAgents` that `SO_AskAgentSnowflake` and `SO_AskAgentBoth` exist; if not, do Part 1 only and say so.

## Part 1: confirm the triage fix (no build)

In `prompts/014`'s run the runs of `SO_TriageAgentBoth` named a tool it does not hold, `snowflake_analyst`, and a run of `SO_TriageAgent` said it asked "the analyst tool" (`TODO.md`, the item on `SO_TriageAgentBoth`). Scott changed both agents on 2026-12-14.

Press Prepare using Snowflake, then Databricks, then both. Repeat checks 1 and 2 of `prompts/014`, and read the run summary of each of the nine triage runs. Pass means all of:

- every Prepare ends "Ready to present on …";
- no finding reads "unavailable", and every count equals the data;
- no run summary names `snowflake_analyst` or "the analyst tool", and in Snowflake and both mode each says it asked `settlement_risk_agent`.

Report the three times beside 77, 77 and 156 seconds. On a failure, quote the four stored fields and the run summary word for word, change nothing on the triage side, and go on to Part 2.

## Part 2: the chat tray on `SO_caseDetail`

At the foot of the agent card, on every case: a tray with the chat on the left and "Sources for the latest answer" on the right. The mockup's notes give the layout.

**The chat** is an `a!agentChatField`, bound as `SO_askPanel` binds its own. The agent follows `SO_triageAgentMode()`:

| Mode | Agent | Outputs the page saves |
|---|---|---|
| SNOWFLAKE | `SO_AskAgentSnowflake` | `snowflakeFinding` |
| DATABRICKS | `SO_AskAgentDatabricks` | `databricksFinding` |
| BOTH | `SO_AskAgentBoth` | both |

- Input `context`: the line the Ask card composes today, ending with two more facts: ", risk tier <tier>, fail probability <whole percent>."
- Title "Ask a follow-up". Placeholder "Your question". No session picker.
- Welcome message: "Ask your own question, or try one of these:", then one per line: "How unusual is this trade?", and the Ask card's first two questions as it composes them today.
- `outputsSaveInto` saves each output, and the time, into page variables.

**The source cards.** One for each platform the mode uses, Snowflake first. Header as the evidence panes: the logo mark and "Snowflake · Cortex Agent" or "Databricks · Genie". Top bar `#29B5E8` or `#FF3621`. The body follows the saved output:

| Saved output | Tag | Body |
|---|---|---|
| empty or "none" | "Standing by", slate | BOTH: "Answers on trades and settlement history." (Snowflake) and "Answers on fail predictions." (Databricks). One platform: "Answers on trades, settlement history and fail predictions." |
| "unavailable" | "No answer · <HH:mm>", amber | "<Platform> did not return an answer to this question." |
| anything else | "Live · <HH:mm>", green | one finding for each line of the output, then "LINEAGE · asked of the Cortex agent" or "LINEAGE · asked of Genie" |

A finding line reads "<Label>: <Headline>. <Detail>." Show the label as the evidence panes label a finding, the headline with its leading figure large as they do, and the detail under it. A line with no label or no leading figure still shows whole.

These cards carry no table and no record link. For a free question the table would be the agent's guess. That departs from the mockup: log it.

**Also:**

- Take the Ask card out of the rail, which then holds Timing and Activity. Leave `SO_askPanel` alone: the Supervisor page uses it.
- If SO Artifacts holds a document named "SO Appian logo", show it beside "Appian agent" through a new constant.
- A persona's chat needs `SO Users` as viewer on `SO Snowflake MCP` and `SO Databricks MCP`. Read both back and add it where it is missing.

## Rules

- A page cannot hold a conversation under `testInterface`. Check the cards' states in a `zz` probe copy with the page variables forced, then confirm the deployed source is unchanged.
- Docs search before the layout work (core §5).
- No write to `SO_triageCase`.
- Scott's yes, given here: delete any `zz` object this session creates, and `zz_SO_chatProbe`, his chat test page of 2026-12-14. Nothing else.

## Checks

1. Part 1.
2. After each Prepare, the hero's screen as the design account: the tray at the foot of the card, the mode's agent bound, every source card "Standing by". In Snowflake and Databricks mode the other platform is named nowhere in the render.
3. In the probe, each of these renders as the table says: a one-line finding, a two-line finding, "unavailable", "none", and a line with no label.
4. One open, one resolved and one New standing case each show the tray.
5. Diamond Trust, through the record types: its trades, its settlement-history rows, its failed rows and its stored fail rate. Report the four numbers (`TODO.md`, the 228 of 1,014 item).

End on a Prepare using both.

## Verification

Run the persona checks through sail where the start-up report shows a live session for that persona. Otherwise they join Scott's list.

- **`alex.analyst`, on the hero:** the tray sits at the foot of the agent card; the rail has no Ask card; Record Disposition still opens from the header.
- **`sam.supervisor`:** the escalated case shows the tray; the Supervisor page's Ask box is as it was.

**Scott's browser list** (a chat needs a browser), as `alex.analyst` on the hero:

1. Prepared on both, ask "How unusual is this trade?". Pass: an answer of two to four sentences; both cards turn "Live" with the time; the Snowflake card holds a finding on the trade's size and the Databricks card one on its risk tier.
2. Ask the fail-rate question. Pass: the Snowflake card is "Live" and the Databricks card is back to "Standing by".
3. Ask "What is the weather in Boston?". Pass: one sentence that declines, and both cards "Standing by".
4. Prepared on Snowflake, ask "How unusual is this trade?". Pass: one card holding two findings, and Databricks named nowhere.
5. Prepared on Databricks: the same, with Snowflake named nowhere.
6. Time the first answer in each mode.

Geometry: the chat and the cards sit side by side, the chat is about as tall as the cards, and nothing is cut off.
