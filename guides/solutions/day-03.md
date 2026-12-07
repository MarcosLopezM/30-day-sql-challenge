# Day 3 solutions

## Exercises

You're a sales analyst at ShopStream, a UK-based e-commerce company. The Head of Sales, Marcus, has sent you a message. He needs a quick analysis for tomorrow's regional review meeting. The board wants to understand Q1 2025 order patterns, and he's got questions he needs answered by end of day.

Using the `online_orders` table (created by [`setup.sql`](setup.sql)), answer these questions:

### 🟢 Warm-Up

**Q1:** What are all the unique product categories ShopStream sells? List them in alphabetical order.

```sql
SELECT DISTINCT category
FROM online_orders
ORDER BY category;
```

**Q2:** What are the top 10 highest-value orders? Show the customer name, product, amount, and region, sorted from highest to lowest.

```sql
SELECT
 customer_name,
 product_name,
 order_amount,
 region
FROM online_orders
ORDER BY order_amount DESC
LIMIT 10;
```

### 🟡 Practice

**Q3:** Find all orders from London, North West, and West Midlands where the order amount is between $40 and $150. Sort by region, then by amount (highest first).

```sql
SELECT *
FROM online_orders
WHERE region IN ('London', 'North West', 'West Midlands')
 AND order_amount BETWEEN 40 AND 150
ORDER BY region, order_amount DESC;
```

**Q4:** Which customers placed orders using a `@shopstream.com` email address? Show their names, emails, products, and amounts, sorted by amount (highest first).

```sql
SELECT
 customer_name,
 email,
 product_name,
 order_amount
FROM online_orders
WHERE email LIKE '%@shopstream.com'
ORDER BY order_amount DESC;
```

**Q5:** Find all Sportswear orders from regions outside Scotland. Sort by amount (highest first).

```sql
SELECT *
FROM online_orders
WHERE category = 'Sportswear'
 AND region <> 'Scotland'
ORDER BY order_amount DESC;
```

### 🔴 Challenge

**Q6:** Find Gmail customers in London, Scotland, or Wales with order amounts between $30 and $300. Sort by region, then by amount (highest first), and show only the top 10.

```sql
SELECT *
FROM online_orders
WHERE email LIKE '%gmail%'
 AND region IN ('London', 'Scotland', 'Wales')
 AND order_amount BETWEEN 30 AND 300
ORDER BY region, order_amount DESC
LIMIT 10;
```

**Q7:** Marcus also wants to know the second page of results for orders sorted by date (most recent first) - specifically rows 11 through 20. Write a query that returns this exact "page 2" of results using OFFSET and LIMIT.

```sql
SELECT *
FROM online_orders
ORDER BY order_date DESC
OFFSET 10
LIMIT 10;
```
