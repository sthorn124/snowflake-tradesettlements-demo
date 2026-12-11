-- appian-query-history.sql
-- Shows the SQL that Appian sent to the SQL warehouse for the table
-- trade_predictions during the 2026-12-11 session (prompts/008, Part 3), so
-- that we can see whether the read through the databricksPrediction
-- relationship fetched only the 17 trades it needed or the whole table.
--
-- How to run: Databricks SQL editor, paste the whole file, Run.
-- It is ONE statement and returns ONE grid: check_name | result | detail.
-- It reads only; it changes nothing. It needs SELECT on system.query.history.
-- If that is refused, the error is the answer for now: copy it word for word.
--
-- One row per finished statement that names trade_predictions, oldest first.
-- PASS: the statement returned at most 100 rows (a filtered read or a count).
-- FAIL: it returned more than 100 rows (a fetch of the whole table).
-- Row 00 says how many statements were found. Query history can lag by a few
-- minutes, so a row 00 FAIL soon after the session may only mean "run again later".
-- Designer's own reads also appear (creating the record type, before 20:40 UTC,
-- and any data preview), so a FAIL row from then is Designer, not a screen.
-- The session's timed reads ran from 21:00:01 to 21:00:49 UTC (reads b and c and
-- the tier counts) and from 21:03:27 to 21:03:38 UTC (the read of both platforms).
-- The grid does not show who ran each statement, on purpose: the repo is public.
-- Export or screenshot the whole grid.

WITH q AS (
  SELECT start_time, total_duration_ms, read_rows, produced_rows,
         client_application, statement_text
  FROM system.query.history
  WHERE start_time >= TIMESTAMP '2026-12-11 19:00:00+00:00'
    AND start_time <  TIMESTAMP '2026-12-12 00:00:00+00:00'
    AND lower(statement_text) LIKE '%trade_predictions%'
    AND execution_status = 'FINISHED'
)
SELECT check_name, result, detail
FROM (

  SELECT 0 AS n,
         CAST(NULL AS TIMESTAMP) AS t,
         '00 statements on trade_predictions, 2026-12-11 19:00 to 24:00 UTC' AS check_name,
         CASE WHEN count(*) > 0 THEN 'PASS' ELSE 'FAIL' END AS result,
         concat('statements=', CAST(count(*) AS STRING),
                ' | returned more than 100 rows=', CAST(count_if(produced_rows > 100) AS STRING)) AS detail
  FROM q

  UNION ALL

  SELECT 1,
         start_time,
         concat(date_format(to_utc_timestamp(start_time, current_timezone()), 'HH:mm:ss'), ' UTC, ', CAST(total_duration_ms AS STRING), ' ms'),
         CASE WHEN produced_rows <= 100 THEN 'PASS' ELSE 'FAIL' END,
         concat('read_rows=', CAST(read_rows AS STRING),
                ' | produced_rows=', CAST(produced_rows AS STRING),
                ' | client=', coalesce(client_application, 'not given'),
                ' | ', substring(regexp_replace(statement_text, '\\s+', ' '), 1, 400))
  FROM q

) AS checks
ORDER BY n, t
