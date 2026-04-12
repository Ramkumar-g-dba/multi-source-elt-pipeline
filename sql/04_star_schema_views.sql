-- ============================================================
-- ANALYTICS Layer — Star Schema Views (No Physical Tables)
-- Author: Ramkumar G
-- Project: Multi-Source ELT Analytics Pipeline
-- ============================================================

USE DATABASE ANALYTICS_DB;
USE SCHEMA PUBLIC;
USE WAREHOUSE COMPUTE_WH;

-- ============================================================
-- WHY VIEWS INSTEAD OF PHYSICAL TABLES?
-- Views = Zero storage cost + Real-time accuracy + Auto-refresh
-- ============================================================

-- ============================================================
-- DIMENSION VIEW: DATE
-- ============================================================
CREATE OR REPLACE VIEW DIM_DATE_VW AS
SELECT DISTINCT
    TO_NUMBER(TO_CHAR(order_date, 'YYYYMMDD'))  AS date_key,
    order_date                                   AS full_date,
    YEAR(order_date)                             AS year,
    MONTH(order_date)                            AS month,
    MONTHNAME(order_date)                        AS month_name,
    QUARTER(order_date)                          AS quarter,
    DAYNAME(order_date)                          AS day_name,
    DAYOFWEEK(order_date)                        AS day_of_week
FROM STAGING_DB.PUBLIC.STG_ORDERS;

-- ============================================================
-- DIMENSION VIEW: CUSTOMER
-- ============================================================
CREATE OR REPLACE VIEW DIM_CUSTOMER_VW AS
SELECT
    customer_id,
    first_name,
    last_name,
    first_name || ' ' || last_name  AS full_name,
    email,
    city,
    country
FROM STAGING_DB.PUBLIC.STG_CUSTOMERS;

-- ============================================================
-- DIMENSION VIEW: PRODUCT
-- ============================================================
CREATE OR REPLACE VIEW DIM_PRODUCT_VW AS
SELECT
    product_id,
    product_name,
    category,
    unit_cost
FROM STAGING_DB.PUBLIC.STG_PRODUCTS;

-- ============================================================
-- FACT VIEW: SALES
-- ============================================================
CREATE OR REPLACE VIEW FACT_SALES_VW AS
SELECT
    o.order_id,
    o.customer_id,
    o.product_id,
    TO_NUMBER(TO_CHAR(o.order_date, 'YYYYMMDD'))  AS date_key,
    o.quantity,
    o.unit_price,
    o.total_amount                                 AS total_revenue,
    o.status
FROM STAGING_DB.PUBLIC.STG_ORDERS o;

-- ============================================================
-- VERIFY ALL VIEWS
-- ============================================================
SELECT * FROM DIM_DATE_VW     LIMIT 5;
SELECT * FROM DIM_CUSTOMER_VW LIMIT 5;
SELECT * FROM DIM_PRODUCT_VW  LIMIT 5;
SELECT * FROM FACT_SALES_VW   LIMIT 5;

-- ============================================================
-- SAMPLE ANALYTICS QUERIES
-- ============================================================

-- Total Revenue
SELECT SUM(total_revenue) AS total_revenue
FROM FACT_SALES_VW;

-- Revenue by Product
SELECT
    p.product_name,
    SUM(f.total_revenue) AS revenue
FROM FACT_SALES_VW f
JOIN DIM_PRODUCT_VW p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- Revenue by Month
SELECT
    d.month_name,
    d.year,
    SUM(f.total_revenue) AS revenue
FROM FACT_SALES_VW f
JOIN DIM_DATE_VW d ON f.date_key = d.date_key
GROUP BY d.month_name, d.year
ORDER BY d.year, d.month;

-- Orders by Status
SELECT
    status,
    COUNT(*) AS order_count
FROM FACT_SALES_VW
GROUP BY status;

-- Revenue by Customer
SELECT
    c.full_name,
    c.city,
    SUM(f.total_revenue) AS revenue
FROM FACT_SALES_VW f
JOIN DIM_CUSTOMER_VW c ON f.customer_id = c.customer_id
GROUP BY c.full_name, c.city
ORDER BY revenue DESC;

