
```sql
-- SALEPULSE
-- Week 2: JOINs, Aggregations and Sales Trends
-- Group 14


-- QUERY 1: Category-wise net sales and sales contribution
SELECT
    p.category,
    ROUND(
        SUM(f.price * (1 - f.discount_pct / 100.0)),
        2
    ) AS net_sales,
    ROUND(
        100.0 * SUM(f.price * (1 - f.discount_pct / 100.0)) /
        NULLIF(
            (
                SELECT SUM(
                    f2.price * (1 - f2.discount_pct / 100.0)
                )
                FROM fact_order_event f2
                WHERE f2.status = 'placed'
                  AND f2.price IS NOT NULL
                  AND f2.discount_pct IS NOT NULL
            ),
            0
        ),
        2
    ) AS sales_contribution_pct
FROM fact_order_event f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
  AND f.discount_pct IS NOT NULL
GROUP BY p.category
ORDER BY net_sales DESC;

```Query 1 calculates contribution across fact records with valid price and discount values; it does not assume missing discounts are zero.```

-- QUERY 2: Regional sales performance
SELECT
    r.state,
    r.zone,
    COUNT(f.fact_id) AS placed_orders,
    ROUND(SUM(f.price), 2) AS gross_sales,
    ROUND(AVG(f.price), 2) AS average_order_value
FROM fact_order_event f
INNER JOIN dim_region r
    ON f.region_key = r.region_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
GROUP BY r.state, r.zone
ORDER BY gross_sales DESC;


-- QUERY 3: Product-level sales performance
SELECT
    p.product_key,
    p.product_name,
    p.category,
    COUNT(f.fact_id) AS placed_orders,
    ROUND(SUM(f.price), 2) AS gross_sales,
    ROUND(AVG(f.price), 2) AS average_order_value
FROM fact_order_event f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
GROUP BY
    p.product_key,
    p.product_name,
    p.category
ORDER BY gross_sales DESC;


-- QUERY 4: Analyse sales across discount categories
SELECT
    CASE
        WHEN discount_pct < 10 THEN 'Low Discount'
        WHEN discount_pct < 30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_category,
    COUNT(*) AS placed_orders,
    ROUND(SUM(price), 2) AS gross_sales,
    ROUND(
        SUM(price * (1 - discount_pct / 100.0)),
        2
    ) AS estimated_net_sales,
    ROUND(AVG(discount_pct), 2) AS average_discount_pct
FROM fact_order_event
WHERE status = 'placed'
  AND price IS NOT NULL
  AND discount_pct IS NOT NULL
GROUP BY
    CASE
        WHEN discount_pct < 10 THEN 'Low Discount'
        WHEN discount_pct < 30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END
ORDER BY estimated_net_sales DESC;


-- QUERY 5: Monthly gross merchandise value (GMV)
SELECT
    strftime('%Y-%m', event_date) AS sales_month,
    COUNT(*) AS placed_orders,
    ROUND(SUM(price), 2) AS monthly_gmv,
    ROUND(AVG(price), 2) AS average_order_value
FROM fact_order_event
WHERE status = 'placed'
  AND price IS NOT NULL
  AND event_date IS NOT NULL
GROUP BY strftime('%Y-%m', event_date)
ORDER BY sales_month;


-- QUERY 6: Monthly sales performance by product category
SELECT
    strftime('%Y-%m', f.event_date) AS sales_month,
    p.category,
    COUNT(f.fact_id) AS placed_orders,
    ROUND(SUM(f.price), 2) AS gross_sales
FROM fact_order_event f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
  AND f.event_date IS NOT NULL
GROUP BY
    strftime('%Y-%m', f.event_date),
    p.category
ORDER BY sales_month, gross_sales DESC;


-- QUERY 7: Monthly cancellation trends
SELECT
    strftime('%Y-%m', event_date) AS sales_month,
    COUNT(*) AS total_records,
    SUM(CASE WHEN status = 'placed' THEN 1 ELSE 0 END)
        AS placed_orders,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END)
        AS cancelled_orders,
    ROUND(
        100.0 *
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) /
        NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_percentage
FROM fact_order_event
WHERE event_date IS NOT NULL
GROUP BY strftime('%Y-%m', event_date)
ORDER BY sales_month;


-- QUERY 8: Validate JOIN record counts and check for join fan-out
SELECT
    'Fact table' AS stage,
    COUNT(*) AS record_count
FROM fact_order_event

UNION ALL

SELECT
    'After product LEFT JOIN',
    COUNT(*)
FROM fact_order_event f
LEFT JOIN dim_product p
    ON f.product_key = p.product_key

UNION ALL

SELECT
    'After region LEFT JOIN',
    COUNT(*)
FROM fact_order_event f
LEFT JOIN dim_region r
    ON f.region_key = r.region_key

UNION ALL

SELECT
    'After both LEFT JOINs',
    COUNT(*)
FROM fact_order_event f
LEFT JOIN dim_product p
    ON f.product_key = p.product_key
LEFT JOIN dim_region r
    ON f.region_key = r.region_key;


-- QUERY 9: Daily order volume
SELECT
    event_date,
    COUNT(*) AS placed_orders
FROM fact_order_event
WHERE status = 'placed'
  AND event_date IS NOT NULL
GROUP BY event_date
ORDER BY event_date;
```



