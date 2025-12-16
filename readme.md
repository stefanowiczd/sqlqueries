# SQL Queries Project

## Database Schema

### Table: orders
- `id` (Primary Key)
- `product_id` (Foreign Key → products.id)
- `currency_id` (Foreign Key → currencies.id)

### Table: products
- `id` (Primary Key)
- `product_name`

### Table: currencies
- `id` (Primary Key)
- `currency_name`

## Files

- **schema.sql** - Database schema with CREATE TABLE statements and indexes
- **queries.sql** - Example SQL queries demonstrating various operations
- **sample_data.sql** - Sample data for testing

## Common Queries

### Get all orders with product and currency names
```sql
SELECT 
    o.id AS order_id,
    p.product_name,
    c.currency_name
FROM orders o
INNER JOIN products p ON o.product_id = p.id
INNER JOIN currencies c ON o.currency_id = c.id;
```

### Count orders per product
```sql
SELECT 
    p.product_name,
    COUNT(o.id) AS order_count
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
GROUP BY p.id, p.product_name;
```

### Count orders per currency
```sql
SELECT 
    c.currency_name,
    COUNT(o.id) AS order_count
FROM currencies c
LEFT JOIN orders o ON c.id = o.currency_id
GROUP BY c.id, c.currency_name;
```
