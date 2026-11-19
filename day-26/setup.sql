-- Day 26: Functions and Stored Procedures - Setup Script
-- 30 Day SQL Challenge | Stephen | Data

-- Day 26 - Functions & Stored Procedures
-- A running app's activity log: three runners, two weeks of runs, and an empty
-- weekly_totals table that the save_weekly_totals procedure fills on camera.
-- The functions and procedure you build in the lesson are dropped first, so
-- every CREATE in the lesson works on a re-run. Safe to re-run.

DROP PROCEDURE IF EXISTS save_weekly_totals(DATE);
DROP FUNCTION IF EXISTS convert_miles_to_km(NUMERIC);
DROP FUNCTION IF EXISTS convert_km_to_miles(NUMERIC, INTEGER);
DROP FUNCTION IF EXISTS calculate_income_tax(NUMERIC);
DROP FUNCTION IF EXISTS income_tax(NUMERIC);   -- the pre-29 Oct name, in case it was left behind

DROP TABLE IF EXISTS weekly_totals;
DROP TABLE IF EXISTS runs;
DROP TABLE IF EXISTS runners;

-- runners: the people using the app
CREATE TABLE runners (
    runner_id    INTEGER     PRIMARY KEY,
    runner_name  VARCHAR(50) NOT NULL
);

INSERT INTO runners (runner_id, runner_name) VALUES
    (1, 'Otis'),
    (2, 'Lena'),
    (3, 'Tunde');

-- runs: one row per run, distance in kilometres
CREATE TABLE runs (
    run_id     INTEGER      PRIMARY KEY,
    runner_id  INTEGER      NOT NULL REFERENCES runners (runner_id),
    run_date   DATE         NOT NULL,
    km         NUMERIC(5,1) NOT NULL CHECK (km > 0)
);

INSERT INTO runs (run_id, runner_id, run_date, km) VALUES
    -- week of Monday 2 March 2026
    ( 1, 1, '2026-03-02',  5.0),
    ( 2, 1, '2026-03-04',  8.0),
    ( 3, 1, '2026-03-07', 21.1),
    ( 4, 2, '2026-03-03',  6.5),
    ( 5, 2, '2026-03-05',  6.5),
    ( 6, 2, '2026-03-06',  5.0),
    ( 7, 2, '2026-03-08', 15.0),
    ( 8, 3, '2026-03-02',  3.0),
    ( 9, 3, '2026-03-06',  4.0),
    -- week of Monday 9 March 2026
    (10, 1, '2026-03-09',  5.0),
    (11, 1, '2026-03-11', 10.0),
    (12, 1, '2026-03-14', 12.0),
    (13, 2, '2026-03-10',  7.0),
    (14, 2, '2026-03-15', 18.0),
    (15, 3, '2026-03-12',  5.0);

-- weekly_totals: starts EMPTY - the save_weekly_totals procedure fills it
CREATE TABLE weekly_totals (
    week_start   DATE         NOT NULL,
    runner_name  VARCHAR(50)  NOT NULL,
    total_km     NUMERIC(6,1) NOT NULL,
    PRIMARY KEY (week_start, runner_name)
);

SELECT 'runners' AS table_name, COUNT(*) AS row_count FROM runners
UNION ALL SELECT 'runs',          COUNT(*) FROM runs
UNION ALL SELECT 'weekly_totals', COUNT(*) FROM weekly_totals;