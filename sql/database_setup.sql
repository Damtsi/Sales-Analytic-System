-- ============================================================
-- SALES ANALYTIC SYSTEM
-- DATABASE SETUP
-- ============================================================

-- ============================================================
-- 1. CUSTOMERS
-- ============================================================

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50),
    segment VARCHAR(30),
    state VARCHAR(50),
    region VARCHAR(30)
);


-- ============================================================
-- 2. PRODUCTS
-- ============================================================

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    price NUMERIC(10,2),
    cost_price NUMERIC(10,2),
    stock_quantity INT
);


-- ============================================================
-- 3. ORDERS
-- ============================================================

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    order_status VARCHAR(20),
    payment_method VARCHAR(30),
    shipping_cost NUMERIC(10,2)
);


-- ============================================================
-- 4. ORDER ITEMS
-- ============================================================

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    unit_price NUMERIC(10,2),
    discount_percent NUMERIC(5,2)
);