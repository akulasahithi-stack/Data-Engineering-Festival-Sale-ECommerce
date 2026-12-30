# WEEK 3 – ADVANCED SQL ANALYTICS
## Festive-Sale E-commerce Analytics

**Course:** D2 – Data Engineering: SQL, Warehousing & Pipelines  
**Module:** Module 2 – Window Functions and CTEs  
**Group:** 14

## Objective

The objective of Week 3 is to apply advanced SQL techniques to analyse festive-sale transaction data. Common Table Expressions (CTEs) and Window Functions are used to identify cumulative trends, rankings, category contributions, regional performance and changes in sales activity.

---

## Query 1: Daily Cumulative Orders

**Business question:** How do placed orders accumulate throughout the festive-sale period?

**Concepts:** CTE, SUM(), OVER(), ROWS.

```sql
WITH daily_orders AS (
    SELECT
        event_date,
        COUNT(*) AS placed_orders
    FROM fact_order_event
    WHERE status = 'placed'
    GROUP BY event_date
)
SELECT
    event_date,
    placed_orders,
    SUM(placed_orders) OVER (
        ORDER BY event_date
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_orders
FROM daily_orders
ORDER BY event_date;
```

**Business interpretation:** Shows daily order activity and cumulative transaction growth during the sale.

## Query 2: Daily Sales Running Total

**Business question:** How does cumulative net sales value change throughout the sale?

**Concepts:** CTE, SUM() OVER().

```sql
WITH daily_sales AS (
    SELECT
        event_date,
        SUM(price * (1 - discount_pct / 100.0)) AS net_sales
    FROM fact_order_event
    WHERE status = 'placed'
      AND price IS NOT NULL
      AND discount_pct IS NOT NULL
    GROUP BY event_date
)
SELECT
    event_date,
    ROUND(net_sales::numeric, 2) AS daily_net_sales,
    ROUND(
        SUM(net_sales) OVER (
            ORDER BY event_date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )::numeric, 2
    ) AS cumulative_net_sales
FROM daily_sales
ORDER BY event_date;
```

**Business interpretation:** Tracks the accumulation of estimated sales value after discounts.

## Query 3: Rank Product Categories by Net Sales

**Business question:** Which product categories perform best in terms of net sales?

**Concepts:** RANK(), OVER(), PARTITION-free ranking.

```sql
WITH category_sales AS (
    SELECT
        p.category,
        SUM(
            f.price * (1 - f.discount_pct / 100.0)
        ) AS net_sales
    FROM fact_order_event f
    JOIN dim_product p
        ON f.product_key = p.product_key
    WHERE f.status = 'placed'
      AND f.price IS NOT NULL
      AND f.discount_pct IS NOT NULL
    GROUP BY p.category
)
SELECT
    category,
    ROUND(net_sales::numeric, 2) AS net_sales,
    RANK() OVER (
        ORDER BY net_sales DESC
    ) AS sales_rank
FROM category_sales
ORDER BY sales_rank;
```

**Business interpretation:** Ranks product categories according to their estimated net sales contribution.

## Query 4: Top Products Within Each Category

**Business question:** Which products have the highest transaction value within each category?

**Concepts:** ROW_NUMBER(), PARTITION BY.

```sql
WITH product_sales AS (
    SELECT
        p.category,
        p.product_name,
        SUM(
            f.price * (1 - f.discount_pct / 100.0)
        ) AS net_sales
    FROM fact_order_event f
    JOIN dim_product p
        ON f.product_key = p.product_key
    WHERE f.status = 'placed'
      AND f.price IS NOT NULL
      AND f.discount_pct IS NOT NULL
    GROUP BY p.category, p.product_name
),
ranked_products AS (
    SELECT
        category,
        product_name,
        net_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY net_sales DESC
        ) AS product_rank
    FROM product_sales
)
SELECT
    category,
    product_name,
    ROUND(net_sales::numeric, 2) AS net_sales,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY category, product_rank;
```

**Business interpretation:** Identifies the three strongest products in each category by estimated net sales.

## Query 5: Compare Daily Orders With the Previous Day

**Business question:** How has the number of placed orders changed compared with the previous day?

**Concepts:** LAG(), OVER().

```sql
WITH daily_orders AS (
    SELECT
        event_date,
        COUNT(*) AS placed_orders
    FROM fact_order_event
    WHERE status = 'placed'
    GROUP BY event_date
)
SELECT
    event_date,
    placed_orders,
    LAG(placed_orders) OVER (
        ORDER BY event_date
    ) AS previous_day_orders,
    placed_orders -
    LAG(placed_orders) OVER (
        ORDER BY event_date
    ) AS order_change
FROM daily_orders
ORDER BY event_date;
```

