# SO Triage Agent — tool specification

Four tools. Three get built; one is deliberately NOT built and the reason matters (see `record_assessment`).

---

## 1. ~~get_case_context~~ — REMOVED — RECORD-TYPE TOOLS DO NOT TRAVERSE

**Removed from the agent 2026-08-31.** Replaced by the `caseContext` text input.

**The finding.** An Agent Studio record-data tool returns the backing record type's **OWN fields only**. It does not traverse relationships. The Record Fields panel on the tool is **display-only — it shows which fields come back, it is not a picker** and cannot be extended to related record types. Establishing this took two sessions: the tool was configured against `SO Settlement Case`, ran without error, and returned case fields with every related field simply absent — the same shape a row-security filter or an omitted `fields:` list produces, which is what made it slow to diagnose.

**How it surfaced.** Three live runs on 2026-08-31 produced assessments that all said some version of *"the case context returned no counterparty, notional, or fail-probability figures."* The agent's grounding rule fired correctly — it reported the gap and discounted confidence rather than inventing figures — so confidence landed at 0.1–0.7 and **the straight-through lane was never exercised**. The agent behaved correctly; the tool could not supply what the design assumed.

**The two ways out, and why this build chose the second.**

| option | cost |
|---|---|
| One record-type tool per record type (case, trade, prediction, counterparty) | Four tool calls per run minimum. Directly contradicts the tool-discipline instruction, multiplies latency on a path already measured at ~46s, and makes the trace unreadable. |
| **Process-side assembly into a single text input** ← chosen | One query, composed by `SO_caseContext` before the agent node. Deterministic field order and wording, no per-run query variance, and the query runs in the process's security context rather than the agent identity's — so row-level security stays where §12 puts it. |

**Replacement contract** — the agent now takes a single input:

- **`caseContext`** (Text). A labeled plain-text block assembled by `SO_caseContext(caseId)` and passed from `pv!caseContext`. Sections in fixed order: `CASE:`, `TRADE:`, `PREDICTION:`, `COUNTERPARTY:`. Every field null-safe; a missing counterparty renders `COUNTERPARTY: not found` rather than erroring, and the agent's grounding rule takes it from there.

**Grants note that still applies.** `SO_caseContext` runs in the process, so it reads under the process initiator's scope, not the agent's. Row-level security on `SO Trade` therefore governs what reaches the context — a caller outside SO Supervisors will silently get a thinner block, not an error (§5/§7: a filtered read and a broken relationship render identically).

## 2. propose_remediation

**Type** — expression rule tool.
**Backing object** — `SO_remediationForReason` `_a-0000f04a-c437-8000-9c47-011c48011c48_561387`.

**Inputs** — three, from 2026-11-13 (`prompts/006`). Until then the tool took `failReason` alone.

| input | type | what the agent copies from the caseContext |
|---|---|---|
| `failReason` | Text | The fail reason code on the CASE line, one of the four canon values. The code, not the plain words. |
| `direction` | Text | `BUY` or `SELL`, the third item on the TRADE line. |
| `onwardDeliveries` | Number (Integer) | The number that begins the ONWARD DELIVERIES line. `SO_caseContext` writes `0` there when there are none; until 2026-11-13 that line began "no onward deliveries" and gave the agent no number to copy. |

`direction` and `onwardDeliveries` are optional on the rule. With no direction the rule returns what it returned before they existed.

**The tool takes its inputs from the rule as it stands.** Measured 2026-11-13, and confirmed by Scott in Agent Studio the same day ("the two inputs were already on the tool"): the two inputs were added to `SO_remediationForReason` over the Dev MCP and nothing was changed in Agent Studio. On the next run the agent, still on version 6 of its instructions, returned "Chase counterparty for funding" for a funding gap on a SELL. Only a call that passed `direction` can return that text. So a change to this rule's inputs reaches the deployed agent at once, and the input descriptions on the rule are what the agent reads. Whether the agent fills an optional input on every run is the agent's choice until its instructions say so (version 7, step 5).

**Output** — a map with three keys:

| key | meaning |
|---|---|
| remediation | the remediation text — the ONLY source of remediation wording in the application |
| urgency | HIGH / CRITICAL / MEDIUM |
| stDisposition | the disposition code to stamp on a straight-through resolution, or null where straight-through is forbidden |

**What it returns, by whose fail it is** (`SO_failSide`; texts and codes ruled by Scott, 2026-11-13):

| failReason | direction | onwardDeliveries | remediation | urgency | stDisposition |
|---|---|---|---|---|---|
| insufficient_securities | SELL, or none passed | any | Arrange cover borrow / partial release | HIGH | Settled - Borrow Executed |
| insufficient_securities | BUY | 1 or more | Arrange cover borrow for onward deliveries / accept partial delivery | HIGH | Settled - Borrow Executed |
| insufficient_securities | BUY | 0, or none passed | Accept partial delivery / chase counterparty | HIGH | Settled - Partial Release |
| funding_gap | BUY, or none passed | any | Treasury funding chase | HIGH | Settled - Funding Received |
| funding_gap | SELL | any | Chase counterparty for funding | HIGH | Settled - Funding Received |
| counterparty_default | any | any | Credit-risk escalation | CRITICAL | *(null)* |
| operational_error | any | any | Correct & resubmit | MEDIUM | Settled - Corrected |
| anything else, including null | any | any | Manual review | MEDIUM | *(null)* |

