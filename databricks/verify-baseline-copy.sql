-- verify-baseline-copy.sql
-- Checks the copy of the five baseline tables in Databricks
-- (catalog capital_markets, schema trade_settlement) against the
-- numbers the Snowflake baseline is known to hold.
--
-- How to run: Databricks SQL editor, paste the whole file, Run.
-- It is ONE statement and returns ONE grid: check_name | result | detail.
-- Every row should say PASS. It reads only; it changes nothing.

SELECT check_name, result, detail
FROM (

  SELECT 1 AS n,
         '01 row counts - 50 / 200 / 50000 / 50000 / 50000' AS check_name,
         CASE WHEN cp = 50 AND ins = 200 AND tr = 50000 AND sh = 50000 AND tp = 50000
              THEN 'PASS' ELSE 'FAIL' END AS result,
         concat('counterparties=', CAST(cp AS STRING),
                ' | instruments=', CAST(ins AS STRING),
                ' | trades=', CAST(tr AS STRING),
                ' | settlement_history=', CAST(sh AS STRING),
                ' | trade_predictions=', CAST(tp AS STRING)) AS detail
  FROM (SELECT (SELECT count(*) FROM capital_markets.trade_settlement.counterparties)     AS cp,
               (SELECT count(*) FROM capital_markets.trade_settlement.instruments)        AS ins,
               (SELECT count(*) FROM capital_markets.trade_settlement.trades)             AS tr,
               (SELECT count(*) FROM capital_markets.trade_settlement.settlement_history) AS sh,
               (SELECT count(*) FROM capital_markets.trade_settlement.trade_predictions)  AS tp) AS c1

  UNION ALL

  SELECT 2,
         '02 ids are filled in and never repeat - one row per id in every table',
         CASE WHEN cp = 50 AND ins = 200 AND tr = 50000 AND sh = 50000 AND tp = 50000
              THEN 'PASS' ELSE 'FAIL' END,
         concat('different ids: counterparties=', CAST(cp AS STRING),
                ' | instruments=', CAST(ins AS STRING),
                ' | trades=', CAST(tr AS STRING),
                ' | settlement_history (by trade)=', CAST(sh AS STRING),
                ' | trade_predictions=', CAST(tp AS STRING))
  FROM (SELECT (SELECT count(DISTINCT COUNTERPARTY_ID) FROM capital_markets.trade_settlement.counterparties)     AS cp,
               (SELECT count(DISTINCT INSTRUMENT_ID)   FROM capital_markets.trade_settlement.instruments)        AS ins,
               (SELECT count(DISTINCT TRADE_ID)        FROM capital_markets.trade_settlement.trades)             AS tr,
               (SELECT count(DISTINCT TRADE_ID)        FROM capital_markets.trade_settlement.settlement_history) AS sh,
               (SELECT count(DISTINCT TRADE_ID)        FROM capital_markets.trade_settlement.trade_predictions)  AS tp) AS c2

  UNION ALL

  SELECT 3,
         '03 no demo trades - no id starts TRD9',
         CASE WHEN tr = 0 AND tp = 0 THEN 'PASS' ELSE 'FAIL' END,
         concat('demo trades in trades=', CAST(tr AS STRING),
                ' | in trade_predictions=', CAST(tp AS STRING))
  FROM (SELECT (SELECT count_if(TRADE_ID LIKE 'TRD9%') FROM capital_markets.trade_settlement.trades)            AS tr,
               (SELECT count_if(TRADE_ID LIKE 'TRD9%') FROM capital_markets.trade_settlement.trade_predictions) AS tp) AS c3

  UNION ALL

  SELECT 4,
         '04 fail rate - 50000 settlements, 6416 failed, 12.83 percent',
         CASE WHEN total = 50000 AND failed = 6416 AND pct = 12.83 THEN 'PASS' ELSE 'FAIL' END,
         concat('settlements=', CAST(total AS STRING),
                ' | failed=', CAST(failed AS STRING),
                ' | fail rate pct=', CAST(pct AS STRING))
  FROM (SELECT count(*)                                                    AS total,
               count_if(STATUS = 'FAILED')                                 AS failed,
               round(100.0 * count_if(STATUS = 'FAILED') / count(*), 2)    AS pct
        FROM capital_markets.trade_settlement.settlement_history) AS c4

  UNION ALL

  SELECT 5,
         '05 risk tiers - Critical 1824 / High 10637 / Medium 16995 / Low 20544',
         CASE WHEN critical = 1824 AND high = 10637 AND medium = 16995 AND low = 20544
              THEN 'PASS' ELSE 'FAIL' END,
         concat('Critical=', CAST(critical AS STRING),
                ' | High=', CAST(high AS STRING),
                ' | Medium=', CAST(medium AS STRING),
                ' | Low=', CAST(low AS STRING),
                ' | average probability on Critical=', CAST(crit_avg AS STRING), ' (Snowflake: 0.794)')
  FROM (SELECT count_if(RISK_TIER = 'Critical')                                         AS critical,
               count_if(RISK_TIER = 'High')                                             AS high,
               count_if(RISK_TIER = 'Medium')                                           AS medium,
               count_if(RISK_TIER = 'Low')                                              AS low,
               round(avg(CASE WHEN RISK_TIER = 'Critical' THEN FAIL_PROBABILITY END), 3) AS crit_avg
        FROM capital_markets.trade_settlement.trade_predictions) AS c5

  UNION ALL

  SELECT 6,
         '06 links hold - every trade has its counterparty and instrument, every prediction and settlement has its trade',
         CASE WHEN no_cp = 0 AND no_ins = 0 AND tp_no_trade = 0 AND sh_no_trade = 0
              THEN 'PASS' ELSE 'FAIL' END,
         concat('trades without counterparty=', CAST(no_cp AS STRING),
                ' | trades without instrument=', CAST(no_ins AS STRING),
                ' | predictions without trade=', CAST(tp_no_trade AS STRING),
                ' | settlements without trade=', CAST(sh_no_trade AS STRING))
  FROM (SELECT (SELECT count(*) FROM capital_markets.trade_settlement.trades t
                 LEFT ANTI JOIN capital_markets.trade_settlement.counterparties c
                   ON t.COUNTERPARTY_ID = c.COUNTERPARTY_ID)                       AS no_cp,
               (SELECT count(*) FROM capital_markets.trade_settlement.trades t
                 LEFT ANTI JOIN capital_markets.trade_settlement.instruments i
                   ON t.INSTRUMENT_ID = i.INSTRUMENT_ID)                           AS no_ins,
               (SELECT count(*) FROM capital_markets.trade_settlement.trade_predictions p
                 LEFT ANTI JOIN capital_markets.trade_settlement.trades t
                   ON p.TRADE_ID = t.TRADE_ID)                                     AS tp_no_trade,
               (SELECT count(*) FROM capital_markets.trade_settlement.settlement_history s
                 LEFT ANTI JOIN capital_markets.trade_settlement.trades t
                   ON s.TRADE_ID = t.TRADE_ID)                                     AS sh_no_trade) AS c6

  UNION ALL

  SELECT 7,
         '07 column types - dates are dates, times are times, numbers are numbers, matched is yes/no',
         CASE WHEN trade_date = 'date' AND exp_settle = 'date' AND act_settle = 'date'
               AND scored_at  IN ('timestamp', 'timestamp_ntz')
               AND matched_at IN ('timestamp', 'timestamp_ntz')
               AND is_matched = 'boolean'
               AND (notional    IN ('double', 'float', 'bigint', 'int') OR notional    LIKE 'decimal%')
               AND (probability IN ('double', 'float')                  OR probability LIKE 'decimal%')
              THEN 'PASS' ELSE 'FAIL' END,
         concat('TRADE_DATE=', trade_date,
                ' | EXPECTED_SETTLEMENT_DATE=', exp_settle,
                ' | ACTUAL_SETTLEMENT_DATE=', act_settle,
                ' | SCORED_AT=', scored_at,
                ' | MATCHED_AT=', matched_at,
                ' | IS_MATCHED=', is_matched,
                ' | NOTIONAL=', notional,
                ' | FAIL_PROBABILITY=', probability)
  FROM (SELECT (SELECT max(typeof(TRADE_DATE))               FROM capital_markets.trade_settlement.trades)             AS trade_date,
               (SELECT max(typeof(EXPECTED_SETTLEMENT_DATE)) FROM capital_markets.trade_settlement.trades)             AS exp_settle,
               (SELECT max(typeof(ACTUAL_SETTLEMENT_DATE))   FROM capital_markets.trade_settlement.settlement_history) AS act_settle,
               (SELECT max(typeof(SCORED_AT))                FROM capital_markets.trade_settlement.trade_predictions)  AS scored_at,
               (SELECT max(typeof(MATCHED_AT))               FROM capital_markets.trade_settlement.trades)             AS matched_at,
               (SELECT max(typeof(IS_MATCHED))               FROM capital_markets.trade_settlement.trades)             AS is_matched,
               (SELECT max(typeof(NOTIONAL))                 FROM capital_markets.trade_settlement.trades)             AS notional,
               (SELECT max(typeof(FAIL_PROBABILITY))         FROM capital_markets.trade_settlement.trade_predictions)  AS probability) AS c7

  UNION ALL

  SELECT 8,
         '08 risk factors - filled in on every prediction',
         CASE WHEN missing = 0 THEN 'PASS' ELSE 'FAIL' END,
         concat('rows with no risk factors=', CAST(missing AS STRING),
                ' | stored as=', col_type,
                ' | first value=', sample)
  FROM (SELECT count_if(TOP_RISK_FACTORS IS NULL)                              AS missing,
               max(typeof(TOP_RISK_FACTORS))                                   AS col_type,
               substring(CAST(min_by(TOP_RISK_FACTORS, TRADE_ID) AS STRING), 1, 120) AS sample
        FROM capital_markets.trade_settlement.trade_predictions) AS c8

) AS checks
ORDER BY n;
