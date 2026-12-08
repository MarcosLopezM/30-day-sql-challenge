# Day 5 solutions

## Exercises

You're a data engineer at CloudMetrics, a SaaS company that tracks website performance for small businesses. The Head of Customer Support, Tobias, sends you a message on Monday morning: "We've got a backlog situation in the ticket system. Before the team standup, I need a few things sorted."

Using the `support_tickets` and `products` tables, complete these tasks:

### Warm-Up

**Q1:** Three new tickets came in over the weekend. Add them to the `support_tickets` table:

- Suki Patel (`suki@pateldesign.co.uk`) - "Heatmap not tracking mobile clicks", High priority, Open, unassigned, created 2025-04-16, product: Heatmap Tracker
- Jordan Marsh (`jordan@marshconsulting.com`) - "Need invoice for April", Low priority, Open, unassigned, created 2025-04-16, product: Enterprise Dashboard
- Freya Mitchell (`freya@mitchellhr.com`) - "A/B test variant not loading", Medium priority, Open, unassigned, created 2025-04-16, product: A/B Test Runner

<details>
<summary>Hint</summary>

Use INSERT INTO support_tickets (customer_name, customer_email, subject, priority, status, assigned_to, created_date, product_name) VALUES (...). For the unassigned agent, use NULL. You can insert all three rows in a single multi-row INSERT by separating value sets with commas.

</details>

```sql
INSERT INTO support_tickets (customer_name, customer_email, subject, priority, status, assigned_to, created_date, product_name)
VALUES
    ('Suki Patel', 'suki@pateldesign.co.uk', 'Heatmap not tracking mobile clicks', 'High', 'Open', NULL, '2025-04-16', 'Heatmap Tracker'),
    ('Jordan Marsh', 'jordan@marshconsulting.com', 'Need invoice for April', 'Low', 'Open', NULL, '2025-04-16', 'Enterprise Dashboard'),
    ('Freya Mitchell', 'freya@mitchellhr.com', 'A/B test variant not loading', 'Medium', 'Open', NULL, '2025-04-16', 'A/B Test Runner');
```

**Q2:** Tobias wants all unassigned Open tickets assigned to a new agent called Suki Patel. Before running the UPDATE, write the SELECT query you would use to preview which tickets would be affected. Then apply the update. How many tickets does Suki get?

<details>
<summary>Hint</summary>

Preview: SELECT * FROM support_tickets WHERE assigned_to IS NULL AND status = 'Open'. Then UPDATE support_tickets SET assigned_to = 'Suki Patel' WHERE assigned_to IS NULL AND status = 'Open'. Always preview before updating.

</details>

```sql
SELECT *
FROM support_tickets
WHERE
 assigned_to IS NULL
 AND status = 'Open';

UPDATE support_tickets
SET assigned_to = 'Suki Patel'
WHERE
 assigned_to IS NULL
 AND status = 'Open';
```

### Practice

**Q3:** Tobias says all Heatmap Tracker tickets that are not already High priority should be escalated. Find any Heatmap Tracker tickets where priority is not High and update them. Before running the UPDATE, write the SELECT query to preview the affected rows.

<details>
<summary>Hint</summary>

Preview: SELECT * FROM support_tickets WHERE product_name = 'Heatmap Tracker' AND priority != 'High'. Then UPDATE support_tickets SET priority = 'High' WHERE product_name = 'Heatmap Tracker' AND priority != 'High'.

</details>

```sql
SELECT *
FROM support_tickets
WHERE priority <> 'High'
 AND product_name LIKE 'Heatmap%';

UPDATE support_tickets
SET priority = 'High'
WHERE priority <> 'High'
 AND product_name LIKE 'Heatmap%';
```

**Q4:** Tobias wants all Cancelled tickets removed from the live system. Write the DELETE query to remove them. Before running it, write the SELECT query to preview how many rows will be affected.

<details>
<summary>Hint</summary>

Preview: SELECT COUNT(*) FROM support_tickets WHERE status = 'Cancelled'. Then DELETE FROM support_tickets WHERE status = 'Cancelled'. There is no undo - always preview first.

</details>

```sql
SELECT COUNT(*)
FROM support_tickets
WHERE status = 'Cancelled';

DELETE FROM support_tickets
WHERE status = 'Cancelled';
```

### Challenge

**Q5:** The data pipeline runs nightly. Before each load, the staging tables must be wiped so yesterday's data does not carry over. Write the TRUNCATE statement to clear the `staging_daily_metrics` table. Why is TRUNCATE faster than DELETE for this job?

<details>
<summary>Hint</summary>

TRUNCATE staging_daily_metrics; - TRUNCATE removes all rows without scanning them individually, resets the sequence, and does not write individual row deletions to the transaction log, making it much faster than DELETE for full-table clears.

</details>

```sql
TRUNCATE staging_daily_metrics;
```

**Q6:** The legacy tables are no longer needed - the product team has confirmed they can be removed entirely. Drop both `legacy_ticket_categories` and `legacy_pricing_v1`. What is the difference between DROP and TRUNCATE?

<details>
<summary>Hint</summary>

DROP TABLE legacy_ticket_categories; DROP TABLE legacy_pricing_v1; - DROP removes the entire table structure including columns, constraints, and indexes. TRUNCATE only empties the data. After DROP, the table no longer exists and cannot be queried.

</details>

```sql
DROP TABLE legacy_ticket_categories, legacy_pricing_v1;
```
