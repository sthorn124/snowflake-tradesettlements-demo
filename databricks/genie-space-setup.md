# Genie space setup (Databricks AI, Phase 12)

What Scott puts into the Genie space that Appian's two Databricks agents call (`SO_TriageAgentDatabricks` and `SO_AskAgentDatabricks`, through the connected system `SO Databricks Genie MCP`). Databricks now calls a Genie space a Genie Agent; the menus may say either. Nothing here is a secret. The space's id and the workspace address are not recorded in this repo.

The six queries below were checked by the planning chat on 2026-12-14 on a local engine against stand-in tables with these column names: each parses as Databricks SQL and returns the right figures there. None has run on Databricks. Press Run on each in the space before saving it.

**Menu labels differ between workspaces.** The Databricks docs page of 2026-12-01 puts the general instructions under Configure > Text and the joins and example queries under Configure > Examples. Scott's workspace did not match those labels on 2026-12-14. Other write-ups show one Instructions tab holding Text, Joins, SQL Expressions and SQL Queries. Each heading below gives both; go by what the block is, not by the label.

## 1. Data (Configure > Data, or Sources)

The five tables of `capital_markets.trade_settlement`, and nothing else:
`trades`, `trade_predictions`, `settlement_history`, `counterparties`, `instruments`.

The warehouse (Configure > About, Default warehouse) is the one Appian's Databricks connection uses.

## 2. Description (Configure > About)

The space keeps the description Databricks generated for it. Scott gave it for the record on 2026-12-14, word for word:

```
This Agent helps teams monitor trade settlement performance, identify drivers of failed or late settlements, and prioritize operational risk across trades, instruments, and counterparties.

* Capabilities:
   * Analyze settlement outcomes such as fail rates, late settlements, days late, and matched versus unmatched trades
   * Identify high-risk trades using predicted fail probability, risk tier, and top risk factors
   * Compare performance by counterparty, instrument, asset class, desk, trader, region, currency, and direction
   * Highlight counterparties with elevated historical fail rates and operational risk characteristics
   * Track settlement timeliness by trade date, expected settlement date, actual settlement date, and broker confirmation lag
   * Support questions about which instruments, counterparties, or desks are associated with the most settlement issues and largest notionals at risk
* Limitations:
   * Cannot explain market prices, trading strategy performance, or P&L because pricing and returns data are not included
   * Cannot provide full lifecycle or operational workflow detail beyond the available trade, matching, prediction, and settlement fields
   * Cannot analyze exposure beyond recorded notional, quantity, and settlement-related attributes
   * Cannot determine root cause from unstructured operational context outside recorded fail reasons and risk factors
   * Cannot guarantee real-time status beyond the freshness of the underlying trade, settlement, and prediction data
```

The planning chat's one-line draft was not used: "Trade settlement fails for the settlements desk: 50,000 trades with their settlement outcomes, the model's fail predictions, counterparties and instruments."

One thing the description promises that the data makes hard: "top risk factors". In Databricks `TOP_RISK_FACTORS` is one line of text per trade ("Counterparty Risk=0.10425; Low Base Risk=0.02; …"), so Genie can show a trade's factors but would have to split text to count them across trades.

## 3. General instructions (Configure > Instructions > Text, or Configure > Text)

**What the space holds, from 2026-12-14.** Scott pressed "Improve with Genie" on the planning chat's seven-rule draft. Genie checked the draft against the tables and kept all seven rules. Over three rounds that day it added the guidance on late settlements, the two risk tiers and actual against stored fail rates; moved the definitions into stored entries (below); and took in two changes the planning chat asked for: the open-trades sentence, and "high risk" removed as another way of saying at-risk. The text, word for word:

