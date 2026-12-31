# Pre-Settlement Fail Prevention: 15-Minute Client Awareness Demo

*Rewritten 2026-12-31 for the current screens and for all three setups (Snowflake, Databricks, or both). Every label and figure below was checked against saved readings of the deployed pages from 29 and 30 December 2026.*

**Environment:** `https://ny.appiancloud.com`, SSO sign-in. Scott adds the presenter's account to the two groups the demo needs.

---

## The demo in one paragraph

Joint demo of Appian with Snowflake and Databricks. The point is what the client gets from using them together: the data platforms predict, Appian turns the prediction into finished work, and the data stays where it is. The example is a settlements desk at a bank. Databricks predicts which trades will fail, Snowflake holds the trades and the history, and Appian opens the cases, runs an AI agent inside the firm's limits, gets a person's approval where the rules want one, and keeps the record. Settlements is only the example, and the script says so in the open and the close.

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

### Beat 1: Why this exists (0:00 to 1:30)

**Tab A, Supervisor page. No clicks in this beat.**

> "This is Appian working together with Snowflake and Databricks. A lot of firms have put serious money into those platforms. The data is there, the models are running, and the predictions are good. Then the prediction lands in a table or a dashboard, and somebody has to notice it and act on it by hand.
>
> What I'm going to show you is that next step. The data platforms predict. Appian turns each prediction into work that gets finished, with an owner, a deadline and a record of who decided what. And the data stays where it is.
>
> The example is a settlements desk at a bank. All you need to know is that when a trade doesn't settle on time, it costs the bank money and lets a client down. Settlements is just the example. Put your own predictions in its place and everything else you see still applies."

### Beat 2: The supervisor's view (1:30 to 3:30)

**Still Tab A. Cursor only, no clicks.** Point at, in this order:

- **Penalties avoided** (green card, **$214.3K**).
- **Straight-through** beside it (**64%**).
- The line under the page title, **"Predictions live from Databricks"**.
- **Ask across the book**, with the line **"Answers computed in Snowflake over all 50,000 trades"**.

> "This is the page the head of the desk opens. Top left, about 214 thousand dollars in penalties avoided over the last 30 days. That's an estimate, and it's about half of what this book normally loses to fails in a month. Next to it, 64 percent of cases closed without an analyst touching them. Money kept and time given back is what most people hoped for when they bought a data platform.
>
> Now, where it comes from. The predictions are read live from Databricks. The trades, the counterparties and the settlement history are read live from Snowflake. That's 50,000 trades, and Appian didn't copy any of them. There's no pipeline to build and no second version of the data to reconcile. Two platforms, and the person using it sees one screen."

**Optional:** click **"Whose fails run the longest?"** under **Ask across the book**. 20 to 40 seconds. While it runs:

> "They can also ask the book a question in plain English. Snowflake works out the answer, and it shows up in the place where they're already working. Nobody had to request a report."

When the answer lands, read the first name and its number of days (Atlas Securities, about nine). On an error, click once more; on a second error, move on. Nothing later depends on it.

### Beat 3: From prediction to work (3:30 to 5:30)

**Tab B, Watchlist page.**

Point at the **Latest scoring batch** band near the top.

> "This is the analyst's page. Fifteen trades in the latest batch, all scored in Databricks. Ten came back low risk, so no case and nobody's time. For the other five, Appian opened a case on its own. Its AI agent cleared three of them. One went to a supervisor. One is waiting for this analyst. So out of fifteen predictions, one needs her."

*The other rows in the list are open cases carried over from earlier batches, if anyone asks.*

Point at the line above **Needs your action**, with the two logos, then across the columns to **Agent**, **Cutoff** and **Next step**.

> "This line tells you which platform is which. The fail risk is from Databricks. The trades and counterparties are from Snowflake. The columns on the right are what Appian adds: what the agent did, how long is left, and what to do next. That's the difference between a list of scores and a day's work."

Scroll to **Escalated, with supervisor**. Point at trade **TRD9DEMO02** (BATS LN) and the text in its **Escalation** column.

> "This is the one that went to the supervisor. The fix can't be confirmed before the cutoff, so the firm's rule sends it to a person, whatever the AI thinks of it. The platforms and the agent supply the intelligence. The firm decides how far it's allowed to go."

Then Tab C.

### Beat 4: One prediction, start to finish (5:30 to 11:30)

