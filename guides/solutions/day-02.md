# Solutions

You're a data analyst at ClearPath Finance - a fintech startup that provides personal loans across the UK. The head of risk, Nia, sends you a message on Thursday morning. She's got a board meeting at 2pm and she needs answers fast. ClearPath is regulated by the Financial Conduct Authority, so if the risk team can't demonstrate proper oversight of high-risk applications, it affects the company's lending licence.

Using the `loan_applications` table, answer the questions below.

## Exercises

### 🟢 Warm-Up

**Q1:** Select just the `applicant_name`, `credit_score`, and `requested_amount` columns for all applications. Don't use `SELECT *` - pick only the three columns Nia needs.

```sql
SELECT
 applicant_name,
 credit_score,
 requested_amount
FROM loan_applications;
```

**Q2:** Find all applications from London. How many are there?

```sql
SELECT
 COUNT(*) AS total_london_applications
FROM loan_applications
WHERE region = 'London';
```

### 🟡 Practice

**Q3:** Which applications have a credit score below 650 AND are requesting more than $50,000? These are the highest-risk candidates.

```sql
SELECT
 applicant_name,
 credit_score,
 requested_amount
FROM loan_applications
WHERE
 credit_score < 650
 AND requested_amount > 50_000;
```

**Q4:** Which applications from London or Edinburgh were for Home Improvement and got approved? The board wants data to support expanding in those cities.

```sql
SELECT *
FROM loan_applications
WHERE
 region IN ('London', 'Edinburgh')
 AND is_approved
 AND loan_purpose = 'Home Improvement';
```

**Q5:** How many self-employed applicants are still pending review (i.e. have no decision yet)? Applications sitting without a decision is a compliance risk.

```sql
SELECT COUNT(*) pending_self_employed
FROM loan_applications
WHERE employment_status = 'Self-employed';
```

### 🔴 Challenge

**Q6:** Find all applications where the requested amount is more than double the applicant's annual income. These represent cases where the borrower is asking for significantly more than they earn in a year - a key risk indicator that Nia would want flagged separately.

```sql
SELECT *
FROM loan_applications
WHERE 2 * annual_income < requested_amount;
```

**Q7:** Nia wants a single query that flags every pending application (no decision yet) where the credit score is below 600 OR the requested amount exceeds the applicant's annual income. These are the cases that need urgent review before the board meeting. How many are there?

There are 9 pending applications.

```sql
SELECT *
FROM loan_applications
WHERE
 (credit_score < 600 OR requested_amount > annual_income)
 AND NOT is_approved;
```
