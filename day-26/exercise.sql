-- Day 26: Functions and Stored Procedures - Exercise Script
-- 30 Day SQL Challenge | Stephen | Data
--
-- This is the take-home exercise from the end of the video. It covers the
-- parts of functions we did not use on camera:
--   Beginner     - deleting a function you no longer need (DROP FUNCTION)
--   Intermediate - two functions with the same name but different inputs
--   Advanced     - a pension function, and a take-home pay function that
--                  calls your calculate_income_tax function
--
-- Run this file first. It builds the three functions from the video (so the
-- exercise works even if you skipped the lesson) and one small table,
-- employees. Re-running it is safe: it drops everything it creates first.
--
-- WARNING: this script DROPs and rebuilds employees and the Day 26 functions
-- in the PUBLIC schema. Do not run it against a live database.

DROP FUNCTION IF EXISTS take_home_pay(NUMERIC, NUMERIC);
DROP FUNCTION IF EXISTS calculate_pension(NUMERIC, NUMERIC);
DROP FUNCTION IF EXISTS convert_miles_to_km(NUMERIC, INTEGER);
DROP FUNCTION IF EXISTS convert_miles_to_km(NUMERIC);
DROP FUNCTION IF EXISTS convert_km_to_miles(NUMERIC, INTEGER);
DROP FUNCTION IF EXISTS calculate_income_tax(NUMERIC);
DROP TABLE IF EXISTS employees;

-- ============================================
-- THE FUNCTIONS FROM THE VIDEO
-- ============================================

-- Miles to kilometres (one input)
CREATE FUNCTION convert_miles_to_km(miles NUMERIC)
RETURNS NUMERIC
LANGUAGE sql
AS $$
    SELECT miles * 1.609
$$;

-- Kilometres to miles (a second input with a default)
CREATE FUNCTION convert_km_to_miles(km NUMERIC, decimals INTEGER DEFAULT 2)
RETURNS NUMERIC
LANGUAGE sql
AS $$
    SELECT ROUND(km / 1.609, decimals)
$$;

-- The FIXED tax function from the end of the tax demo:
-- the first 10,000 is tax-free, 20% up to 50,000, 40% above that
CREATE FUNCTION calculate_income_tax(annual_salary NUMERIC)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
    tax NUMERIC;
BEGIN
    IF annual_salary <= 10000 THEN
        tax := 0;
    ELSIF annual_salary <= 50000 THEN
        tax := (annual_salary - 10000) * 0.20;
    ELSE
        tax := 40000 * 0.20 + (annual_salary - 50000) * 0.40;
    END IF;

    RETURN ROUND(tax, 2);
END;
$$;

-- ============================================
-- TABLE: employees
-- ============================================
-- employees: four staff on the payroll, with the share of their salary
-- they pay into their pension
CREATE TABLE employees (
    employee_id      INTEGER      PRIMARY KEY,
    employee_name    VARCHAR(50)  NOT NULL,
    annual_salary    NUMERIC(10,2) NOT NULL CHECK (annual_salary >= 0),
    pension_percent  NUMERIC(4,1) NOT NULL DEFAULT 5
);

INSERT INTO employees (employee_id, employee_name, annual_salary, pension_percent) VALUES
    (1, 'Ama',    24000, 5),
    (2, 'Ben',    48000, 5),
    (3, 'Chidi',  65000, 8),
    (4, 'Dana',    9000, 5);

SELECT 'employees' AS table_name, COUNT(*) AS row_count FROM employees;

-- =====================================================================
-- YOUR TURN
-- =====================================================================
-- You look after the payroll reports at a small company. Rosa, who runs
-- payroll, says:
--
--   "Every month someone works out take-home pay by hand in a spreadsheet,
--    and every month the numbers are slightly different. I want one function
--    that gives the answer, so the sum is written down once."
--
-- Try each level yourself before you open solutions.sql.

-- ---------------------------------------------------------------------
-- BEGINNER: delete a function you no longer need
-- ---------------------------------------------------------------------
-- The team has stopped using convert_km_to_miles.
--   1. Delete it with DROP FUNCTION.
--   2. Try to call it, convert_km_to_miles(5), and read the error.
--   3. Run the DROP again, but write it so it does NOT error when the
--      function is already gone.

-- Your answer:


-- ---------------------------------------------------------------------
-- INTERMEDIATE: two functions with the same name, different inputs
-- ---------------------------------------------------------------------
-- convert_miles_to_km(miles) gives answers like 42.1558. The app team wants
-- to ask for a number of decimal places too, without breaking the old one.
--   1. Create a SECOND function called convert_miles_to_km that takes
--      miles NUMERIC and decimals INTEGER, and rounds the answer.
--   2. Call both: convert_miles_to_km(26.2) and convert_miles_to_km(26.2, 1).
--      Expected: 42.1558 and 42.2.
--   3. Now try DROP FUNCTION convert_miles_to_km; with no inputs listed.
--      Read the error. How do you tell PostgreSQL which one to delete?
--      Delete only the two-input version.

-- Your answer:


-- ---------------------------------------------------------------------
-- ADVANCED: a pension function, and a take-home pay function
-- ---------------------------------------------------------------------
--   1. Create calculate_pension(annual_salary NUMERIC, pension_percent NUMERIC
--      DEFAULT 5) that returns the yearly pension payment, rounded to 2
--      decimal places. calculate_pension(24000) should be 1200.00.
--   2. Create take_home_pay(annual_salary NUMERIC, pension_percent NUMERIC
--      DEFAULT 5) that returns salary minus income tax minus pension.
--      It must CALL calculate_income_tax and calculate_pension, not repeat
--      their sums. (Keep it simple: tax is worked out on the full salary.)
--   3. Run it for every row in employees, next to the tax and the pension.
--      Expected take-home pay: Ama 20000.00, Ben 38000.00, Chidi 45800.00,
--      Dana 8550.00.
--   4. Should take_home_pay be IMMUTABLE, STABLE or VOLATILE? Why?

-- Your answer:

