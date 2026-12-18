/* ============================================================================
   scale-trade-sizes.sql
   Settlement Operations demo: make the generated trades institutional-size.
   Run in Snowsight as FINSERVADMIN, warehouse COMPUTE_WH, with "Run All".
   Safe to run twice: it always scales from the kept originals.
   Written 2026-12-17 by the planning chat, on Scott's ruling of that day:
   "we can literally choose the numbers that are realistic but make this the
   most convincing". Its twin is databricks/scale-trade-sizes.sql: run both.

   WHAT IT CHANGES
     TRADES (the 50,000 generated rows): NOTIONAL and QUANTITY, times a whole
     factor for the trade's asset class, so price per unit is unchanged.
         equity      x10   (average about 0.49M USD eq. -> about 4.9M)
         etf         x10   (0.61M -> 6.1M)
         bond        x5    (1.83M -> 9.1M)
         fx_forward  x1    (unchanged, 6.9M)
     Factors chosen from snowflake/trade-size-probe.sql's grid of 2026-12-17.
   WHAT IT LEAVES ALONE
     - the 17 standing cases' trades (already full-size, and their stored
       assessments quote their values);
     - the demo's own trades (TRD9...), loaded or not;
     - every other column and table. Predictions are not recomputed: do not
       rerun the scoring script afterwards without checking what it reads.
   WHAT IT ADDS
     TRADES_SIZE_ORIG: each trade's original NOTIONAL and QUANTITY.

   RESTORE (run by hand if ever wanted; then drop the table):
     UPDATE FINSERV.TRADE_SETTLEMENT.TRADES t
        SET NOTIONAL = b.NOTIONAL, QUANTITY = b.QUANTITY
       FROM FINSERV.TRADE_SETTLEMENT.TRADES_SIZE_ORIG b
      WHERE t.TRADE_ID = b.TRADE_ID;
     -- DROP TABLE FINSERV.TRADE_SETTLEMENT.TRADES_SIZE_ORIG;

   EVIDENCE: the last statement returns one grid, check_name | result | detail.
   ============================================================================ */

-- Statement 1: keep the originals, once. A second run does not overwrite them.
CREATE TABLE IF NOT EXISTS FINSERV.TRADE_SETTLEMENT.TRADES_SIZE_ORIG AS
SELECT TRADE_ID, INSTRUMENT_ID, NOTIONAL, QUANTITY
FROM FINSERV.TRADE_SETTLEMENT.TRADES
WHERE TRADE_ID NOT LIKE 'TRD9%';

-- Statement 2: scale from the originals.
UPDATE FINSERV.TRADE_SETTLEMENT.TRADES t
   SET NOTIONAL = s.NEW_NOTIONAL,
       QUANTITY = s.NEW_QUANTITY
  FROM (
        SELECT b.TRADE_ID,
               b.NOTIONAL * f.FACTOR AS NEW_NOTIONAL,
               b.QUANTITY * f.FACTOR AS NEW_QUANTITY
          FROM FINSERV.TRADE_SETTLEMENT.TRADES_SIZE_ORIG b
          JOIN FINSERV.TRADE_SETTLEMENT.INSTRUMENTS i ON i.INSTRUMENT_ID = b.INSTRUMENT_ID
          JOIN (SELECT column1 AS ASSET_CLASS, column2 AS FACTOR
                  FROM VALUES ('equity', 10), ('etf', 10), ('bond', 5), ('fx_forward', 1)) f
            ON f.ASSET_CLASS = LOWER(i.ASSET_CLASS)
         WHERE b.TRADE_ID NOT IN ('TRD026800','TRD030639','TRD021300','TRD030318','TRD010391','TRD040157',
                                  'TRD012727','TRD028734','TRD000774','TRD030857','TRD022363','TRD006739',
                                  'TRD032042','TRD046440','TRD049072','TRD023894','TRD045027')
       ) s
 WHERE t.TRADE_ID = s.TRADE_ID;

