-- Day 25: Views and Materialised Views - Exercise Script
-- 30 Day SQL Challenge | Stephen | Data
--
-- Creates ONLY the exercise table. If you have already run setup.sql you do
-- not need the CREATE/INSERT part - setup.sql builds the teaching AND the
-- exercise tables. (Re-running this is safe: it drops and rebuilds trade_data
-- and any objects you built on top of it.)
--
-- The exercise (the Quarterly Trade Report) uses trade_data: 17 trades booked
-- by three desks (Equities, Rates, FX) between April and September 2026.
--
-- WARNING: this script DROPs and rebuilds trade_data in the PUBLIC schema.
-- Do not run against a live database without first confirming that is intended.

DROP MATERIALIZED VIEW IF EXISTS mv_quarterly_desk_summary;
DROP VIEW IF EXISTS vw_reportable_trades CASCADE;
DROP TABLE IF EXISTS trade_data;

-- ============================================
-- TABLE: trade_data
-- ============================================
-- trade_data: one row per trade booked by the firm's three trading desks
-- status 'cancelled' and is_test = TRUE trades must NEVER reach the regulator
CREATE TABLE trade_data (
    trade_id      VARCHAR(10) PRIMARY KEY,
    trade_date    DATE        NOT NULL,
    desk          VARCHAR(20) NOT NULL,
    instrument    VARCHAR(30) NOT NULL,
    side          VARCHAR(4)  NOT NULL,
    notional_gbp  BIGINT      NOT NULL,
    status        VARCHAR(10) NOT NULL,
    is_test       BOOLEAN     NOT NULL DEFAULT FALSE
);

INSERT INTO trade_data
    (trade_id, trade_date, desk, instrument, side, notional_gbp, status, is_test) VALUES
    ('T-1001', '2026-04-14', 'Equities', 'UK equity basket', 'BUY',   250000, 'settled',   FALSE),
    ('T-1002', '2026-05-20', 'Rates',    'Gilt 2030',        'SELL', 1000000, 'settled',   FALSE),
    ('T-1003', '2026-06-11', 'FX',       'GBP/USD',          'BUY',   500000, 'settled',   FALSE),
    ('T-1004', '2026-06-25', 'Equities', 'UK equity basket', 'SELL',  150000, 'cancelled', FALSE),
    ('T-1005', '2026-07-02', 'Equities', 'UK equity basket', 'BUY',   300000, 'settled',   FALSE),
    ('T-1006', '2026-07-09', 'FX',       'GBP/EUR',          'SELL',  750000, 'settled',   FALSE),
    ('T-1007', '2026-07-15', 'Rates',    'Gilt 2035',        'BUY',  2000000, 'settled',   FALSE),
    ('T-1008', '2026-07-22', 'Equities', 'UK equity basket', 'SELL',  120000, 'cancelled', FALSE),
    ('T-1009', '2026-08-03', 'FX',       'GBP/USD',          'BUY',   400000, 'settled',   FALSE),
    ('T-1010', '2026-08-12', 'Equities', 'UK equity basket', 'BUY',   180000, 'settled',   TRUE),
    ('T-1011', '2026-08-19', 'Rates',    'Gilt 2030',        'SELL', 1500000, 'settled',   FALSE),
    ('T-1012', '2026-08-27', 'Equities', 'US equity basket', 'BUY',   220000, 'settled',   FALSE),
    ('T-1013', '2026-09-04', 'FX',       'GBP/EUR',          'SELL',  600000, 'cancelled', FALSE),
    ('T-1014', '2026-09-10', 'Rates',    'Gilt 2035',        'BUY',  1250000, 'settled',   FALSE),
    ('T-1015', '2026-09-17', 'Equities', 'US equity basket', 'SELL',  280000, 'settled',   FALSE),
    ('T-1016', '2026-09-24', 'FX',       'GBP/USD',          'BUY',   350000, 'settled',   FALSE),
    ('T-1017', '2026-09-29', 'Rates',    'Gilt 2030',        'SELL',  900000, 'settled',   TRUE);

SELECT 'trade_data' AS table_name, COUNT(*) AS row_count FROM trade_data;

