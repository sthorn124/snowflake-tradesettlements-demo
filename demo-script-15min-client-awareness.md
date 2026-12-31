# Pre-Settlement Fail Prevention: 15-Minute Client Awareness Demo

*Rewritten 2026-12-31 for the current screens and for all three setups (Snowflake, Databricks, or both). Every label and figure below was checked against saved readings of the deployed pages from 29 and 30 December 2026.*

**Environment:** `https://ny.appiancloud.com`, SSO sign-in. Scott adds the presenter's account to the two groups the demo needs.

---

## The demo in one paragraph

Firms have already paid for Snowflake or Databricks and for the models that run there. Those platforms' own AI can answer questions and take simple actions. Appian runs the complex work end to end: fixed rules, deadlines, handoffs between teams, approvals and other systems, with their AI working inside the process. This demo shows what the business gets from that: losses avoided, more work handled by the same team, and AI that a risk team can sign off. A bank's settlements desk is the example. Keep the settlements detail to what is written here and spend the time on the value.

## The value, by who brings what

| | Snowflake / Databricks | Appian | What the business gets from both |
|---|---|---|---|
| **Timing** | Predicts the problem early | Starts the work the moment the prediction arrives | The loss is avoided, where before it was only reported |
| **Data** | One governed copy, with the history | Reads it live inside the work | No pipeline to build, and a better model reaches the desk as soon as it is running |
| **Process** | Answers questions and takes simple actions | Runs the whole case: fixed rules, deadlines, handoffs, approvals, other systems | Complex work finished the same way every time |
| **AI** | Agents that know the data | Puts those agents to work inside the process, next to its own | AI that gets work done, checked by rules at each step |
| **Control** | Governs the data and the AI's access to it | Its control plane governs the AI at work: which step it gets, which rules apply, who approves | AI used in a regulated process, with the evidence kept |
| **Adoption** | The platform and its data | Puts them in front of operations staff all day | More of the business uses the platform you pay for |
| **Next use case** | The next model | The same connections, controls and record | The second one costs less than the first |

---

## Before the day

1. **Access.** Sign in to `https://ny.appiancloud.com` with SSO. The account must be in both `SO Supervisors` and `SO Demo Admins`. Check by opening both links below; if the Demo Admin page shows a single card asking for a group, one is missing.
2. **The two sites.**
   - Settlement Operations (the demo): https://ny.appiancloud.com/suite/sites/settlement-ops. Three pages: Watchlist, Cases, Supervisor.
   - Demo Admin (setup only, never shown to the client): https://ny.appiancloud.com/suite/sites/settlement-ops-admin.
3. **Pick the setup.** This script is written for both platforms together. If the client has only one, use that platform's button in Step 1 and the changed lines under **If the client has only one platform**.
4. **Dry run** the full sequence, from setup to the end. Approving the plan in Beat 4 closes the main case, so after any rehearsal, prepare the demo again before presenting.

---

## 30 minutes before: setup

**Step 1. Prepare the demo.**

- Open the Demo Admin site. Refresh the page first, since a page left open shows the status it loaded with.
- Press **Prepare the demo using both**. If the line still isn't Ready after five minutes, press it again: now and then an AI call fails. Wait about two minutes, refresh the page, and confirm the line says **"Ready to present on Snowflake and Databricks."**
- Ready lasts about 65 minutes from the load. If the meeting starts late and an hour has gone by, prepare again and re-open the tabs.

**Step 2. Open three browser tabs on the Settlement Operations site.**

- **Tab A:** the **Supervisor** page.
- **Tab B:** the **Watchlist** page.
- **Tab C:** the main case. On the Watchlist, under **Needs your action**, find trade **TRD9DEMO01** (Bayer, counterparty Diamond Trust). It is usually the third or fourth row. Click the trade id and leave this tab open. **Check that the red box shows an Approve Plan button.** If it doesn't, prepare the demo again.

**Step 3. Before sharing.**