-- Statement 3: the evidence. One grid.
WITH cur AS (
    SELECT tr.TRADE_ID,
           LOWER(i.ASSET_CLASS) AS ac,
           tr.NOTIONAL, tr.QUANTITY,
           b.NOTIONAL AS o_notional, b.QUANTITY AS o_quantity,
           CASE LOWER(i.ASSET_CLASS) WHEN 'equity' THEN 10 WHEN 'etf' THEN 10 WHEN 'bond' THEN 5 ELSE 1 END AS factor,
           CASE LOWER(i.ASSET_CLASS) WHEN 'equity' THEN 1.0 WHEN 'etf' THEN 0.5 WHEN 'bond' THEN 0.1
                                     WHEN 'fx_forward' THEN 0 ELSE 1.0 END AS rate_bp,
           CASE tr.CURRENCY
               WHEN 'USD' THEN 1.0   WHEN 'EUR' THEN 1.08  WHEN 'GBP' THEN 1.27
               WHEN 'CHF' THEN 1.13  WHEN 'JPY' THEN 0.0067 WHEN 'AUD' THEN 0.66
               WHEN 'CAD' THEN 0.73  WHEN 'SEK' THEN 0.095 WHEN 'HKD' THEN 0.128
               WHEN 'SGD' THEN 0.74  ELSE 1.0 END AS usd_rate,
           tr.TRADE_ID IN ('TRD026800','TRD030639','TRD021300','TRD030318','TRD010391','TRD040157',
                           'TRD012727','TRD028734','TRD000774','TRD030857','TRD022363','TRD006739',
                           'TRD032042','TRD046440','TRD049072','TRD023894','TRD045027') AS standing
      FROM FINSERV.TRADE_SETTLEMENT.TRADES tr
      JOIN FINSERV.TRADE_SETTLEMENT.INSTRUMENTS i ON i.INSTRUMENT_ID = tr.INSTRUMENT_ID
      LEFT JOIN FINSERV.TRADE_SETTLEMENT.TRADES_SIZE_ORIG b ON b.TRADE_ID = tr.TRADE_ID
     WHERE tr.TRADE_ID NOT LIKE 'TRD9%'
),
agg AS (
    SELECT COUNT(*) AS n_all,
           COUNT_IF(o_notional IS NULL) AS n_no_orig,
           COUNT_IF(NOT standing AND (NOT EQUAL_NULL(NOTIONAL, o_notional * factor)
                                   OR NOT EQUAL_NULL(QUANTITY, o_quantity * factor))) AS n_wrong,
           COUNT_IF(standing) AS n_standing,
           COUNT_IF(standing AND (NOT EQUAL_NULL(NOTIONAL, o_notional)
                               OR NOT EQUAL_NULL(QUANTITY, o_quantity))) AS n_standing_changed,
           AVG(IFF(ac = 'equity',     o_notional * usd_rate, NULL)) AS eq_before,
           AVG(IFF(ac = 'equity',     NOTIONAL   * usd_rate, NULL)) AS eq_after,
           AVG(IFF(ac = 'etf',        o_notional * usd_rate, NULL)) AS etf_before,
           AVG(IFF(ac = 'etf',        NOTIONAL   * usd_rate, NULL)) AS etf_after,
           AVG(IFF(ac = 'bond',       o_notional * usd_rate, NULL)) AS bond_before,
           AVG(IFF(ac = 'bond',       NOTIONAL   * usd_rate, NULL)) AS bond_after,
           AVG(IFF(ac = 'fx_forward', o_notional * usd_rate, NULL)) AS fx_before,
           AVG(IFF(ac = 'fx_forward', NOTIONAL   * usd_rate, NULL)) AS fx_after,
           MAX(IFF(ac = 'equity', NOTIONAL * usd_rate, NULL)) AS eq_max,
           MAX(IFF(ac = 'bond',   NOTIONAL * usd_rate, NULL)) AS bond_max
      FROM cur
),
pen AS (
    SELECT COUNT(*) AS n_fail,
           SUM(c.o_notional * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE) AS before_total,
           SUM(c.NOTIONAL   * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE) AS after_total,
           COUNT_IF(sh.COUNTERPARTY_ID = 'CP0023' AND sh.FAIL_REASON = 'insufficient_securities') AS dt_n,
           SUM(IFF(sh.COUNTERPARTY_ID = 'CP0023' AND sh.FAIL_REASON = 'insufficient_securities',
                   c.o_notional * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE, 0)) AS dt_before,
           SUM(IFF(sh.COUNTERPARTY_ID = 'CP0023' AND sh.FAIL_REASON = 'insufficient_securities',
                   c.NOTIONAL   * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE, 0)) AS dt_after
      FROM cur c
      JOIN FINSERV.TRADE_SETTLEMENT.SETTLEMENT_HISTORY sh ON sh.TRADE_ID = c.TRADE_ID
     WHERE sh.STATUS = 'FAILED'
),
-- The span is the whole history's, first to last settlement date, as the Appian rule
-- SO_failsCostPerYear measures it (929 days). The failed rows alone span 924.
span AS (
    SELECT DATEDIFF(day, MIN(ACTUAL_SETTLEMENT_DATE), MAX(ACTUAL_SETTLEMENT_DATE)) / 365.25 AS years
      FROM FINSERV.TRADE_SETTLEMENT.SETTLEMENT_HISTORY
     WHERE ACTUAL_SETTLEMENT_DATE IS NOT NULL
)
SELECT check_name, result, detail FROM (
    SELECT 1 AS ord, 'originals_kept' AS check_name,
           IFF(n_all = 50000 AND n_no_orig = 0, 'PASS', 'FAIL') AS result,
           n_all || ' generated trades; ' || n_no_orig || ' with no kept original' AS detail
      FROM agg
    UNION ALL
    SELECT 2, 'every_trade_scaled_by_its_factor',
           IFF(n_wrong = 0, 'PASS', 'FAIL'),
           n_wrong || ' trades whose size is not original x factor (equity 10, etf 10, bond 5, fx_forward 1)'
      FROM agg
    UNION ALL
    SELECT 3, 'standing_17_unchanged',
           IFF(n_standing = 17 AND n_standing_changed = 0, 'PASS', 'FAIL'),
           n_standing || ' standing trades found; ' || n_standing_changed || ' changed'
      FROM agg
    UNION ALL
    SELECT 4, 'average_size_usd_eq',
           IFF(eq_after > eq_before * 9 AND etf_after > etf_before * 9
               AND bond_after > bond_before * 4.5 AND ABS(fx_after - fx_before) < 1, 'PASS', 'FAIL'),
           'equity ' || TO_VARCHAR(ROUND(eq_before)) || ' -> ' || TO_VARCHAR(ROUND(eq_after))
           || '; etf ' || TO_VARCHAR(ROUND(etf_before)) || ' -> ' || TO_VARCHAR(ROUND(etf_after))
           || '; bond ' || TO_VARCHAR(ROUND(bond_before)) || ' -> ' || TO_VARCHAR(ROUND(bond_after))
           || '; fx_forward ' || TO_VARCHAR(ROUND(fx_before)) || ' -> ' || TO_VARCHAR(ROUND(fx_after))
           || '; largest equity ' || TO_VARCHAR(ROUND(eq_max)) || '; largest bond ' || TO_VARCHAR(ROUND(bond_max))
      FROM agg
    UNION ALL
    SELECT 5, 'failed_settlements_untouched',
           IFF(n_fail = 6416, 'PASS', 'FAIL'),
           n_fail || ' failed settlements; the history spans ' || TO_VARCHAR(ROUND(years, 4)) || ' years'
      FROM pen CROSS JOIN span
    UNION ALL
    SELECT 6, 'book_penalties_per_year_usd_eq',
           IFF(ABS(before_total / years - 549261.34) / 549261.34 < 0.005, 'PASS', 'FAIL'),
           'before ' || TO_VARCHAR(ROUND(before_total / years, 2)) || ' (Appian read 549,261.34); after '
           || TO_VARCHAR(ROUND(after_total / years, 2))
      FROM pen CROSS JOIN span
    UNION ALL
    SELECT 7, 'diamond_trust_short_deliveries_usd_eq',
           IFF(dt_n = 87 AND ABS(dt_before - 23125.61) / 23125.61 < 0.005, 'PASS', 'FAIL'),
           dt_n || ' fails; before ' || TO_VARCHAR(ROUND(dt_before, 2)) || ' (Appian read 23,125.61); after '
           || TO_VARCHAR(ROUND(dt_after, 2))
      FROM pen
)
ORDER BY ord;