**Business interpretation:** Shows whether daily order volumes increased or decreased compared with the previous recorded sale date.

## Query 6: Three-Day Moving Average of Orders

**Business question:** What is the short-term trend in daily placed orders?

**Concepts:** AVG(), ROWS, OVER().

```sql
WITH daily_orders AS (
    SELECT
        event_date,
        COUNT(*) AS placed_orders
    FROM fact_order_event
    WHERE status = 'placed'
    GROUP BY event_date
)
SELECT
    event_date,
    placed_orders,
    ROUND(
        AVG(placed_orders) OVER (
            ORDER BY event_date
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS three_day_moving_average
FROM daily_orders
ORDER BY event_date;
```

**Business interpretation:** Smooths daily fluctuations and helps identify the underlying order trend across the sale period. The calculation uses the current and previous two recorded transaction dates.

## Query 7: Category Contribution to Total Sales

**Business question:** What percentage of total net sales does each category contribute?

**Concepts:** SUM() OVER().

```sql
WITH category_sales AS (
    SELECT
        p.category,
        SUM(
            f.price * (1 - f.discount_pct / 100.0)
        ) AS net_sales
    FROM fact_order_event f
    JOIN dim_product p
        ON f.product_key = p.product_key
    WHERE f.status = 'placed'
      AND f.price IS NOT NULL
      AND f.discount_pct IS NOT NULL
    GROUP BY p.category
)
SELECT
    category,
    ROUND(net_sales::numeric, 2) AS net_sales,
    ROUND(
        100.0 * net_sales /
        NULLIF(SUM(net_sales) OVER (), 0),
        2
    ) AS sales_contribution_percentage
FROM category_sales
ORDER BY sales_contribution_percentage DESC;
```

**Business interpretation:** Measures each category's share of total estimated net sales.

## Query 8: Rank Regions by Cancellation Rate

**Business question:** Which regions have the highest cancellation rates?

**Concepts:** CTE, RANK(), OVER().

```sql
WITH regional_cancellations AS (
    SELECT
        r.state,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (
            WHERE f.status = 'cancelled'
        ) AS cancelled_orders,
        100.0 * COUNT(*) FILTER (
            WHERE f.status = 'cancelled'
        ) / NULLIF(COUNT(*), 0) AS cancellation_rate
    FROM fact_order_event f
    JOIN dim_region r
        ON f.region_key = r.region_key
    GROUP BY r.state
)
SELECT
    state,
    total_orders,
    cancelled_orders,
    ROUND(cancellation_rate::numeric, 2) AS cancellation_percentage,
    RANK() OVER (
        ORDER BY cancellation_rate DESC
    ) AS cancellation_rank
FROM regional_cancellations
ORDER BY cancellation_rank;
```

**Business interpretation:** Ranks states according to cancellation percentage to identify regions that may require further operational investigation.

## Query 9: Transactions Above Average Order Value

**Business question:** Which placed transactions have prices higher than the overall average placed transaction price?

**Concepts:** CTE, AVG().

```sql
WITH average_value AS (
    SELECT
        AVG(price) AS avg_price
    FROM fact_order_event
    WHERE status = 'placed'
      AND price IS NOT NULL
)
SELECT
    f.fact_id,
    f.event_date,
    f.price,
    ROUND(a.avg_price::numeric, 2) AS average_price
FROM fact_order_event f
CROSS JOIN average_value a
WHERE f.status = 'placed'
  AND f.price > a.avg_price
ORDER BY f.price DESC;
```

**Business interpretation:** Identifies transactions above the average recorded price, which can help investigate higher-value purchases.

## Query 10: Cumulative Sales Contribution by Category

**Business question:** How much of total net sales is contributed cumulatively by the highest-performing categories?

**Concepts:** CTE, SUM() OVER(), window frame.

```sql
WITH category_sales AS (
    SELECT
        p.category,
        SUM(
            f.price * (1 - f.discount_pct / 100.0)
        ) AS net_sales
    FROM fact_order_event f
    JOIN dim_product p
        ON f.product_key = p.product_key
    WHERE f.status = 'placed'
      AND f.price IS NOT NULL
      AND f.discount_pct IS NOT NULL
    GROUP BY p.category
),
category_contribution AS (
    SELECT
        category,
        net_sales,
        100.0 * net_sales /
        NULLIF(SUM(net_sales) OVER (), 0) AS contribution_pct
    FROM category_sales
)
SELECT
    category,
    ROUND(net_sales::numeric, 2) AS net_sales,
    ROUND(contribution_pct::numeric, 2) AS