**Tab C, the main case (TRD9DEMO01).**

**1. What happened.** Point at the **What happened** card on the right and go down it.

> "This is the one waiting for her. We're buying 18.7 million euros of Bayer shares, and we've already promised those shares to a client of ours. Read down the right side. Databricks scored the trade 83 percent likely to fail, and that opened the case. Appian wrote to the seller, Diamond Trust, and asked if they can deliver. They wrote back: 240,000 of the 340,000 shares. The agent read that reply and proposed a plan. All of that was done before she opened the page."

**2. What the agent used.** On the left, find **What the score and the plan are based on** and click **Show the detail**. Four cards open. Point at the **Snowflake** card, then **Databricks**, then the two **Appian** cards.

> "This is the part I'd like you to remember. Appian's agent went and asked the other two platforms' AI.
>
> It asked Snowflake's agent how this seller has behaved. 228 failed settlements, 87 of them for this same reason, and those ran about eight days late.
>
> It asked Genie, in Databricks, why the model flagged this trade. The seller's risk came first and the size of the trade second.
>
> Then Appian added what it holds itself: the seller's email, and how this desk closed cases like this before. Nine out of fourteen were covered by borrowing the shares, and those settled on time.
>
> Put those side by side. The seller says one to two days. The history in Snowflake says eight. You only see that when the data, the prediction and the email are in the same place, and that's what Appian is doing here."

**3. The plan.** Click **Hide the detail**, then scroll up to the top of the agent's card. Point at the score, **Appian's rule**, and the three money boxes.

> "So here's the plan. Take the shares they have, and borrow the other 100,000 so our own client gets all of their shares on time. The borrow costs about 370 euros. It protects an 18.8 million euro delivery.
>
> The agent scored its own confidence, and below 80 it isn't allowed to act alone. On this one the score doesn't even matter. The firm's rule is that a person approves any borrow."

**4. Ask both platforms.** In **Ask the Fail Prevention AI Agent**, on the right, paste the question and send it: **"Does Diamond Trust's record back up this prediction?"** 30 to 45 seconds. While it runs:

> "Before she approves, she can question it. This is one question that needs two platforms, because the prediction is in Databricks and the seller's record is in Snowflake. She doesn't have to know that. Appian asks both of them, live, and brings back one answer. And it's running on the platforms you already pay for."

When the answer lands, point at the **Snowflake** box and the **Databricks** box under it, both marked **Live**, and read one figure from each.

> "One answer, and you can see exactly which platform said what."

**Optional (20 seconds):** click **Draft a note to Relationship Management**, let the draft show, then click **Discard**.

> "And the answer can turn into work as well. This goes to the team that owns the relationship with that seller, already filled in."

**5. Approve.** Scroll to the top. In the red **Needs you** box, click **Approve Plan**. Point at the two messages, then click **Approve and send both**.

> "One approval sends both messages: the acceptance to the seller, and the request to borrow the shares, which the agent drafted. She can change the agent's draft before it goes, and the change is recorded."

The page comes back in about five seconds, and the box reads **"Waiting for Stock Loan Desk to confirm the borrow."** The case closes itself within about a minute, with no refresh. While you wait, point at **What happened** again:

> "Everything is on the record as it happens: the prediction, what each platform's AI said, what our agent proposed, who approved it and when. Nobody has to piece that together later for model risk or compliance."

When the box turns green:

> "The desk confirmed the borrow and the case closed itself. A prediction came in, and it left as a finished piece of work."

### Beat 5: What you get from the combination (11:30 to 13:00)

**Tab A. Refresh the page.** Point at **Penalties avoided**, now **$230.7K**.

> "Back where we started. Penalties avoided was about 214 thousand. It's now about 231. That's one prediction that somebody acted on in time.
>
> So who did what? Databricks predicted the problem. Snowflake had the history that told us how serious it was. Appian brought them together with an email and the firm's own rules, let the AI do what it's allowed to do, and got it finished before the deadline. And the data stayed where it was.
>
> If you have Snowflake or Databricks, or both, you've already paid for the predictions. This is how you get the return on them. It works anywhere you have a score sitting in a table and people acting on it by hand. That could be fraud alerts, client reviews, credit limits or claims.
>
> Happy to take questions, and we can set up a working session on what this would look like with your own data."

---

## If the client has only one platform

