-- ============================================================
-- SALES DATA ANALYSIS PROJECT
-- File: 02_analysis_queries_mysql.sql
-- Database: MySQL 8.0+
-- Description: 10 analytical queries for KPI extraction
--              All PostgreSQL functions replaced with MySQL equivalents
-- ============================================================

USE sales_db;


-- ─────────────────────────────────────────────
-- QUERY 1: Total Revenue & Profit Summary
-- KPI: Overall business performance snapshot
-- MySQL change: none — standard SQL throughout
-- ─────────────────────────────────────────────
SELECT
    COUNT(DISTINCT o.order_id)                                              AS total_orders,
    COUNT(DISTINCT o.customer_id)                                           AS unique_customers,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS total_revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1 - oi.discount)
          - p.unit_cost)), 2)                                               AS total_profit,
    ROUND(
        SUM(oi.quantity * (oi.unit_price * (1 - oi.discount) - p.unit_cost)) /
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) * 100
    , 2)                                                                    AS profit_margin_pct
FROM orders o
JOIN order_items oi ON o.order_id   = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'Completed';


-- ─────────────────────────────────────────────
-- QUERY 2: Monthly Revenue Trend
-- KPI: Tracks revenue over time for trend analysis
--
-- MySQL changes:
--   DATE_TRUNC('month', date)  →  DATE_FORMAT(date, '%Y-%m-01')
--   TO_CHAR(date, 'Mon YYYY')  →  DATE_FORMAT(date, '%b %Y')
--   LAG() window function      →  supported in MySQL 8.0+
-- ─────────────────────────────────────────────
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m-01')                                   AS month,
    DATE_FORMAT(o.order_date, '%b %Y')                                      AS month_label,
    COUNT(DISTINCT o.order_id)                                              AS orders_count,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1 - oi.discount)
          - p.unit_cost)), 2)                                               AS profit,
    -- Month-over-month growth using LAG() window function (MySQL 8.0+)
    ROUND(
        (SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) -
         LAG(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)))
             OVER (ORDER BY DATE_FORMAT(o.order_date, '%Y-%m-01')))
        /
        NULLIF(
            LAG(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)))
                OVER (ORDER BY DATE_FORMAT(o.order_date, '%Y-%m-01'))
        , 0) * 100
    , 2)                                                                    AS mom_growth_pct
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m-01'),
    DATE_FORMAT(o.order_date, '%b %Y')
ORDER BY month;


-- ─────────────────────────────────────────────
-- QUERY 3: Top 10 Products by Revenue
-- KPI: Identify best-selling products
-- MySQL change: none — standard SQL throughout
-- ─────────────────────────────────────────────
SELECT
    p.product_name,
    p.category,
    p.sub_category,
    SUM(oi.quantity)                                                        AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS total_revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1 - oi.discount)
          - p.unit_cost)), 2)                                               AS total_profit,
    ROUND(
        SUM(oi.quantity * (oi.unit_price * (1 - oi.discount) - p.unit_cost)) /
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) * 100
    , 2)                                                                    AS margin_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o   ON oi.order_id   = o.order_id
WHERE o.status = 'Completed'
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_revenue DESC
LIMIT 10;


-- ─────────────────────────────────────────────
-- QUERY 4: Revenue by Product Category
-- KPI: Category performance breakdown
--
-- MySQL change:
--   SUM(...) OVER ()  →  wrapped in a subquery
--   (MySQL supports window functions in 8.0+, but
--    mixing them with GROUP BY requires a subquery)
-- ─────────────────────────────────────────────
SELECT
    category,
    orders,
    units_sold,
    revenue,
    ROUND(revenue / SUM(revenue) OVER () * 100, 2)  AS revenue_share_pct
FROM (
    SELECT
        p.category,
        COUNT(DISTINCT oi.order_id)                                         AS orders,
        SUM(oi.quantity)                                                    AS units_sold,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)      AS revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    JOIN orders o   ON oi.order_id   = o.order_id
    WHERE o.status = 'Completed'
    GROUP BY p.category
) AS category_totals
ORDER BY revenue DESC;


