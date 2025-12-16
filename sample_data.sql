-- Sample Data for Testing

-- Insert sample currencies
INSERT INTO currencies (currency_name) VALUES
    ('USD'),
    ('EUR'),
    ('GBP'),
    ('JPY'),
    ('CAD');

-- Insert sample products
INSERT INTO products (product_name) VALUES
    ('Laptop'),
    ('Smartphone'),
    ('Tablet'),
    ('Headphones'),
    ('Keyboard');

-- Insert sample orders
INSERT INTO orders (product_id, currency_id) VALUES
    (1, 1),  -- Laptop in USD
    (1, 2),  -- Laptop in EUR
    (2, 1),  -- Smartphone in USD
    (2, 1),  -- Smartphone in USD (duplicate)
    (3, 3),  -- Tablet in GBP
    (4, 1),  -- Headphones in USD
    (4, 2),  -- Headphones in EUR
    (5, 1);  -- Keyboard in USD

