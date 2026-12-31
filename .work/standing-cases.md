# The 17 standing cases (session P4-VERIFY), as of 2026-12-17

Read on NY at 05:59 UTC on 2026-12-17, after `prompts/019` Part 2, as `scott.thorn@appian.com` (member of `SO Supervisors`, so full scope), in SNOWFLAKE mode through `SO_dataRef`. The same cases read the same trade, instrument, counterparty and prediction values in DATABRICKS mode (cases 39, 43, 44, 45 and 46 checked field by field, 37 of 37 fields each). Value uses `SO_fmtMoney` compact, probability and lag the screen's rounding; USD eq. through `SO_fxToUsd`. Assessment is a comment with no author; events are rows of the case's event history.

| Case | Status | Trade | Ticker | Asset class | Desk | Side | Fail reason | Counterparty | Value | Fail risk | Lag | Assessment | Events |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 36 | Pending Analyst | TRD026800 | ENGI FP | Equity | EQ_FLOW | SELL | insufficient_securities | Vanguard Prime | 11.8M EUR | 79% Critical | 10.2h | yes | 3 |
| 37 | New | TRD030639 | ULVR LN | Equity | EQ_FLOW | BUY | operational_error | Beacon Finance | 8.3M GBP | 75% Critical | 2.0h | no | 0 |
| 38 | In Remediation | TRD021300 | HSBC 2.962 01/29 | Bond | EQ_FLOW | BUY | funding_gap | Quartz Bank | 11.7M GBP | 77% Critical | 5.2h | yes | 3 |
| 39 | Escalated | TRD030318 | HOLN SW | Equity | EQ_FLOW | BUY | funding_gap | Diamond Trust | 4.9M CHF | 76% Critical | 1.2h | yes | 2 |
| 40 | Escalated | TRD010391 | XDWD GY | ETF | EQ_FLOW | BUY | counterparty_default | Beacon Finance | 10.2M EUR | 80% Critical | 7.3h | yes | 2 |
| 41 | Resolved - Analyst | TRD040157 | 1321 JT | ETF | EQ_FLOW | BUY | operational_error | Vanguard Prime | 2.4M JPY | 82% Critical | 8.2h | yes | 2 |
| 42 | Resolved - Analyst | TRD012727 | TOKYO 4.32 11/31 | Bond | EQ_FLOW | SELL | insufficient_securities | Liberty Trust | 11.1M JPY | 76% Critical | 8.8h | yes | 2 |
| 43 | Escalated | TRD028734 | LGEN LN | Equity | CREDIT | SELL | counterparty_default | Liberty Trust | 7.6M GBP | 85% Critical | 1.3h | yes | 0 |
| 44 | Pending Analyst | TRD000774 | SSE LN | Equity | FX_DESK | BUY | funding_gap | Delta Securities | 1.6M GBP | 87% Critical | 3.5h | yes | 0 |
| 45 | In Remediation | TRD030857 | AAPL US | Equity | FX_DESK | SELL | funding_gap | Quartz Bank | 1.3M USD | 80% Critical | 0.5h | yes | 0 |
| 46 | New | TRD022363 | BP LN | Equity | ETF_MM | SELL | funding_gap | Beacon Finance | 5.1M GBP | 83% Critical | 5.9h | no | 0 |
| 47 | Pending Analyst | TRD006739 | NESNCH 4.5 06/30 | Bond | EQ_FLOW | BUY | funding_gap | Delta Securities | 24.6M CHF | 74% High | 2.7h | yes | 0 |
| 48 | New | TRD032042 | BPLN 1.115 07/38 | Bond | EQ_FLOW | BUY | funding_gap | Jade Capital | 19.6M GBP | 70% High | 2.1h | no | 0 |
| 49 | In Remediation | TRD046440 | BMW 4.23 11/27 | Bond | EQ_FLOW | SELL | insufficient_securities | Emerald Bank | 48.8M EUR | 48% Medium | 5.0h | yes | 0 |
| 50 | Resolved - Straight Through | TRD049072 | KFW 3.062 08/31 | Bond | EQ_FLOW | SELL | insufficient_securities | Fortress Bank | 27.2M EUR | 36% Medium | 2.9h | yes | 0 |
| 51 | New | TRD023894 | PHILIP 4.412 06/29 | Bond | EQ_FLOW | BUY | funding_gap | Summit Finance | 40.2M JPY | 21% Low | 2.0h | no | 0 |
| 52 | New | TRD045027 | CALST 1.232 10/30 | Bond | EQ_FLOW | SELL | insufficient_securities | Sapphire Bank | 37.5M USD | 12% Low | 2.1h | no | 0 |