- Close the Demo Admin tab.
- Copy this question so you can paste it in Beat 4: `Does Diamond Trust's record back up this prediction?`
- Browser zoom 110 percent. On a laptop, a higher zoom stacks the four source cards in Beat 4 one above the other.
- Refresh all three tabs. Tab A on screen. Share the browser window only.

---

## The demo (about 13 minutes plus questions)

**DO** is what to click or point at. **SAY** is the talking points, in order. Bold is what has to land.

### Beat 1: Predictions don't pay for themselves (0:00 to 2:00)

**DO:** Tab A, Supervisor page. No clicks.

**SAY:**

- Most large financial firms already run on **Snowflake, Databricks, or both**
- Those platforms spot **what's about to go wrong**, and their AI can answer questions and take simple actions
- A prediction saves nothing until **the work behind it gets finished in time**
- That work is the hard part: it **crosses teams and systems**, has a deadline, and has rules nobody can skip
- Today a lot of it still runs on **email and spreadsheets**
- **Appian runs that work end to end**, with AI, fixed rules and people in one process
- Appian partners with **both Snowflake and Databricks**
- The risk side: once your model flags a problem, **you knew about it**
- Today's example: a bank's settlements desk. A late trade means **a penalty and an unhappy client**

### Beat 2: What the combination is worth (2:00 to 4:00)

**DO:** Still Tab A. Point at **Penalties avoided** ($214.3K).

**SAY:**

- This desk loses about **$400K a month** to failed trades, close to **$5M a year**
- Last 30 days: an estimated **$214K avoided**, a little over half
- Data platform alone: a great list, maybe a ticket, and **nobody running the work to the end**
- Appian alone: a great process that starts **after the trade has failed**
- The savings need both: **know early, act right away**

**DO:** Point at **Straight-through** (64%).

**SAY:**

- **64%** of cases closed without an analyst
- More volume **without hiring at the same rate**
- People spend their time on the cases that **need judgment**

### Beat 3: How the platforms work together (4:00 to 6:30)

**DO:** Tab B, Watchlist. Point at the line with the two logos, above **Needs your action**.

**SAY:**

- **Databricks** predicts
- **Snowflake** holds the trades and the history
- **Appian** reads both live and runs the work on top
- Nothing copied, no pipeline to build: **value sooner**
- Better model goes in, the desk gets **better predictions right away**, with no rebuild

**DO:** Point at the **Latest scoring batch** band.

**SAY:**

- **15 trades** scored in the latest batch
- **10** low risk: nobody spends time on them
- **5** became cases: AI cleared **3**, a supervisor has **1**, this analyst has **1**
- On a dashboard that's 15 rows to look through. Here it's **one decision**

**DO:** Scroll to **Escalated, with supervisor**. Point at **TRD9DEMO02** and the text in its **Escalation** column.

**SAY:**

- A **fixed rule** sent this one to a supervisor: there isn't enough time left to fix it
- The AI gave its view. **The rule decided**
- Same facts, **same answer, every time**

*If asked: the other rows are open cases carried over from earlier batches.*

### Beat 4: One process, three AIs (6:30 to 11:30)

**DO:** Tab C, the main case. Under **What the score and the plan are based on**, click **Show the detail**. Point at each card as you name it.

**SAY: three AIs, three jobs**

- The situation: we're buying **€18.7M of shares** already promised to a client, and the trade will probably fail
- **Snowflake's agent** knows the history
- **Databricks' Genie** knows the prediction and what's behind it
- **Appian's agent** runs the case: asks the other two, reads the seller's email, checks how the desk solved this before

**SAY: why that's worth money**

- The seller's email: shares will be **1 to 2 days** late
- Snowflake's agent: this seller usually runs about **8 days** late
- Waiting would mean a let-down client and about **€15,000** in penalties
- Appian's agent proposes borrowing the shares for about **€370**
- That protects an **€18.8M** client delivery
- Done in **about a minute**, before anyone opened the case
- **No AI does this on its own.** It takes a process around it: rules, other systems, people and a deadline

**DO:** In the chat on the right, paste **"Does Diamond Trust's record back up this prediction?"** and send. It takes 30 to 45 seconds.

**SAY, while it runs:**

