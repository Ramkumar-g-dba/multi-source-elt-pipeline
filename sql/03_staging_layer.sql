-- ============================================================
-- STAGING Layer — Cleaned & Validated Data
-- Author: Ramkumar G
-- Project: Multi-Source ELT Analytics Pipeline
-- ============================================================

USE DATABASE STAGING_DB;
USE SCHEMA PUBLIC;
USE WAREHOUSE COMPUTE_WH;

-- ============================================================
-- STAGING ORDERS (from S3 via RAW_DB)
-- ============================================================
CREATE OR REPLACE TABLE STG_ORDERS AS
SELECT
    order_id,
    customer_id,
    product_id,
    order_date,
    quantity,
    unit_price,
    UPPER(TRIM(status))          AS status,
    quantity * unit_price        AS total_amount,
    CURRENT_TIMESTAMP()          AS loaded_at
FROM RAW_DB.PUBLIC.RAW_ORDERS
WHERE order_id    IS NOT NULL
  AND quantity    > 0
  AND unit_price  > 0;

-- ============================================================
-- STAGING CUSTOMERS (from Oracle via IICS → RAW_DB)
-- ============================================================
CREATE OR REPLACE TABLE STG_CUSTOMERS AS
SELECT
    customer_id,
    TRIM(first_name)             AS first_name,
    TRIM(last_name)              AS last_name,
    LOWER(TRIM(email))           AS email,
    INITCAP(city)                AS city,
    UPPER(country)               AS country,
    created_at,
    CURRENT_TIMESTAMP()          AS loaded_at
FROM RAW_DB.PUBLIC.RAW_CUSTOMERS
WHERE customer_id IS NOT NULL;

-- ============================================================
-- STAGING PRODUCTS (from Oracle via IICS → RAW_DB)
-- ============================================================
CREATE OR REPLACE TABLE STG_PRODUCTS AS
SELECT
    product_id,
    TRIM(product_name)           AS product_name,
    UPPER(category)              AS category,
    unit_cost,
    created_at,
    CURRENT_TIMESTAMP()          AS loaded_at
FROM RAW_DB.PUBLIC.RAW_PRODUCTS
WHERE product_id IS NOT NULL;

-- ============================================================
-- VERIFY STAGING DATA
-- ============================================================
SELECT COUNT(*) AS order_count    FROM STG_ORDERS;
SELECT COUNT(*) AS customer_count FROM STG_CUSTOMERS;
SELECT COUNT(*) AS product_count  FROM STG_PRODUCTS;

SELECT * FROM STG_ORDERS    LIMIT 5;
SELECT * FROM STG_CUSTOMERS LIMIT 5;
SELECT * FROM STG_PRODUCTS  LIMIT 5;

