-- ============================================================================
-- scale-trade-sizes.sql (Databricks)
-- Settlement Operations demo: make the generated trades institutional-size.
-- Run in the Databricks SQL editor, all statements, on the warehouse the demo uses.
-- Safe to run twice: it always scales from the kept originals.
-- Written 2026-12-17 by the planning chat, on Scott's ruling of that day.
-- Its twin is snowflake/scale-trade-sizes.sql: same factors, same 17 trades left
-- alone. Run both, so the two platforms still hold the same book.
--
-- WHAT IT CHANGES
--   trades (the 50,000 generated rows): NOTIONAL and QUANTITY, times a whole
--   factor for the asset class: equity 10, etf 10, bond 5, fx_forward 1.
-- WHAT IT LEAVES ALONE
--   the 17 standing cases' trades, the demo's own trades (TRD9...), and every
--   other column and table.
-- WHAT IT ADDS
--   trades_size_orig: each trade's original NOTIONAL and QUANTITY.
--
-- RESTORE (run by hand if ever wanted; then drop the table):
--   MERGE INTO capital_markets.trade_settlement.trades t
--   USING capital_markets.trade_settlement.trades_size_orig b ON t.TRADE_ID = b.TRADE_ID
--   WHEN MATCHED THEN UPDATE SET t.NOTIONAL = b.NOTIONAL, t.QUANTITY = b.QUANTITY;
--   -- DROP TABLE capital_markets.trade_settlement.trades_size_orig;
--
-- EVIDENCE: the last statement returns one grid, check_name | result | detail.
-- This script prints no hostname, path, id or user name.
-- ============================================================================

-- Statement 1: keep the originals, once. A second run does not overwrite them.
CREATE TABLE IF NOT EXISTS capital_markets.trade_settlement.trades_size_orig AS
SELECT TRADE_ID, INSTRUMENT_ID, NOTIONAL, QUANTITY
FROM capital_markets.trade_settlement.trades
WHERE TRADE_ID NOT LIKE 'TRD9%';

-- Statement 2: scale from the originals.
MERGE INTO capital_markets.trade_settlement.trades t
USING (
    SELECT b.TRADE_ID,
           b.NOTIONAL * f.factor AS new_notional,
           b.QUANTITY * f.factor AS new_quantity
      FROM capital_markets.trade_settlement.trades_size_orig b
      JOIN capital_markets.trade_settlement.instruments i ON i.INSTRUMENT_ID = b.INSTRUMENT_ID
      JOIN (VALUES ('equity', 10), ('etf', 10), ('bond', 5), ('fx_forward', 1)) AS f(asset_class, factor)
        ON f.asset_class = lower(i.ASSET_CLASS)
     WHERE b.TRADE_ID NOT IN ('TRD026800','TRD030639','TRD021300','TRD030318','TRD010391','TRD040157',
                              'TRD012727','TRD028734','TRD000774','TRD030857','TRD022363','TRD006739',
                              'TRD032042','TRD046440','TRD049072','TRD023894','TRD045027')
) s
ON t.TRADE_ID = s.TRADE_ID
WHEN MATCHED THEN UPDATE SET t.NOTIONAL = s.new_notional, t.QUANTITY = s.new_quantity;

