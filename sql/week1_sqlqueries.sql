
```sql
-- SALEPULSE
-- Week 1: Relational Model and SQL Foundations
-- Group 14

-- QUERY 1: Inspect the structure of the fact table
PRAGMA table_info(fact_order_event);

-- Inspect the product dimension
PRAGMA table_info(dim_product);

-- Inspect the region dimension
PRAGMA table_info(dim_region);


-- QUERY 2: View sample transaction records
SELECT *
FROM fact_order_event
LIMIT 10;


-- QUERY 3: Calculate the total number of transaction records
SELECT
    COUNT(*) AS total_order_records
FROM fact_order_event;


-- QUERY 4: Identify the 10 highest-value placed orders
SELECT
    fact_id,
    event_date,
    product_key,
    region_key,
    price,
    discount_pct,
    status
FROM fact_order_event
WHERE status = 'placed'
  AND price IS NOT NULL
ORDER BY price DESC
LIMIT 10;


-- QUERY 5: Understand the distribution of order statuses
SELECT
    status,
    COUNT(*) AS total_records
FROM fact_order_event
GROUP BY status
ORDER BY total_records DESC;


-- QUERY 6: Identify duplicate transaction identifiers
SELECT
    fact_id,
    COUNT(*) AS occurrence_count
FROM fact_order_event
GROUP BY fact_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;


-- QUERY 7: Check missing values in important columns
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN event_date IS NULL THEN 1 ELSE 0 END)
        AS missing_event_dates,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END)
        AS missing_prices,
    SUM(CASE WHEN discount_pct IS NULL THEN 1 ELSE 0 END)
        AS missing_discount_values,
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END)
        AS missing_product_keys,
    SUM(CASE WHEN region_key IS NULL THEN 1 ELSE 0 END)
        AS missing_region_keys
FROM fact_order_event;


-- QUERY 8: Identify potentially invalid transaction values
SELECT
    fact_id,
    price,
    discount_pct,
    status
FROM fact_order_event
WHERE (price IS NOT NULL AND price < 0)
   OR (discount_pct IS NOT NULL
       AND (discount_pct < 0 OR discount_pct > 100))
   OR status IS NULL
   OR TRIM(status) = '';
```
Week 1 concepts covered: PRAGMA, SELECT, LIMIT, WHERE, ORDER BY, COUNT, GROUP BY, HAVING, IS NULL, CASE WHEN and basic data-quality checks.
