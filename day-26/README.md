<p align="center">
  <a href="https://youtu.be/Ha7UJrhAPto"><img src="../assets/banners/day-26-functions-procedures.svg" width="800" alt="Day 26 - Functions & Stored Procedures"></a>
</p>

<p align="center">
  <a href="https://youtu.be/Ha7UJrhAPto"><img src="https://img.shields.io/badge/Watch_Lesson-YouTube-red?logo=youtube" alt="Watch on YouTube"></a>
  <img src="https://img.shields.io/badge/Day-26_of_30-blue" alt="Day 26">
  <img src="https://img.shields.io/badge/Week-4-purple" alt="Week 4">
  <img src="https://img.shields.io/badge/Difficulty-Advanced-orange" alt="Advanced">
</p>

# Day 26 - Functions & Stored Procedures

[<< Day 25: Views & Materialised Views](../day-25/) | [Day 27: Triggers >>](../day-27/)

---

### Contents
- [What You'll Learn](#what-youll-learn)
- [Dataset](#dataset)
- [Exercises](#exercises)
- [Key Concepts Covered](#key-concepts-covered)

---

## What You'll Learn

- How to save a calculation you keep retyping as your own function with CREATE FUNCTION, then call it like COUNT or ROUND
- How to give a function more than one input, and a default value for an input you usually leave the same
- How to add decisions with IF / ELSIF / ELSE in a PL/pgSQL function, and fix a bug in it with CREATE OR REPLACE
- What the IMMUTABLE, STABLE and VOLATILE labels mean, and when to use each
- How to write a stored procedure that saves results with one INSERT, and run it with CALL
- The difference between a function and a procedure, and how to tell which one to write

## Prerequisites

> **First time here?** You need PostgreSQL and pgAdmin installed.
> [Watch the setup guide](https://youtu.be/g8GwhsVPaOg) | [Start from Day 1](../day-01/)

- Complete Days 1-25. Today uses INSERT, JOINs and GROUP BY from earlier in the course

## Dataset

Run the SQL in [setup.sql](setup.sql) to create the tables used in the video, or run [exercise.sql](exercise.sql) for just the take-home exercise.

**Teaching dataset (a running app's activity log):**

- **runners**: 3 people using the app (Otis, Lena and Tunde)
- **runs**: 15 runs over two weeks in March 2026, distance in kilometres
- **weekly_totals**: starts empty. The `save_weekly_totals` procedure you build in the video fills it

**Exercise dataset:**

- **employees**: 4 staff on a payroll, each with a salary and the share of it they pay into their pension

### Setup

Run [setup.sql](setup.sql) to create and populate the teaching tables. Re-running it is safe - it drops the functions and procedure you build in the video first, so every CREATE in the lesson works again.

### Verification

After running the setup, verify your tables:

```sql
SELECT COUNT(*) FROM runners; -- expected: 3 rows
SELECT COUNT(*) FROM runs; -- expected: 15 rows
SELECT COUNT(*) FROM weekly_totals; -- expected: 0 rows (the procedure fills it)
```

## Exercises

The video's homework points here. It covers the parts of functions we didn't use on camera. You look after the payroll reports at a small company, and **Rosa**, who runs payroll, says:

> Every month someone works out take-home pay by hand in a spreadsheet, and every month the numbers are slightly different. I want one function that gives the answer, so the sum is written down once.

There are three levels:

- **Beginner - delete a function you no longer need.** Remove `convert_km_to_miles` with DROP FUNCTION, read the error when you call it afterwards, and write the DROP so it doesn't fail when the function is already gone.
- **Intermediate - two functions with the same name.** Add a second `convert_miles_to_km` that also takes a number of decimal places, call both versions, then work out how to delete just one of them.
- **Advanced - pension and take-home pay.** Write `calculate_pension`, then `take_home_pay`, which calls your `calculate_income_tax` and `calculate_pension` functions instead of repeating their sums. Run it for every employee.

### Exercise Setup

Run [exercise.sql](exercise.sql) first. It builds the three functions from the video (so it works even if you skipped the lesson) and the `employees` table. The tasks are written as comments inside it, with the expected answers and space for yours.

### Solutions

Finished? Check your answers: [`solutions.sql`](solutions.sql)

## Key Concepts Covered

- **A function answers a question** - it takes inputs, runs your logic and hands back one answer. If you keep typing the same calculation in query after query, save it as a function so the rule lives in one place
- **Defaults keep calls short** - `decimals INTEGER DEFAULT 2` means you only pass the second input when you want something different
- **CREATE OR REPLACE fixes a function in place** - the name and inputs stay the same, so every query that uses it picks up the fix
- **Label how a function behaves** - IMMUTABLE: same inputs, same answer, reads no tables. STABLE: reads tables but doesn't change them. VOLATILE (the default): may give a different answer each time, or change data
- **A procedure does a job** - it runs steps such as an INSERT, you start it with CALL, and it doesn't hand back an answer. SELECT a procedure, or CALL a function, and PostgreSQL tells you so
- **Same name, different inputs** - PostgreSQL can keep two functions with one name and picks by the inputs you pass. To delete one, list its input types: `DROP FUNCTION convert_miles_to_km(NUMERIC, INTEGER)`

---

<p align="center">
  <a href="https://www.youtube.com/@sdw-online?sub_confirmation=1"><img src="../assets/banners/support-creator.svg" width="800" alt="Subscribe on YouTube"></a>
</p>

## Where To Next?

<p align="center">
  <img src="../assets/banners/day-26-where-next.svg" width="900" alt="Where To Next?">
</p>

---

<p align="center">
  <a href="../day-25/">&#9664; Day 25: Views & Materialised Views</a> &nbsp;&nbsp;|&nbsp;&nbsp; <a href="../day-27/">Day 27: Triggers &#9654;</a>
</p>

---

<!-- CLIFFHANGER -->
<p align="center"><sub><b>UP NEXT</b></sub></p>
<p align="center"><a href="../README.md#curriculum"><b>Day 27 coming soon &raquo;</b></a></p>
<p align="center"><b>Day 27 &nbsp;&middot;&nbsp; Triggers</b></p>
<p align="center"><i>The code that runs when nobody asked it to. Handle with care.</i></p>
<!-- /CLIFFHANGER -->