- One question that needs **both platforms**, and the user doesn't have to know that
- You're **reusing AI you've already paid for**
- Your data teams build it once, next to the data. Appian brings it **to the people making decisions**

**DO:** When it answers, point at the **Snowflake** and **Databricks** boxes under it.

**SAY:**

- One answer, and you can see **which platform said what**

**DO:** Scroll to the top. Point at the score and **Appian's rule**.

**SAY:**

- Who's in charge of all this AI? **You are, through Appian's control plane**
- It shows every Appian agent in one place: **who owns it, how much it's used, and how it's running**
- **Fixed rules come first, and the AI's score can't override them.** A borrow always goes to a person
- At a confidence of 80 or more, the agent can act alone. **You set that bar**
- You set it by testing: Appian's **built-in evaluations** run the agent against your own test cases before it goes live
- For more assurance, a **second, independent AI** can score the first one's work
- Whoever's AI it is: **one set of rules, one approval, one record**

**DO:** In the red **Needs you** box, click **Approve Plan**, then **Approve and send both**. The page is back in about five seconds.

**SAY:**

- This is Alex's case. I'm signed in as the supervisor, so **I'll approve this one for him**
- **One approval**, two messages out: one to the seller, one to the desk that lends the shares
- A score in Databricks just became **two actions in the business**

**DO:** Point at **What happened** while the case closes itself (about a minute, no refresh).

**SAY:**

- **The case runs to the end:** an owner, a deadline, a handoff to another team, and their reply
- It's all on the record: the prediction, what each AI said, who approved
- If a regulator asks next year, **the evidence is already there**

**DO:** When the box turns green, go to Tab A.

### Beat 5: The business case (11:30 to 13:00)

**DO:** Tab A. **Refresh the page.** Point at **Penalties avoided**, now $230.7K.

**SAY:**

- One case moved it from **$214K to $231K**

**SAY: why put these together**

- **Finished work.** Predictions turn into savings because something gets done about them
- **More people using your platform.** Your data, models and AI reach operations all day, inside the work
- **Control.** AI works inside limits your risk team can sign off
- **Each one makes the next easier.** Outcomes can go back to train your models, and the connections and controls are already in place
- Same pattern for **fraud alerts, client reviews, credit limits, claims**

**SAY: close with the question**

- **Where do you have a score today that someone still acts on by hand?**
- Pick one, and we'll work out what it's worth with your data

---

## If the client has only one platform

Prepare with that platform's button. The screens then name only that platform, and the clicks are the same except where the table says so.

| Where | Snowflake only | Databricks only |
|---|---|---|
| Setup | **Prepare the demo using Snowflake**; wait for "Ready to present on Snowflake." | **Prepare the demo using Databricks**; wait for "Ready to present on Databricks." |
| Every beat | Say only "Snowflake" | Say only "Databricks" |
| Beat 3, first bullets | Snowflake predicts, and holds the trades and the history | Databricks predicts, and holds the trades and the history |
| Beat 4, the AIs | **Two AIs, two jobs.** Snowflake's agent knows the history and what's behind the prediction | **Two AIs, two jobs.** Databricks' Genie knows the history and what's behind the prediction |
| Beat 4, the chat question | "How late has Diamond Trust delivered when it was short of shares?" One box shows. Skip the "both platforms" bullet | The same question. One box shows. Skip the "both platforms" bullet |

Do a dry run in the setup you will present. The chat answers in the two one-platform setups have not been watched in a browser since the case page was rebuilt.

---

## Likely questions

**We already have dashboards and alerts. What's different?**
- An alert says there's a problem
- Here it already has an owner, a deadline and a proposed fix

**Snowflake's agents and Databricks' Genie One can take actions now. Why Appian?**
- Use them. They're good at helping a person with a task
- This is a process: fixed rules, owners, deadlines, handoffs, approvals, other systems
- They aren't built to run that end to end. Appian is, and it calls on their AI along the way

**Could we build it there ourselves?**
- Your developers could write it, and they'd own it from then on
- In Appian, those parts come with the platform

