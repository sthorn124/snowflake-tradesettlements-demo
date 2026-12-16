/* =====================================================================
   bayer-isin.sql
   Settlement Operations demo, Phase 12, the short-delivery story.
   Written 2026-12-16. Ruled by Scott that day: the main demo case's
   stock is Bayer, and Bayer's instrument row carries its real ISIN on
   both platforms.

   NOT RUN YET. Run it with the first build prompt of the short-delivery
   story, when snowflake/simulate-reset-procedures.sql is run.

   What it does: sets one value. Instrument INS0057 (BAYN GY, Bayer AG)
   gets ISIN DE000BAY0017 in place of the generated placeholder the copy
   from Snowflake brought over. The case screen shows the ISIN.
   It changes no other row and no other column. Safe to run again.

   Who runs it: Scott, in the Databricks SQL editor, on a SQL warehouse.
   He owns the table. Run statement 1, then statement 2.
   The evidence is statement 2: one grid, check_name | result | detail.
   ===================================================================== */

-- Statement 1: the update. The ticker test makes it a no-op if INS0057
-- is not Bayer, and statement 2 then shows FAIL.
UPDATE capital_markets.trade_settlement.instruments
   SET ISIN = 'DE000BAY0017'
 WHERE INSTRUMENT_ID = 'INS0057'
   AND TICKER = 'BAYN GY';

-- Statement 2: the evidence. One grid.
WITH bayer AS (
  SELECT count(*)                                   AS n,
         max(TICKER)                                AS ticker,
         max(NAME)                                  AS name,
         max(ISIN)                                  AS isin,
         max(ASSET_CLASS)                           AS asset_class,
         max(CURRENCY)                              AS currency,
         max(CSD)                                   AS csd
  FROM capital_markets.trade_settlement.instruments
  WHERE INSTRUMENT_ID = 'INS0057'
),
others AS (
  SELECT count(*)                                         AS n,
         count_if(ISIN = 'DE000BAY0017')                  AS with_bayer_isin
  FROM capital_markets.trade_settlement.instruments
  WHERE INSTRUMENT_ID <> 'INS0057'
)
SELECT check_name, result, detail FROM (
  SELECT 1 AS ord,
         'INS0057 is Bayer with its real ISIN' AS check_name,
         CASE WHEN n = 1 AND ticker = 'BAYN GY' AND name = 'Bayer AG' AND isin = 'DE000BAY0017'
              THEN 'PASS' ELSE 'FAIL' END AS result,
         concat(coalesce(ticker, 'not found'), ' | ', coalesce(name, 'not found'),
                ' | ISIN ', coalesce(isin, 'null')) AS detail
  FROM bayer
  UNION ALL
  SELECT 2,
         'INS0057 is an EUR equity settling at Clearstream',
         CASE WHEN asset_class = 'equity' AND currency = 'EUR' AND csd = 'Clearstream (CBF)'
              THEN 'PASS' ELSE 'FAIL' END,
         concat(coalesce(asset_class, 'null'), ' | ', coalesce(currency, 'null'), ' | ', coalesce(csd, 'null'))
  FROM bayer
  UNION ALL
  SELECT 3,
         'the other 199 instruments are untouched',
         CASE WHEN n = 199 AND with_bayer_isin = 0 THEN 'PASS' ELSE 'FAIL' END,
         concat(CAST(n AS STRING), ' other instruments, ', CAST(with_bayer_isin AS STRING), ' carrying the Bayer ISIN')
  FROM others
)
ORDER BY ord;