`stDisposition` was added to this rule on 2026-08-28. It is null for `counterparty_default` — which is what makes "never straight-through a credit case" a property of the data rather than a rule the agent has to remember. Any input outside the canon four, including null, returns `Manual review` / `MEDIUM` / null and never errors.

**The process is the authority for the text a case stores.** From 2026-11-13 `SO_triageCase` node 11 takes the remediation text and the straight-through code from `SO_remediationForCase`, which reads the case's fail reason, its trade's direction and its onward deliveries and calls the same rule. The agent's tool call gives the agent the same text to reason about; what the agent returns as `remediation` is no longer what is stored. Before that day the node stored the agent's text and asked the rule only for the code.

**Grants** — the agent identity needs Viewer on the rule.

---

## 3. snowflake_analyst

**Type** — MCP tool, already live. No build required.
**Backing object** — connected system `SO Snowflake MCP`, tool `trade_settlement_analyst` (Cortex Analyst over the `TRADE_SETTLEMENT_ANALYTICS` semantic view).

**Input** — `message` (Text). Natural-language question.
**Output** — the analyst's answer text.

**From the agent card's triage half (`agent/triage-findings.md`, not applied until Scott says so) this tool comes off the triage agents and `settlement_risk_agent` goes on in its place,** by Scott's ruling of 2026-12-14 that the point is Appian's agent asking Snowflake's agent. The paragraph below is the reasoning that held until then; what survives of it is that an agent holds one Snowflake tool, never both.

**Scope discipline** — this is the cheap lookup tool. Its sibling `settlement_risk_agent` is the expensive multi-step agent and is **deliberately NOT given to this agent**: a one-hop delegation is not needed for single-case triage, and its availability is what produced the Phase 1 three-call trace. Ask it counterparty- or market-level questions only, and only when the answer would change the remediation choice.

**Depends on** the network policy to Snowflake. While the demo runs on the 24h bypass, this tool is the first thing that breaks when the bypass lapses.

---

## 4. record_assessment — NOT BUILT (deliberate)

**What it would do** — write the agent's `remediation` and `confidence` back onto the case.

**Why it is not a tool.** The process model `SO_triageCase` already consumes the agent's structured output and writes those fields itself, on the branch that its own routing decided. Giving the agent a write tool would create a **second write path to the same two fields**, and §6's write-path census is explicit that audit coverage is defined by enumerating write paths — two paths to one field means either two audit stories or one silent one. It would also let a write happen before the confidence gate has decided anything, so a case could carry a remediation it was never routed for.

**Consequence for the build** — the agent is read-only. Every mutation of a case in this application goes through a process model's Write Records node, error-wired, with its event gated on write success. Keep it that way.

---

## 5. The Genie tool, and the two Databricks agents (2026-12-14, `prompts/012`)

**The tool.** An MCP tool on the connected system `SO Databricks MCP` (`_a-0000f0d8-4312-8000-9c6b-011c48011c48_641691`; the build sheets and the prompt call it `SO Databricks Genie MCP`, and its name on NY is `SO Databricks MCP`). It asks the Genie space over the five `capital_markets.trade_settlement` tables. Databricks names the tool after the space, beginning `query_space`. Its exact name and input are read in Agent Studio, not over the Dev MCP: `getAgent` answers 401 on NY. **Security:** viewer `SO Users`, read back 2026-12-14, so a persona's chat can call it (a chat agent's user must have permission on every tool the agent has). The Genie space's content is `databricks/genie-space-setup.md`.

**`SO_TriageAgentDatabricks`** (`5c5e59d2-71fc-462c-8b8f-10a81ef11e9a`, process agent). `SO_TriageAgent` with the Genie tool in place of `snowflake_analyst`: `propose_remediation` and the Genie tool, the same input and five outputs. Build sheet `agent/instructions-databricks.md`. `SO_triageCase` calls it in DATABRICKS and BOTH mode, from node 16. **Its Genie call is required**, from version 2 of its instructions (2026-12-14): one Genie call on every run, then one `propose_remediation` call. The question is "How many settlement fails has <counterparty name> had in total, and how many for each fail reason?", and the answer goes into the assessment as one sentence beginning "Genie:". Checked in `prompts/013`: three runs, each sentence's counts equal to the settlement history (`agent/eval.md`).

**`SO_AskAgentDatabricks`** (`be5142b0-da31-4e46-a242-d707d320d0e3`, chat agent). One optional Text input, `context`; no outputs; the Genie tool only. Build sheet `agent/ask-databricks.md`. Called by `SO_askPanel` version 7's `a!agentChatField` in DATABRICKS mode, by the UUID-qualified reference `'agent!{be5142b0-da31-4e46-a242-d707d320d0e3}SO_AskAgentDatabricks'`; the case screen passes its context line as `context`, the supervisor page passes an empty one.

**Agent UUIDs from `listAgents` on 2026-12-14:** `SO_TriageAgent` `126a096b-787c-400c-ba21-6498d3ba0a0e`, `SO_TriageAgentDatabricks` `5c5e59d2-71fc-462c-8b8f-10a81ef11e9a`, `SO_AskAgentDatabricks` `be5142b0-da31-4e46-a242-d707d320d0e3`.
