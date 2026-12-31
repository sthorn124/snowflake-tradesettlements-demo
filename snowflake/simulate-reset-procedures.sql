/* =====================================================================
   simulate-reset-procedures.sql
   Settlement Operations demo — SIMULATE_FEED / RESET_SESSION, Phase 5
   Run in Snowsight as FINSERVADMIN. Regenerated 2026-09-10.

   CHANGED 2026-12-30 (Scott's yes that evening; prompts/046): the demo's
   dates follow a settlement calendar.  Until then they were plain day
   arithmetic, so a Friday load delivered to the client on a Saturday, a
   Monday load had been traded on a Sunday, and a load on 31 December 2026
   delivered on New Year's Day.
     Two new functions, IS_SETTLEMENT_DAY and SETTLEMENT_DAY: weekends and
       the euro payment system's closing days (T2, ECB calendar) are skipped.
     SIMULATE_FEED: "the day before" is the last settlement day before the
       run date, and "the day after" the first one after it.
     Nothing else changed: the rows, amounts, predictions and messages are
     as they were.  A load on a weekend or a closing day still settles that
     same day, because the case's cutoff is a few hours after the load.
   Appian holds the same calendar in SO_settlementDay: a change to one is a
   change to the other.

   CHANGED 2026-12-16 (ruled by Scott that day; BUILD_PLAN.md, Phase 12,
   the short-delivery story). NOT RUN YET: run it with the first build
   prompt of that story, not before, because it changes what the main
   demo case shows.
     Row 01, the main case: the stock is Bayer (INS0057, BAYN GY), 340,000
       shares, 18,700,000 EUR. It was SAP (INS0147), 210,000 shares,
       18,700,500 EUR. Seller, desk, lag and prediction are as before.
     Row 13: our sale of the same 340,000 Bayer shares, traded on the run
       date and settling the day after. It was a Volkswagen sale dated like
       the other rows. It is what SO_onwardDeliveries counts as the main
       case's one onward delivery. It opens no case (0.45, Medium).
     INSTRUMENTS: INS0057's ISIN becomes Bayer's real one, DE000BAY0017.
       It was a generated placeholder, and the case screen shows the ISIN.
       This is the file's one change to a baseline table: one row, one
       column, a column this demo added (snowflake-mockup-columns.sql).

   Contract: packet-spec.md.  Pattern: snowflake/hero-trade-insert.sql
   (the proven insert) — same TRADES column list, same date and NTZ forms.
   TRADE_PREDICTIONS adds TOP_RISK_FACTORS: packet predictions are
   baseline-shaped (ruled 2026-09-10; the hero's NULL precedent is retired).

   READY TO RUN — finalized 2026-09-10 from probe P9.
     SCORED_AT  TIMESTAMP_NTZ  -> written as SYSDATE()::TIMESTAMP_NTZ
     GRANTS     none required  -> see the GRANTS section for the P9 rows
     Run date   the UTC date   -> SYSDATE()::DATE (see SIMULATE_FEED)
   Run the whole file as FINSERVADMIN.  It sets one ISIN and creates the
   two date functions and the two procedures, and nothing else.  Its evidence is
   snowflake/verification-summary.sql: one statement, one grid
   (CLAUDE.md, Snowsight deliverables).

   WHAT THESE PROCEDURES MAY TOUCH
     TRADES and TRADE_PREDICTIONS, and only the fifteen EXACT ids
     'TRD9' || <code> || '01'..'15' for the run name passed in.
     Never LIKE: a prefix predicate is unsafe once codes vary in length
     (resetting DEMO1 would take DEMO12).  The baseline is 50,000 rows on
     a shared partner account and is never read for update.

   IDEMPOTENT: SIMULATE_FEED deletes its own fifteen ids before inserting,
   so re-running a run name replaces that run.
   ===================================================================== */

USE ROLE FINSERVADMIN;
USE WAREHOUSE COMPUTE_WH;
USE DATABASE FINSERV;
USE SCHEMA TRADE_SETTLEMENT;


