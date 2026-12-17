# The 17 standing cases (session P4-VERIFY), as of 2026-12-17

Read on NY at 05:24 UTC on 2026-12-17, after `prompts/018` Part 2, as `scott.thorn@appian.com` (member of `SO Supervisors`, so full scope), in SNOWFLAKE mode through `SO_dataRef`. The same cases read the same trade, instrument, counterparty and prediction values in DATABRICKS mode (cases 39, 43, 44, 45 and 46 checked field by field). Value uses `SO_fmtMoney` compact, probability and lag the screen's rounding. Assessment is a comment with no author; events are rows of the case's event history.

| Case | Status | Trade | Ticker | Asset class | Desk | Side | Fail reason | Counterparty | Value | Fail risk | Lag | Assessment | Events |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 36 | Pending Analyst | TRD026800 | ENGI FP | Equity | EQ_FLOW | SELL | insufficient_securities | Vanguard Prime | 11.8M EUR | 79% Critical | 10.2h | yes | 3 |
| 37 | New | TRD030639 | ULVR LN | Equity | EQ_FLOW | BUY | operational_error | Beacon Finance | 8.3M GBP | 75% Critical | 2.0h | no | 0 |
| 38 | In Remediation | TRD021300 | HSBC 2.962 01/29 | Bond | EQ_FLOW | BUY | funding_gap | Quartz Bank | 11.7M GBP | 77% Critical | 5.2h | yes | 3 |
| 39 | Escalated | TRD022161 | NG LN | Equity | EQ_FLOW | BUY | funding_gap | Liberty Trust | 146.9K GBP | 83% Critical | 3.2h | yes | 2 |
| 40 | Escalated | TRD010391 | XDWD GY | ETF | EQ_FLOW | BUY | counterparty_default | Beacon Finance | 10.2M EUR | 80% Critical | 7.3h | yes | 2 |
| 41 | Resolved - Analyst | TRD040157 | 1321 JT | ETF | EQ_FLOW | BUY | operational_error | Vanguard Prime | 2.4M JPY | 82% Critical | 8.2h | yes | 2 |
| 42 | Resolved - Analyst | TRD012727 | TOKYO 4.32 11/31 | Bond | EQ_FLOW | SELL | insufficient_securities | Liberty Trust | 11.1M JPY | 76% Critical | 8.8h | yes | 2 |
| 43 | Escalated | TRD002690 | 9983 JT | Equity | EQ_FLOW | SELL | counterparty_default | Delta Securities | 7.1K JPY | 85% Critical | 2.6h | yes | 0 |
| 44 | Pending Analyst | TRD004654 | RWE GY | Equity | EQ_FLOW | BUY | funding_gap | Beacon Finance | 388.5K EUR | 85% Critical | 3.5h | yes | 0 |
| 45 | In Remediation | TRD037781 | SIE GY | Equity | EQ_FLOW | SELL | funding_gap | Vanguard Prime | 8.8K EUR | 81% Critical | 0.5h | yes | 0 |
| 46 | New | TRD045847 | MBG GY | Equity | EQ_FLOW | SELL | funding_gap | Delta Securities | 128.6K EUR | 92% Critical | 1.4h | no | 0 |
| 47 | Pending Analyst | TRD006739 | NESNCH 4.5 06/30 | Bond | EQ_FLOW | BUY | funding_gap | Delta Securities | 24.6M CHF | 74% High | 2.7h | yes | 0 |
| 48 | New | TRD032042 | BPLN 1.115 07/38 | Bond | EQ_FLOW | BUY | funding_gap | Jade Capital | 19.6M GBP | 70% High | 2.1h | no | 0 |
| 49 | In Remediation | TRD046440 | BMW 4.23 11/27 | Bond | EQ_FLOW | SELL | insufficient_securities | Emerald Bank | 48.8M EUR | 48% Medium | 5.0h | yes | 0 |
| 50 | Resolved - Straight Through | TRD049072 | KFW 3.062 08/31 | Bond | EQ_FLOW | SELL | insufficient_securities | Fortress Bank | 27.2M EUR | 36% Medium | 2.9h | yes | 0 |
| 51 | New | TRD023894 | PHILIP 4.412 06/29 | Bond | EQ_FLOW | BUY | funding_gap | Summit Finance | 40.2M JPY | 21% Low | 2.0h | no | 0 |
| 52 | New | TRD045027 | CALST 1.232 10/30 | Bond | EQ_FLOW | SELL | insufficient_securities | Sapphire Bank | 37.5M USD | 12% Low | 2.1h | no | 0 |