```
This space answers questions from a settlements desk about trade settlement fails, late settlements, and predicted settlement risk.

Settlement outcomes
- A settlement fail is a trade matching the "Failed settlements" filter. Each row in settlement_history is one trade's final outcome. A trade that has not reached settlement yet has no row there. Count fails with the "Failed trade count" measure and compute fail rates with the "Settlement fail rate" measure.
- Use actual outcomes in settlement_history for fail rates by default. Use a counterparty's stored HISTORICAL_FAIL_RATE only when the user asks for the stored, reference, or historical rate on the counterparty record. That column is a fraction: 0.1989 means 19.89 percent. When both are relevant, show them side by side and label them clearly.
- "Late" settlements are the same trades as fails: only failed trades have days late, and settled trades always settled on time. Use the "Average days late on fails" measure for lateness.

Predicted risk
- trade_predictions holds one model prediction per trade: FAIL_PROBABILITY from 0 to 1, and a predicted risk tier of Critical, High, Medium, or Low. "At risk" or "likely to fail" means the "At-risk trades (predicted)" filter.
- There are two different risk tiers: the model's predicted tier in trade_predictions (Critical, High, Medium, Low) and the counterparty's assigned tier in counterparties (high, medium, low). When a user says "risk tier" without context, use the predicted tier for questions about trades and the counterparty tier for questions about counterparties, and say which one you used.

Reporting rules
- Whenever you give a rate or a percentage, also give the numerator and the denominator.
- Never add NOTIONAL across different currencies. The data has no exchange rates. Report notional for each currency, or give trade counts.
- Show asset classes with the "Asset class label" expression and fail reasons with the "Fail reason label" expression, not the stored codes.
```

**What Genie stored beside the text, by its own report (2026-12-14). This chat has not seen the entries themselves.**

- Filters: failed settlements; at-risk trades, predicted High or Critical, which answers to "at risk", "likely to fail" and "predicted fails"; unmatched trades.
- Measures: failed trade count, total trades, settlement fail rate, average days late on fails. The fail rate and the total count rows in settlement_history, not rows in trades, so open trades are left out. Genie confirmed this and wrote it into both definitions.
- Expressions: a readable label for asset classes and one for fail reasons.
- Joins: the four of section 4.
- One example query: a counterparty's actual fail rate beside its stored one.
- Column settings: `NAME_ORIG` and `TICKER_ORIG` on instruments are hidden from the space. Value lookup is off on `OPS_CONTACT_PHONE`. The table and Appian's record type are unchanged.

**Figures Genie reported and this chat could not check:** only failed trades have DAYS_LATE, from 1 to 14; one counterparty's actual fail rate is 27.23 percent against a stored 21.23 percent.

The planning chat's seven-rule draft, and Genie's first rewrite, are in this file's git history.

## 4. Joins (Configure > Instructions > Joins, or Configure > Examples > Add > Joins)

| Left table | Right table | Join condition | Relationship type |
|---|---|---|---|
| trades | trade_predictions | `trades.TRADE_ID = trade_predictions.TRADE_ID` | One to one |
| trades | settlement_history | `trades.TRADE_ID = settlement_history.TRADE_ID` | One to one |
| trades | counterparties | `trades.COUNTERPARTY_ID = counterparties.COUNTERPARTY_ID` | Many to one |
| trades | instruments | `trades.INSTRUMENT_ID = instruments.INSTRUMENT_ID` | Many to one |

Genie added these four itself on 2026-12-14, with the same relationship types. There is nothing to add by hand.

## 5. Example queries (Configure > Instructions > SQL Queries, or Configure > Examples)

The first five are the questions Snowflake's semantic model ships as verified queries, so Genie answers what Cortex answers. The sixth is the question a case screen's chip asks. For each: the question goes in the text field, the SQL under it.

Where the demo asks them: questions 2, 4 and 5 are the three the Supervisor page offers, word for word. Question 6 is the case screen's second, with the case's asset class in place of Equity. The case screen's first, how a counterparty's fail rate compares with the rest of the book, is covered by the example Genie added. Its third, how a trade's notional compares with typical trades of its asset class, has no example in this file.

**1. What is the overall settlement fail rate?**

