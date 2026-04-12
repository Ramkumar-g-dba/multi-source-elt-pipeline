-- ============================================================
-- AWS S3 External Stage Configuration
-- Author: Ramkumar G
-- Project: Multi-Source ELT Analytics Pipeline
-- ============================================================

USE DATABASE RAW_DB;
USE SCHEMA PUBLIC;
USE WAREHOUSE COMPUTE_WH;

-- ============================================================
-- STEP 1: Create Storage Integration (IAM Role-based)
-- ============================================================
CREATE OR REPLACE STORAGE INTEGRATION s3_integration
  TYPE                      = EXTERNAL_STAGE
  STORAGE_PROVIDER          = 'S3'
  ENABLED                   = TRUE
  STORAGE_AWS_ROLE_ARN      = 'arn:aws:iam::YOUR_ACCOUNT_ID:role/snowflake-s3-role'
  STORAGE_ALLOWED_LOCATIONS = ('s3://your-bucket-name/project2/');

-- Get Snowflake AWS ARN & External ID (share with AWS IAM Trust Policy)
DESC INTEGRATION s3_integration;

-- ============================================================
-- STEP 2: Create RAW Tables for S3 Data
-- ============================================================

CREATE OR REPLACE TABLE RAW_ORDERS (
    order_id     NUMBER,
    customer_id  NUMBER,
    product_id   NUMBER,
    quantity     NUMBER,
    unit_price   FLOAT,
    order_date   DATE,
    status       VARCHAR(50),
    loaded_at    TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE RAW_CUSTOMERS (
    customer_id  NUMBER,
    first_name   VARCHAR(100),
    last_name    VARCHAR(100),
    email        VARCHAR(200),
    city         VARCHAR(100),
    country      VARCHAR(100),
    created_at   TIMESTAMP_NTZ,
    loaded_at    TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE RAW_PRODUCTS (
    product_id   NUMBER,
    product_name VARCHAR(200),
    category     VARCHAR(100),
    unit_cost    FLOAT,
    created_at   TIMESTAMP_NTZ,
    loaded_at    TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- STEP 3: Create External Stage
-- ============================================================
CREATE OR REPLACE STAGE s3_project2_stage
  STORAGE_INTEGRATION = s3_integration
  URL                 = 's3://your-bucket-name/project2/'
  FILE_FORMAT         = (
    TYPE                        = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER                 = 1
    NULL_IF                     = ('NULL', 'null', '')
  );

-- List files in stage
LIST @s3_project2_stage;

-- ============================================================
-- STEP 4: Load Orders from S3
-- ============================================================
COPY INTO RAW_DB.PUBLIC.RAW_ORDERS (
    order_id, customer_id, product_id,
    quantity, unit_price, order_date, status
)
FROM @s3_project2_stage/orders/
FILE_FORMAT = (
    TYPE                        = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER                 = 1
)
ON_ERROR = 'CONTINUE';

-- Verify load
SELECT COUNT(*) FROM RAW_DB.PUBLIC.RAW_ORDERS;
SELECT * FROM RAW_DB.PUBLIC.RAW_ORDERS LIMIT 5;

