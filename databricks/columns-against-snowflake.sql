-- columns-against-snowflake.sql
-- Lists every column of the five baseline tables in Databricks
-- (catalog capital_markets, schema trade_settlement) with its Databricks
-- type, beside the Appian field and type that reads the same column on the
-- Snowflake record type (SO Trade, SO Counterparty, SO Instrument,
-- SO Settlement History, SO Trade Predictions), as read back from Appian on
-- 2026-12-11. Written for prompts/008, Part 1 step 6: the Dev MCP cannot list
-- the tables of a Databricks connected system, so this script does it.
--
-- How to run: Databricks SQL editor, paste the whole file, Run.
-- It is ONE statement and returns ONE grid: check_name | result | detail.
-- It reads only; it changes nothing.
--
-- A row per column. PASS: the column is in Databricks and its type can be
-- read as the Appian field's type. FAIL: the column is missing, or its type
-- does not fit. A Databricks column that no Snowflake record type maps is a
-- PASS row whose detail says so. Row 00 counts the five tables as the account
-- that runs this script sees them (Scott), not as Appian's service account.
-- Export or screenshot the whole grid.

WITH expected AS (
  SELECT * FROM VALUES
    (101, 'trades', 'TRADE_ID', 'SO Trade', 'tradeId', 'TEXT', 'VARCHAR(20)'),
    (102, 'trades', 'TRADE_DATE', 'SO Trade', 'tradeDate', 'DATE', 'DATE'),
    (103, 'trades', 'EXPECTED_SETTLEMENT_DATE', 'SO Trade', 'expectedSettlementDate', 'DATE', 'DATE'),
    (104, 'trades', 'INSTRUMENT_ID', 'SO Trade', 'instrumentId', 'TEXT', 'VARCHAR(10)'),
    (105, 'trades', 'COUNTERPARTY_ID', 'SO Trade', 'counterpartyId', 'TEXT', 'VARCHAR(10)'),
    (106, 'trades', 'DIRECTION', 'SO Trade', 'direction', 'TEXT', 'VARCHAR(4)'),
    (107, 'trades', 'NOTIONAL', 'SO Trade', 'notional', 'DECIMAL', 'DOUBLE'),
    (108, 'trades', 'CURRENCY', 'SO Trade', 'currency', 'TEXT', 'VARCHAR(3)'),
    (109, 'trades', 'BROKER_CONFIRMATION_LAG_HRS', 'SO Trade', 'brokerConfirmationLagHrs', 'DECIMAL', 'DOUBLE'),
    (110, 'trades', 'TRADER_ID', 'SO Trade', 'traderId', 'TEXT', 'VARCHAR(10)'),
    (111, 'trades', 'DESK', 'SO Trade', 'desk', 'TEXT', 'VARCHAR(20)'),
    (112, 'trades', 'QUANTITY', 'SO Trade', 'quantity', 'DECIMAL', 'DECIMAL'),
    (113, 'trades', 'IS_MATCHED', 'SO Trade', 'isMatched', 'BOOLEAN', 'BOOLEAN'),
    (114, 'trades', 'MATCHED_AT', 'SO Trade', 'matchedAt', 'DATETIME', 'TIMESTAMP'),
    (201, 'counterparties', 'COUNTERPARTY_ID', 'SO Counterparty', 'counterpartyId', 'TEXT', 'VARCHAR(10)'),
    (202, 'counterparties', 'NAME', 'SO Counterparty', 'name', 'TEXT', 'VARCHAR(100)'),
    (203, 'counterparties', 'TYPE', 'SO Counterparty', 'type', 'TEXT', 'VARCHAR(20)'),
    (204, 'counterparties', 'REGION', 'SO Counterparty', 'region', 'TEXT', 'VARCHAR(30)'),
    (205, 'counterparties', 'RISK_TIER', 'SO Counterparty', 'riskTier', 'TEXT', 'VARCHAR(10)'),
    (206, 'counterparties', 'HISTORICAL_FAIL_RATE', 'SO Counterparty', 'historicalFailRate', 'DECIMAL', 'DOUBLE'),
    (207, 'counterparties', 'OPS_CONTACT_NAME', 'SO Counterparty', 'opsContactName', 'TEXT', 'VARCHAR(120)'),
    (208, 'counterparties', 'OPS_CONTACT_PHONE', 'SO Counterparty', 'opsContactPhone', 'TEXT', 'VARCHAR(30)'),
    (301, 'instruments', 'INSTRUMENT_ID', 'SO Instrument', 'instrumentId', 'TEXT', 'VARCHAR(10)'),
    (302, 'instruments', 'TICKER', 'SO Instrument', 'ticker', 'TEXT', 'VARCHAR(20)'),
    (303, 'instruments', 'NAME', 'SO Instrument', 'name', 'TEXT', 'VARCHAR(100)'),
    (304, 'instruments', 'ASSET_CLASS', 'SO Instrument', 'assetClass', 'TEXT', 'VARCHAR(20)'),
    (305, 'instruments', 'CURRENCY', 'SO Instrument', 'currency', 'TEXT', 'VARCHAR(3)'),
    (306, 'instruments', 'AVG_VOLATILITY', 'SO Instrument', 'avgVolatility', 'DECIMAL', 'DOUBLE'),
    (307, 'instruments', 'MARKET_CAP_TIER', 'SO Instrument', 'marketCapTier', 'TEXT', 'VARCHAR(10)'),
    (308, 'instruments', 'ISIN', 'SO Instrument', 'isin', 'TEXT', 'VARCHAR(12)'),
    (309, 'instruments', 'CSD', 'SO Instrument', 'csd', 'TEXT', 'VARCHAR(40)'),
    (401, 'settlement_history', 'TRADE_ID', 'SO Settlement History', 'tradeId', 'TEXT', 'VARCHAR(20)'),
    (402, 'settlement_history', 'STATUS', 'SO Settlement History', 'status', 'TEXT', 'VARCHAR(10)'),
    (403, 'settlement_history', 'ACTUAL_SETTLEMENT_DATE', 'SO Settlement History', 'actualSettlementDate', 'DATE', 'DATE'),
    (404, 'settlement_history', 'FAIL_REASON', 'SO Settlement History', 'failReason', 'TEXT', 'VARCHAR(50)'),
    (405, 'settlement_history', 'DAYS_LATE', 'SO Settlement History', 'daysLate', 'INTEGER', 'BIGINT'),
    (406, 'settlement_history', 'COUNTERPARTY_ID', 'SO Settlement History', 'counterpartyId', 'TEXT', 'VARCHAR(10)'),
    (501, 'trade_predictions', 'TRADE_ID', 'SO Trade Predictions', 'tradeId', 'TEXT', 'VARCHAR(20)'),
    (502, 'trade_predictions', 'FAIL_PROBABILITY', 'SO Trade Predictions', 'failProbability', 'DECIMAL', 'DOUBLE'),
    (503, 'trade_predictions', 'RISK_TIER', 'SO Trade Predictions', 'riskTier', 'TEXT', 'VARCHAR(10)'),
    (504, 'trade_predictions', 'SCORED_AT', 'SO Trade Predictions', 'scoredAt', 'DATETIME', 'TIMESTAMP'),
    (505, 'trade_predictions', 'TOP_RISK_FACTORS', 'SO Trade Predictions', 'topRiskFactors (on SO Databricks Trade Prediction only)', 'TEXT', 'VARIANT, not mapped')
  AS e(n, tbl, col, rt, field, appian_type, snowflake_type)
),
tbls AS (
  SELECT * FROM VALUES
    ('trades', 'SO Trade', 100),
    ('counterparties', 'SO Counterparty', 200),
    ('instruments', 'SO Instrument', 300),
    ('settlement_history', 'SO Settlement History', 400),
    ('trade_predictions', 'SO Trade Predictions', 500)
  AS t(tbl, rt, n)
),
actual AS (
  SELECT lower(table_name) AS tbl, upper(column_name) AS col,
         lower(full_data_type) AS dtype, ordinal_position AS pos
  FROM capital_markets.information_schema.columns
  WHERE table_schema = 'trade_settlement'
    AND lower(table_name) IN ('trades', 'counterparties', 'instruments', 'settlement_history', 'trade_predictions')
)
SELECT check_name, result, detail
FROM (

  SELECT 0 AS n,
         '00 tables - all five present' AS check_name,
         CASE WHEN count(DISTINCT tbl) = 5 THEN 'PASS' ELSE 'FAIL' END AS result,
         concat('tables seen=', CAST(count(DISTINCT tbl) AS STRING), ' | ',
                array_join(array_sort(collect_set(tbl)), ', ')) AS detail
  FROM actual

  UNION ALL

  SELECT e.n,
         concat(e.tbl, '.', e.col),
         CASE
           WHEN a.dtype IS NULL THEN 'FAIL'
           WHEN e.appian_type = 'TEXT'     AND (a.dtype = 'string' OR a.dtype LIKE 'varchar%' OR a.dtype LIKE 'char%') THEN 'PASS'
           WHEN e.appian_type = 'DATE'     AND a.dtype = 'date' THEN 'PASS'
           WHEN e.appian_type = 'DATETIME' AND a.dtype IN ('timestamp', 'timestamp_ntz') THEN 'PASS'
           WHEN e.appian_type = 'DECIMAL'  AND (a.dtype IN ('double', 'float') OR a.dtype LIKE 'decimal%') THEN 'PASS'
           WHEN e.appian_type = 'INTEGER'  AND a.dtype IN ('bigint', 'int', 'smallint', 'tinyint') THEN 'PASS'
           WHEN e.appian_type = 'BOOLEAN'  AND a.dtype = 'boolean' THEN 'PASS'
           ELSE 'FAIL'
         END,
         concat('databricks=', coalesce(a.dtype, 'MISSING'),
                ' | snowflake=', e.snowflake_type,
                ' | ', e.rt, '.', e.field, ' ', e.appian_type)
  FROM expected e
  LEFT JOIN actual a ON a.tbl = e.tbl AND a.col = e.col

  UNION ALL

  SELECT t.n + 50 + a.pos,
         concat(a.tbl, '.', a.col),
         'PASS',
         concat('databricks=', a.dtype, ' | no field on ', t.rt, ' reads this column')
  FROM actual a
  JOIN tbls t ON t.tbl = a.tbl
  LEFT ANTI JOIN expected e ON e.tbl = a.tbl AND e.col = a.col

) AS checks
ORDER BY n, check_name