Prepare with that platform's button. The screens then name only that platform, and the clicks are the same except where the table says so.

| Where | Snowflake only | Databricks only |
|---|---|---|
| Setup | **Prepare the demo using Snowflake**; wait for "Ready to present on Snowflake." | **Prepare the demo using Databricks**; wait for "Ready to present on Databricks." |
| Beat 1, first line | "This is Appian working together with Snowflake." | "This is Appian working together with Databricks." |
| Beat 2, where it comes from | "The predictions, the trades and the history are all read live from Snowflake." | "The predictions, the trades and the history are all read live from Databricks." |
| Beat 2, optional question | The same button | The box is a Genie chat with no buttons. Type "Whose fails run the longest?" only if it worked in your dry run |
| Beat 4, step 2 | "Appian's agent went and asked Snowflake's own agent two things." Both platform cards say Snowflake | "Appian's agent went and asked Genie, in Databricks, two things." Both platform cards say Databricks |
| Beat 4, step 4: the question | "How late has Diamond Trust delivered when it was short of shares?" | The same question |
| Beat 4, step 4: while it runs | "Appian sends it to Snowflake's own agent, live, against the full history." One box shows | "Appian sends it to Genie, live, against the full history." One box shows |
| Beat 5, who did what | "Snowflake predicted the problem and had the history that told us how serious it was." | "Databricks predicted the problem and had the history that told us how serious it was." |

Do a dry run in the setup you will present. The chat answers in the two one-platform setups have not been watched in a browser since the case page was rebuilt.

---

## Likely questions

**What does Appian add if we already have Snowflake or Databricks?** The step after the prediction. It opens the case, gives it an owner and a deadline, brings in what isn't on the data platform (here, an email and the desk's own past cases), runs the AI inside your rules, gets the approval, sends the messages and keeps the record.

**What do the platforms add if we already have Appian?** The prediction and the history. Appian knows what to do about a problem. The data platform tells it which trades are about to have one, early enough to act.

**Why not build all of this in Snowflake or Databricks?** You can build screens on either one. You would then have to build the rest yourself: cases, owners, deadlines, approvals, escalations and an audit trail. That's what Appian is, and it can sit across both platforms at once.

**We have both. Do we have to pick one?** No. This setup keeps the predictions in Databricks and the trades and history in Snowflake, and Appian reads both on the same page.

**Is the data copied into Appian?** No. Appian reads the trades, history and predictions from the platforms when the page needs them. Appian stores the work: the case, the messages, what the agent found, and who approved it.

**Will this run up our platform bill?** Reads and AI questions do run on your platform's compute. In this batch the agent asked about five trades out of fifteen, because it only looks at the ones that were flagged.

**Is the AI deciding on its own?** Only at or above a score the firm sets, which is 80 here. Below that it hands the case to a person with its reasoning. Some things always go to a person whatever the score, like the borrow you saw.

**How is the prediction model built?** "The predictions sit in a table on the data platform and Appian reads them. It would read your own model's output the same way. I'll have our team walk you through how this one is set up."

**Who can see what?** Appian applies the firm's access rules on top of the live data. An analyst sees their own desk's trades and a supervisor sees every desk.

**Is this a product or a demo?** It's a demo built on the standard Appian platform, using Appian's standard connections to Snowflake and Databricks.

---

## If something goes wrong

- **The chat in Beat 4 is slow.** 30 to 45 seconds is normal. Keep talking.
- **The chat doesn't answer, or one platform's box says "No answer".** Move on to the approval. The four cards you already opened make the same point.
- **An Ask on the Supervisor page shows an amber error.** Click the question once more. If it fails twice, move on.
- **The agent's score is different from the rehearsal.** It's a live agent. It has landed between 40 and 60, and this case waits for a person at any score.
- **The box stays on "Waiting for Stock Loan Desk" for more than a minute and a half.** Refresh the page.
- **Penalties avoided still says $214.3K in Beat 5.** Refresh again. The figure moves once the case has closed.
- **The main case isn't in Needs your action, or has no Approve Plan button.** It was already approved, probably in a rehearsal. Demo Admin: prepare again, wait about two minutes, refresh, confirm the Ready line, re-open the three tabs. About 3 minutes end to end.
- **A screen is empty or shows zeros.** Reload once. If it stays empty, move to the next beat.

---

## After the demo

Demo Admin site, press **Prepare the demo using both** again.
