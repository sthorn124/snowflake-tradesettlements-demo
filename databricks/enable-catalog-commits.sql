/* =====================================================================
   enable-catalog-commits.sql
   Settlement Operations demo, Phase 12 (Databricks), 2026-12-11.

   What it does: turns on catalog commits (the table feature
   `catalogManaged`) on the two tables that hold the 15 demo trades,
   `trades` and `trade_predictions`. Nothing else. It changes no row.

   Why: Appian writes a record with a MERGE inside a transaction, and
   Databricks writes in a transaction only to tables with this feature.
   Measured from Appian on 2026-12-11 (prompts/010, Part 1), word for
   word from the trades write:
     [TRANSACTION_NOT_SUPPORTED.WRITE_NON_CATALOG_MANAGED_TABLE] Failed to
     execute the statement. Table `capital_markets`.`trade_settlement`.
     `trades` does not have table feature 'catalogManaged' enabled. Only
     tables with this feature enabled can be written to in a transaction.
     Please enable this feature and then retry the transaction.
   trade_predictions gave the same error. Scott ruled the same day to
   turn the feature on rather than build a SQL route around it.

   Who runs it: Scott, in the Databricks SQL editor, on a SQL warehouse.
   He owns both tables.

   From Databricks' "Catalog commits" page (read 2026-12-11):
     - The tables must be Unity Catalog managed tables. Step 2 checks it.
     - Turning the feature on for an existing table needs Databricks
       Runtime 18.0 or above. If the ALTER fails on a runtime version,
       send the error as it reads.
     - DO NOT CANCEL an ALTER while it runs. The page warns that a
       cancelled upgrade can leave the table locked for reads and
       writes; if one is interrupted, run the same ALTER again.
     - The feature can be turned off again (the page "Drop a Delta Lake
       table feature and downgrade table protocol"). Not needed here.

   The repo is public. This file holds no hostname, HTTP path, client ID,
   secret or warehouse id, and the grid shows none.
   ===================================================================== */


/* ---- Step 1 of 2: turn the feature on. Run the two lines one at a
        time, and let each finish. ------------------------------------- */

ALTER TABLE capital_markets.trade_settlement.trades            SET TBLPROPERTIES ('delta.feature.catalogManaged' = 'supported');
ALTER TABLE capital_markets.trade_settlement.trade_predictions SET TBLPROPERTIES ('delta.feature.catalogManaged' = 'supported');


/* ---- Step 2 of 2: the check. Run this one statement. It returns one
        grid of five rows, and every row should say PASS.

        It proves the two tables are managed and that the ALTER changed
        no data: 50,000 rows in each, no demo trade (TRD9), and the four
        tiers as copied from Snowflake. Whether Appian can now write is
        proven from Appian, by writing one demo row and deleting it.

        To see the feature itself, which is not part of the evidence:
          DESCRIBE DETAIL capital_markets.trade_settlement.trades;
        and look for catalogManaged in the tableFeatures column.
   ---------------------------------------------------------------------- */

WITH kind AS (
  SELECT t.table_name,
         i.table_type,
         i.data_source_format
  FROM (VALUES ('trades'), ('trade_predictions')) AS t(table_name)
  LEFT JOIN system.information_schema.tables i
    ON  i.table_catalog = 'capital_markets'
    AND i.table_schema  = 'trade_settlement'
    AND i.table_name    = t.table_name
),
rows_now AS (
  SELECT 'trades' AS table_name,
         count(*) AS n,
         count_if(startswith(trade_id, 'TRD9')) AS n_demo
  FROM capital_markets.trade_settlement.trades
  UNION ALL
  SELECT 'trade_predictions',
         count(*),
         count_if(startswith(trade_id, 'TRD9'))
  FROM capital_markets.trade_settlement.trade_predictions
),
tiers AS (
  SELECT count_if(risk_tier = 'Critical') AS critical,
         count_if(risk_tier = 'High')     AS high,
         count_if(risk_tier = 'Medium')   AS medium,
         count_if(risk_tier = 'Low')      AS low
  FROM capital_markets.trade_settlement.trade_predictions
)
SELECT check_name, result, detail FROM (
  SELECT 1 AS ord,
         concat(table_name, ': Unity Catalog managed Delta table') AS check_name,
         CASE WHEN table_type = 'MANAGED' AND upper(data_source_format) = 'DELTA' THEN 'PASS' ELSE 'FAIL' END AS result,
         concat('type ', coalesce(table_type, 'not found'), ', format ', coalesce(data_source_format, 'not found')) AS detail
  FROM kind
  UNION ALL
  SELECT 2,
         concat(table_name, ': 50,000 rows, no demo trade'),
         CASE WHEN n = 50000 AND n_demo = 0 THEN 'PASS' ELSE 'FAIL' END,
         concat(CAST(n AS STRING), ' rows, ', CAST(n_demo AS STRING), ' starting TRD9')
  FROM rows_now
  UNION ALL
  SELECT 3,
         'trade_predictions: tiers as copied from Snowflake',
         CASE WHEN critical = 1824 AND high = 10637 AND medium = 16995 AND low = 20544 THEN 'PASS' ELSE 'FAIL' END,
         concat('Critical ', CAST(critical AS STRING), ' / High ', CAST(high AS STRING),
                ' / Medium ', CAST(medium AS STRING), ' / Low ', CAST(low AS STRING),
                ' (expected 1824 / 10637 / 16995 / 20544)')
  FROM tiers
)
ORDER BY ord, check_name;