/* =====================================================================
   INSTRUMENTS — Bayer's real ISIN (ruled 2026-12-16)
   One row. The TICKER test makes it a no-op if INS0057 is not Bayer, and
   verification-summary.sql check 26 then fails. Safe to run again.
   ===================================================================== */
UPDATE INSTRUMENTS
   SET ISIN = 'DE000BAY0017'
 WHERE INSTRUMENT_ID = 'INS0057'
   AND TICKER = 'BAYN GY';


/* =====================================================================
   THE SETTLEMENT CALENDAR (2026-12-30)
   IS_SETTLEMENT_DAY(day): TRUE on a weekday that is not a closing day.
     The list is T2's closing days that fall on a weekday, from the ECB's
     calendar, December 2026 to December 2028: New Year's Day, Good Friday,
     Easter Monday, 1 May, 25 and 26 December.  After 2028 only weekends
     are skipped until the list is extended (here and in Appian).
   SETTLEMENT_DAY(day, step): the first settlement day after the day given
     (step 1) or the last one before it (step -1).  The longest closure is
     four days (Easter), so seven candidates are enough.
   Both are plain expressions with no subquery, so they work on a column.
   ===================================================================== */
CREATE OR REPLACE FUNCTION FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(D DATE)
RETURNS BOOLEAN
LANGUAGE SQL
AS
$$
    DAYOFWEEKISO(D) <= 5
    AND TO_VARCHAR(D, 'YYYY-MM-DD') NOT IN
              ('2026-12-25',
               '2027-01-01',
               '2027-03-26',
               '2027-03-29',
               '2028-04-14',
               '2028-04-17',
               '2028-05-01',
               '2028-12-25',
               '2028-12-26')
$$;

CREATE OR REPLACE FUNCTION FINSERV.TRADE_SETTLEMENT.SETTLEMENT_DAY(D DATE, STEP NUMBER)
RETURNS DATE
LANGUAGE SQL
AS
$$
    CASE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 1 * STEP, D)::DATE) THEN DATEADD(day, 1 * STEP, D)::DATE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 2 * STEP, D)::DATE) THEN DATEADD(day, 2 * STEP, D)::DATE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 3 * STEP, D)::DATE) THEN DATEADD(day, 3 * STEP, D)::DATE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 4 * STEP, D)::DATE) THEN DATEADD(day, 4 * STEP, D)::DATE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 5 * STEP, D)::DATE) THEN DATEADD(day, 5 * STEP, D)::DATE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 6 * STEP, D)::DATE) THEN DATEADD(day, 6 * STEP, D)::DATE
        WHEN FINSERV.TRADE_SETTLEMENT.IS_SETTLEMENT_DAY(DATEADD(day, 7 * STEP, D)::DATE) THEN DATEADD(day, 7 * STEP, D)::DATE
    END
$$;


/* =====================================================================
   SIMULATE_FEED(RUN_NAME)
   ===================================================================== */
CREATE OR REPLACE PROCEDURE SIMULATE_FEED(RUN_NAME VARCHAR)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS OWNER
AS
$$
DECLARE
    code          VARCHAR;
    run_date      DATE;
    prev_day      DATE;
    next_day      DATE;
    trades_in     NUMBER;
    preds_in      NUMBER;
    case_eligible NUMBER;
