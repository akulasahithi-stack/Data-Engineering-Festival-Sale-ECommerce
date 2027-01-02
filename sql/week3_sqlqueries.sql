-- ============================================================
-- SALEPULSE
-- Week 3: Advanced SQL Analytics
-- Topics: Subqueries, CTEs and Anti-Joins
-- Database: SQLite
-- Dataset: Week 8 - Big Billion Days Case Dataset
--
-- Objectives:
-- 1. Identify above-average and high-value orders.
-- 2. Perform category-relative price exception analysis.
-- 3. Detect unmatched product and region references.
-- 4. Identify dimension records without placed transactions.
-- 5. Apply subqueries, CTEs and anti-join techniques.
--
-- Note:
-- The dataset contains date-only event_date values.
-- Minute-level aggregation is outside the project scope.
-- ============================================================


-- ============================================================
-- QUERY 01: ORDERS ABOVE AVERAGE PRICE
-- Concept: Scalar Subquery
-- Objective: Identify placed orders priced above the
-- overall average price of placed orders.
-- ============================================================

SELECT
    fact_id,
    event_date,
    product_key,
    price,
    discount_pct,
    status
FROM fact_order_event
WHERE status = 'placed'
  AND price IS NOT NULL
  AND price > (
      SELECT AVG(price)
      FROM fact_order_event
      WHERE status = 'placed'
        AND price IS NOT NULL
  )
ORDER BY price DESC;


-- ============================================================
-- QUERY 02: HIGH-VALUE ORDER SEGMENTATION
-- Concept: Common Table Expression (CTE), CASE WHEN
-- Objective: Classify placed orders into value segments
-- using the average placed-order price as the benchmark.
-- ============================================================

WITH average_order_price AS (
    SELECT
        AVG(price) AS avg_price
    FROM fact_order_event
    WHERE status = 'placed'
      AND price IS NOT NULL
),
order_segments AS (
    SELECT
        f.fact_id,
        f.event_date,
        f.product_key,
        f.price,
        CASE
            WHEN f.price >= a.avg_price * 1.5
                THEN 'High Value'
            WHEN f.price >= a.avg_price
                THEN 'Medium Value'
            ELSE 'Below Average'
        END AS order_segment
    FROM fact_order_event f
    CROSS JOIN average_order_price a
    WHERE f.status = 'placed'
      AND f.price IS NOT NULL
)
SELECT
    order_segment,
    COUNT(*) AS order_count,
    ROUND(AVG(price), 2) AS average_price,
    ROUND(SUM(price), 2) AS total_order_value
FROM order_segments
GROUP BY order_segment
ORDER BY total_order_value DESC;


-- ============================================================
-- QUERY 03: CATEGORY-RELATIVE PRICE EXCEPTIONS
-- Concept: Correlated Subquery
-- Objective: Identify placed orders whose price is
-- significantly higher or lower than their category average.
-- Exception thresholds: 1.5 times and 0.5 times average.
-- ============================================================

SELECT
    f.fact_id,
    f.event_date,
    p.product_name,
    p.category,
    f.price,
    ROUND(
        (
            SELECT AVG(f2.price)
            FROM fact_order_event f2
            INNER JOIN dim_product p2
                ON f2.product_key = p2.product_key
            WHERE p2.category = p.category
              AND f2.status = 'placed'
              AND f2.price IS NOT NULL
        ),
        2
    ) AS category_average_price,
    CASE
        WHEN f.price > 1.5 * (
            SELECT AVG(f2.price)
            FROM fact_order_event f2
            INNER JOIN dim_product p2
                ON f2.product_key = p2.product_key
            WHERE p2.category = p.category
              AND f2.status = 'placed'
              AND f2.price IS NOT NULL
        )
            THEN 'Above Category Range'
        WHEN f.price < 0.5 * (
            SELECT AVG(f2.price)
            FROM fact_order_event f2
            INNER JOIN dim_product p2
                ON f2.product_key = p2.product_key
            WHERE p2.category = p.category
              AND f2.status = 'placed'
              AND f2.price IS NOT NULL
        )
            THEN 'Below Category Range'
    END AS exception_type
FROM fact_order_event f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
  AND (
      f.price > 1.5 * (
          SELECT AVG(f2.price)
          FROM fact_order_event f2
          INNER JOIN dim_product p2
              ON f2.product_key = p2.product_key
          WHERE p2.category = p.category
            AND f2.status = 'placed'
            AND f2.price IS NOT NULL
      )
      OR
      f.price < 0.5 * (
          SELECT AVG(f2.price)
          FROM fact_order_event f2
          INNER JOIN dim_product p2
              ON f2.product_key = p2.product_key
          WHERE p2.category = p.category
            AND f2.status = 'placed'
            AND f2.price IS NOT NULL
      )
  )
ORDER BY p.category, f.price DESC;


-- ============================================================
-- QUERY 04: UNMATCHED PRODUCT REFERENCES
-- Concept: Anti-Join using LEFT JOIN
-- Objective: Identify transaction records whose product_key
-- does not have a matching record in dim_product.
-- ============================================================

SELECT
    f.fact_id,
    f.event_date,
    f.product_key,
    f.price,
    f.status
FROM fact_order_event f
LEFT JOIN dim_product p
    ON f.product_key = p.product_key
WHERE p.product_key IS NULL
ORDER BY f.product_key;


-- ============================================================
-- QUERY 05: UNMATCHED REGION REFERENCES
-- Concept: Anti-Join using LEFT JOIN
-- Objective: Identify transaction records whose region_key
-- does not have a matching record in dim_region.
-- ============================================================

SELECT
    f.fact_id,
    f.event_date,
    f.region_key,
    f.price,
    f.status
FROM fact_order_event f
LEFT JOIN dim_region r
    ON f.region_key = r.region_key
WHERE r.region_key IS NULL
ORDER BY f.region_key;


-- ============================================================
-- QUERY 06: PRODUCTS WITHOUT PLACED ORDERS
-- Concept: NOT EXISTS
-- Objective: Identify products in dim_product that have
-- no matching placed transaction in fact_order_event.
-- ============================================================

SELECT
    p.product_key,
    p.product_name,
    p.category,
    p.price_band
FROM dim_product p
WHERE NOT EXISTS (
    SELECT 1
    FROM fact_order_event f
    WHERE f.product_key = p.product_key
      AND f.status = 'placed'
)
ORDER BY p.category, p.product_name;


-- ============================================================
-- QUERY 07: REGIONS WITHOUT PLACED ORDERS
-- Concept: NOT EXISTS
-- Objective: Identify regions in dim_region that have
-- no matching placed transaction in fact_order_event.
-- ============================================================

SELECT
    r.region_key,
    r.state,
    r.zone
FROM dim_region r
WHERE NOT EXISTS (
    SELECT 1
    FROM fact_order_event f
    WHERE f.region_key = r.region_key
      AND f.status = 'placed'
)
ORDER BY r.state;


-- ============================================================
-- END OF WEEK 3 SQL QUERIES
-- ============================================================
```
