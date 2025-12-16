-- Example SQL Queries for Orders, Products, and Currencies

-- 1. Get all orders with product and currency names (JOIN)
SELECT 
    o.id AS order_id,
    p.product_name,
    c.currency_name
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id;

-- 2. Count orders per product
SELECT 
    p.product_name,
    COUNT(o.id) AS order_count
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
GROUP BY p.id, p.product_name
ORDER BY order_count DESC;

-- 3. Count orders per currency
SELECT 
    c.currency_name,
    COUNT(o.id) AS order_count
FROM currencies c
LEFT JOIN orders o ON c.id = o.currency_id
GROUP BY c.id, c.currency_name
ORDER BY order_count DESC;

-- 4. Get products that have orders in a specific currency
SELECT DISTINCT
    p.id,
    p.product_name
FROM products p
INNER JOIN orders o ON p.id = o.product_id
INNER JOIN currencies c ON o.currency_id = c.id
WHERE c.currency_name = 'USD';  -- Replace with desired currency

-- 5. Get all orders for a specific product
SELECT 
    o.id AS order_id,
    c.currency_name
FROM orders o
INNER JOIN currencies c ON o.currency_id = c.id
WHERE o.product_id = 1;  -- Replace with desired product_id

-- 6. Find products with no orders
SELECT 
    p.id,
    p.product_name
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
WHERE o.id IS NULL;

-- 7. Get order statistics by currency and product
SELECT 
    c.currency_name,
    p.product_name,
    COUNT(o.id) AS order_count
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id
GROUP BY c.currency_name, p.product_name
ORDER BY c.currency_name, order_count DESC;

-- 8. Get the most popular product (by order count)
SELECT 
    p.product_name,
    COUNT(o.id) AS order_count
FROM products p
INNER JOIN orders o ON p.id = o.product_id
GROUP BY p.id, p.product_name
ORDER BY order_count DESC
LIMIT 1;

-- 9. Get all currencies used in orders
SELECT DISTINCT
    c.id,
    c.currency_name
FROM currencies c
INNER JOIN orders o ON c.id = o.currency_id;

-- 10. Get orders with product and currency details (with NULL handling)
SELECT 
    o.id AS order_id,
    COALESCE(p.product_name, 'Unknown Product') AS product_name,
    COALESCE(c.currency_name, 'Unknown Currency') AS currency_name
FROM orders o
LEFT JOIN products p ON o.product_id = p.id
LEFT JOIN currencies c ON o.currency_id = c.id;

-- ============================================================================
-- ADVANCED QUERIES: Complex SQL Patterns
-- ============================================================================

-- ============================================================================
-- COMMON TABLE EXPRESSIONS (CTEs)
-- ============================================================================

-- 11. Simple CTE: Calculate order statistics per product
WITH product_stats AS (
    SELECT 
        p.id AS product_id,
        p.product_name,
        COUNT(o.id) AS order_count
    FROM products p
    LEFT JOIN orders o ON p.id = o.product_id
    GROUP BY p.id, p.product_name
)
SELECT 
    product_name,
    order_count,
    CASE 
        WHEN order_count = 0 THEN 'No orders'
        WHEN order_count <= 2 THEN 'Low'
        WHEN order_count <= 5 THEN 'Medium'
        ELSE 'High'
    END AS popularity_level
FROM product_stats
ORDER BY order_count DESC;

-- 12. Multi-level CTE: Calculate statistics with multiple transformations
WITH order_details AS (
    SELECT 
        o.id AS order_id,
        p.product_name,
        c.currency_name
    FROM orders o
    INNER JOIN products p ON o.product_id = p.id
    INNER JOIN currencies c ON o.currency_id = c.id
),
currency_stats AS (
    SELECT 
        currency_name,
        COUNT(*) AS total_orders,
        COUNT(DISTINCT product_name) AS unique_products
    FROM order_details
    GROUP BY currency_name
),
product_stats AS (
    SELECT 
        product_name,
        COUNT(*) AS total_orders,
        COUNT(DISTINCT currency_name) AS unique_currencies
    FROM order_details
    GROUP BY product_name
)
SELECT 
    'Currency Statistics' AS report_type,
    currency_name AS name,
    total_orders,
    unique_products AS unique_items
