-- ============================================================
-- SALES DATA ANALYSIS PROJECT
-- File: 01_schema_and_data_mysql.sql
-- Database: MySQL 8.0+
-- Description: Create database schema and seed sample data
-- ============================================================

-- ─────────────────────────────────────────────
-- CREATE & SELECT DATABASE
-- ─────────────────────────────────────────────
CREATE DATABASE IF NOT EXISTS sales_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sales_db;

-- ─────────────────────────────────────────────
-- DROP EXISTING TABLES (safe re-run order)
-- Foreign key checks disabled during drop
-- ─────────────────────────────────────────────
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS regions;

SET FOREIGN_KEY_CHECKS = 1;

-- ─────────────────────────────────────────────
-- TABLE: regions
-- ─────────────────────────────────────────────
CREATE TABLE regions (
    region_id   INT          NOT NULL,
    region_name VARCHAR(50)  NOT NULL,
    country     VARCHAR(50)  NOT NULL,
    PRIMARY KEY (region_id)
) ENGINE=InnoDB;

INSERT INTO regions VALUES
(1, 'North',   'USA'),
(2, 'South',   'USA'),
(3, 'East',    'USA'),
(4, 'West',    'USA'),
(5, 'Central', 'USA');

-- ─────────────────────────────────────────────
-- TABLE: customers
-- ─────────────────────────────────────────────
CREATE TABLE customers (
    customer_id   INT          NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    email         VARCHAR(100),
    segment       VARCHAR(30),        -- Consumer / Corporate / Home Office
    region_id     INT,
    join_date     DATE,
    PRIMARY KEY (customer_id),
    CONSTRAINT fk_customers_region
        FOREIGN KEY (region_id) REFERENCES regions(region_id)
) ENGINE=InnoDB;

INSERT INTO customers VALUES
(101, 'Alpha Corp',       'alpha@corp.com',   'Corporate',   1, '2021-03-15'),
(102, 'Jane Smith',       'jane@email.com',   'Consumer',    3, '2021-07-22'),
(103, 'Beta Solutions',   'beta@sol.com',     'Corporate',   2, '2020-11-01'),
(104, 'HomeBase LLC',     'home@base.com',    'Home Office', 4, '2022-01-10'),
(105, 'Gamma Industries', 'gamma@ind.com',    'Corporate',   1, '2021-05-18'),
(106, 'Tom Johnson',      'tom@email.com',    'Consumer',    5, '2022-06-30'),
(107, 'Delta Retail',     'delta@retail.com', 'Corporate',   3, '2020-09-14'),
(108, 'Mary Williams',    'mary@email.com',   'Consumer',    2, '2023-02-05'),
(109, 'Epsilon Tech',     'eps@tech.com',     'Corporate',   4, '2021-12-20'),
(110, 'Quick Shop',       'quick@shop.com',   'Home Office', 5, '2022-08-11');

-- ─────────────────────────────────────────────
-- TABLE: products
-- ─────────────────────────────────────────────
CREATE TABLE products (
    product_id   INT           NOT NULL,
    product_name VARCHAR(100)  NOT NULL,
    category     VARCHAR(50),
    sub_category VARCHAR(50),
    unit_price   DECIMAL(10,2),
    unit_cost    DECIMAL(10,2),
    PRIMARY KEY (product_id)
) ENGINE=InnoDB;

INSERT INTO products VALUES
(201, 'Laptop Pro 15"',      'Technology', 'Computers',   1199.99, 820.00),
(202, 'Wireless Mouse',      'Technology', 'Accessories',   29.99,  12.00),
(203, 'Office Chair Deluxe', 'Furniture',  'Chairs',        349.99, 180.00),
(204, 'Standing Desk',       'Furniture',  'Tables',        549.99, 290.00),
(205, 'Printer InkJet X',    'Technology', 'Printers',      199.99,  95.00),
(206, 'A4 Paper Ream',       'Stationery', 'Paper',           9.99,   3.50),
(207, 'Mechanical Keyboard', 'Technology', 'Accessories',   129.99,  60.00),
(208, 'Monitor 27" 4K',      'Technology', 'Computers',     499.99, 290.00),
(209, 'Bookshelf Organizer', 'Furniture',  'Storage',        89.99,  40.00),
(210, 'Whiteboard 4x6',      'Stationery', 'Boards',         74.99,  32.00);

