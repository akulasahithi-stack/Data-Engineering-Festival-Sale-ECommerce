## week1 SQL Business Analysis Queries

The following SQL queries are designed to analyse festive-sale transaction data and answer important business questions. LIVE SANDBOX is used for database querying and analysis.

### Query 1: Total Number of Orders

**Business question:** How many transaction records are present in the dataset?

```sql
SELECT COUNT(*) AS total_orders
FROM fact_order_event;
```

**Purpose:** Establishes the overall transaction volume.

### Query 2: Highest-Value Orders

**Business question:** Which are the ten highest-value orders?

```sql
SELECT fact_id, event_date, price, discount_pct, status
FROM fact_order_event
WHERE price IS NOT NULL
ORDER BY price DESC
LIMIT 10;
```

**Purpose:** Identifies high-value transactions.

### Query 3: Order Status Distribution

**Business question:** How many orders are placed and cancelled?

```sql
SELECT
    status,
    COUNT(*) AS total_orders
FROM fact_order_event
GROUP BY status
ORDER BY total_orders DESC;
```

**Purpose:** Understands the distribution of order statuses.

### Query 4: Product Category Performance

**Business question:** Which product categories have the highest number of orders?

```sql
SELECT
    p.category,
    COUNT(*) AS total_orders
FROM fact_order_event f
JOIN dim_product p
    ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_orders DESC;
```

**Purpose:** Identifies categories generating higher transaction volumes.

### Query 5: Regional Order Distribution

**Business question:** Which states contribute the most orders?

```sql
SELECT
    r.state,
    COUNT(*) AS total_orders
FROM fact_order_event f
JOIN dim_region r
    ON f.region_key = r.region_key
GROUP BY r.state
ORDER BY total_orders DESC;
```

**Purpose:** Highlights geographical demand patterns.

### Query 6: Average Order Value by Category

**Business question:** Which product categories have the highest average order value?

```sql
SELECT
    p.category,
    ROUND(AVG(f.price)::numeric, 2) AS average_order_value
FROM fact_order_event f
JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
GROUP BY p.category
ORDER BY average_order_value DESC;
```

**Purpose:** Compares the average recorded transaction value across categories.

### Query 7: Category-Wise Sales Value

**Business question:** Which categories generate the highest net sales value after discounts?

```sql
SELECT
    p.category,
    ROUND(
        SUM(f.price * (1 - f.discount_pct / 100.0))::numeric,
        2
    ) AS net_sales
FROM fact_order_event f
JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
  AND f.price IS NOT NULL
  AND f.discount_pct IS NOT NULL
GROUP BY p.category
ORDER BY net_sales DESC;
```

**Purpose:** Estimates sales value after applying discounts to placed orders.

### Query 8: Regional Cancellation Analysis

**Business question:** Which states have higher order cancellation rates?

```sql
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
FROM fact_order_event f
JOIN dim_region r
    ON f.region_key = r.region_key
GROUP BY r.state
ORDER BY cancellation_percentage DESC;
```

**Purpose:** Helps identify regions with comparatively high cancellation rates.

### Query 9: Discount Classification Using CASE WHEN

**Business question:** How are orders distributed across discount categories?

```sql
SELECT
    CASE
        WHEN discount_pct < 10 THEN 'Low Discount'
        WHEN discount_pct < 30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_category,
    COUNT(*) AS total_orders
FROM fact_order_event
WHERE discount_pct IS NOT NULL
GROUP BY
    CASE
        WHEN discount_pct < 10 THEN 'Low Discount'
        WHEN discount_pct < 30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END
ORDER BY total_orders DESC;
```

**Purpose:** Groups transactions by discount levels to understand discount patterns.

### Query 10: Categories with More Than 100 Placed Orders

**Business question:** Which categories have more than 100 placed orders?

```sql
SELECT
    p.category,
    COUNT(*) AS placed_orders
FROM fact_order_event f
JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status = 'placed'
GROUP BY p.category
HAVING COUNT(*) > 100
ORDER BY placed_orders DESC;
```

**Purpose:** Identifies categories with substantial order volumes using the HAVING clause.

---

## SQL Concepts Covered

| SQL Concept |
|---|
| SELECT and COUNT| 
| WHERE |
| ORDER BY |
| LIMIT | |
| GROUP BY ||
| JOIN | 
| HAVING | 
| CASE WHEN ||
| Aggregate functions|
| NULL handling |
**Note:** Net sales is calculated as price × (1 − discount percentage / 100). This is an estimated transaction value after discount, not necessarily recognised revenue. The analysis excludes cancelled orders from sales calculations.
