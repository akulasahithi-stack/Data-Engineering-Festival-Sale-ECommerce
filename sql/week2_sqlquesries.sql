

-- ============================================================
-- D2: FESTIVE-SALE E-COMMERCE ANALYTICS
-- WEEK 2: JOINS AND AGGREGATION
-- GROUP 14
-- ============================================================


-- QUERY 1: Total Transaction Records
-- Measures the total number of source transaction records.

SELECT
    COUNT(*) AS total_records
FROM fact_order_event;


-- QUERY 2: Order Status Distribution
-- Compares placed and cancelled transaction records.

SELECT
    status,
    COUNT(*) AS total_orders
FROM fact_order_event
GROUP BY status
ORDER BY total_orders DESC;


-- QUERY 3: Highest-Value Orders
-- Identifies the highest recorded transaction prices.

SELECT
    fact_id,
    event_date,
    price,
    discount_pct
FROM fact_order_event
WHERE price IS NOT NULL
ORDER BY price DESC
LIMIT 10;


-- QUERY 4: Category-Wise Placed Order Count
-- Uses JOIN to analyse transaction volume by product category.

SELECT
    p.category,
    COUNT(*) AS placed_orders
FROM fact_order_event AS f
JOIN dim_product AS p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
GROUP BY p.category
ORDER BY placed_orders DESC;


-- QUERY 5: Regional Placed Order Distribution
-- Analyses placed transaction records by state.

SELECT
    r.state,
    COUNT(*) AS placed_orders
FROM fact_order_event AS f
JOIN dim_region AS r
    ON f.region_key = r.region_key
WHERE f.status = 'placed'
GROUP BY r.state
ORDER BY placed_orders DESC;


-- QUERY 6: Average Order Value
-- Calculates the average recorded price of placed transactions.

SELECT
    ROUND(AVG(price)::numeric, 2) AS average_order_value
FROM fact_order_event
WHERE status = 'placed'
  AND price IS NOT NULL;


-- QUERY 7: Category-Wise Net Sales
-- Calculates estimated sales after applying discounts.

SELECT
    p.category,
    ROUND(
        SUM(
            f.price * (1 - f.discount_pct / 100.0)
        )::numeric,
        2
    ) AS net_sales
FROM fact_order_event AS f
JOIN dim_product AS p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
  AND f.discount_pct IS NOT NULL
GROUP BY p.category
ORDER BY net_sales DESC;


-- QUERY 8: Regional Cancellation Rate
-- Calculates cancellation percentages for each state.

SELECT
    r.state,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE f.status = 'cancelled'
    ) AS cancelled_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.status = 'cancelled'
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_percentage
FROM fact_order_event AS f
JOIN dim_region AS r
    ON f.region_key = r.region_key
GROUP BY r.state
ORDER BY cancellation_percentage DESC;


-- QUERY 9: Monthly GMV
-- Calculates monthly gross merchandise value for placed transactions.
-- GMV is measured before discounts.

SELECT
    DATE_TRUNC('month', event_date)::date AS sales_month,
    COUNT(*) AS placed_orders,
    ROUND(SUM(price)::numeric, 2) AS monthly_gmv
FROM fact_order_event
WHERE status = 'placed'
  AND price IS NOT NULL
  AND event_date IS NOT NULL
GROUP BY DATE_TRUNC('month', event_date)
ORDER BY sales_month;


-- QUERY 10: Product-Wise Monthly Sales
-- Compares monthly GMV and placed orders by product.

SELECT
    DATE_TRUNC('month', f.event_date)::date AS sales_month,
    p.product_name,
    COUNT(*) AS placed_orders,
    ROUND(SUM(f.price)::numeric, 2) AS monthly_gmv
FROM fact_order_event AS f
JOIN dim_product AS p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
  AND f.event_date IS NOT NULL
GROUP BY
    DATE_TRUNC('month', f.event_date),
    p.product_name
ORDER BY sales_month, monthly_gmv DESC;


-- QUERY 11: Join Fan-Out Validation
-- Compares record counts before and after dimension joins.
-- An increase may indicate duplicate dimension-key matches.

SELECT
    'Fact table' AS stage,
    COUNT(*) AS record_count
FROM fact_order_event

UNION ALL

SELECT
    'After product join',
    COUNT(*)
FROM fact_order_event AS f
LEFT JOIN dim_product AS p
    ON f.product_key = p.product_key

UNION ALL

SELECT
    'After region join',
    COUNT(*)
FROM fact_order_event AS f
LEFT JOIN dim_region AS r
    ON f.region_key = r.region_key

UNION ALL

SELECT
    'After both joins',
    COUNT(*)
FROM fact_order_event AS f
LEFT JOIN dim_product AS p
    ON f.product_key = p.product_key
LEFT JOIN dim_region AS r
    ON f.region_key = r.region_key;


-- QUERY 12: Daily Order Volume
-- Measures placed transactions for each calendar date.

SELECT
    event_date,
    COUNT(*) AS daily_orders
FROM fact_order_event
WHERE status = 'placed'
  AND event_date IS NOT NULL
GROUP BY event_date
ORDER BY event_date;

-- QUERY 13: Daily Peak-to-Normal Ratio by Product and Month
-- Peak daily orders / average daily orders for each product and month.

WITH daily_product_orders AS (
    SELECT
        DATE_TRUNC('month', f.event_date)::date AS sales_month,
        f.event_date,
        p.product_name,
        COUNT(*) AS daily_orders
    FROM fact_order_event AS f
    JOIN dim_product AS p
        ON f.product_key = p.product_key
    WHERE f.status = 'placed'
      AND f.event_date IS NOT NULL
    GROUP BY
        DATE_TRUNC('month', f.event_date),
        f.event_date,
        p.product_name
),
monthly_product_metrics AS (
    SELECT
        sales_month,
        product_name,
        MAX(daily_orders) AS peak_daily_orders,
        AVG(daily_orders) AS average_daily_orders
    FROM daily_product_orders
    GROUP BY sales_month, product_name
)
SELECT
    sales_month,
    product_name,
    peak_daily_orders,
    ROUND(average_daily_orders::numeric, 2)
        AS average_daily_orders,
    ROUND(
        peak_daily_orders::numeric /
        NULLIF(average_daily_orders, 0),
        2
    ) AS peak_to_normal_ratio
FROM monthly_product_metrics
ORDER BY sales_month, peak_to_normal_ratio DESC;

-- ============================================================
-- WEEK 2 SQL CONCEPTS COVERED
-- ============================================================
-- COUNT(), SUM(), AVG()
-- ROUND()
-- INNER JOIN
-- LEFT JOIN
-- GROUP BY
-- ORDER BY
-- WHERE
-- LIMIT
-- COUNT(*) FILTER
-- NULLIF()
-- DATE_TRUNC()
-- UNION ALL
-- Aggregate calculations
-- Join fan-out validation
-- ============================================================