-- =====================================================================
-- YOUR TURN: THE QUARTERLY TRADE REPORT
-- =====================================================================
-- You work in the data team at an investment firm with three trading desks:
-- Equities (shares), Rates (government bonds) and FX (currencies).
--
-- Odette runs Regulatory Reporting. Every quarter she sends the regulator a
-- report of the firm's trades. The regulator has one strict rule: only REAL
-- trades. No cancelled trades and no test trades. Last quarter someone
-- forgot the test-trade filter and the whole report had to be resubmitted,
-- so Odette wants the rule written down once, in one place.
--
-- Write your answers in the gaps below, then compare with solutions.sql.

-- ---------------------------------------------------------------------
-- EXPLORE THE DATA
-- ---------------------------------------------------------------------
-- a) Preview trade_data, oldest trade first. You should see 17 rows.
-- b) Count the trades for each status and is_test combination.
--    How many trades are real (not cancelled and not a test)? Expect 12.


-- ---------------------------------------------------------------------
-- TASK 1: Save the regulator's rule as a view
-- ---------------------------------------------------------------------
-- Create a view called vw_reportable_trades that keeps only the real
-- trades. Select trade_id, trade_date, desk, instrument, side and
-- notional_gbp (leave out status and is_test - every row is already clean).
-- Then count the rows in your view. It should match your answer above (12).


-- ---------------------------------------------------------------------
-- TASK 2: Build the quarterly summary
-- ---------------------------------------------------------------------
-- Create a MATERIALIZED view called mv_quarterly_desk_summary, built on top
-- of vw_reportable_trades (so the rule still lives in one place only).
-- For each quarter and each desk it should show:
--   quarter_start       (use DATE_TRUNC('quarter', trade_date), cast to DATE)
--   desk
--   trades              (how many)
--   total_notional_gbp  (sum of notional_gbp)
-- It should have 6 rows (2 quarters x 3 desks).
-- Then add a UNIQUE index called idx_mv_quarterly_desk on the pair
-- (quarter_start, desk). Neither column is unique alone, but the pair is.
-- Finally, read the summary ordered by quarter_start, desk.


-- ---------------------------------------------------------------------
-- TASK 3: Catch the stale report and refresh it
-- ---------------------------------------------------------------------
-- It is 2 October 2026 and Odette sends the report tomorrow morning.
-- Two things just happened on the trading floor. Once Tasks 1 and 2 are
-- done, run this to apply them (it is commented out so loading this file
-- does not change your data early):
--
-- INSERT INTO trade_data
--     (trade_id, trade_date, desk, instrument, side, notional_gbp, status, is_test)
-- VALUES
--     ('T-1018', '2026-09-30', 'Rates', 'Gilt 2035', 'BUY', 500000, 'settled', FALSE);
--
-- UPDATE trade_data
-- SET status = 'cancelled'
-- WHERE trade_id = 'T-1015';

-- a) Write a check that shows every desk-and-quarter where the saved
--    materialised view disagrees with the live data. Recalculate the totals
--    live from vw_reportable_trades, JOIN them to mv_quarterly_desk_summary
--    on quarter_start AND desk, and keep only rows where the totals differ.
--    Show desk, in_report and live_total. You should get 2 rows
--    (Equities and Rates).
-- b) Refresh the materialised view WITHOUT blocking anyone who is reading it.
-- c) Run your check again. It should return no rows.
-- d) Show the final July quarter report (quarter_start = '2026-07-01'):
--    desk, trades, total_notional_gbp, ordered by desk.


-- ---------------------------------------------------------------------
-- TAKE IT FURTHER (optional homework from the video)
-- ---------------------------------------------------------------------
-- Beginner: create a simple view called vw_equities_trades that shows
--   trade_id, trade_date, instrument, side, notional_gbp and status for the
--   Equities desk only (from trade_data). Then UPDATE a trade THROUGH the
--   view (for example, set T-1005 to status 'cancelled' - add status to the
--   view if you left it out) and check the change reached trade_data.
--   A simple one-table view lets you do this.
--
-- Intermediate: create a small desks table (desk, desk_head) and a view
--   called vw_trades_with_desk_head that joins it to vw_reportable_trades,
--   so nobody has to write that join again. Make up three desk heads.
--
-- Advanced: a materialised view never refreshes itself. Write down (as a
--   comment or in a file) how you would schedule a nightly
--   REFRESH MATERIALIZED VIEW CONCURRENTLY mv_quarterly_desk_summary;
--   Hint: the pg_cron extension, or the operating system's scheduler
--   running psql.

