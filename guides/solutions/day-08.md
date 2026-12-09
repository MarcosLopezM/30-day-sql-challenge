# Day 8 solutions

## Exercises

**[Exercise questions](questions.md)** - the same tasks written as questions to solve, without the
technique named and with a way to check yourself. No solutions on the page.

You are a data analyst at Bean & Leaf, a coffee shop chain. The operations manager, **Kwame**, needs an audit of missing data before the monthly supplier review.

Using the `menu_items` table, complete the tasks below.

### Task 1: Audit Missing Data Counts

Write a single query that counts the number of NULLs in `cost_price`, `supplier_name`, and `category`. Use the `COUNT(*) - COUNT(column)` pattern to produce a summary row showing how many gaps exist in each column.

```sql
SELECT
 COUNT(*) - COUNT(cost_price) AS missing_price,
 COUNT(*) - COUNT(supplier_name) AS missing_supplier,
 COUNT(*) - COUNT(category) AS missing_category
FROM menu_items;
```

### Task 2: Menu Pricing with Missing Cost

For every menu item, show the item name, sell price, cost price, and a `display_cost` column that shows the cost price if known, or the text `'Cost not recorded'` if it is NULL. Use COALESCE.

```sql
SELECT
 item_name,
 sell_price,
 cost_price,
 COALESCE(cost_price::TEXT, 'No cost has been recorded') AS display_cost
FROM menu_items;
```

### Task 3: Uncategorised Items

Find all menu items that have no category assigned. Show the item name, sell price, and stock quantity. How many items are uncategorised?

```sql
SELECT
 item_name,
 sell_price,
 stock_quantity
FROM menu_items
WHERE category IS NULL;
```

### Task 4: Low-Stock Items with No Supplier

Find all items with fewer than 20 units in stock where the supplier name is also NULL. These are the urgent procurement blind spots. Show the item name, stock quantity, and sell price.

```sql
SELECT
 item_name,
 sell_price,
 stock_quantity
FROM menu_items
WHERE
 stock_quantity < 20
 AND supplier_name IS NULL;
```