**We have both. Do we have to pick?**
- No. This demo runs on both, and the user sees one page

**How is the $214K worked out?**
- It's an estimate: the penalties at stake on flagged trades that closed on time

**What would our return be?**
- What the problem costs you today
- How much of it your model can see coming
- How much of that gets acted on in time
- A working session can put a first estimate on it

**How long would it take?**
- The connections are standard
- Most of the work is agreeing the rules: what AI may do alone, and what needs a person
- We'd scope it with you

**Is the data copied into Appian?**
- No. Appian reads the trades, history and predictions live
- Appian stores the work: the case, the messages, what each AI found, who approved

**Will this run up our platform bill?**
- Reads and AI questions do use your platform's compute
- The agent only looks at flagged trades: 5 of 15 in this batch

**Is the AI deciding on its own?**
- Only at or above a score you set (80 here)
- Some things always go to a person, like the borrow

**The AI is scoring itself. Why trust that?**
- You don't have to rely on it. Fixed rules come first, and the score can't override them
- Test before you trust: Appian's evaluations run the agent against your test cases, and your team rates the answers
- Add a second, independent agent to score the first, ideally on a different model. It can be built in Appian, or be an outside one that Appian calls through MCP, the open standard for connecting AI tools
- You can also set it so nothing goes out without a person
- Appian's control plane lists every Appian agent with its owner and its last 30 days

**Snowflake and Databricks say they're the control plane too. What's different?**
- Theirs govern how agents reach data, models and tools
- Appian's governs the work: which step an agent gets, which rules apply, who approves
- If an agent fails or is stopped, Appian hands the task to a person and the case keeps moving

**Does Appian's control plane cover agents built somewhere else?**
- Yes, as steps in the process. That's how this demo uses Snowflake's and Databricks' AI, under the same rules, approvals and record
- Listing and tracing outside agents in Appian's registry is on the roadmap

**Which banks use AI this way in Appian?**
- Raiffeisen Bank International is testing it on payment inquiries
- Mixing agents with fixed rules cut AI usage and processing time by 80% in its tests
- *For you: Appian's announcement doesn't mention Snowflake or Databricks, so don't present it as an example of either*

**Who can see what?**
- Appian connects to the platform with an account you control
- Appian then limits each user: an analyst sees their own desk, a supervisor sees every desk

**What else would it connect to?**
- Your settlement system, stock loan system, email and others, through Appian's integrations

**How is the prediction model built?**
- The predictions sit in a table on the data platform, and Appian reads them
- It would read your own model's output the same way
- Our team can walk you through how this one is set up

**Is this a product or a demo?**
- A demo, built on standard Appian with its standard Snowflake and Databricks connections

---

## If Snowflake or Databricks is in the room

- Every page and every agent question **runs on their compute**
- Operations staff who would never log in to a data platform **now use it all day**
- A prediction that gets acted on is a reason to **put the next use case on the platform**

---

## If something goes wrong

- **Someone asks to open a trade the AI cleared.** Offer the main case or the escalated one. The cleared ones close within a minute of opening, which raises questions about how the cash or the correction arrived.
- **The chat in Beat 4 is slow.** 30 to 45 seconds is normal. Keep talking.
- **The chat doesn't answer, or one platform's box says "No answer".** Move on to the score and the approval. The four cards you already opened make the same point.
- **The agent's score is different from the rehearsal.** It's a live agent. It has landed between 40 and 60, and this case waits for a person at any score.
- **The box stays on "Waiting for Stock Loan Desk" for more than a minute and a half.** Refresh the page.
- **Penalties avoided still says $214.3K in Beat 5.** Refresh again. The figure moves once the case has closed.
- **The main case isn't in Needs your action, or has no Approve Plan button.** It was already approved, probably in a rehearsal, or its AI call came back empty. Demo Admin: prepare again, wait about two minutes, refresh, confirm the Ready line, re-open the three tabs. About 3 minutes end to end.
- **A screen is empty or shows zeros.** Reload once. If it stays empty, move to the next beat.

---

## After the demo

Demo Admin site, press **Prepare the demo using both** again.
