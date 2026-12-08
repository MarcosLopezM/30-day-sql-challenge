# Day 6 solutions

## Exercises

You are a data engineer at a UK-based fintech startup called **NovaPay**. They process payments for online merchants. The company is growing fast - 150 merchants, tens of thousands of transactions per month, and a team of 40 people.

The problem? The current database has no constraints. Tables were created quickly during the MVP phase, and now the data quality problems are piling up: duplicate merchant records causing double billing, transactions referencing merchants that were deleted months ago, negative transaction amounts in financial reports, and employees with no department assignment breaking the org chart dashboard.

The Head of Engineering has asked you to redesign the schema with proper constraints.

Using the concepts from today's lesson, complete these tasks:

### Warm-Up

**Q1:** Create a `novapay_merchants` table with: `merchant_id` as an auto-incrementing primary key, `merchant_name` (required, max 100 characters), `contact_email` (required and unique), `category` (must be one of 'retail', 'hospitality', 'saas', or 'marketplace'), `monthly_volume_limit` (must be greater than zero), `onboarded_date` (defaults to today), and `is_active` (defaults to TRUE).

```sql
CREATE TABLE IF NOT EXISTS novapay_merchants (
 merchant_id SERIAL PRIMARY KEY,
 merchant_name VARCHAR(100) NOT NULL,
 contact_email VARCHAR
  NOT NULL
  UNIQUE,
 category VARCHAR(20) NOT NULL
  CHECK (category IN ('retail', 'hospitality', 'saas', 'marketplace')),
 monthly_volume_limit NUMERIC(12, 2)
  NOT NULL
  CHECK (monthly_volume_limit > 0),
 onboarded_date DATE DEFAULT CURRENT_DATE,
 is_active BOOLEAN DEFAULT TRUE
);
```

**Q2:** Insert two valid merchants into your `novapay_merchants` table - one with category 'retail' and one with category 'saas'. Then SELECT all rows to confirm they were inserted correctly.

```sql
INSERT INTO novapay_merchants (merchant_name, contact_email, category, monthly_volume_limit)
VALUES
    ('HighStreet Goods', 'ops@highstreetgoods.co.uk', 'retail', 500000.00),
    ('CloudPay Pro', 'hello@cloudpaypro.com', 'saas', 250000.00);

SELECT * FROM novapay_merchants;
```

### Practice

**Q3:** Create a `novapay_transactions` table with a foreign key linking to merchants, a CHECK constraint ensuring the amount is greater than zero, currency restricted to 'GBP', 'EUR', or 'USD', status restricted to 'pending', 'completed', 'failed', or 'refunded', and ON DELETE CASCADE.

```sql
CREATE TABLE IF NOT EXISTS novapay_transactions (
 transaction_id SERIAL PRIMARY KEY,
 merchant_id INTEGER
  NOT NULL
  REFERENCES novapay_merchants(merchant_id)
  ON DELETE CASCADE,
 amount NUMERIC(10, 2)
  NOT NULL
  CHECK (amount > 0),
 currency VARCHAR(3)
  NOT NULL
  CHECK (currency IN ('GBP', 'EUR', 'USD')),
 status VARCHAR(10)
  NOT NULL
  CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
 created_at TIMESTAMP DEFAULT NOW()
);
```

**Q4:** Create a `novapay_employees` table with CHECK constraints on department (must be 'engineering', 'operations', 'compliance', or 'sales'), role level (must be 'junior', 'mid', 'senior', 'lead', or 'head'), and salary (must be between 25,000 and 250,000). Include a required `start_date` with no default.

```sql
CREATE TABLE IF NOT EXISTS novapay_employees (
 employee_id SERIAL PRIMARY KEY,
 full_name VARCHAR(100) NOT NULL,
 department VARCHAR(20)
  NOT NULL
  CHECK (department IN ('engineering', 'operations', 'compliance', 'sales')),
 role_level VARCHAR(20)
  NOT NULL
  CHECK (role_level IN ('junior', 'mid', 'senior', 'lead', 'head')),
 salary INTEGER
  NOT NULL
  CHECK (salary BETWEEN 25_000 AND 250_000),
 start_date DATE NOT NULL
);
```

**Q5:** Test your constraints by attempting these inserts. Each one should fail - verify that the database rejects them and understand why:

- Insert a merchant with a duplicate email

```sql
INSERT INTO novapay_merchants (merchant_name, contact_email, category, monthly_volume_limit)
VALUES ('Duplicate Shop', 'ops@highstreetgoods.co.uk', 'retail', 100_000);
```

- Insert a merchant with category 'crypto'

```sql
INSERT INTO novapay_merchants (merchant_name, contact_email, category, monthly_volume_limit)
VALUES ('Non-duplicate Shop', 'ops@monstersinc.co.uk', 'crypto', 200_000);
```

- Insert a transaction with a negative amount

```sql
INSERT INTO novapay_transactions (merchant_id, amount, currency, status)
VALUES (1, -1000.00, 'USD', 'pending');
```

> [!TIP]
> If we want to know the table's constraints we can use the following snippet:
>
> ```sql
> SELECT
>     constraint_name,
>     constraint_type
> FROM information_schema.table_constraints
> WHERE table_schema = 'public'
>   AND table_name = 'your_table';
> ```

- Insert a transaction referencing a non-existent merchant (merchant_id 999)

```sql
INSERT INTO novapay_transactions (merchant_id, amount, currency, status)
VALUES (666, 400, 'EUR', 'pending');
```

### Challenge

**Q6:** Delete a merchant that has transactions and verify that the CASCADE action automatically removes all their associated transactions. Count the transactions before and after the delete to prove it worked.

```sql
SELECT COUNT(*) FROM novapay_transactions WHERE merchant_id = 999;

DELETE FROM novapay_transactions WHERE merchant_id = 999;

SELECT COUNT(*) FROM novapay_transactions WHERE merchant_id = 999;
```

**Q7:** NovaPay's compliance team wants a single ALTER TABLE statement that adds a UNIQUE constraint on the combination of `merchant_id` and `currency` in the `novapay_transactions` table - so that each merchant can only have one pending transaction per currency at a time. Write the ALTER TABLE statement. Then test it by inserting two transactions with the same merchant and currency to confirm the constraint rejects the duplicate.

```sql
ALTER TABLE novapay_transactions
ADD CONSTRAINT unique_merchant_currency UNIQUE (merchant_id, currency);
```
