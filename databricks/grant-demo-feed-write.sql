/* =====================================================================
   grant-demo-feed-write.sql
   Settlement Operations demo, Phase 12 (Databricks), 2026-12-11.

   What it does: lets Appian's Databricks login (the service principal)
   write to the two tables that hold the 15 demo trades, `trades` and
   `trade_predictions`. It already reads all five tables. It gets write
   on these two and nothing else.

   Why: each Prepare button loads the 15 demo trades into the platform
   it names (Scott, 2026-12-11), so Appian has to write them to
   Databricks. `prompts/010` builds that.

   Who runs it: Scott, in the Databricks SQL editor. He owns both tables.

   The repo is public. This file holds a placeholder, <CLIENT_ID>, never
   the real value. Replace it in the editor only, and do not save the
   edited text back here. The client ID is the Client ID field of the
   `SO Databricks Data Source` connected system in Appian Designer.
   ===================================================================== */


/* ---- Step 1 of 2: the grant. Replace <CLIENT_ID> in both lines and
        keep the backticks. Run both lines. ------------------------------ */

GRANT MODIFY ON TABLE capital_markets.trade_settlement.trades            TO `<CLIENT_ID>`;
GRANT MODIFY ON TABLE capital_markets.trade_settlement.trade_predictions TO `<CLIENT_ID>`;


/* ---- Step 2 of 2: the check. Replace <CLIENT_ID> once, here in plain
        quotes. Run this one statement. It returns one grid of two rows,
        and both should say PASS. The grid never shows the client ID.

        If a row says FAIL although both lines of step 1 ran without an
        error, run this instead and look for MODIFY in its result:
          SHOW GRANTS `<CLIENT_ID>` ON TABLE capital_markets.trade_settlement.trades;
   ---------------------------------------------------------------------- */

SELECT
  concat(t.table_name, ': Appian can write') AS check_name,
  CASE WHEN count(p.grantee) >= 1 THEN 'PASS' ELSE 'FAIL' END AS result,
  CASE WHEN count(p.grantee) >= 1 THEN 'MODIFY is granted' ELSE 'MODIFY is not granted' END AS detail
FROM (VALUES ('trades'), ('trade_predictions')) AS t(table_name)
LEFT JOIN system.information_schema.table_privileges p
  ON  p.table_catalog  = 'capital_markets'
  AND p.table_schema   = 'trade_settlement'
  AND p.table_name     = t.table_name
  AND p.privilege_type = 'MODIFY'
  AND p.grantee        = '<CLIENT_ID>'
GROUP BY t.table_name
ORDER BY t.table_name;