-- ─────────────────────────────────────────────
-- TABLE: orders
-- ─────────────────────────────────────────────
CREATE TABLE orders (
    order_id    INT         NOT NULL,
    customer_id INT,
    order_date  DATE        NOT NULL,
    ship_date   DATE,
    ship_mode   VARCHAR(30),           -- Standard / Express / Same Day
    status      VARCHAR(20),           -- Completed / Returned / Pending
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

INSERT INTO orders VALUES
(3001, 101, '2023-01-05', '2023-01-08', 'Standard', 'Completed'),
(3002, 102, '2023-01-14', '2023-01-17', 'Express',  'Completed'),
(3003, 103, '2023-02-02', '2023-02-06', 'Standard', 'Completed'),
(3004, 104, '2023-02-19', '2023-02-22', 'Express',  'Returned'),
(3005, 105, '2023-03-07', '2023-03-10', 'Same Day', 'Completed'),
(3006, 106, '2023-03-25', '2023-03-28', 'Standard', 'Completed'),
(3007, 107, '2023-04-11', '2023-04-15', 'Express',  'Completed'),
(3008, 108, '2023-05-03', '2023-05-07', 'Standard', 'Completed'),
(3009, 109, '2023-05-22', '2023-05-25', 'Same Day', 'Completed'),
(3010, 110, '2023-06-08', '2023-06-12', 'Express',  'Returned'),
(3011, 101, '2023-06-30', '2023-07-04', 'Standard', 'Completed'),
(3012, 102, '2023-07-15', '2023-07-18', 'Standard', 'Completed'),
(3013, 103, '2023-07-28', '2023-08-01', 'Express',  'Completed'),
(3014, 105, '2023-08-10', '2023-08-13', 'Same Day', 'Completed'),
(3015, 107, '2023-09-05', '2023-09-09', 'Standard', 'Completed'),
(3016, 109, '2023-09-22', '2023-09-26', 'Express',  'Completed'),
(3017, 101, '2023-10-14', '2023-10-17', 'Standard', 'Completed'),
(3018, 104, '2023-11-03', '2023-11-07', 'Express',  'Completed'),
(3019, 106, '2023-11-25', '2023-11-28', 'Same Day', 'Completed'),
(3020, 110, '2023-12-12', '2023-12-16', 'Standard', 'Completed');

-- ─────────────────────────────────────────────
-- TABLE: order_items
-- ─────────────────────────────────────────────
CREATE TABLE order_items (
    item_id    INT           NOT NULL,
    order_id   INT,
    product_id INT,
    quantity   INT,
    unit_price DECIMAL(10,2),          -- actual sale price
    discount   DECIMAL(4,2),           -- fraction: 0.10 = 10%
    PRIMARY KEY (item_id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

INSERT INTO order_items VALUES
(1,  3001, 201, 2,  1199.99, 0.05),
(2,  3001, 202, 3,    29.99, 0.00),
(3,  3002, 207, 1,   129.99, 0.10),
(4,  3002, 208, 1,   499.99, 0.05),
(5,  3003, 203, 4,   349.99, 0.15),
(6,  3003, 206, 10,    9.99, 0.00),
(7,  3004, 204, 2,   549.99, 0.10),
(8,  3005, 201, 3,  1199.99, 0.05),
(9,  3005, 205, 2,   199.99, 0.00),
(10, 3006, 209, 5,    89.99, 0.05),
(11, 3007, 208, 2,   499.99, 0.10),
(12, 3007, 202, 5,    29.99, 0.00),
(13, 3008, 206, 20,    9.99, 0.00),
(14, 3008, 210, 2,    74.99, 0.05),
(15, 3009, 201, 1,  1199.99, 0.00),
(16, 3009, 207, 3,   129.99, 0.10),
(17, 3010, 203, 6,   349.99, 0.20),
(18, 3011, 204, 1,   549.99, 0.00),
(19, 3011, 208, 3,   499.99, 0.05),
(20, 3012, 201, 2,  1199.99, 0.10),
(21, 3013, 205, 4,   199.99, 0.05),
(22, 3014, 207, 6,   129.99, 0.00),
(23, 3015, 201, 1,  1199.99, 0.05),
(24, 3015, 202, 8,    29.99, 0.00),
(25, 3016, 204, 2,   549.99, 0.10),
(26, 3017, 208, 4,   499.99, 0.05),
(27, 3017, 206, 15,    9.99, 0.00),
(28, 3018, 203, 3,   349.99, 0.15),
(29, 3019, 201, 2,  1199.99, 0.05),
(30, 3020, 209, 4,    89.99, 0.10);

-- ─────────────────────────────────────────────
-- VERIFY ROW COUNTS
-- ─────────────────────────────────────────────
SELECT 'regions'     AS tbl, COUNT(*) AS row_count FROM regions
UNION ALL
SELECT 'customers'   AS tbl, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'products'    AS tbl, COUNT(*) AS row_count FROM products
UNION ALL
SELECT 'orders'      AS tbl, COUNT(*) AS row_count FROM orders
UNION ALL
SELECT 'order_items' AS tbl, COUNT(*) AS row_count FROM order_items;