By asset class: equity 7, bond 8, ETF 2, FX forward 0 (before 2026-12-17: equity 2, bond 8, ETF 2, FX forward 5). Every case is on desk EQ_FLOW. 12 assessments, 14 events.

## The five cases moved on 2026-12-17 (`prompts/018` Part 2)

Written by id: the case's `tradeID` and `desk`; the assessment comment's text; on case 39 events 117 and 118. Status, score, remediation, assignee, cutoff and every stamp were not written and read back unchanged; `SO_remediationForCase` returns the stored remediation for each, in SNOWFLAKE and DATABRICKS mode.

| Case | Before | After | Why this trade |
|---|---|---|---|
| 39 | TRD001089 CHFJPY 1M FWD, BUY, Liberty Trust, EQ_FLOW, 38.2M CHF, 83%, lag 3.0 | TRD022161 NG LN (National Grid PLC), BUY, Liberty Trust, 146.9K GBP, 700 shares, 83%, lag 3.23 | Same counterparty, same probability. A breached-window escalation needs a lag over the 1.0h left at triage. |
| 43 | TRD000136 EURHUF 1M FWD, SELL, Delta Securities, CREDIT, 36.5M EUR, 87%, lag 6.32 | TRD002690 9983 JT (Fast Retailing Co Ltd), SELL, Delta Securities, 7.1K JPY, 100 shares, 85%, lag 2.64 | Same counterparty, closest probability among lags that leave 3h of headroom in the 9h window. |
| 44 | TRD026551 GBPUSD 1M FWD, BUY, Delta Securities, FI_TRADING, 154.7M GBP, 85%, lag 2.87 | TRD004654 RWE GY (RWE AG), BUY, Beacon Finance, 388.5K EUR, 1,100 shares, 85%, lag 3.48 | Delta has no Critical BUY equity on EQ_FLOW with a lag from 3.0 to under 3.5h (over 3h so it does not fit; under the 3.5h left at triage, or triage would have escalated it). Same counterparty tier, closest probability. |
| 45 | TRD005533 GBPSEK 1M FWD, SELL, Eagle Rock Capital, FX_DESK, 101.3M GBP, 81%, lag 0.5 | TRD037781 SIE GY (Siemens AG), SELL, Vanguard Prime, 8.8K EUR, 100 shares, 81%, lag 0.5 | Eagle Rock's lowest such lag is 0.8h. Same tier, closest probability; tied with TRD003842 (BAS GY, also 0.8113), which is unmatched, so the matched trade was taken. |
| 46 | TRD040366 AUDJPY 1M FWD, SELL, Delta Securities, ETF_MM, 80.8M AUD, 92%, lag 3.41 | TRD045847 MBG GY (Mercedes-Benz Group AG), SELL, Delta Securities, 128.6K EUR, 400 shares, 92%, lag 1.38 | Unscored, so no timing verdict. Same counterparty, same probability. |

Sentences rewritten because they no longer held: case 44's "barely half an hour of margin" (now "almost no margin") and "The notional is the largest on the book by a wide margin" (removed; "on this timing and this size" became "on this timing"); case 45's "and the notional is large for the desk; those two facts" (now "; that, not the timing,"). The counterparty sentences of 44 and 45 name the new counterparties and rates.
