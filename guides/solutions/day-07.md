# Day 7 solutions

## Exercises

You are a data analyst at **Orion Freight**, a UK-based logistics company with six regional depots. Your operations director has a board meeting next week. He is presenting Q1 2025 performance - January through March - and he needs answers. But the warehouse team has warned that there are dodgy records in the system: shipments marked as delivered with no delivery date, shipments marked as in transit that have already been delivered, and duplicate entries from a system migration in February.

This is how real data projects work. You explore first, clean second, analyse third. Complete the following steps to build the board report:

### Step 1 - Explore the Raw Data

Query all four tables to understand what you are working with. How many depots are there? What vehicle types exist? How many shipments are in each status? Get a feel for the data before changing anything.

We can count the number of records, see the minimum of maximum value of important data.

### Step 2 - Find the Mislabelled "Delivered" Records

Find all shipments where the status is 'delivered' but delivery_date is NULL. These have been mislabelled. There should be 4 of them (shipments 9, 33, 51, 73) - look for the notes that say "status needs review".

```sql
SELECT
 shipment_id,
 tracking_code,
 status,
 delivery_date,
 notes
FROM shipments
WHERE
 status = 'delivered'
 AND delivery_date IS NULL;

```

### Step 3 - Fix the Mislabelled "Delivered" Records

Update those 4 records: change their status from 'delivered' to 'pending' since we do not know when they were actually delivered. Always SELECT before UPDATE to preview what will change.

```sql
UPDATE shipments
SET status = 'pending'
WHERE
 status = 'delivered'
 AND delivery_date IS NULL;
```

### Step 4 - Find the Mislabelled "In Transit" Records

Find all shipments where the status is 'in_transit' but delivery_date IS NOT NULL. These have actually been delivered. There should be 3 of them (shipments 12, 37, 57) - look for the notes that say "actually delivered".

```sql
SELECT
 shipment_id,
 tracking_code,
 status,
 delivery_date,
 notes
FROM shipments
WHERE
 status = 'in_transit'
 AND delivery_date IS NOT NULL;
```

### Step 5 - Fix the Mislabelled "In Transit" Records

Update those 3 records: change their status from 'in_transit' to 'delivered'. Again, SELECT first to preview.

```sql
UPDATE shipments
SET status = 'delivered'
WHERE
 status = 'in_transit'
 AND delivery_date IS NOT NULL;
```

### Step 6 - Find the Duplicate Tracking Codes

Use GROUP BY on tracking_code with HAVING COUNT(*) > 1 to find duplicate tracking codes. There should be 5 duplicated codes. Examine them to confirm they are genuine copies from the system migration.

```sql
SELECT
 tracking_code,
 COUNT(*) AS tot_duplicates
FROM shipments
GROUP BY tracking_code
HAVING COUNT(*) > 1;
```

### Step 7 - Remove the Duplicates

Delete the duplicate rows (the ones with the higher shipment_id - these are the migration copies, shipments 116-120). After deletion, the shipment count should drop from 120 to 115.

```sql
DELETE FROM shipments
WHERE shipment_id IN (
 SELECT MAX(shipment_id)
 FROM shipments
 GROUP BY tracking_code
 HAVING COUNT(*) > 1
)
```

### Step 8 - Build the Executive Summary

Now that the data is clean, build the board report. Calculate total shipments by status, shipments per depot, total revenue by region, and the overall delivery rate. These are the numbers the operations director takes to the board.

```sql
-- 1. Total shipments by status
SELECT
    status,
    COUNT(*) AS total_shipments
FROM shipments
GROUP BY status
ORDER BY total_shipments DESC;

-- 2. Shipments per depot
SELECT
    depot_name,
    COUNT(shipment_id) AS total_shipments
FROM shipments
GROUP BY depot_name
ORDER BY total_shipments DESC;

-- 3. Total revenue by region
SELECT
    region,
    COUNT(*) AS total_shipments,
    SUM(cost) AS total_revenue,
    ROUND(AVG(cost), 2) AS avg_cost
FROM shipments
GROUP BY region
ORDER BY total_revenue DESC;

-- 4. Overall delivery rate (%)
SELECT
    ROUND(
        100.0 * SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS delivery_rate_pct
FROM shipments;
```
