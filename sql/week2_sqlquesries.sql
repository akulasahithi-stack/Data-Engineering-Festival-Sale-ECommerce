## week2 SQL Analysis queries

The following SQL analyses are executed in the LIVE SANDBOX database.

### Query 1: Total Transaction Records

```sql
SELECT COUNT(*) AS total_records
FROM fact_order_event;
```

**Purpose:** Measures the size of the transaction dataset.

### Query 2: Order Status Distribution

```sql
SELECT
    status,
    COUNT(*) AS total_orders
FROM fact_order_event
GROUP BY status;
```

**Purpose:** Compares placed and cancelled orders.

### Query 3: Highest-Value Orders

```sql
SELECT fact_id, event_date, price, discount_pct
FROM fact_order_event
WHERE price IS NOT NULL
ORDER BY price DESC
LIMIT 10;
```

**Purpose:** Identifies high-value transactions.

### Query 4: Category-Wise Order Count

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

**Purpose:** Identifies categories with higher transaction volumes.

### Query 5: Regional Order Distribution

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

**Purpose:** Understands the geographical distribution of orders.

### Query 6: Average Order Value

```sql
SELECT
    ROUND(AVG(price)::numeric, 2) AS average_order_value
FROM fact_order_event
WHERE status = 'placed'
AND price IS NOT NULL;
```

**Purpose:** Estimates the average recorded price of placed transactions.

### Query 7: Category-Wise Net Sales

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

**Purpose:** Compares estimated sales values after discounts across product categories.

### Query 8: Regional Cancellation Rate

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

**Purpose:** Identifies states with higher cancellation percentages.