Expected on the baseline: 6,416 failed of 50,000, 12.83 percent.

```sql
SELECT
  count_if(sh.STATUS = 'FAILED') AS failed_trades,
  count(*) AS total_trades,
  round(100.0 * count_if(sh.STATUS = 'FAILED') / count(*), 2) AS fail_rate_pct
FROM capital_markets.trade_settlement.settlement_history sh
```

**2. Which counterparties have the highest settlement fail rates?**

```sql
SELECT
  c.NAME AS counterparty,
  c.RISK_TIER AS counterparty_risk_tier,
  count_if(sh.STATUS = 'FAILED') AS failed_trades,
  count(*) AS total_trades,
  round(100.0 * count_if(sh.STATUS = 'FAILED') / count(*), 2) AS fail_rate_pct
FROM capital_markets.trade_settlement.settlement_history sh
JOIN capital_markets.trade_settlement.trades t
  ON sh.TRADE_ID = t.TRADE_ID
JOIN capital_markets.trade_settlement.counterparties c
  ON t.COUNTERPARTY_ID = c.COUNTERPARTY_ID
GROUP BY c.NAME, c.RISK_TIER
ORDER BY fail_rate_pct DESC
LIMIT 10
```

**3. How many trades are in each risk tier?**

Expected on the baseline: Critical 1,824, High 10,637, Medium 16,995, Low 20,544. A loaded demo run adds 15 trades.

```sql
SELECT
  p.RISK_TIER AS risk_tier,
  count(*) AS trades,
  round(avg(p.FAIL_PROBABILITY), 3) AS avg_fail_probability
FROM capital_markets.trade_settlement.trade_predictions p
GROUP BY p.RISK_TIER
ORDER BY CASE p.RISK_TIER
  WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END
```

**4. What is the settlement fail rate by asset class?**

```sql
SELECT
  CASE i.ASSET_CLASS
    WHEN 'equity' THEN 'Equity' WHEN 'bond' THEN 'Bond'
    WHEN 'etf' THEN 'ETF' WHEN 'fx_forward' THEN 'FX forward'
    ELSE i.ASSET_CLASS END AS asset_class,
  count_if(sh.STATUS = 'FAILED') AS failed_trades,
  count(*) AS total_trades,
  round(100.0 * count_if(sh.STATUS = 'FAILED') / count(*), 2) AS fail_rate_pct
FROM capital_markets.trade_settlement.settlement_history sh
JOIN capital_markets.trade_settlement.trades t
  ON sh.TRADE_ID = t.TRADE_ID
JOIN capital_markets.trade_settlement.instruments i
  ON t.INSTRUMENT_ID = i.INSTRUMENT_ID
GROUP BY i.ASSET_CLASS
ORDER BY fail_rate_pct DESC
```

**5. What is the notional at risk for High and Critical risk trades, by currency?**

```sql
SELECT
  t.CURRENCY AS currency,
  count(*) AS trades,
  round(sum(t.NOTIONAL), 2) AS notional_at_risk
FROM capital_markets.trade_settlement.trades t
JOIN capital_markets.trade_settlement.trade_predictions p
  ON t.TRADE_ID = p.TRADE_ID
WHERE p.RISK_TIER IN ('High', 'Critical')
GROUP BY t.CURRENCY
ORDER BY notional_at_risk DESC
```

**6. What are the most common fail reasons for Equity trades?**

```sql
SELECT
  replace(sh.FAIL_REASON, '_', ' ') AS fail_reason,
  count(*) AS failed_trades
FROM capital_markets.trade_settlement.settlement_history sh
JOIN capital_markets.trade_settlement.trades t
  ON sh.TRADE_ID = t.TRADE_ID
JOIN capital_markets.trade_settlement.instruments i
  ON t.INSTRUMENT_ID = i.INSTRUMENT_ID
WHERE sh.STATUS = 'FAILED'
  AND i.ASSET_CLASS = 'equity'
GROUP BY sh.FAIL_REASON
ORDER BY failed_trades DESC
```

