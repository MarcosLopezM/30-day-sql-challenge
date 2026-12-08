# SQL

When we want to filter data, we can do it using wildcards with `LIKE` and `ILIKE`, the
first is case-sensitive, whereas the latter it is not.

> [!TIP]
> Use a column's position number in the `SELECT` statement, instead of its name in the
> `GROUP BY` or `ORDER BY` clauses.

> [!IMPORTANT]
> SQL run `GROUP BY` before `SELECT`. Column aliases created in the `SELECT` statement
> don't exist yet for the `GROUP BY` clause.

## WHERE vs HAVING

`HAVING` is the equivalent of `WHERE` but for groups. That is the latter filters rows,
and the former the groups.

> [!NOTE]
> `WHERE` runs before `GROUP BY`

## SQL execution order

1. FROM
2. WHERE
3. GROUP BY
4. HAVING
5. SELECT
6. DISTINCT
7. ORDER BY
8. LIMIT