-- Statement 3: the evidence. One grid.
WITH cur AS (
    SELECT tr.TRADE_ID,
           lower(i.ASSET_CLASS) AS ac,
           tr.NOTIONAL, tr.QUANTITY,
           b.NOTIONAL AS o_notional, b.QUANTITY AS o_quantity,
           CASE lower(i.ASSET_CLASS) WHEN 'equity' THEN 10 WHEN 'etf' THEN 10 WHEN 'bond' THEN 5 ELSE 1 END AS factor,
           CASE lower(i.ASSET_CLASS) WHEN 'equity' THEN 1.0 WHEN 'etf' THEN 0.5 WHEN 'bond' THEN 0.1
                                     WHEN 'fx_forward' THEN 0.0 ELSE 1.0 END AS rate_bp,
           CASE tr.CURRENCY
               WHEN 'USD' THEN 1.0   WHEN 'EUR' THEN 1.08  WHEN 'GBP' THEN 1.27
               WHEN 'CHF' THEN 1.13  WHEN 'JPY' THEN 0.0067 WHEN 'AUD' THEN 0.66
               WHEN 'CAD' THEN 0.73  WHEN 'SEK' THEN 0.095 WHEN 'HKD' THEN 0.128
               WHEN 'SGD' THEN 0.74  ELSE 1.0 END AS usd_rate,
           tr.TRADE_ID IN ('TRD026800','TRD030639','TRD021300','TRD030318','TRD010391','TRD040157',
                           'TRD012727','TRD028734','TRD000774','TRD030857','TRD022363','TRD006739',
                           'TRD032042','TRD046440','TRD049072','TRD023894','TRD045027') AS standing
      FROM capital_markets.trade_settlement.trades tr
      JOIN capital_markets.trade_settlement.instruments i ON i.INSTRUMENT_ID = tr.INSTRUMENT_ID
      LEFT JOIN capital_markets.trade_settlement.trades_size_orig b ON b.TRADE_ID = tr.TRADE_ID
     WHERE tr.TRADE_ID NOT LIKE 'TRD9%'
),
agg AS (
    SELECT count(*) AS n_all,
           count_if(o_notional IS NULL) AS n_no_orig,
           count_if(NOT standing AND (NOT (NOTIONAL <=> o_notional * factor)
                                   OR NOT (QUANTITY <=> o_quantity * factor))) AS n_wrong,
           count_if(standing) AS n_standing,
           count_if(standing AND (NOT (NOTIONAL <=> o_notional) OR NOT (QUANTITY <=> o_quantity))) AS n_standing_changed,
           avg(CASE WHEN ac = 'equity'     THEN o_notional * usd_rate END) AS eq_before,
           avg(CASE WHEN ac = 'equity'     THEN NOTIONAL   * usd_rate END) AS eq_after,
           avg(CASE WHEN ac = 'etf'        THEN o_notional * usd_rate END) AS etf_before,
           avg(CASE WHEN ac = 'etf'        THEN NOTIONAL   * usd_rate END) AS etf_after,
           avg(CASE WHEN ac = 'bond'       THEN o_notional * usd_rate END) AS bond_before,
           avg(CASE WHEN ac = 'bond'       THEN NOTIONAL   * usd_rate END) AS bond_after,
           avg(CASE WHEN ac = 'fx_forward' THEN o_notional * usd_rate END) AS fx_before,
           avg(CASE WHEN ac = 'fx_forward' THEN NOTIONAL   * usd_rate END) AS fx_after,
           max(CASE WHEN ac = 'equity' THEN NOTIONAL * usd_rate END) AS eq_max,
           max(CASE WHEN ac = 'bond'   THEN NOTIONAL * usd_rate END) AS bond_max
      FROM cur
),
pen AS (
    SELECT count(*) AS n_fail,
           sum(c.o_notional * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE) AS before_total,
           sum(c.NOTIONAL   * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE) AS after_total,
           count_if(sh.COUNTERPARTY_ID = 'CP0023' AND sh.FAIL_REASON = 'insufficient_securities') AS dt_n,
           sum(CASE WHEN sh.COUNTERPARTY_ID = 'CP0023' AND sh.FAIL_REASON = 'insufficient_securities'
                    THEN c.o_notional * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE ELSE 0 END) AS dt_before,
           sum(CASE WHEN sh.COUNTERPARTY_ID = 'CP0023' AND sh.FAIL_REASON = 'insufficient_securities'
                    THEN c.NOTIONAL   * c.usd_rate * c.rate_bp / 10000 * sh.DAYS_LATE ELSE 0 END) AS dt_after
      FROM cur c
      JOIN capital_markets.trade_settlement.settlement_history sh ON sh.TRADE_ID = c.TRADE_ID
     WHERE sh.STATUS = 'FAILED'
),
-- The span is the whole history's, first to last settlement date, as the Appian rule
-- SO_failsCostPerYear measures it (929 days). The failed rows alone span 924.
span AS (
    SELECT datediff(max(ACTUAL_SETTLEMENT_DATE), min(ACTUAL_SETTLEMENT_DATE)) / 365.25 AS years
      FROM capital_markets.trade_settlement.settlement_history
     WHERE ACTUAL_SETTLEMENT_DATE IS NOT NULL
)
SELECT check_name, result, detail FROM (
    SELECT 1 AS ord, 'originals_kept' AS check_name,
           CASE WHEN n_all = 50000 AND n_no_orig = 0 THEN 'PASS' ELSE 'FAIL' END AS result,
           concat(CAST(n_all AS STRING), ' generated trades; ', CAST(n_no_orig AS STRING), ' with no kept original') AS detail
      FROM agg
    UNION ALL
    SELECT 2, 'every_trade_scaled_by_its_factor',
           CASE WHEN n_wrong = 0 THEN 'PASS' ELSE 'FAIL' END,
           concat(CAST(n_wrong AS STRING), ' trades whose size is not original x factor (equity 10, etf 10, bond 5, fx_forward 1)')
      FROM agg
    UNION ALL
    SELECT 3, 'standing_17_unchanged',
           CASE WHEN n_standing = 17 AND n_standing_changed = 0 THEN 'PASS' ELSE 'FAIL' END,
           concat(CAST(n_standing AS STRING), ' standing trades found; ', CAST(n_standing_changed AS STRING), ' changed')
      FROM agg
    UNION ALL
    SELECT 4, 'average_size_usd_eq',
           CASE WHEN eq_after > eq_before * 9 AND etf_after > etf_before * 9
                 AND bond_after > bond_before * 4.5 AND abs(fx_after - fx_before) < 1 THEN 'PASS' ELSE 'FAIL' END,
           concat('equity ', format_number(eq_before, 0), ' -> ', format_number(eq_after, 0),
                  '; etf ', format_number(etf_before, 0), ' -> ', format_number(etf_after, 0),
                  '; bond ', format_number(bond_before, 0), ' -> ', format_number(bond_after, 0),
                  '; fx_forward ', format_number(fx_before, 0), ' -> ', format_number(fx_after, 0),
                  '; largest equity ', format_number(eq_max, 0), '; largest bond ', format_number(bond_max, 0))
      FROM agg
    UNION ALL
    SELECT 5, 'failed_settlements_untouched',
           CASE WHEN n_fail = 6416 THEN 'PASS' ELSE 'FAIL' END,
           concat(CAST(n_fail AS STRING), ' failed settlements; the history spans ', format_number(years, 4), ' years')
      FROM pen CROSS JOIN span
    UNION ALL
    SELECT 6, 'book_penalties_per_year_usd_eq',
           CASE WHEN abs(before_total / years - 549261.34) / 549261.34 < 0.005 THEN 'PASS' ELSE 'FAIL' END,
           concat('before ', format_number(before_total / years, 2), ' (Appian read 549,261.34); after ',
                  format_number(after_total / years, 2))
      FROM pen CROSS JOIN span
    UNION ALL
    SELECT 7, 'diamond_trust_short_deliveries_usd_eq',
           CASE WHEN dt_n = 87 AND abs(dt_before - 23125.61) / 23125.61 < 0.005 THEN 'PASS' ELSE 'FAIL' END,
           concat(CAST(dt_n AS STRING), ' fails; before ', format_number(dt_before, 2), ' (Appian read 23,125.61); after ',
                  format_number(dt_after, 2))
      FROM pen
)
ORDER BY ord;
