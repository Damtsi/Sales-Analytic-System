-- ============================================================
-- SALES ANALYTIC SYSTEM
-- ANALYTICAL SQL
-- ============================================================

-- ============================================================
-- 1. ANALYTICAL VIEW
-- ============================================================

CREATE OR REPLACE VIEW sales_analysis AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    o.payment_method,
    o.shipping_cost,

    c.customer_id,
    c.name AS customer_name,
    c.city,
    c.state,
    c.region,
    c.segment,

    oi.order_item_id,
    oi.product_id,
    p.name AS product_name,
    p.category,

    oi.quantity,
    oi.unit_price,
    oi.discount_percent,
    p.cost_price,

    ROUND(
        (
            oi.quantity
            * oi.unit_price
            * (1 - oi.discount_percent / 100)
        )::numeric,
        2
    ) AS revenue,

    ROUND(
        (oi.quantity * p.cost_price)::numeric,
        2
    ) AS product_cost,

    ROUND(
        (
            oi.quantity
            * oi.unit_price
            * (1 - oi.discount_percent / 100)
            - oi.quantity * p.cost_price
        )::numeric,
        2
    ) AS profit

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id;

-- ============================================================
-- 2. DATA QUALITY CHECKS
-- ============================================================


-- ------------------------------------------------------------
-- 2.1 Orders without a valid customer
-- ------------------------------------------------------------

SELECT COUNT(*) AS orphan_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- ------------------------------------------------------------
-- 2.2 Order items without a valid order
-- ------------------------------------------------------------

SELECT COUNT(*) AS orphan_order_items
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ------------------------------------------------------------
-- 2.3 Order items without a valid product
-- ------------------------------------------------------------

SELECT COUNT(*) AS orphan_products
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- ============================================================
-- 2.4 MISSING VALUES — ORDERS
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer,
    COUNT(*) FILTER (WHERE order_date IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE order_status IS NULL) AS missing_status,
    COUNT(*) FILTER (WHERE payment_method IS NULL) AS missing_payment,
    COUNT(*) FILTER (WHERE shipping_cost IS NULL) AS missing_shipping
FROM orders;


-- ============================================================
-- 2.5 MISSING VALUES — ORDER ITEMS
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS missing_quantity,
    COUNT(*) FILTER (WHERE unit_price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE discount_percent IS NULL) AS missing_discount
FROM order_items;


-- ============================================================
-- 2.6 MISSING VALUES — CUSTOMERS
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE name IS NULL) AS missing_name,
    COUNT(*) FILTER (WHERE city IS NULL) AS missing_city,
    COUNT(*) FILTER (WHERE segment IS NULL) AS missing_segment,
    COUNT(*) FILTER (WHERE state IS NULL) AS missing_state,
    COUNT(*) FILTER (WHERE region IS NULL) AS missing_region
FROM customers;


-- ============================================================
-- 2.7 MISSING VALUES — PRODUCTS
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE name IS NULL) AS missing_name,
    COUNT(*) FILTER (WHERE category IS NULL) AS missing_category,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE cost_price IS NULL) AS missing_cost,
    COUNT(*) FILTER (WHERE stock_quantity IS NULL) AS missing_stock
FROM products;

-- ============================================================
-- 2.8 DATE RANGE CHECK
-- ============================================================

SELECT
    MIN(order_date) AS earliest_order,
    MAX(order_date) AS latest_order
FROM orders;


-- ============================================================
-- 2.9 INVALID QUANTITY CHECK
-- ============================================================

SELECT COUNT(*) AS invalid_quantity
FROM order_items
WHERE quantity <= 0;


-- ============================================================
-- 2.10 INVALID SELLING PRICE CHECK
-- ============================================================

SELECT COUNT(*) AS invalid_price
FROM order_items
WHERE unit_price <= 0;


-- ============================================================
-- 2.11 INVALID DISCOUNT CHECK
-- ============================================================

SELECT COUNT(*) AS invalid_discount
FROM order_items
WHERE discount_percent < 0
   OR discount_percent > 100;