-- ─────────────────────────────────────────────
-- QUERY 5: Customer Segment Analysis
-- KPI: Revenue contribution by customer segment
-- MySQL change: none — standard SQL throughout
-- ─────────────────────────────────────────────
SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id)                                           AS customer_count,
    COUNT(DISTINCT o.order_id)                                              AS total_orders,
    ROUND(AVG(order_totals.order_value), 2)                                 AS avg_order_value,
    ROUND(SUM(order_totals.order_value), 2)                                 AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN (
    SELECT
        order_id,
        SUM(quantity * unit_price * (1 - discount))  AS order_value
    FROM order_items
    GROUP BY order_id
) AS order_totals ON o.order_id = order_totals.order_id
WHERE o.status = 'Completed'
GROUP BY c.segment
ORDER BY total_revenue DESC;


-- ─────────────────────────────────────────────
-- QUERY 6: Regional Sales Performance
-- KPI: Geographic revenue distribution
-- MySQL change: none — standard SQL throughout
-- ─────────────────────────────────────────────
SELECT
    r.region_name,
    COUNT(DISTINCT c.customer_id)                                           AS customers,
    COUNT(DISTINCT o.order_id)                                              AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1 - oi.discount)
          - p.unit_cost)), 2)                                               AS profit
FROM regions r
JOIN customers c    ON r.region_id   = c.region_id
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY r.region_id, r.region_name
ORDER BY revenue DESC;


-- ─────────────────────────────────────────────
-- QUERY 7: Top Customers by Lifetime Value
-- KPI: High-value customer identification
-- MySQL change: none — standard SQL throughout
-- ─────────────────────────────────────────────
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    r.region_name,
    COUNT(DISTINCT o.order_id)                                              AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS lifetime_value,
    ROUND(AVG(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS avg_item_value,
    MIN(o.order_date)                                                       AS first_purchase,
    MAX(o.order_date)                                                       AS last_purchase
FROM customers c
JOIN regions r      ON c.region_id   = r.region_id
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.customer_name, c.segment, r.region_name
ORDER BY lifetime_value DESC
LIMIT 10;


-- ─────────────────────────────────────────────
-- QUERY 8: Discount Impact Analysis
-- KPI: How discounting affects profitability
-- MySQL change: none — standard SQL throughout
-- ─────────────────────────────────────────────
SELECT
    CASE
        WHEN oi.discount = 0     THEN 'No Discount'
        WHEN oi.discount <= 0.05 THEN '1-5%'
        WHEN oi.discount <= 0.10 THEN '6-10%'
        WHEN oi.discount <= 0.20 THEN '11-20%'
        ELSE '> 20%'
    END                                                                     AS discount_tier,
    COUNT(*)                                                                AS line_items,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1 - oi.discount)
          - p.unit_cost)), 2)                                               AS profit,
    ROUND(
        SUM(oi.quantity * (oi.unit_price * (1 - oi.discount) - p.unit_cost)) /
        NULLIF(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 0) * 100
    , 2)                                                                    AS margin_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o   ON oi.order_id   = o.order_id
WHERE o.status = 'Completed'
GROUP BY discount_tier
ORDER BY revenue DESC;


-- ─────────────────────────────────────────────
-- QUERY 9: Return Rate Analysis
-- KPI: Order return tracking
--
-- MySQL change:
--   COUNT(*) OVER ()  →  wrapped in a subquery
--   (same pattern as Query 4 — subquery first,
--    then apply window function on the result)
-- ─────────────────────────────────────────────
SELECT
    status,
    order_count,
    revenue_at_risk,
    ROUND(order_count / SUM(order_count) OVER () * 100, 2)  AS pct_of_total
FROM (
    SELECT
        o.status,
        COUNT(*)                                                            AS order_count,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)     AS revenue_at_risk
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.status
) AS status_counts;


-- ─────────────────────────────────────────────
-- QUERY 10: Shipping Mode Performance
-- KPI: Fulfillment method usage
--
-- MySQL change:
--   ship_date - order_date  →  DATEDIFF(ship_date, order_date)
--   (MySQL does not support direct DATE subtraction
--    returning a number; DATEDIFF returns integer days)
-- ─────────────────────────────────────────────
SELECT
    o.ship_mode,
    COUNT(DISTINCT o.order_id)                                              AS orders,
    ROUND(AVG(DATEDIFF(o.ship_date, o.order_date)), 1)                      AS avg_ship_days,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)          AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status   = 'Completed'
  AND o.ship_date IS NOT NULL
GROUP BY o.ship_mode
ORDER BY orders DESC;
