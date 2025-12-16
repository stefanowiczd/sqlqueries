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

