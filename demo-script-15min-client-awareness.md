# Pre-Settlement Fail Prevention: 15-Minute Client Awareness Demo

*Rewritten 2026-12-31 for the current screens and for all three setups (Snowflake, Databricks, or both). Every label and figure below was checked against saved readings of the deployed pages from 29 and 30 December 2026.*

**Environment:** `https://ny.appiancloud.com`, SSO sign-in. Scott adds the presenter's account to the two groups the demo needs.

---

## The demo in one paragraph

Firms have already paid for Snowflake or Databricks and for the models that run there. A prediction only pays back when somebody acts on it in time, and that is the part Appian does. This demo shows what the business gets when the platforms work as one: losses avoided, more work handled by the same team, and AI that a risk team can sign off. A bank's settlements desk is the example. Keep the settlements detail to what is written here and spend the time on the value.

## The value, by who brings what

| | Snowflake / Databricks | Appian | What the business gets from both |
|---|---|---|---|
| **Timing** | Predicts the problem early | Starts the work the moment the prediction arrives | The loss is avoided, where before it was only reported |
| **Data** | One governed copy, with the history | Reads it live inside the work | No pipeline to build, and a better model reaches the desk as soon as it is running |
| **AI** | Agents that know the data | An agent that runs the case and asks the others | A decision no single AI could reach, in about a minute |
| **Control** | Governs the data | Governs what the AI may do and who approves | AI used in a regulated process, with the evidence kept |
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
- Press **Prepare the demo using both**. Wait about two minutes, refresh the page, and confirm the line says **"Ready to present on Snowflake and Databricks."**
- Ready lasts about 65 minutes from the load. If the meeting starts late and an hour has gone by, prepare again and re-open the tabs.

**Step 2. Open three browser tabs on the Settlement Operations site.**

- **Tab A:** the **Supervisor** page.
- **Tab B:** the **Watchlist** page.
- **Tab C:** the main case. On the Watchlist, under **Needs your action**, find trade **TRD9DEMO01** (Bayer, counterparty Diamond Trust). It is usually the third or fourth row. Click the trade id and leave this tab open.

**Step 3. Before sharing.**

- Close the Demo Admin tab.
- Copy this question so you can paste it in Beat 4: `Does Diamond Trust's record back up this prediction?`
- Browser zoom 110 percent. On a laptop, a higher zoom stacks the four source cards in Beat 4 one above the other.
- Refresh all three tabs. Tab A on screen. Share the browser window only.

---

## The demo (about 13 minutes plus questions)

### Beat 1: Predictions don't pay for themselves (0:00 to 2:00)

*The point: the data investment is made. The return comes from acting on it.*

**Tab A, Supervisor page. No clicks in this beat.**

> "Most large financial firms have already made the big data investment. They're on Snowflake, or Databricks, or both, and they have models that are good at telling them what's about to go wrong.
>
> Where a lot of them get stuck is turning that into money. A prediction doesn't save you anything until the right person does the right thing about it, in time. That part often still runs on email and spreadsheets, so plenty of good predictions expire before anybody gets to them.
>
> That's why Appian belongs next to those platforms. Snowflake and Databricks tell you what's going to happen. Appian makes sure something gets done about it, by AI where you allow it and by a person where you don't.
>
> There's a risk side as well. Once your own model has flagged a problem, you knew about it. If nobody acted, that's a hard conversation with a client or a regulator. So the better your models get, the more this matters.
>
> I'll use one example, a bank's settlements desk. When a trade doesn't settle on time, the bank pays a penalty and lets a client down. That's all the settlements you need for today."

### Beat 2: What the combination is worth (2:00 to 4:00)

*The point: neither side produces this number alone.*

**Still Tab A.** Point at **Penalties avoided** (**$214.3K**) and the line under it, then at **Straight-through** (**64%**).

> "Here's what it's worth on one desk. This book loses about 400 thousand dollars a month to failed trades, so close to five million a year. In the last 30 days the desk avoided an estimated 214 thousand of that. That's a little over half.
>
> Take either side away and you lose that number. With only the data platform, you'd have a very good list of trades that are going to fail, and somebody still has to work the list. With only Appian, you'd have a well-run process that starts after the trade has already failed. The savings come from knowing early and starting the work straight away, and you need both for that.
>
> The other number is 64 percent. That's the share of cases closed without an analyst. So this desk can take on more volume without hiring at the same rate, and the people it has spend their time on the cases that need judgment."

### Beat 3: How the platforms work together (4:00 to 6:00)

*The point: working from live data gets you there sooner and keeps paying off.*