By asset class: equity 7, bond 8, ETF 2, FX forward 0 (before 2026-12-17: equity 2, bond 8, ETF 2, FX forward 5). By desk, from `prompts/019`: EQ_FLOW 13, FX_DESK 2 (44, 45), CREDIT 1 (43), ETF_MM 1 (46); `prompts/018` had put all 17 on EQ_FLOW. 12 assessments, 14 events. `alex.analyst` (desk EQ_FLOW) sees 13 of the 17.

## The five cases picked again on 2026-12-17 (`prompts/019`)

`prompts/018` (below) had chosen each trade without regard to size and put every one on EQ_FLOW: the five were worth 7.1K JPY to 388.5K EUR, the Supervisor page read "1 desk" and Value at risk fell from 698.4M to 238.1M USD eq. `prompts/019` picked them again. Each trade is an equity, on no case, in an instrument no other standing case and none of the demo's 15 trades shows; worth 1M to 50M USD eq.; the direction, prediction risk tier and counterparty risk tier the case showed; a trade for which `SO_remediationForReason` returns the stored remediation; a lag inside the window that keeps the stored timing verdict (39: over 1.0h; 43: 6.0h or less; 44: 3.0h to under 3.5h; 45: 0.5h or less; 46: any). Order of choice: the case's desk before `prompts/018`, then 5M USD eq. or more, then the fail probability closest to the case's. Reader `.work/gen/p19_candidates.sailt` (the deleted rule `zz_p19candidates`).

Qualifying trades by desk (qualifying / of those 5M USD eq. or more):

| Case | EQ_FLOW | CREDIT | FI_TRADING | FX_DESK | ETF_MM |
|---|---|---|---|---|---|
| 39 | 12 / 1 | 12 / 3 | 15 / 2 | 12 / 1 | 13 / 0 |
| 43 | 6 / 1 | 9 / 2 | 14 / 0 | 9 / 1 | 14 / 2 |
| 44 | 0 | 2 / 0 | 0 | 1 / 0 | 0 |
| 45 | 1 / 0 | 1 / 1 | 1 / 0 | 1 / 0 | 3 / 0 |
| 46 | 11 / 2 | 12 / 3 | 18 / 0 | 11 / 1 | 15 / 2 |

| Case | Before (`prompts/018`) | After (`prompts/019`) | Why this trade |
|---|---|---|---|
| 39 | TRD022161 NG LN, BUY, Liberty Trust, EQ_FLOW, 146.9K GBP, 83%, lag 3.23 | TRD030318 HOLN SW (Holcim AG), BUY, Diamond Trust, EQ_FLOW, 4.9M CHF (5.5M USD eq.), 71,000 shares, 76%, lag 1.2 | Its desk before 018 is EQ_FLOW; the one EQ_FLOW trade worth 5M USD eq. or more. |
| 43 | TRD002690 9983 JT, SELL, Delta Securities, EQ_FLOW, 7.1K JPY, 85%, lag 2.64 | TRD028734 LGEN LN (Legal & General Group PLC), SELL, Liberty Trust, CREDIT, 7.6M GBP (9.7M USD eq.), 22,400 shares, 85%, lag 1.26 | Back on CREDIT; of its two trades over 5M, the one at the case's probability. |
| 44 | TRD004654 RWE GY, BUY, Beacon Finance, EQ_FLOW, 388.5K EUR, 85%, lag 3.48 | TRD000774 SSE LN (SSE PLC), BUY, Delta Securities, FX_DESK, 1.6M GBP (2.0M USD eq.), 20,100 shares, 87%, lag 3.49 | FI_TRADING, its desk before 018, has no qualifying trade: three qualify on any desk. FX_DESK and CREDIT tie on desk and size (none over 5M); this one is closest in probability. |
| 45 | TRD037781 SIE GY, SELL, Vanguard Prime, EQ_FLOW, 8.8K EUR, 81%, lag 0.5 | TRD030857 AAPL US (Apple Inc), SELL, Quartz Bank, FX_DESK, 1.3M USD, 7,800 shares, 80%, lag 0.5 | Back on FX_DESK, the one qualifying trade there. |
| 46 | TRD045847 MBG GY, SELL, Delta Securities, EQ_FLOW, 128.6K EUR, 92%, lag 1.38 | TRD022363 BP LN (BP PLC), SELL, Beacon Finance, ETF_MM, 5.1M GBP (6.5M USD eq.), 111,200 shares, 83%, lag 5.85 | Back on ETF_MM; of its two trades over 5M, the one closest in probability. Unscored, so no timing verdict to keep. |

