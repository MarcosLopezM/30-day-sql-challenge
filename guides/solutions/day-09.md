# Day 9 solutions

## Exercises

**[Exercise questions](questions.md)** - the same tasks written as questions to solve, without the
technique named and with a way to check yourself. No solutions on the page.

You are a data analyst supporting a city council infrastructure team. The data manager has flagged that the road repair records imported from four district offices are inconsistent and cannot be used for reporting until cleaned.

Using the `raw_road_repairs` table, complete the tasks below.

### Task 1: Audit Spacing Issues

Write a query to identify records where `road_name` or `district` have leading or trailing spaces. Compare `LENGTH(road_name)` against `LENGTH(TRIM(road_name))` to surface any rows where extra whitespace is present.

```sql
SELECT
 repair_id,
 road_name,
 LENGTH(road_name) AS road_name_length,
 LENGTH(TRIM(road_name)) AS road_name_trimmed_length,
 district,
 LENGTH(district) AS district_length,
 LENGTH(TRIM(district)) AS district_trimmed_length
FROM raw_road_repairs;
```

### Task 2: Clean Text with TRIM and INITCAP

Write a query that returns a cleaned version of the data. Use TRIM to remove extra whitespace from `road_name`, `district`, and `repair_type`. Use INITCAP to standardise the casing on `road_name` and UPPER for `district`. Show the repair_ref alongside the cleaned columns.

```sql
SELECT
 repair_id,
 INITCAP(TRIM(road_name)) AS road_name,
 UPPER(TRIM(district)) AS district,
 INITCAP(TRIM(repair_type)) AS repair_type
FROM raw_road_repairs;
```

### Task 3: Calculate Cost Variance with ROUND

For each repair, calculate the cost variance between `actual_cost` and `estimated_cost`. Use ROUND to display the variance to 2 decimal places. Add a second column showing the variance as a percentage of estimated cost, also rounded to 2 decimal places. Show repair_ref, road_name (trimmed), and both variance columns.

```sql
SELECT
 repair_ref,
 TRIM(road_name) AS road_name,
 ROUND(actual_cost - estimated_cost, 2) AS cost_difference_pounds,
 ROUND(((actual_cost - estimated_cost) / estimated_cost) * 100, 2) AS cost_difference_pct
FROM raw_road_repairs;
```

### Task 4: Extract Location Codes with SUBSTRING

The `repair_ref` column contains structured codes in the format `RD-XXX-Y-NNNN`. Extract the city code (characters 4-6, e.g. `LON`, `BRI`, `MAN`, `EDI`) using SUBSTRING. Show repair_ref, the extracted city code as `city_code`, and the trimmed road_name.

```sql
SELECT
 repair_ref,
 SUBSTRING(repair_ref, 4, 3) AS city_code,
 TRIM(road_name) AS road_name
FROM raw_road_repairs;
```
