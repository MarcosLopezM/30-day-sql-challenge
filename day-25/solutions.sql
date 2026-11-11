-- Day 25: Views and Materialised Views - Exercise Solutions
-- 30 Day SQL Challenge | Stephen | Data
--
-- Scenario: the Quarterly Trade Report. Odette, head of Regulatory Reporting,
-- must send the regulator only REAL trades (no cancelled trades, no test
-- trades) and wants that rule written down once, in one place.
--
-- Run setup.sql (or exercise.sql) first. Every query below reads trade_data.
-- Try each task yourself before you read the answer.
-- Run this file top to bottom: Task 3 changes the data on purpose.

-- =====================================================================
-- EXPLORE THE DATA
-- =====================================================================

-- Preview the table: expect 17 trades from April to September 2026
SELECT *
FROM trade_data
ORDER BY trade_date;

-- Count by status and test flag. 3 cancelled, 2 settled test trades,
-- which leaves 12 real trades.
SELECT
    status,
    is_test,
    COUNT(*) AS trades
FROM trade_data
GROUP BY
    status,
    is_test
ORDER BY
    status,
    is_test;

-- =====================================================================
-- TASK 1: Save the regulator's rule as a view
-- =====================================================================

-- The WHERE clause is the regulator's rule, written once.
-- status and is_test are left out of the SELECT list: every row is already clean.
CREATE VIEW vw_reportable_trades AS
SELECT
    trade_id,
    trade_date,
    desk,
    instrument,
    side,
    notional_gbp
FROM trade_data
WHERE status <> 'cancelled'
  AND is_test = FALSE;

-- Expect 12, the same as the real trades we counted above
SELECT COUNT(*) AS reportable_trades
FROM vw_reportable_trades;

-- =====================================================================
-- TASK 2: Build the quarterly summary
-- =====================================================================

-- Built on top of the view, so the rule still lives in one place only.
-- DATE_TRUNC('quarter', ...) rounds every date down to the first day of its quarter.
-- Expect 6 rows: 2 quarters x 3 desks.
CREATE MATERIALIZED VIEW mv_quarterly_desk_summary AS
SELECT
    DATE_TRUNC('quarter', trade_date)::DATE AS quarter_start,
    desk,
    COUNT(*)                                AS trades,
    SUM(notional_gbp)                       AS total_notional_gbp
FROM vw_reportable_trades
GROUP BY
    DATE_TRUNC('quarter', trade_date),
    desk;

-- REFRESH ... CONCURRENTLY needs a unique index. No single column is unique,
-- but the pair (quarter_start, desk) points to exactly one row.
CREATE UNIQUE INDEX idx_mv_quarterly_desk
ON mv_quarterly_desk_summary (quarter_start, desk);

-- Read the report. July quarter: Equities 3 / 800,000, FX 3 / 1,500,000, Rates 3 / 4,750,000
SELECT *
FROM mv_quarterly_desk_summary
ORDER BY
    quarter_start,
    desk;

-- =====================================================================
-- TASK 3: Catch the stale report and refresh it
-- =====================================================================

-- The late changes arrive: a Rates trade booked late, an Equities trade cancelled.
INSERT INTO trade_data
    (trade_id, trade_date, desk, instrument, side, notional_gbp, status, is_test)
VALUES
    ('T-1018', '2026-09-30', 'Rates', 'Gilt 2035', 'BUY', 500000, 'settled', FALSE);

UPDATE trade_data
SET status = 'cancelled'
WHERE trade_id = 'T-1015';

-- (a) The stale check: recalculate live from the view, compare with the saved report.
-- Expect 2 rows: Equities 800,000 vs 520,000 and Rates 4,750,000 vs 5,250,000.
SELECT
    s.desk,
    s.total_notional_gbp AS in_report,
    l.total_notional_gbp AS live_total
FROM mv_quarterly_desk_summary s
JOIN (
    SELECT
        DATE_TRUNC('quarter', trade_date)::DATE AS quarter_start,
        desk,
        SUM(notional_gbp) AS total_notional_gbp
    FROM vw_reportable_trades
    GROUP BY
        DATE_TRUNC('quarter', trade_date),
        desk
) l
  ON l.quarter_start = s.quarter_start
 AND l.desk = s.desk
WHERE s.total_notional_gbp <> l.total_notional_gbp;

-- (b) Refresh without blocking readers (works because of the unique index)
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_quarterly_desk_summary;

-- (c) Run the check again: expect no rows
SELECT
    s.desk,
    s.total_notional_gbp AS in_report,
    l.total_notional_gbp AS live_total
FROM mv_quarterly_desk_summary s
JOIN (
    SELECT
        DATE_TRUNC('quarter', trade_date)::DATE AS quarter_start,
        desk,
        SUM(notional_gbp) AS total_notional_gbp
    FROM vw_reportable_trades
    GROUP BY
        DATE_TRUNC('quarter', trade_date),
        desk
) l
  ON l.quarter_start = s.quarter_start
 AND l.desk = s.desk
WHERE s.total_notional_gbp <> l.total_notional_gbp;

-- (d) The final July quarter report: Equities 2 / 520,000, FX 3 / 1,500,000, Rates 4 / 5,250,000
SELECT
    desk,
    trades,
    total_notional_gbp
FROM mv_quarterly_desk_summary
WHERE quarter_start = '2026-07-01'
ORDER BY desk;

-- =====================================================================
-- TAKE IT FURTHER (optional homework from the video)
-- =====================================================================

-- Beginner: a simple one-table view can be updated THROUGH the view.
CREATE VIEW vw_equities_trades AS
SELECT
    trade_id,
    trade_date,
    instrument,
    side,
    notional_gbp,
    status
FROM trade_data
WHERE desk = 'Equities';

UPDATE vw_equities_trades
SET status = 'cancelled'
WHERE trade_id = 'T-1005';

-- The change reached the real table: expect 'cancelled'
SELECT
    trade_id,
    status
FROM trade_data
WHERE trade_id = 'T-1005';

-- Intermediate: a view that joins two tables, so nobody writes the join again.
DROP TABLE IF EXISTS desks CASCADE;

CREATE TABLE desks (
    desk      VARCHAR(20) PRIMARY KEY,
    desk_head VARCHAR(30) NOT NULL
);

INSERT INTO desks (desk, desk_head) VALUES
    ('Equities', 'Amara'),
    ('Rates',    'Tom'),
    ('FX',       'Priya');

CREATE VIEW vw_trades_with_desk_head AS
SELECT
    t.trade_id,
    t.trade_date,
    t.desk,
    d.desk_head,
    t.notional_gbp
FROM vw_reportable_trades t
JOIN desks d
  ON d.desk = t.desk;

SELECT *
FROM vw_trades_with_desk_head
ORDER BY trade_date;

-- Advanced: a materialised view never refreshes itself. Schedule the refresh.
-- With the pg_cron extension (needs it installed and enabled), nightly at 02:00:
--
--   SELECT cron.schedule(
--       'refresh-quarterly-summary',
--       '0 2 * * *',
--       'REFRESH MATERIALIZED VIEW CONCURRENTLY mv_quarterly_desk_summary'
--   );
--
-- Without pg_cron, have the operating system's scheduler (cron on Linux/Mac,
-- Task Scheduler on Windows) run:
--   psql -d your_database -c "REFRESH MATERIALIZED VIEW CONCURRENTLY mv_quarterly_desk_summary;"