Written by id: the case's `tradeID` and `desk`; the assessment comment's text (comments 43, 47, 48, 49); on case 39 events 117 and 118. Status, score, remediation, assignee, cutoff and every stamp were not written and read back unchanged; `SO_remediationForCase` returns the stored remediation for each, in SNOWFLAKE, DATABRICKS and BOTH mode.

Sentence rewritten because it no longer held: case 39's ", the worst rate on this book" (Diamond Trust's 19.9% is not the worst: Liberty Trust, on case 42, is 21.6%) became ", more than twice the 9.2% book average". Every other change replaces a figure or a name read from the new row. No sentence about size was added.

The lag window for case 45 is inferred: `prompts/018` took a lag of 0.5 and recorded that 0.8h would not do; every trade that qualified has a lag of 0.5.

## The five cases moved on 2026-12-17 (`prompts/018` Part 2), superseded the same day by `prompts/019`


Written by id: the case's `tradeID` and `desk`; the assessment comment's text; on case 39 events 117 and 118. Status, score, remediation, assignee, cutoff and every stamp were not written and read back unchanged; `SO_remediationForCase` returns the stored remediation for each, in SNOWFLAKE and DATABRICKS mode.

| Case | Before | After | Why this trade |
|---|---|---|---|
| 39 | TRD001089 CHFJPY 1M FWD, BUY, Liberty Trust, EQ_FLOW, 38.2M CHF, 83%, lag 3.0 | TRD022161 NG LN (National Grid PLC), BUY, Liberty Trust, 146.9K GBP, 700 shares, 83%, lag 3.23 | Same counterparty, same probability. A breached-window escalation needs a lag over the 1.0h left at triage. |
| 43 | TRD000136 EURHUF 1M FWD, SELL, Delta Securities, CREDIT, 36.5M EUR, 87%, lag 6.32 | TRD002690 9983 JT (Fast Retailing Co Ltd), SELL, Delta Securities, 7.1K JPY, 100 shares, 85%, lag 2.64 | Same counterparty, closest probability among lags that leave 3h of headroom in the 9h window. |
| 44 | TRD026551 GBPUSD 1M FWD, BUY, Delta Securities, FI_TRADING, 154.7M GBP, 85%, lag 2.87 | TRD004654 RWE GY (RWE AG), BUY, Beacon Finance, 388.5K EUR, 1,100 shares, 85%, lag 3.48 | Delta has no Critical BUY equity on EQ_FLOW with a lag from 3.0 to under 3.5h (over 3h so it does not fit; under the 3.5h left at triage, or triage would have escalated it). Same counterparty tier, closest probability. |
| 45 | TRD005533 GBPSEK 1M FWD, SELL, Eagle Rock Capital, FX_DESK, 101.3M GBP, 81%, lag 0.5 | TRD037781 SIE GY (Siemens AG), SELL, Vanguard Prime, 8.8K EUR, 100 shares, 81%, lag 0.5 | Eagle Rock's lowest such lag is 0.8h. Same tier, closest probability; tied with TRD003842 (BAS GY, also 0.8113), which is unmatched, so the matched trade was taken. |
| 46 | TRD040366 AUDJPY 1M FWD, SELL, Delta Securities, ETF_MM, 80.8M AUD, 92%, lag 3.41 | TRD045847 MBG GY (Mercedes-Benz Group AG), SELL, Delta Securities, 128.6K EUR, 400 shares, 92%, lag 1.38 | Unscored, so no timing verdict. Same counterparty, same probability. |

Sentences rewritten because they no longer held: case 44's "barely half an hour of margin" (now "almost no margin") and "The notional is the largest on the book by a wide margin" (removed; "on this timing and this size" became "on this timing"); case 45's "and the notional is large for the desk; those two facts" (now "; that, not the timing,"). The counterparty sentences of 44 and 45 name the new counterparties and rates.

## Owners, from 2026-12-31 (`prompts/047`)

Alex Analyst: 36, 38, 47, 49 (and 41 and 42, resolved). Sam Supervisor: 39, 40, 43 (given that day, `assignee` only, by id, no event) and 45. Nobody: 37, 44, 46, 48, 50, 51, 52.
