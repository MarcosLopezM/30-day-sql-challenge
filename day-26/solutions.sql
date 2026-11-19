-- Day 26: Functions and Stored Procedures - Exercise Solutions
-- 30 Day SQL Challenge | Stephen | Data
--
-- Run exercise.sql first: it builds the functions from the video and the
-- employees table. Try each level yourself before you read the answer.
-- Run this file top to bottom: each level changes which functions exist.
--
-- Two lines below are MEANT to fail, so you can read the error. In pgAdmin,
-- run them one at a time (highlight the line and press F5). They are marked
-- "EXPECTED ERROR".

-- =====================================================================
-- BEGINNER: delete a function you no longer need
-- =====================================================================

-- 1. Only one function has this name, so the name alone is enough
DROP FUNCTION convert_km_to_miles;

-- 2. EXPECTED ERROR: function convert_km_to_miles(integer) does not exist
-- SELECT convert_km_to_miles(5);

-- 3. IF EXISTS turns the error into a notice, so a script can be re-run
DROP FUNCTION IF EXISTS convert_km_to_miles;

-- =====================================================================
-- INTERMEDIATE: two functions with the same name, different inputs
-- =====================================================================

-- 1. Same name, different inputs. PostgreSQL keeps both, and picks one by
--    the number and type of inputs you pass ("overloading").
CREATE FUNCTION convert_miles_to_km(miles NUMERIC, decimals INTEGER)
RETURNS NUMERIC
LANGUAGE sql
AS $$
    SELECT ROUND(miles * 1.609, decimals)
$$;

-- 2. One input runs the old function, two inputs run the new one
SELECT
    convert_miles_to_km(26.2)    AS one_input,    -- 42.1558
    convert_miles_to_km(26.2, 1) AS two_inputs;   -- 42.2

-- 3. EXPECTED ERROR: function name "convert_miles_to_km" is not unique
-- DROP FUNCTION convert_miles_to_km;

-- List the input types to say which one you mean
DROP FUNCTION convert_miles_to_km(NUMERIC, INTEGER);

-- The one-input version is still there
SELECT convert_miles_to_km(26.2) AS still_here;   -- 42.1558

-- Watch out: if you had given the new version DEFAULT 2 for decimals,
-- convert_miles_to_km(26.2) would match BOTH functions and PostgreSQL would
-- refuse to choose ("function ... is not unique"). Overload OR use a default,
-- not both on the same inputs.

-- =====================================================================
-- ADVANCED: a pension function, and a take-home pay function
-- =====================================================================

-- 1. Pension: a percentage of salary, 5% unless you say otherwise
CREATE FUNCTION calculate_pension(annual_salary NUMERIC,
                                  pension_percent NUMERIC DEFAULT 5)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT ROUND(annual_salary * pension_percent / 100, 2)
$$;

SELECT
    calculate_pension(24000)    AS default_five_percent,   -- 1200.00
    calculate_pension(65000, 8) AS eight_percent;          -- 5200.00

-- 2. Take-home pay CALLS the other two functions. The tax rule and the
--    pension rule each live in one place only.
CREATE FUNCTION take_home_pay(annual_salary NUMERIC,
                              pension_percent NUMERIC DEFAULT 5)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT annual_salary
         - calculate_income_tax(annual_salary)
         - calculate_pension(annual_salary, pension_percent)
$$;

-- 3. Every employee, with the working shown
SELECT
    employee_name,
    annual_salary,
    calculate_income_tax(annual_salary)                AS income_tax,
    calculate_pension(annual_salary, pension_percent)  AS pension,
    take_home_pay(annual_salary, pension_percent)      AS take_home
FROM employees
ORDER BY employee_id;
-- Expected:
--   Ama    24000.00   2800.00   1200.00   20000.00
--   Ben    48000.00   7600.00   2400.00   38000.00
--   Chidi  65000.00  14000.00   5200.00   45800.00
--   Dana    9000.00      0.00    450.00    8550.00

-- 4. IMMUTABLE: the same salary and percentage always give the same answer,
--    and it reads no tables. That is also why it can call
--    calculate_income_tax, which is IMMUTABLE too. If it read a tax-rates
--    TABLE instead of having the rates written in, it would be STABLE.

-- =====================================================================
-- TIDY UP (optional)
-- =====================================================================
-- DROP FUNCTION IF EXISTS take_home_pay(NUMERIC, NUMERIC);
-- DROP FUNCTION IF EXISTS calculate_pension(NUMERIC, NUMERIC);
