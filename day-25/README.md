<p align="center">
  <a href="https://youtu.be/GiEAKsojFX0"><img src="../assets/banners/day-25-views.svg" width="800" alt="Day 25 - Views & Materialised Views"></a>
</p>

<p align="center">
  <a href="https://youtu.be/GiEAKsojFX0"><img src="https://img.shields.io/badge/Watch_Lesson-YouTube-red?logo=youtube" alt="Watch on YouTube"></a>
  <img src="https://img.shields.io/badge/Day-25_of_30-blue" alt="Day 25">
  <img src="https://img.shields.io/badge/Week-4-purple" alt="Week 4">
  <img src="https://img.shields.io/badge/Difficulty-Advanced-orange" alt="Advanced">
</p>

# Day 25 - Views & Materialised Views

[<< Day 24: SCD Types & MERGE](../day-24/) | [Day 26: Functions & Stored Procedures >>](../day-26/)

---

### Contents
- [What You'll Learn](#what-youll-learn)
- [Dataset](#dataset)
- [Exercises](#exercises)
- [Key Concepts Covered](#key-concepts-covered)

---

## What You'll Learn

- How to save queries permanently as views so your entire team can reuse them without writing JOINs
- The difference between regular views (always fresh) and materialised views (pre-computed, instant reads)
- How to refresh materialised views - including CONCURRENTLY to avoid blocking readers
- When to use CTEs, views, materialised views, and tables
- How to catch a stale materialised view by comparing it with the live data

## Prerequisites

> **First time here?** You need PostgreSQL and pgAdmin installed.
> [Watch the setup guide](https://youtu.be/g8GwhsVPaOg) | [Start from Day 1](../day-01/)

- Complete Days 1-24. Today builds on JOINs, GROUP BY and CTEs from earlier in the course

## Dataset

Run the SQL in [setup.sql](setup.sql) to create everything, or run [exercise.sql](exercise.sql) for just the exercise table.

**Teaching dataset:**

- **property_listings**: 12 rentals across Leeds, Bristol and Glasgow, 9 of them still available. Used in the video to build a view and a materialised view

**Exercise dataset:**

- **trade_data**: 17 trades booked by three trading desks (Equities, Rates, FX) between April and September 2026. 3 are cancelled and 2 are test trades, so only 12 are real

### Setup

Run [setup.sql](setup.sql) to create and populate both tables. Re-running it is safe - it drops and rebuilds them, and the views built on top.

### Verification

After running the setup, verify your tables:

```sql
SELECT COUNT(*) FROM property_listings; -- expected: 12 rows
SELECT COUNT(*) FROM trade_data; -- expected: 17 rows
```

## Exercises

The video's homework points here. You work in the data team at an investment firm. **Odette** runs Regulatory Reporting and sends the financial regulator a report of the firm's trades every quarter:

> The regulator has one strict rule: only real trades. No cancelled trades and no test trades. Last quarter someone forgot the test-trade filter by hand and we had to resubmit the whole report. I want the rule written down once, in one place, so nobody can forget it again.

Everything lives in one table, `trade_data`. Here is what you need to work out:

- **Explore the data.** Preview the table, count the trades by status and test flag, and confirm that 12 trades are real.
- **Task 1 - Save the regulator's rule as a view.** Create `vw_reportable_trades`, which keeps only the real trades, and check that it has 12 rows.
- **Task 2 - Build the quarterly summary.** Create a materialised view `mv_quarterly_desk_summary` on top of your view, with the number of trades and total notional for each quarter and desk (6 rows). Add a unique index on the quarter and desk pair.
- **Task 3 - Catch the stale report and refresh it.** A late Rates trade arrives and an Equities trade is cancelled. Write a check that compares the saved report with the live data (two desks should disagree), refresh the report without blocking readers, and run the check again (no rows).

### Exercise Setup

Run [exercise.sql](exercise.sql) to create just the exercise table. The tasks are written as comments inside it, with space for your answers.

### Take it further

The video sets a take-home with three levels. Beginner: update a trade through a simple one-table view. Intermediate: save a join between your reportable trades and a small desks table as a view. Advanced: work out how you would schedule a nightly `REFRESH MATERIALIZED VIEW CONCURRENTLY`. The tasks are at the bottom of [exercise.sql](exercise.sql).

### Solutions

Finished? Check your answers: [`solutions.sql`](solutions.sql)

## Key Concepts Covered

- **A view saves the query, not the results** - every time you read it, the query runs on the spot, so the data is always fresh. Put a rule like "no cancelled or test trades" in a view and nobody can forget it
- **A materialised view saves the results** - the rows are stored, so reads are instant, but it never updates itself. It goes stale until you refresh it
- **A view can sit on top of a view** - the quarterly summary reads from `vw_reportable_trades`, so the regulator's rule still lives in one place only
- **Catch staleness with a check** - recalculate the totals live, join them to the saved report and keep only the rows that disagree
- **REFRESH ... CONCURRENTLY needs a unique index** - when no single column is unique, index the pair (quarter and desk) together. Readers are never locked out while it refreshes
- **Pick the right tool** - a CTE for one query, a view when others need the logic and it is fast enough, a materialised view when it is too slow and slightly old data is fine

---

<p align="center">
  <a href="https://www.youtube.com/@sdw-online?sub_confirmation=1"><img src="../assets/banners/support-creator.svg" width="800" alt="Subscribe on YouTube"></a>
</p>

## Where To Next?

<p align="center">
  <img src="../assets/banners/day-25-where-next.svg" width="900" alt="Where To Next?">
</p>

---

<p align="center">
  <a href="../day-24/">&#9664; Day 24: SCD Types & MERGE</a> &nbsp;&nbsp;|&nbsp;&nbsp; <a href="../day-26/">Day 26: Functions & Stored Procedures &#9654;</a>
</p>

---

<!-- CLIFFHANGER -->
<p align="center"><sub><b>UP NEXT</b></sub></p>
<p align="center"><a href="../README.md#curriculum"><b>Day 26 coming soon &raquo;</b></a></p>
<p align="center"><b>Day 26 &nbsp;&middot;&nbsp; Functions & Stored Procedures</b></p>
<p align="center"><i>Functions answer questions. Procedures do the work. Interviewers ask which is which.</i></p>
<!-- /CLIFFHANGER -->