**Tab B, Watchlist page.** Point at the line above **Needs your action** with the two logos.

> "This is how they split the work. Databricks does the predicting. Snowflake holds the trades and the history. Appian reads both of them live and runs the work on top. Nothing gets copied.
>
> That matters to the business for two reasons. You get to value sooner, because there's no pipeline to build between your data and the people who use it, and nobody arguing over which copy is right. And it keeps improving. When your data science team puts a better model in, this desk is working from the better predictions right away. Nobody has to rebuild the application."

Point at the **Latest scoring batch** band.

> "Look at what that does to a day's work. Fifteen trades came through in the latest batch. Databricks scored ten of them low risk, so nobody spent any time on those. Appian opened a case on the other five. Its AI agent cleared three, one went to a supervisor, and one is waiting for this analyst. On a dashboard that's fifteen rows for someone to look through. Here it's one decision."

*The other rows in the list are open cases carried over from earlier batches, if anyone asks.*

### Beat 4: How the AI works together (6:00 to 11:00)

*The point: three AIs, each good at one thing, reach a decision none of them could reach alone. The firm stays in charge of it.*

**Tab C, the main case (TRD9DEMO01).** Find **What the score and the plan are based on** and click **Show the detail**. Four cards open. Point at each source as you name it.

> "This is that one decision. The bank is buying 18.7 million euros of shares that it has already promised to a client, and the prediction says the purchase will probably fail.
>
> Three AIs worked on this, and each has its own job. Snowflake's agent knows the history. Genie, in Databricks, knows the prediction and what's behind it. Appian's agent runs the case. It asked the other two what they know, read an email from the seller, checked how this desk solved the same problem before, and came back with a plan.
>
> Here's why that's worth money. The seller's email says the missing shares will be one or two days late. If that's all you had, you'd probably wait. Snowflake's agent says that when this seller comes up short, it runs about eight days late. So waiting means letting the client down and paying about 15 thousand euros in penalties.
>
> Databricks knew the trade was risky. Snowflake knew the seller's record. The email wasn't in either one. Appian's agent put them together and proposed borrowing the missing shares, for about 370 euros. That took about a minute, and it was done before anyone opened the case."

In **Ask the Fail Prevention AI Agent**, on the right, paste the question and send it: **"Does Diamond Trust's record back up this prediction?"** 30 to 45 seconds. While it runs:

> "I'll ask it something live. This question needs both platforms, and the person asking doesn't have to know that.
>
> It also means you're reusing AI you've already paid for. Your data teams build those agents once, right next to the data. Appian calls on them from inside the work, so that knowledge reaches the people making decisions, and you don't rebuild it in every application."

When the answer lands, point at the **Snowflake** box and the **Databricks** box under it.

> "One answer, and it shows you which platform said what."

Scroll to the top. Point at the score and **Appian's rule**.

> "Your risk team will ask who's in charge of all this AI. You are, and this is where you set it. At a confidence of 80 or more, the agent can act on its own. A borrow always goes to a person, whatever the score. Those limits hold no matter whose AI did the thinking, and that's what lets you use AI in a regulated process."

In the red **Needs you** box, click **Approve Plan**, then **Approve and send both**.

> "She approves once. The seller gets its answer, and the desk that borrows the shares gets a request the agent already wrote. So a score in Databricks has just become two actions in the business."

The page comes back in about five seconds. The case closes itself within about a minute, with no refresh. While you wait, point at **What happened**:

> "This is where the value gets collected. Somebody had to be accountable, the messages had to go out, and another team had to respond. And it's all on the record: the prediction, what each platform's AI said, what was proposed, and who approved it. If a regulator asks next year, the evidence is already there."

When the box turns green, go to Tab A.

### Beat 5: The business case for putting them together (11:00 to 13:00)

*The point: this is a way to get paid back on data and AI, and it repeats.*

**Tab A. Refresh the page.** Point at **Penalties avoided**, now **$230.7K**.

> "That one case moved the number, from about 214 thousand to about 231.
>
> So here's the case for putting these together. You've already paid for the data and the models. Appian is how you collect on them, because the predictions turn into finished work.
>
> You also get more out of the AI you have. Snowflake's and Databricks' AI understand your data. Appian's AI gets the job done with what they know, inside limits your risk team can sign off.
>
> And the next one costs you less. The connections, the controls and the record are already in place. Change settlement fails to fraud alerts, client reviews, credit limits or claims, and the pattern is the same. The outcome of every case is data too, so you can send it back to your platform and train the next model on what actually worked.
>
> I'll leave you with a question. Where do you have a score or a prediction today that somebody still has to act on by hand? Pick one, and we'll set up a working session on what this would be worth with your data."

