-- ============================================================
-- SALES ANALYTIC SYSTEM
-- DATA GENERATION
-- ============================================================


-- ============================================================
-- 1. CUSTOMERS
-- ============================================================

INSERT INTO customers (
    name,
    city,
    segment,
    state,
    region
)
SELECT
    'Customer ' || LPAD(gs::text, 3, '0') AS name,

    city,

    CASE
        WHEN gs <= 100 THEN 'Premium'
        WHEN gs <= 300 THEN 'Regular'
        WHEN gs <= 425 THEN 'Occasional'
        ELSE 'New'
    END AS segment,

    state,
    region

FROM generate_series(1, 500) AS gs

CROSS JOIN LATERAL (
    SELECT
        CASE
            WHEN gs % 5 = 1 THEN 'Delhi'
            WHEN gs % 5 = 2 THEN 'Mumbai'
            WHEN gs % 5 = 3 THEN 'Bangalore'
            WHEN gs % 5 = 4 THEN 'Chennai'
            ELSE 'Kolkata'
        END AS city,

        CASE
            WHEN gs % 5 = 1 THEN 'Delhi'
            WHEN gs % 5 = 2 THEN 'Maharashtra'
            WHEN gs % 5 = 3 THEN 'Karnataka'
            WHEN gs % 5 = 4 THEN 'Tamil Nadu'
            ELSE 'West Bengal'
        END AS state,

        CASE
            WHEN gs % 5 = 1 THEN 'North'
            WHEN gs % 5 = 2 THEN 'West'
            WHEN gs % 5 = 3 THEN 'South'
            WHEN gs % 5 = 4 THEN 'South'
            ELSE 'East'
        END AS region
) location;


-- ============================================================
-- 2. PRODUCTS
-- ============================================================

INSERT INTO products (
    name,
    category,
    price,
    cost_price,
    stock_quantity
)
SELECT
    category || ' Product ' || gs AS name,

    category,

    ROUND(
        (
            CASE category
                WHEN 'Electronics'
                    THEN 15000 + random() * 85000

                WHEN 'Fashion'
                    THEN 800 + random() * 7000

                WHEN 'Home & Kitchen'
                    THEN 500 + random() * 12000

                WHEN 'Beauty'
                    THEN 300 + random() * 5000

                WHEN 'Sports'
                    THEN 500 + random() * 10000

                WHEN 'Accessories'
                    THEN 200 + random() * 5000
            END
        )::numeric,
        2
    ) AS price,

    0 AS cost_price,

    (20 + random() * 180)::int AS stock_quantity

FROM generate_series(1, 75) AS gs

CROSS JOIN LATERAL (
    SELECT
        CASE
            WHEN gs <= 12 THEN 'Electronics'
            WHEN gs <= 25 THEN 'Fashion'
            WHEN gs <= 38 THEN 'Home & Kitchen'
            WHEN gs <= 50 THEN 'Beauty'
            WHEN gs <= 63 THEN 'Sports'
            ELSE 'Accessories'
        END AS category
) c;


-- ============================================================
-- 2.1 PRODUCT COST PRICE
-- ============================================================

UPDATE products
SET cost_price =
    ROUND(
        price *
        CASE category
            WHEN 'Electronics' THEN 0.82
            WHEN 'Fashion' THEN 0.55
            WHEN 'Home & Kitchen' THEN 0.65
            WHEN 'Beauty' THEN 0.60
            WHEN 'Sports' THEN 0.62
            WHEN 'Accessories' THEN 0.50
        END,
        2
    );


-- ============================================================
-- 3. ORDERS
-- ============================================================

INSERT INTO orders (
    customer_id,
    order_date,
    order_status,
    payment_method,
    shipping_cost
)
SELECT
    floor(random() * 500 + 1)::int AS customer_id,

    DATE '2023-01-01'
    + floor(
        random() *
        (
            DATE '2025-12-31'
            - DATE '2023-01-01'
            + 1
        )
    )::int AS order_date,

    CASE
        WHEN r < 0.90 THEN 'Completed'
        WHEN r < 0.96 THEN 'Returned'
        ELSE 'Cancelled'
    END AS order_status,

    (
        ARRAY[
            'UPI',
            'Credit Card',
            'Debit Card',
            'Net Banking'
        ]
    )[floor(random() * 4 + 1)::int] AS payment_method,

    CASE
        WHEN random() < 0.50 THEN 100
        WHEN random() < 0.85 THEN 200
        ELSE 500
    END::numeric AS shipping_cost

FROM generate_series(1, 5000) AS gs

CROSS JOIN LATERAL (
    SELECT random() AS r
) status_random;


-- ============================================================
-- 4. ORDER ITEMS
-- ============================================================

-- Exactly 3 products per order
-- 5,000 orders × 3 items = 15,000 order items

INSERT INTO order_items (
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_percent
)
SELECT
    o.order_id,

    ((o.order_id - 1) * 3 + item_no - 1) % 75 + 1
        AS product_id,

    floor(random() * 4 + 1)::int
        AS quantity,

    p.price
        AS unit_price,

    CASE
        WHEN random() < 0.55 THEN 0
        WHEN random() < 0.75 THEN 5
        WHEN random() < 0.90 THEN 10
        WHEN random() < 0.97 THEN 15
        ELSE 20
    END AS discount_percent

FROM orders o

CROSS JOIN generate_series(1, 3) AS item_no

JOIN products p
    ON p.product_id =
       ((o.order_id - 1) * 3 + item_no - 1) % 75 + 1;