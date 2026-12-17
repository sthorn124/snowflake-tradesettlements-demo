/* ============================================================================
   trade-size-probe.sql
   READ-ONLY. Run in Snowsight as FINSERVADMIN, warehouse COMPUTE_WH.
   One statement, one grid (check_name | result | detail). It changes nothing.
   Written 2026-12-17 by the planning chat.

   WHY: the generated history's trades are small, so every total built from it
   (a counterparty's past penalties, the book's yearly cost) reads small beside
   the demo's own trades. Before the sizes are scaled, this shows how big they
   are today, by asset class, in USD eq. at the application's indicative rates.
   The demo's own trades (TRD9...) are left out.
   ============================================================================ */
WITH t AS (
    SELECT tr.TRADE_ID,
           LOWER(i.ASSET_CLASS) AS asset_class,
           tr.QUANTITY,
           sh.STATUS,
           tr.NOTIONAL * CASE tr.CURRENCY
               WHEN 'USD' THEN 1.0   WHEN 'EUR' THEN 1.08  WHEN 'GBP' THEN 1.27
               WHEN 'CHF' THEN 1.13  WHEN 'JPY' THEN 0.0067 WHEN 'AUD' THEN 0.66
               WHEN 'CAD' THEN 0.73  WHEN 'SEK' THEN 0.095 WHEN 'HKD' THEN 0.128
               WHEN 'SGD' THEN 0.74  ELSE 1.0 END AS usd
    FROM FINSERV.TRADE_SETTLEMENT.TRADES tr
    JOIN FINSERV.TRADE_SETTLEMENT.INSTRUMENTS i ON i.INSTRUMENT_ID = tr.INSTRUMENT_ID
    LEFT JOIN FINSERV.TRADE_SETTLEMENT.SETTLEMENT_HISTORY sh ON sh.TRADE_ID = tr.TRADE_ID
    WHERE tr.TRADE_ID NOT LIKE 'TRD9%'
),
g AS (
    SELECT 1 AS ord, 'sizes_' || asset_class AS check_name, usd, QUANTITY FROM t
    UNION ALL SELECT 2, 'sizes_all_trades', usd, QUANTITY FROM t
    UNION ALL SELECT 3, 'sizes_failed_settlements', usd, QUANTITY FROM t WHERE STATUS = 'FAILED'
    UNION ALL SELECT 4, 'sizes_17_standing_cases', usd, QUANTITY FROM t
        WHERE TRADE_ID IN ('TRD026800','TRD030639','TRD021300','TRD030318','TRD010391','TRD040157',
                           'TRD012727','TRD028734','TRD000774','TRD030857','TRD022363','TRD006739',
                           'TRD032042','TRD046440','TRD049072','TRD023894','TRD045027')
)
SELECT check_name,
       'INFO' AS result,
       'trades=' || COUNT(*)
       || '; avg_usd=' || TO_VARCHAR(ROUND(AVG(usd)))
       || '; p10=' || TO_VARCHAR(ROUND(PERCENTILE_CONT(0.10) WITHIN GROUP (ORDER BY usd)))
       || '; median=' || TO_VARCHAR(ROUND(MEDIAN(usd)))
       || '; p90=' || TO_VARCHAR(ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY usd)))
       || '; p99=' || TO_VARCHAR(ROUND(PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY usd)))
       || '; max=' || TO_VARCHAR(ROUND(MAX(usd)))
       || '; at_least_1M=' || COUNT_IF(usd >= 1000000)
       || '; at_least_10M=' || COUNT_IF(usd >= 10000000)
       || '; at_least_50M=' || COUNT_IF(usd >= 50000000)
       || '; min_qty=' || TO_VARCHAR(MIN(QUANTITY))
       || '; median_qty=' || TO_VARCHAR(MEDIAN(QUANTITY)) AS detail
FROM g
GROUP BY ord, check_name
ORDER BY ord, check_name;