---

## If the client has only one platform

Prepare with that platform's button. The screens then name only that platform, and the clicks are the same except where the table says so.

| Where | Snowflake only | Databricks only |
|---|---|---|
| Setup | **Prepare the demo using Snowflake**; wait for "Ready to present on Snowflake." | **Prepare the demo using Databricks**; wait for "Ready to present on Databricks." |
| Every beat | Say "Snowflake" wherever the script says "Snowflake and Databricks" or "Databricks" | Say "Databricks" wherever the script says "Snowflake and Databricks" or "Snowflake" |
| Beat 3, the split | "Snowflake does the predicting and holds the trades and the history. Appian reads it live and runs the work on top." | "Databricks does the predicting and holds the trades and the history. Appian reads it live and runs the work on top." |
| Beat 4, the AIs | "Two AIs worked on this. Snowflake's agent knows the history and what's behind the prediction. Appian's agent runs the case." | "Two AIs worked on this. Genie, in Databricks, knows the history and what's behind the prediction. Appian's agent runs the case." |
| Beat 4, why it's worth money | "Snowflake knew the trade was risky and knew the seller's record. The email wasn't there. Appian's agent put them together." | "Databricks knew the trade was risky and knew the seller's record. The email wasn't there. Appian's agent put them together." |
| Beat 4, the live question | "How late has Diamond Trust delivered when it was short of shares?" One box shows. Leave out "This question needs both platforms" | The same question. One box shows. Leave out "This question needs both platforms" |

Do a dry run in the setup you will present. The chat answers in the two one-platform setups have not been watched in a browser since the case page was rebuilt.

---

## Likely questions

**We already have dashboards and alerts on this data. What's different?** An alert tells someone there's a problem. Here the problem already has an owner, a deadline, a proposed fix and an approval step, and most cases close without anyone needing to look.

**Snowflake and Databricks have their own AI agents. Why do we need Appian's?** Theirs are experts on the data they hold. Appian's agent works the case: it asks them, reads what isn't on the platform, follows your rules, gets the approval and sends the messages. Each one makes the others more useful.

**Why not build all of this in Snowflake or Databricks?** You can build screens on either one. You would then have to build and maintain the rest yourself: cases, owners, deadlines, approvals, escalations and an audit trail. Appian already has them, and it works across both platforms at once.

**We have both. Do we have to pick one?** No. Here the predictions are in Databricks and the trades and history are in Snowflake, and the person doing the work sees one page.

**What would the return be for us?** It comes from three numbers you already have: what the problem costs you today, how much of it your model can see coming, and how much of that gets acted on in time. A working session can put a first estimate on it.

**How long would it take?** The connections to Snowflake and Databricks are standard. Most of the work is agreeing the rules: what AI may do alone, what needs a person, and who that is. We would scope that with you.

**Is the data copied into Appian?** No. Appian reads the trades, history and predictions live. Appian stores the work: the case, the messages, what each AI found, and who approved it.

**Will this run up our platform bill?** Reads and AI questions do use your platform's compute. In this batch the agent asked about five trades out of fifteen, because it only looks at the ones that were flagged.

**Is the AI deciding on its own?** Only at or above a score the firm sets, which is 80 here. Below that it goes to a person. Some things always go to a person whatever the score, like the borrow you saw.

**How is the prediction model built?** "The predictions sit in a table on the data platform and Appian reads them. It would read your own model's output the same way. I'll have our team walk you through how this one is set up."

**Is this a product or a demo?** It's a demo built on the standard Appian platform, using Appian's standard connections to Snowflake and Databricks.

---

## If something goes wrong

- **The chat in Beat 4 is slow.** 30 to 45 seconds is normal. Keep talking.
- **The chat doesn't answer, or one platform's box says "No answer".** Move on to the score and the approval. The four cards you already opened make the same point.
- **The agent's score is different from the rehearsal.** It's a live agent. It has landed between 40 and 60, and this case waits for a person at any score.
- **The box stays on "Waiting for Stock Loan Desk" for more than a minute and a half.** Refresh the page.
- **Penalties avoided still says $214.3K in Beat 5.** Refresh again. The figure moves once the case has closed.
- **The main case isn't in Needs your action, or has no Approve Plan button.** It was already approved, probably in a rehearsal. Demo Admin: prepare again, wait about two minutes, refresh, confirm the Ready line, re-open the three tabs. About 3 minutes end to end.
- **A screen is empty or shows zeros.** Reload once. If it stays empty, move to the next beat.

---

## After the demo

Demo Admin site, press **Prepare the demo using both** again.