FROM currency_stats
UNION ALL
SELECT 
    'Product Statistics' AS report_type,
    product_name AS name,
    total_orders,
    unique_currencies AS unique_items
FROM product_stats
ORDER BY report_type, total_orders DESC;

-- 13. CTE Chain: Step-by-step data transformation
WITH base_orders AS (
    SELECT 
        o.id,
        o.product_id,
        o.currency_id,
        p.product_name,
        c.currency_name
    FROM orders o
    INNER JOIN products p ON o.product_id = p.id
    INNER JOIN currencies c ON o.currency_id = c.id
),
product_totals AS (
    SELECT 
        product_id,
        product_name,
        COUNT(*) AS order_count
    FROM base_orders
    GROUP BY product_id, product_name
),
currency_totals AS (
    SELECT 
        currency_id,
        currency_name,
        COUNT(*) AS order_count
    FROM base_orders
    GROUP BY currency_id, currency_name
)
SELECT 
    pt.product_name,
    pt.order_count AS product_orders,
    ct.currency_name,
    ct.order_count AS currency_orders,
    (pt.order_count + ct.order_count) AS combined_count
FROM product_totals pt
CROSS JOIN currency_totals ct
ORDER BY combined_count DESC;

-- ============================================================================
-- WINDOW FUNCTIONS
-- ============================================================================

-- 14. ROW_NUMBER: Rank orders within each product
SELECT 
    o.id AS order_id,
    p.product_name,
    c.currency_name,
    ROW_NUMBER() OVER (PARTITION BY o.product_id ORDER BY o.id) AS order_rank
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id
ORDER BY p.product_name, order_rank;

-- 15. RANK and DENSE_RANK: Rank products by order count
SELECT 
    p.product_name,
    COUNT(o.id) AS order_count,
    RANK() OVER (ORDER BY COUNT(o.id) DESC) AS rank_by_orders,
    DENSE_RANK() OVER (ORDER BY COUNT(o.id) DESC) AS dense_rank_by_orders
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
GROUP BY p.id, p.product_name
ORDER BY order_count DESC;

-- 16. Running totals using SUM() OVER()
SELECT 
    o.id AS order_id,
    p.product_name,
    c.currency_name,
    COUNT(*) OVER (PARTITION BY o.product_id) AS total_orders_for_product,
    COUNT(*) OVER (PARTITION BY o.currency_id) AS total_orders_for_currency,
    COUNT(*) OVER () AS total_orders_all
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id
ORDER BY o.id;

-- 17. PERCENT_RANK and CUME_DIST: Statistical distribution of orders
SELECT 
    p.product_name,
    COUNT(o.id) AS order_count,
    PERCENT_RANK() OVER (ORDER BY COUNT(o.id)) AS percent_rank,
    CUME_DIST() OVER (ORDER BY COUNT(o.id)) AS cumulative_distribution
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
GROUP BY p.id, p.product_name
ORDER BY order_count DESC;

-- 18. Window functions with multiple partitions
SELECT 
    c.currency_name,
    p.product_name,
    COUNT(o.id) AS order_count,
    ROW_NUMBER() OVER (PARTITION BY c.currency_name ORDER BY COUNT(o.id) DESC) AS rank_in_currency,
    ROW_NUMBER() OVER (PARTITION BY p.product_name ORDER BY COUNT(o.id) DESC) AS rank_in_product
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id
GROUP BY c.currency_name, p.product_name
ORDER BY c.currency_name, order_count DESC;

-- ============================================================================
-- SUBQUERIES
-- ============================================================================

-- 19. Correlated subquery: Find products with above-average order counts
SELECT 
    p.id,
    p.product_name,
    (SELECT COUNT(*) FROM orders o WHERE o.product_id = p.id) AS order_count
FROM products p
WHERE (SELECT COUNT(*) FROM orders o WHERE o.product_id = p.id) > 
      (SELECT AVG(product_order_count) 
       FROM (SELECT COUNT(*) AS product_order_count 
             FROM orders 
             GROUP BY product_id) AS avg_orders)
ORDER BY order_count DESC;

-- 20. EXISTS: Find currencies that have orders for all products
SELECT 
    c.id,
    c.currency_name
