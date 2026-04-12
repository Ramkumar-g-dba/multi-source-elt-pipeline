-- ============================================================
-- Oracle SQL Developer — Source Tables & Sample Data
-- Author: Ramkumar G
-- Project: Multi-Source ELT Analytics Pipeline
-- ============================================================

-- NOTE: Run this in (Oracle SQL Developer)
-- Connect to your Oracle database before running

-- ============================================================
-- CREATE TABLES
-- ============================================================

-- Customers Table
CREATE TABLE customers (
    customer_id   NUMBER PRIMARY KEY,
    first_name    VARCHAR2(100),
    last_name     VARCHAR2(100),
    email         VARCHAR2(200),
    city          VARCHAR2(100),
    country       VARCHAR2(100),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products Table
CREATE TABLE products (
    product_id    NUMBER PRIMARY KEY,
    product_name  VARCHAR2(200),
    category      VARCHAR2(100),
    unit_cost     NUMBER(10,2),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- INSERT SAMPLE DATA
-- ============================================================

-- Customers Data
INSERT INTO customers VALUES (1,'Arjun','Kumar','arjun.kumar@email.com','Chennai','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (2,'Priya','Sharma','priya.sharma@email.com','Mumbai','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (3,'Ravi','Verma','ravi.verma@email.com','Bangalore','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (4,'Sneha','Patel','sneha.patel@email.com','Delhi','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (5,'Karthik','Raj','karthik.raj@email.com','Hyderabad','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (6,'Divya','Nair','divya.nair@email.com','Pune','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (7,'Vikram','Singh','vikram.singh@email.com','Kolkata','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (8,'Meena','Iyer','meena.iyer@email.com','Chennai','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (9,'Suresh','Pillai','suresh.pillai@email.com','Coimbatore','India',CURRENT_TIMESTAMP);
INSERT INTO customers VALUES (10,'Anitha','Reddy','anitha.reddy@email.com','Hyderabad','India',CURRENT_TIMESTAMP);

-- Products Data
INSERT INTO products VALUES (1,'Laptop Pro 15','Electronics',45000.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (2,'Wireless Mouse','Electronics',800.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (3,'Office Chair','Furniture',5500.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (4,'USB Hub 7-Port','Electronics',1200.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (5,'Standing Desk','Furniture',12000.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (6,'Mechanical Keyboard','Electronics',3500.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (7,'Monitor 27 inch','Electronics',18000.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (8,'Webcam HD','Electronics',2200.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (9,'Desk Lamp LED','Furniture',900.00,CURRENT_TIMESTAMP);
INSERT INTO products VALUES (10,'Headphones Pro','Electronics',4500.00,CURRENT_TIMESTAMP);

COMMIT;

-- ============================================================
-- VERIFY DATA
-- ============================================================
SELECT * FROM customers;
SELECT * FROM products;

