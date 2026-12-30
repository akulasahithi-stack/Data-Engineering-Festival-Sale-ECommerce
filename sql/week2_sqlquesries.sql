
-- ============================================================
-- D2: FESTIVE-SALE E-COMMERCE ANALYTICS
-- WEEK 2: DATA CLEANING AND QUALITY VALIDATION
-- Group 14
-- ============================================================

-- QUERY 1: Missing-value audit
-- Identify NULL values across all important fact-table columns.

SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE fact_id IS NULL) AS missing_fact_id,
    COUNT(*) FILTER (WHERE event_date IS NULL) AS missing_event_date,
    COUNT(*) FILTER (WHERE product_key IS NULL) AS missing_product_key,
    COUNT(*) FILTER (WHERE region_key IS NULL) AS missing_region_key,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE discount_pct IS NULL) AS missing_discount,
    COUNT(*) FILTER (WHERE status IS NULL) AS missing_status
FROM fact_order_event;


-- QUERY 2: Identify duplicate transaction IDs
-- Find fact_id values appearing more than once.

SELECT
    fact_id,
    COUNT(*) AS duplicate_count
FROM fact_order_event
WHERE fact_id IS NOT NULL
GROUP BY fact_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC, fact_id;


-- QUERY 3: Inspect duplicate transaction records
-- Check whether repeated IDs contain identical or different data.

SELECT
    fact_id,
    event_date,
    product_key,
    region_key,
    price,
    discount_pct,
    status
FROM fact_order_event
WHERE fact_id IN (
    SELECT fact_id
    FROM fact_order_event
    WHERE fact_id IS NOT NULL
    GROUP BY fact_id
    HAVING COUNT(*) > 1
)
ORDER BY fact_id, event_date;


-- QUERY 4: Identify invalid product references
-- Find transactions whose product_key is missing from dim_product.

SELECT
    f.fact_id,
    f.product_key,
    f.event_date,
    f.price,
    f.status
FROM fact_order_event AS f
LEFT JOIN dim_product AS p
    ON f.product_key = p.product_key
WHERE f.product_key IS NOT NULL
  AND p.product_key IS NULL;


-- QUERY 5: Identify invalid regional references
-- Find transactions whose region_key is missing from dim_region.

SELECT
    f.fact_id,
    f.region_key,
    f.event_date,
    f.price,
    f.status
FROM fact_order_event AS f
LEFT JOIN dim_region AS r
    ON f.region_key = r.region_key
WHERE f.region_key IS NOT NULL
  AND r.region_key IS NULL;


-- QUERY 6: Validate price values
-- Identify zero or negative prices that may be invalid.

SELECT
    fact_id,
    price,
    event_date,
    status
FROM fact_order_event
WHERE price <= 0;


-- QUERY 7: Validate discount percentage
-- Identify discounts outside the permitted 0–100% range.

SELECT
    fact_id,
    discount_pct
FROM fact_order_event
WHERE discount_pct < 0
   OR discount_pct > 100;


-- QUERY 8: Validate order status values
-- Identify unexpected or inconsistent status labels.

SELECT
    status,
    COUNT(*) AS occurrences
FROM fact_order_event
GROUP BY status
HAVING status IS NULL
    OR LOWER(TRIM(status)) NOT IN ('placed', 'cancelled')
ORDER BY occurrences DESC;


-- QUERY 9: Check exact duplicate records
-- Identify rows where every recorded field is identical.

SELECT
    fact_id,
    event_date,
    product_key,
    region_key,
    price,
    discount_pct,
    status,
    COUNT(*) AS identical_occurrences
FROM fact_order_event
GROUP BY
    fact_id,
    event_date,
    product_key,
    region_key,
    price,
    discount_pct,
    status
HAVING COUNT(*) > 1
ORDER BY identical_occurrences DESC;


-- QUERY 10: Create a consolidated data-quality summary
-- Count different types of issues for the fact table.

SELECT
    'Missing price' AS issue_type,
    COUNT(*) AS affected_records
FROM fact_order_event
WHERE price IS NULL

UNION ALL

SELECT
    'Missing event date',
    COUNT(*)
FROM fact_order_event
WHERE event_date IS NULL

UNION ALL

SELECT
    'Missing product reference',
    COUNT(*)
FROM fact_order_event
WHERE product_key IS NULL

UNION ALL

SELECT
    'Invalid product reference',
    COUNT(*)
FROM fact_order_event AS f
LEFT JOIN dim_product AS p
    ON f.product_key = p.product_key
WHERE f.product_key IS NOT NULL
  AND p.product_key IS NULL

UNION ALL

SELECT
    'Invalid regional reference',
    COUNT(*)
FROM fact_order_event AS f
LEFT JOIN dim_region AS r
    ON f.region_key = r.region_key
WHERE f.region_key IS NOT NULL
  AND r.region_key IS NULL

UNION ALL

SELECT
    'Invalid discount percentage',
    COUNT(*)
FROM fact_order_event
WHERE discount_pct < 0
   OR discount_pct > 100

UNION ALL

SELECT
    'Invalid price',
    COUNT(*)
FROM fact_order_event
WHERE price <= 0

UNION ALL

SELECT
    'Missing order status',
    COUNT(*)
FROM fact_order_event
WHERE status IS NULL;

Concepts covered in Week 2
|SQL concept	Where used|
|--------------------|  |-----------------------|    
IS NULL / IS NOT NULL	Queries 1, 2, 4, 5, 8, 10
COUNT(*) FILTER	Query 1
GROUP BY and HAVING	Queries 2, 8, 9
Subqueries (IN)	Query 3
LEFT JOIN	Queries 4, 5, 10
CASE not needed here	Reserved for other analysis
UNION ALL	Query 10
LOWER() and TRIM()	Query 8
Data validation conditions	Queries 6–8
Duplicate detection	Queries 2, 3, 9 