FROM currencies c
WHERE NOT EXISTS (
    SELECT 1
    FROM products p
    WHERE NOT EXISTS (
        SELECT 1
        FROM orders o
        WHERE o.currency_id = c.id 
        AND o.product_id = p.id
    )
);

-- 21. NOT EXISTS: Find products that don't have orders in a specific currency
SELECT 
    p.id,
    p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    INNER JOIN currencies c ON o.currency_id = c.id
    WHERE o.product_id = p.id 
    AND c.currency_name = 'USD'  -- Replace with desired currency
);

-- 22. Scalar subquery in SELECT: Add aggregate statistics to each row
SELECT 
    o.id AS order_id,
    p.product_name,
    c.currency_name,
    (SELECT COUNT(*) FROM orders o2 WHERE o2.product_id = o.product_id) AS total_orders_for_product,
    (SELECT COUNT(*) FROM orders o3 WHERE o3.currency_id = o.currency_id) AS total_orders_for_currency
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id
ORDER BY o.id;

-- 23. IN with subquery: Products that have orders in multiple currencies
SELECT 
    p.id,
    p.product_name,
    COUNT(DISTINCT o.currency_id) AS currency_count
FROM products p
INNER JOIN orders o ON p.id = o.product_id
WHERE p.id IN (
    SELECT product_id
    FROM orders
    GROUP BY product_id
    HAVING COUNT(DISTINCT currency_id) > 1
)
GROUP BY p.id, p.product_name
ORDER BY currency_count DESC;

-- 24. Derived table (subquery in FROM): Complex aggregation with subquery
SELECT 
    currency_stats.currency_name,
    currency_stats.total_orders,
    currency_stats.unique_products,
    ROUND(currency_stats.total_orders * 100.0 / 
          (SELECT COUNT(*) FROM orders), 2) AS percentage_of_all_orders
FROM (
    SELECT 
        c.currency_name,
        COUNT(o.id) AS total_orders,
        COUNT(DISTINCT o.product_id) AS unique_products
    FROM currencies c
    LEFT JOIN orders o ON c.id = o.currency_id
    GROUP BY c.id, c.currency_name
) AS currency_stats
ORDER BY total_orders DESC;

-- ============================================================================
-- ADVANCED AGGREGATIONS
-- ============================================================================

-- 25. HAVING clause: Filter groups after aggregation
SELECT 
    p.product_name,
    COUNT(o.id) AS order_count
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
GROUP BY p.id, p.product_name
HAVING COUNT(o.id) >= 2  -- Only products with 2 or more orders
ORDER BY order_count DESC;

-- 26. Conditional aggregation with CASE: Count orders by currency type
SELECT 
    p.product_name,
    COUNT(CASE WHEN c.currency_name = 'USD' THEN 1 END) AS usd_orders,
    COUNT(CASE WHEN c.currency_name = 'EUR' THEN 1 END) AS eur_orders,
    COUNT(CASE WHEN c.currency_name NOT IN ('USD', 'EUR') THEN 1 END) AS other_currency_orders,
    COUNT(o.id) AS total_orders
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
LEFT JOIN currencies c ON o.currency_id = c.id
GROUP BY p.id, p.product_name
ORDER BY total_orders DESC;

-- 27. Multiple aggregation levels with CASE
SELECT 
    c.currency_name,
    COUNT(DISTINCT o.product_id) AS unique_products,
    COUNT(o.id) AS total_orders,
    COUNT(DISTINCT CASE WHEN o.product_id IN (
        SELECT product_id 
        FROM orders 
        GROUP BY product_id 
        HAVING COUNT(*) >= 2
    ) THEN o.product_id END) AS products_with_multiple_orders
FROM currencies c
LEFT JOIN orders o ON c.id = o.currency_id
GROUP BY c.id, c.currency_name
HAVING COUNT(o.id) > 0
ORDER BY total_orders DESC;

-- 28. Aggregation with FILTER clause (PostgreSQL syntax, comment if using SQLite)
-- SELECT 
--     p.product_name,
--     COUNT(*) FILTER (WHERE c.currency_name = 'USD') AS usd_orders,
--     COUNT(*) FILTER (WHERE c.currency_name = 'EUR') AS eur_orders,
--     COUNT(*) AS total_orders
-- FROM products p
-- LEFT JOIN orders o ON p.id = o.product_id
-- LEFT JOIN currencies c ON o.currency_id = c.id
-- GROUP BY p.id, p.product_name
-- ORDER BY total_orders DESC;

