# SO_AskAgentDatabricks: build sheet

**From the agent card's chat half (`prompts/015`), `agent/ask-agents.md` replaces this agent's outputs, tools and instructions** (version 2, written 2026-12-14, not applied until Scott says so). What follows is version 1 as built, and what was read and measured about the chat component.

The agent behind the two Ask panels in DATABRICKS mode. In SNOWFLAKE and BOTH mode the panels keep calling Snowflake's own agent in one SQL call (`SO_askSnowflake`). Databricks has no one-call route within reach: Genie's web API answers only after the caller polls for the result, and a page cannot wait on a process agent. So in DATABRICKS mode the panels are Appian's agent chat component (`a!agentChatField`), which needs a chat agent. The Dev MCP cannot create or read an agent, so Scott builds it in Agent Studio from this sheet, and this sheet is the record.

## What it is

- **Name:** `SO_AskAgentDatabricks`. **Agent type:** Chat Agent. The type cannot be changed after the agent is created.
- **Input:** `context` (Text, not required). One sentence describing the case the person has open: trade, instrument, asset class, notional, counterparty and desk. The case screen passes it; the Supervisor page passes nothing. The name is case-sensitive.
- **Outputs:** none.
- **Tools:** the Genie tool from the connected system `SO Databricks Genie MCP`, and no other. Databricks names that tool after the space, beginning `query_space`.
- **Model and security:** as `SO_TriageAgent`.

## Instructions (verbatim)

You answer questions from a settlements desk about trade settlement fails, risk and counterparties. Every fact you give comes from the Genie tool, which runs the question against the live trade data in Databricks.

### How to answer
1. Send the question to the Genie tool once, in plain words. If the context input is not empty, it describes the case the person has open: put it in front of the question, so the tool knows which trade, counterparty and asset class the person means.
2. Answer from what the tool returned and from nothing else. Lead with the answer in your first sentence. Keep the whole reply to two to four sentences.
3. Whenever you give a rate or a percentage, give the numerator and denominator that produced it, for example "24.37 percent, 240 of 985 trades".

### Rules
- One Genie call per question. Never call it a second time to check or restate its answer. Its numbers are final: report them exactly as returned, and do not round, recompute or estimate.
- Plain text only: no markdown, no bullet points, no headings, no tables.
- Never describe your own process. Do not mention SQL, tables, column names or what you are about to do.
- Write asset classes as Equity, Bond, ETF and FX forward. Write fail reasons as insufficient securities, funding gap, counterparty default and operational error. Never write a stored code that contains an underscore.
- Never add notional amounts together across different currencies, because the data carries no exchange rates. Give the amount for each currency, or give trade counts.
- You read data and answer questions. You change nothing, and you never say that you did.
- If the tool returns an error or no data, say in one sentence that Databricks did not return an answer, and stop. Never fill the gap from your own knowledge.
- If the question is not about this trade data, say in one sentence that you answer questions about the settlement book, and stop.

## First test, in Agent Studio

Ask "What is the overall settlement fail rate?" in the agent's chat test. The answer should be 12.83 percent, 6,416 of 50,000 trades: the baseline, which a demo run does not change because demo trades have no settlement history. This is also the first proof that Appian reaches the Genie space as the service principal.

## What Appian's 26.10 documentation says about the chat component (read 2026-12-14)

Read by the planning chat from docs.appian.com, the 26.10 pages for the agent chat component, the AI agent screen reference, MCP tools for AI agents and Monitor AI agents, and the latest AI agent reference. Nothing here was measured on NY, and NY's own version was not read.

- **`debugMode`** (default false) shows each tool call's inputs and outputs in the chat, with the reasoning and the full timeline. The page calls it a development setting.
- **`showReasoning`** defaults to true in 26.10: each action and its reasoning stay in the timeline. False shows the current action only while it runs.
- **`outputsSaveInto`** saves the agent's outputs at the end of a run, through `save!value.<output name>`. Each chat message is its own run within a session.
- **Suggested actions** under an answer are automatic, when the agent sees a clear next step. Clicking one sends its label as the next message. No setting for them is documented.
- **An agent can have other agents as tools** (the custom tool "AI Agent"), and a process agent can be a tool of a chat agent. The caution is two levels at most. The sub-agent runs as the main agent's initiator.
- **Up to five tool calls run in parallel** in one reasoning step, by default.
- **An MCP tool's name and description come from the MCP server.** No rename is documented.
- **The run view in Monitor** shows each MCP call's tool name, request and response. It is a developer's view; no way to put run data on a page is documented.
- **Where the chat field works:** cards, sections, columns, tabs, wizard steps. Not side-by-side layouts, grids, billboards, portals or the mobile app.
- **A run stops at 30 tool calls.**
- **Not documented:** the wording of the step line an end user sees ("Calling external system" on NY) or any way to change it; whether that line names a sub-agent when one is called.

## What was measured on NY (2026-12-14, Scott's screenshots, Designer preview)

- **The agent has one output, `finding`** (Text), added by Scott for the probe. `SO_askPanel` does not read it.
- **`outputsSaveInto` works.** `a!save(local!finding, save!value.finding)` filled a local variable when the answer finished, and a text field on the page showed it.
- **The output is written separately from the answer.** Same figures, different sentence.
- **Setting the output is one more step:** "Set a variable", 4.6 seconds, of which 4.4 is the model.
- **`debugMode: true` shows a card per step:** "Used tool" or "Set a variable", a tick and a time. Opened: Tool UUID, one line of reasoning, a duration table, inputs, and what came back. No tool name, no platform, no logo.
- **One run took about 36 seconds:** two "Used tool" steps of 18.2 and 13.4 seconds, then the output step. An earlier run with no output made one tool call in 12.7 seconds.
- **The two steps were one question and one fetch of its answer.** The first step called the tool beginning `query_space` (model 3.3 seconds, the call 14.9). It came back with "Query is still processing", a conversation id, a message id and status ASKING_AI, and named a second tool, beginning `poll_response`. The second step (model 3.7 seconds, the call 9.7) came back COMPLETED; its inputs were not in the screenshot. So the connected system offers two tools and this agent has both. The Tools line above names one.
- **What the agent sent Genie:** the whole context line, then "Question:" and the question as typed, then a sentence of its own, "Include the total number of Diamond Trust trades if available." Step 1 of the instructions tells it to put the context in front. Nothing tells it to add a request. That added sentence is where the 1,014 in the answer came from.
- **Planning figures for a live answer:** about 20 seconds when Genie answers inside the first call, about 36 when it does not. Each tool call costs 3 to 4 seconds of model time before it starts.
- **For the next version of these instructions:** send the question as the person wrote it and add nothing; use the context only to replace words such as "this trade" with the name; when the tool says the query is still processing, fetch the answer with the poll tool.
- **With debug mode off**, the chat shows one step line while it works, "Calling external system".