BEGIN
    /* ---- run name: 1-13 letters, digits or dashes (packet-spec §1) ---- */
    IF (RUN_NAME IS NULL OR NOT REGEXP_LIKE(RUN_NAME, '^[A-Za-z0-9-]{1,13}$')) THEN
        RETURN 'REFUSED: a run name is 1 to 13 letters, digits or dashes, e.g. 1012-ACME.';
    END IF;
    code := UPPER(REPLACE(RUN_NAME, '-', ''));
    IF (LENGTH(code) = 0) THEN
        RETURN 'REFUSED: a run name needs at least one letter or digit.';
    END IF;

    /* ---- run date = the UTC date --------------------------------------
       P9 measured the Snowsight session at America/Los_Angeles, so
       CURRENT_DATE is the PACIFIC date — a day behind an APAC business
       morning and London before 08:00.  The UTC date is right for New York
       until 20:00, London all day and Singapore from 08:00, is independent
       of whichever session calls the procedure (Snowsight or the REST API),
       and is the clock Appian reads NTZ stamps on.  (The hero insert used
       CURRENT_DATE; reverting is this one line.) */
    run_date := SYSDATE()::DATE;

    /* ---- the settlement days either side of it (2026-12-30) ---- */
    SELECT FINSERV.TRADE_SETTLEMENT.SETTLEMENT_DAY(:run_date, -1),
           FINSERV.TRADE_SETTLEMENT.SETTLEMENT_DAY(:run_date, 1)
      INTO :prev_day, :next_day;

    /* ---- idempotence: remove this run's fifteen exact ids (child first) ---- */
    DELETE FROM TRADE_PREDICTIONS
     WHERE TRADE_ID IN (SELECT 'TRD9' || :code || LPAD(TO_VARCHAR(ROW_NUMBER() OVER (ORDER BY SEQ4())), 2, '0')
                          FROM TABLE(GENERATOR(ROWCOUNT => 15)));
    DELETE FROM TRADES
     WHERE TRADE_ID IN (SELECT 'TRD9' || :code || LPAD(TO_VARCHAR(ROW_NUMBER() OVER (ORDER BY SEQ4())), 2, '0')
                          FROM TABLE(GENERATOR(ROWCOUNT => 15)));

    /* ---- TRADES — hero-insert forms ----------------------------------
       Every row is T+1.  trade_day and settle_day count SETTLEMENT days from
       run_date (2026-12-30): -1 is prev_day, 0 run_date, 1 next_day.
       Fourteen rows trade on prev_day and settle on run_date (-1, 0).
       Row 13, our onward sale, trades on run_date and settles on next_day
       (0, 1), so it settles one settlement day after the main case.
       MATCHED_AT: trade-date evening, 18:mm with minutes varied per trade
       (ruled 2026-09-10).  Row 13 trades today, so its stamp is matched_min
       minutes before this call, never earlier than the start of run_date
       and never in the future.  The column is TIMESTAMP_NTZ per its
       creating DDL (snowflake-mockup-columns.sql), so the cast is explicit. */
    INSERT INTO TRADES
        (TRADE_ID, TRADE_DATE, EXPECTED_SETTLEMENT_DATE, INSTRUMENT_ID, COUNTERPARTY_ID,
         DIRECTION, NOTIONAL, CURRENCY, BROKER_CONFIRMATION_LAG_HRS, TRADER_ID, DESK,
         QUANTITY, IS_MATCHED, MATCHED_AT)
    SELECT
        'TRD9' || :code || seq,
        IFF(trade_day = 0, :run_date, :prev_day),
        IFF(settle_day = 0, :run_date, :next_day),
        instrument_id, counterparty_id, direction, notional, currency,
        lag_hrs, trader_id, desk, quantity,
        TRUE,
        IFF(trade_day = 0,
            GREATEST(DATEADD(minute, -matched_min, SYSDATE()::TIMESTAMP_NTZ),
                     TO_TIMESTAMP_NTZ(:run_date)),
            DATEADD(minute, matched_min,
                    DATEADD(hour, 18, TO_TIMESTAMP_NTZ(:prev_day))))
    FROM VALUES
        /* ---- stories 01 to 03 — High/Critical, open cases ---- */
        -- 01 HERO — held for review: timing fits; a 19.89% counterparty and a
        --    large notional compound into a human decision.  Bayer from
        --    2026-12-16: 340,000 x 55.00 EUR.
        ('01','INS0057','CP0023','BUY' , 18700000.00,'EUR', 1.15,'TR010','EQ_FLOW'   ,    340000.00,12,-1, 0),
        -- 02 ESCALATION — 26.07h of lag against a ~2.5h window.
        ('02','INS0153','CP0027','BUY' , 19584000.00,'GBP',26.07,'TR010','EQ_FLOW'   ,    640000.00,37,-1, 0),
        -- 03 STRAIGHT-THROUGH — clean across the board (0.72, High).
        ('03','INS0143','CP0037','SELL',   634800.00,'EUR', 0.75,'TR010','EQ_FLOW'   ,     18400.00, 5,-1, 0),
        /* ---- rows 04 to 15 — ten background trades below the High floor, and
                stories 11 and 15 (High from 2026-12-17, released by the agent) ---- */
        ('04','INS0003','CP0012','SELL',   287700.00,'GBP', 1.40,'TR010','EQ_FLOW'   ,     42000.00,48,-1, 0),
        ('05','INS0158','CP0010','BUY' ,  5118000.00,'EUR', 0.50,'TR005','FI_TRADING',   5000000.00,21,-1, 0),
        ('06','INS0160','CP0002','SELL', 22400000.00,'AUD', 3.20,'TR003','FX_DESK'   ,  22400000.00,56,-1, 0),
        ('07','INS0004','CP0015','BUY' ,  6912500.00,'USD', 0.90,'TR002','ETF_MM'    ,     12500.00, 9,-1, 0),
        ('08','INS0150','CP0033','BUY' ,  1617000.00,'USD', 2.10,'TR010','EQ_FLOW'   ,     55000.00,33,-1, 0),
        ('09','INS0162','CP0016','SELL',  8264000.00,'EUR', 0.75,'TR019','FI_TRADING',   8000000.00,17,-1, 0),
        ('10','INS0164','CP0022','BUY' , 31900000.00,'GBP', 4.00,'TR015','FX_DESK'   ,  31900000.00,44,-1, 0),
        ('11','INS0167','CP0028','BUY' ,  4067000.00,'USD', 1.05,'TR010','EQ_FLOW'   ,      9800.00, 2,-1, 0),
        ('12','INS0170','CP0019','BUY' ,918000000.00,'JPY', 2.60,'TR012','CREDIT'    , 900000000.00,29,-1, 0),
        -- 13 OUR ONWARD SALE of the main case's shares (2026-12-16): the same
        --    340,000 Bayer, x 55.20 EUR, traded today, settling on the
        --    next settlement day.
        ('13','INS0057','CP0041','SELL', 18768000.00,'EUR', 1.90,'TR010','EQ_FLOW'   ,    340000.00,51, 0, 1),
        ('14','INS0152','CP0026','BUY' ,  4271400.00,'GBP', 0.60,'TR005','FI_TRADING',   4200000.00,14,-1, 0),
        ('15','INS0159','CP0046','BUY' ,434000000.00,'JPY', 1.30,'TR010','EQ_FLOW'   ,     31000.00,40,-1, 0)
    AS packet(seq, instrument_id, counterparty_id, direction, notional, currency,
              lag_hrs, trader_id, desk, quantity, matched_min, trade_day, settle_day);

    trades_in := SQLROWCOUNT;

    /* ---- TRADE_PREDICTIONS — baseline-shaped (ruled 2026-09-10) ------
       The hero insert's four scalar columns plus TOP_RISK_FACTORS.
       TOP_RISK_FACTORS shape, MEASURED (probes P4 and P5, 2026-09-10):
         an ARRAY of exactly three {contribution, factor} objects;
         [0]  Counterparty Risk, contribution = 2.5 x the counterparty's
              HISTORICAL_FAIL_RATE, stored as DOUBLE — exact on all five
              specimens.  Computed HERE from COUNTERPARTIES, so it cannot
              drift from the counterparty the trade row names.
         [1]  one of the fixed (factor, DECIMAL contribution) pairs observed
         [2]  at that position — authored per story (packet-spec §4).
       COHERENCE RULE (ruled): factors never contradict the story's fail
       reason or lane.  No Extended Settlement (every packet trade is T+1,
       row 13 included),
       no Month-End Pressure (the run date is arbitrary), Slow Confirmation
       only where confirmation IS the story (seq 02).
       RISK_TIER is capitalised; COUNTERPARTIES uses lower-case tiers.
       SCORED_AT is CALL TIME (ruled).  P9: the column is TIMESTAMP_NTZ with
       DEFAULT CURRENT_TIMESTAMP() — which would stamp the SESSION's wall
       clock (Pacific in Snowsight), and Appian reads NTZ as UTC (measured),
       so a defaulted stamp would look seven hours old.  It is therefore
       written explicitly as the UTC wall clock. */
    INSERT INTO TRADE_PREDICTIONS
        (TRADE_ID, FAIL_PROBABILITY, RISK_TIER, SCORED_AT, TOP_RISK_FACTORS)
    SELECT
        t.TRADE_ID,
        preds.fail_probability,
        preds.risk_tier,
        SYSDATE()::TIMESTAMP_NTZ,
        ARRAY_CONSTRUCT(
            OBJECT_CONSTRUCT('contribution', (2.5 * c.HISTORICAL_FAIL_RATE)::FLOAT, 'factor', 'Counterparty Risk'),
            OBJECT_CONSTRUCT('contribution', preds.f1_contribution, 'factor', preds.f1_factor),
            OBJECT_CONSTRUCT('contribution', preds.f2_contribution, 'factor', preds.f2_factor))
    FROM (VALUES
        /*  seq   p     tier        [1] factor           [1]    [2] factor           [2]  */
        -- 01 HERO — counterparty and size are what hold it.  NO confirmation
        --    factor: the 1.15h lag FITS the window, so Slow Confirmation
        --    would contradict the held-for-review lane.
        ('01', 0.83, 'Critical', 'Large Notional'   , 0.02, 'Large Notional'   , 0.05),
        -- 02 ESCALATION — the measured TRD044567 array: the lag is the story.
        ('02', 0.81, 'Critical', 'Slow Confirmation', 0.05, 'Large Notional'   , 0.05),
        -- 03 STRAIGHT-THROUGH — nothing concerning.
        ('03', 0.72, 'High'    , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        -- background — generic low weight.  10 and 12 (largest nominal notionals) carry
        -- Large Notional 0.02 + Large Notional 0.05: the pair measured on 1,402 baseline
        -- rows.  (Low Base Risk 0.02 + Large Notional 0.05 occurs on 0 baseline rows.)
        -- 13 carries the same pair from 2026-12-16: it is the size of row 01, which has it.
        ('04', 0.18, 'Low'     , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('05', 0.12, 'Low'     , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('06', 0.24, 'Low'     , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('07', 0.15, 'Low'     , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('08', 0.31, 'Medium'  , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('09', 0.21, 'Low'     , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('10', 0.28, 'Medium'  , 'Large Notional'   , 0.02, 'Large Notional'   , 0.05),
        ('11', 0.58, 'High'    , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('12', 0.33, 'Medium'  , 'Large Notional'   , 0.02, 'Large Notional'   , 0.05),
        ('13', 0.45, 'Medium'  , 'Large Notional'   , 0.02, 'Large Notional'   , 0.05),
        ('14', 0.10, 'Low'     , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01),
        ('15', 0.64, 'High'    , 'Low Base Risk'    , 0.02, 'Normal Operations', 0.01)
    ) AS preds(seq, fail_probability, risk_tier, f1_factor, f1_contribution, f2_factor, f2_contribution)
    JOIN TRADES t         ON t.TRADE_ID = 'TRD9' || :code || preds.seq
    JOIN COUNTERPARTIES c ON c.COUNTERPARTY_ID = t.COUNTERPARTY_ID;

    preds_in := SQLROWCOUNT;

    /* ---- how many will open a case: RISK_TIER in High/Critical (ruled) ---- */
    SELECT COUNT(*) INTO :case_eligible
      FROM TRADE_PREDICTIONS
     WHERE TRADE_ID IN (SELECT 'TRD9' || :code || LPAD(TO_VARCHAR(ROW_NUMBER() OVER (ORDER BY SEQ4())), 2, '0')
                          FROM TABLE(GENERATOR(ROWCOUNT => 15)))
       AND RISK_TIER IN ('High', 'Critical');

    RETURN 'OK run=' || code
        || ' trades=' || trades_in
        || ' predictions=' || preds_in
        || ' high_or_critical=' || case_eligible;
END;
$$;


/* =====================================================================
   RESET_SESSION(RUN_NAME)
   Deletes exactly that run's fifteen ids.  Predictions first.
   ===================================================================== */
CREATE OR REPLACE PROCEDURE RESET_SESSION(RUN_NAME VARCHAR)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS OWNER
AS
$$
DECLARE
    code       VARCHAR;
    preds_out  NUMBER;
    trades_out NUMBER;
BEGIN
    IF (RUN_NAME IS NULL OR NOT REGEXP_LIKE(RUN_NAME, '^[A-Za-z0-9-]{1,13}$')) THEN
        RETURN 'REFUSED: a run name is 1 to 13 letters, digits or dashes, e.g. 1012-ACME.';
    END IF;
    code := UPPER(REPLACE(RUN_NAME, '-', ''));
    IF (LENGTH(code) = 0) THEN
        RETURN 'REFUSED: a run name needs at least one letter or digit.';
    END IF;

    DELETE FROM TRADE_PREDICTIONS
     WHERE TRADE_ID IN (SELECT 'TRD9' || :code || LPAD(TO_VARCHAR(ROW_NUMBER() OVER (ORDER BY SEQ4())), 2, '0')
                          FROM TABLE(GENERATOR(ROWCOUNT => 15)));
    preds_out := SQLROWCOUNT;

    DELETE FROM TRADES
     WHERE TRADE_ID IN (SELECT 'TRD9' || :code || LPAD(TO_VARCHAR(ROW_NUMBER() OVER (ORDER BY SEQ4())), 2, '0')
                          FROM TABLE(GENERATOR(ROWCOUNT => 15)));
    trades_out := SQLROWCOUNT;

    RETURN 'OK run=' || code
        || ' trades_deleted=' || trades_out
        || ' predictions_deleted=' || preds_out;
END;
$$;


/* =====================================================================
   GRANTS — NONE REQUIRED.  Written from probe P9's privilege rows
   (2026-09-10), not from expectation:
     SCHEMA   TRADE_SETTLEMENT    OWNERSHIP         FINSERVADMIN
                                  CREATE PROCEDURE  FINSERVADMIN
     TABLE    TRADES              OWNERSHIP         FINSERVADMIN
     TABLE    TRADE_PREDICTIONS   OWNERSHIP         FINSERVADMIN
     DATABASE FINSERV             USAGE             FINSERVADMIN
                                  (the database itself is owned by ACCOUNTADMIN)
   FINSERVADMIN creates both procedures, so it owns them and may call
   them; EXECUTE AS OWNER runs their DML under its table ownership; the
   Appian PAT authenticates as FINSERVADMIN.  COUNTERPARTIES, which the
   factor join reads, is outside P9's scope — FINSERVADMIN's read of it is
   proven by hero-trade-insert.sql's V1 join, which ran clean.
   ===================================================================== */


/* =====================================================================
   VERIFICATION — NOT IN THIS FILE (ruled 2026-09-11).
   This is a setup script.  Its evidence is snowflake/verification-summary.sql:
   ONE statement that pre-cleans, loads, reloads, tries bad run names, proves
   prefix safety, resets, and returns ONE grid of check_name | result | detail
   rows.  The V0-V10 block that lived here produced eleven separate grids and
   could not be read as evidence in Snowsight, which shows one grid at a
   time, so it is retired.
   ===================================================================== */