## 6. Share

Share > add the service principal that `SO Databricks Data Source` signs in as > Can Run. That principal already reads the five tables through the warehouse: Appian's Databricks record types work that way.

Scott, 2026-12-14: "service principal already has can share". The planning chat read that as the principal already holding access to the space. The proof is the chat agent's first test question in Agent Studio (`agent/ask-databricks.md`).

## 7. Check

In the space's own chat, ask "What is the overall settlement fail rate?". The answer should be 12.83 percent, 6,416 of 50,000.

## 8. What Genie stored and ran on 2026-12-14, by its own report

Scott gave Genie the six queries of section 5 and asked it to store them with its own definitions, run each, write a seventh, and add benchmarks. This chat has not seen the stored entries.

**The six examples.** Every question's wording is as in section 5. Genie changed the SQL in two ways:

- Examples 1, 2 and 4 count settlement rows through its total-trades definition, not `count(*)`. Same results.
- Example 6 uses its fail reason label, so a reason reads "Insufficient securities", with a capital.

Results it reported:

- Example 1: 6,416 failed of 50,000, 12.83 percent.
- Example 3: Critical 1,824 (average fail probability 0.794), High 10,637 (0.650), Medium 16,995 (0.343), Low 20,544 (0.169). No open trades at the time: the tiers add up to 50,000. Its note on the example says open trades are counted once they exist.

**The seventh example, written by Genie.** Question: "How does this trade's notional compare with typical Equity trades?" It takes the trade's notional, currency and asset class from the question and compares within that currency and asset class only. It returns the number of trades, the median and the average notional, how many times the median the trade is, and the share of trades at or below it. Run with sample values, a 2,500,000 USD Equity trade: 6,289 trades, median 162,185.03, average 475,363.61, about 15.4 times the median, larger than 96.9 percent.

**Four benchmarks here, and a fifth below, all passing.** The first three ran together; the fourth was added and run on its own later the same day, and the first three were not rerun after it.

| Benchmark question | Expected answer |
|---|---|
| What share of our trades failed to settle? | 6,416 of 50,000, 12.83% |
| Which reason is behind the largest number of settlement failures? | Insufficient securities, 2,236 fails |
| How many trades does the model say are likely to fail? | 12,461 (High plus Critical) |
| How does this trade's 18.7M EUR notional compare with typical Equity trades? | 6,277 EUR Equity trades, median 164,729.43 EUR, average 506,104.79 EUR |

The fourth is the hero case's question as the case screen composes it. Genie read the query its agent wrote: 18.7M became 18,700,000, and the comparison was with EUR Equity trades only, with no currency conversion. The answer added that the trade is about 113.5 times the median and larger than 99.9 percent of EUR Equity trades, with 4 bigger.

**Not tested yet:** any question while open trades exist. It is in `TODO.md`.

**Added 2026-12-14: the triage agent's question, by Genie's own report.** From version 2 of its instructions, `SO_TriageAgentDatabricks` asks Genie one question on every run: "How many settlement fails has <counterparty name> had in total, and how many for each fail reason?" Genie stored it as an example query with the counterparty's name as an input: one row per fail reason, using the fail reason labels, with the counterparty's total failed settlements repeated on each row; settlement_history rows only.

Run for Diamond Trust, the hero's counterparty: 228 failed settlements in total. Insufficient securities 87, funding gap 67, operational error 37, counterparty default 37. So the hero's agent card should say 87 of 228 for insufficient securities, its most common reason.

A fifth benchmark, passing on its own run: "Break down Diamond Trust's failed settlements by reason, and give me its overall number of fails." All five benchmarks then passed together in one run, 5 of 5, the same day. A sixth was added after that, "How many trades are in the high risk tier?", and all six passed together: Genie answered 10,637, the High tier alone, said it used the model's predicted tier, and noted that "at risk" would be 12,461.