-- 29. Nested aggregations: Products with their most used currency
SELECT 
    p.product_name,
    MAX(currency_usage.currency_name) AS most_used_currency,
    MAX(currency_usage.order_count) AS orders_in_most_used_currency
FROM products p
INNER JOIN (
    SELECT 
        o.product_id,
        c.currency_name,
        COUNT(*) AS order_count
    FROM orders o
    INNER JOIN currencies c ON o.currency_id = c.id
    GROUP BY o.product_id, c.currency_name
) AS currency_usage ON p.id = currency_usage.product_id
WHERE currency_usage.order_count = (
    SELECT MAX(order_count)
    FROM (
        SELECT 
            o2.product_id,
            COUNT(*) AS order_count
        FROM orders o2
        WHERE o2.product_id = currency_usage.product_id
        GROUP BY o2.currency_id
    )
)
GROUP BY p.id, p.product_name;

-- ============================================================================
-- SET OPERATIONS
-- ============================================================================

-- 30. UNION: Combine products and currencies in a single list
SELECT 
    'Product' AS item_type,
    id,
    product_name AS item_name
FROM products
UNION
SELECT 
    'Currency' AS item_type,
    id,
    currency_name AS item_name
FROM currencies
ORDER BY item_type, item_name;

-- 31. UNION ALL: All orders with product names and currency names (with duplicates)
SELECT 
    'Product' AS source,
    CAST(product_id AS TEXT) AS identifier,
    (SELECT product_name FROM products WHERE id = product_id) AS name
FROM orders
UNION ALL
SELECT 
    'Currency' AS source,
    CAST(currency_id AS TEXT) AS identifier,
    (SELECT currency_name FROM currencies WHERE id = currency_id) AS name
FROM orders
ORDER BY source, identifier;

-- 32. INTERSECT: Products that have orders in both USD and EUR
SELECT p.id, p.product_name
FROM products p
INNER JOIN orders o1 ON p.id = o1.product_id
INNER JOIN currencies c1 ON o1.currency_id = c1.id
WHERE c1.currency_name = 'USD'
INTERSECT
SELECT p.id, p.product_name
FROM products p
INNER JOIN orders o2 ON p.id = o2.product_id
INNER JOIN currencies c2 ON o2.currency_id = c2.id
WHERE c2.currency_name = 'EUR';

-- 33. EXCEPT: Products that have orders in USD but not in EUR
SELECT p.id, p.product_name
FROM products p
INNER JOIN orders o1 ON p.id = o1.product_id
INNER JOIN currencies c1 ON o1.currency_id = c1.id
WHERE c1.currency_name = 'USD'
EXCEPT
SELECT p.id, p.product_name
FROM products p
INNER JOIN orders o2 ON p.id = o2.product_id
INNER JOIN currencies c2 ON o2.currency_id = c2.id
WHERE c2.currency_name = 'EUR';

-- ============================================================================
-- ADVANCED JOIN PATTERNS
-- ============================================================================

-- 34. JOIN with subquery: Join orders with aggregated product statistics
SELECT 
    o.id AS order_id,
    o.product_id,
    p.product_name,
    c.currency_name,
    product_stats.total_orders_for_product
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id
INNER JOIN (
    SELECT 
        product_id,
        COUNT(*) AS total_orders_for_product
    FROM orders
    GROUP BY product_id
) AS product_stats ON o.product_id = product_stats.product_id
ORDER BY o.id;

-- 35. Multiple JOIN conditions: Complex filtering with multiple criteria
SELECT 
    o.id AS order_id,
    p.product_name,
    c.currency_name
FROM orders o
INNER JOIN products p ON o.product_id = p.id 
    AND p.id IN (SELECT product_id FROM orders GROUP BY product_id HAVING COUNT(*) >= 2)
INNER JOIN currencies c ON o.currency_id = c.id
    AND c.id IN (SELECT currency_id FROM orders GROUP BY currency_id HAVING COUNT(*) >= 2)
ORDER BY o.id;