-- ============================================================
-- 2.12 COST GREATER THAN SELLING PRICE
-- ============================================================

SELECT COUNT(*) AS cost_above_selling_price
FROM products
WHERE cost_price > price;

-- ============================================================
-- 3. EXECUTIVE KPI ANALYSIS
-- ============================================================

SELECT
    ROUND(SUM(revenue), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    SUM(quantity) AS total_units_sold,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    ROUND(
        SUM(revenue) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value,

    ROUND(
        SUM(profit) * 100.0 / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent

FROM sales_analysis

WHERE order_status = 'Completed';

-- ============================================================
-- 3.1 MONTHLY REVENUE ANALYSIS
-- ============================================================

SELECT
    DATE_TRUNC('month', order_date)::date AS month,

    ROUND(SUM(revenue), 2) AS revenue,

    SUM(quantity) AS units_sold,

    COUNT(DISTINCT order_id) AS orders,

    ROUND(
        SUM(revenue) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY DATE_TRUNC('month', order_date)

ORDER BY month;

-- ============================================================
-- 3.2 MONTH-OVER-MONTH REVENUE GROWTH
-- ============================================================

WITH monthly_sales AS (

    SELECT
        DATE_TRUNC('month', order_date)::date AS month,

        SUM(revenue) AS revenue

    FROM sales_analysis

    WHERE order_status = 'Completed'

    GROUP BY DATE_TRUNC('month', order_date)

),

monthly_growth AS (

    SELECT
        month,

        revenue,

        LAG(revenue) OVER (
            ORDER BY month
        ) AS previous_month_revenue

    FROM monthly_sales

)

SELECT
    month,

    ROUND(revenue, 2) AS revenue,

    ROUND(previous_month_revenue, 2) AS previous_month_revenue,

    ROUND(
        (
            (revenue - previous_month_revenue)
            / NULLIF(previous_month_revenue, 0)
        ) * 100,
        2
    ) AS mom_growth_percent

FROM monthly_growth

ORDER BY month;

-- ============================================================
-- 3.3 YEAR-OVER-YEAR REVENUE GROWTH
-- ============================================================

WITH monthly_sales AS (

    SELECT
        DATE_TRUNC('month', order_date)::date AS month,
        SUM(revenue) AS revenue

    FROM sales_analysis

    WHERE order_status = 'Completed'

    GROUP BY DATE_TRUNC('month', order_date)

),

yearly_comparison AS (

    SELECT
        month,
        revenue,

        LAG(revenue, 12) OVER (
            ORDER BY month
        ) AS previous_year_revenue

    FROM monthly_sales

)

SELECT
    month,

    ROUND(revenue, 2) AS revenue,

    ROUND(previous_year_revenue, 2) AS previous_year_revenue,

    ROUND(
        (
            (revenue - previous_year_revenue)
            / NULLIF(previous_year_revenue, 0)
        ) * 100,
        2
    ) AS yoy_growth_percent

FROM yearly_comparison

ORDER BY month;

-- ============================================================
-- 3.4 CATEGORY PERFORMANCE ANALYSIS
-- ============================================================

SELECT
    category,

    COUNT(DISTINCT product_id) AS products,

    COUNT(DISTINCT order_id) AS orders,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(product_cost), 2) AS product_cost,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY category

ORDER BY profit DESC;

-- ============================================================
-- 3.5 PRODUCT PERFORMANCE ANALYSIS
-- ============================================================

SELECT
    product_id,

    product_name,

    category,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(product_cost), 2) AS product_cost,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY
    product_id,
    product_name,
    category

ORDER BY revenue DESC;

-- ============================================================
-- 3.6 TOP 10 PRODUCTS BY REVENUE
-- ============================================================

SELECT
    product_id,
    product_name,
    category,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY
    product_id,
    product_name,
    category

ORDER BY revenue DESC

LIMIT 10;


-- ============================================================
-- 3.7 TOP 10 PRODUCTS BY PROFIT
-- ============================================================

SELECT
    product_id,
    product_name,
    category,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY
    product_id,
    product_name,
    category

ORDER BY profit DESC

LIMIT 10;


-- ============================================================
-- 3.8 BOTTOM 10 PRODUCTS BY PROFIT
-- ============================================================

SELECT
    product_id,
    product_name,
    category,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY
    product_id,
    product_name,
    category

ORDER BY profit ASC

LIMIT 10;


-- ============================================================
-- 3.9 CUSTOMER PERFORMANCE ANALYSIS
-- ============================================================

SELECT
    customer_id,
    customer_name,
    segment,
    city,
    state,
    region,

    COUNT(DISTINCT order_id) AS orders,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        SUM(revenue)
        / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY
    customer_id,
    customer_name,
    segment,
    city,
    state,
    region

ORDER BY revenue DESC;

-- ============================================================
-- 4.0 CUSTOMER SEGMENT PERFORMANCE
-- ============================================================

SELECT
    segment,

    COUNT(DISTINCT customer_id) AS customers,

    COUNT(DISTINCT order_id) AS orders,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        SUM(revenue)
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY segment

ORDER BY revenue DESC;

-- ============================================================
-- 4.1 REGIONAL PERFORMANCE
-- ============================================================

SELECT
    region,

    COUNT(DISTINCT customer_id) AS customers,

    COUNT(DISTINCT order_id) AS orders,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        SUM(revenue)
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY region

ORDER BY revenue DESC;

-- ============================================================
-- 4.2 PAYMENT METHOD PERFORMANCE
-- ============================================================

SELECT
    payment_method,

    COUNT(DISTINCT order_id) AS orders,

    COUNT(DISTINCT customer_id) AS customers,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        SUM(revenue)
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY payment_method

ORDER BY revenue DESC;

-- ============================================================
-- 4.3 RETURNS & CANCELLATIONS ANALYSIS
-- ============================================================

SELECT
    order_status,

    COUNT(DISTINCT order_id) AS orders,

    COUNT(DISTINCT customer_id) AS customers,

    SUM(quantity) AS units,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(product_cost), 2) AS product_cost,

    ROUND(SUM(profit), 2) AS profit

FROM sales_analysis

GROUP BY order_status

ORDER BY orders DESC;

-- ============================================================
-- 4.4 DISCOUNT IMPACT ANALYSIS
-- ============================================================

SELECT
    discount_percent,

    COUNT(DISTINCT order_id) AS orders,

    SUM(quantity) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,

    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SUM(profit) * 100.0
        / NULLIF(SUM(revenue), 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        SUM(revenue)
        / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM sales_analysis

WHERE order_status = 'Completed'

GROUP BY discount_percent

ORDER BY discount_percent;

-- ============================================================
-- 4.5 ABC / PARETO PRODUCT ANALYSIS
-- ============================================================

WITH product_revenue AS (

    SELECT
        product_id,
        product_name,
        category,

        SUM(revenue) AS revenue

    FROM sales_analysis

    WHERE order_status = 'Completed'

    GROUP BY
        product_id,
        product_name,
        category

),

ranked_products AS (

    SELECT
        product_id,
        product_name,
        category,
        revenue,

        SUM(revenue) OVER () AS total_revenue,

        SUM(revenue) OVER (
            ORDER BY revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM product_revenue

),

classified_products AS (

    SELECT
        product_id,
        product_name,
        category,
        revenue,

        ROUND(
            revenue * 100.0
            / NULLIF(total_revenue, 0),
            2
        ) AS revenue_contribution_percent,

        ROUND(
            cumulative_revenue * 100.0
            / NULLIF(total_revenue, 0),
            2
        ) AS cumulative_revenue_percent

    FROM ranked_products

)

SELECT
    product_id,
    product_name,
    category,

    ROUND(revenue, 2) AS revenue,

    revenue_contribution_percent,

    cumulative_revenue_percent,

    CASE
        WHEN cumulative_revenue_percent <= 80
            THEN 'A'
        WHEN cumulative_revenue_percent <= 95
            THEN 'B'
        ELSE 'C'
    END AS abc_class

FROM classified_products

ORDER BY revenue DESC;