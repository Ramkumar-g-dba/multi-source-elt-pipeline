# Pipeline Implementation Notes

## Project: Multi-Source ELT Analytics Pipeline

---

## Source 1 — AWS S3 (CSV Files)

### What data?
- `orders.csv` — 15 orders records
- Fields: order_id, customer_id, product_id, quantity, unit_price, order_date, status

### How loaded?
1. CSV uploaded to S3 bucket: `s3://bucket/project2/orders/`
2. Snowflake External Stage created with IAM Role integration
3. COPY INTO command loads CSV into RAW_ORDERS table

### Key learning:
- IAM Role-based authentication — more secure than access keys
- `ON_ERROR = CONTINUE` — skips bad rows without failing entire load
- `FIELD_OPTIONALLY_ENCLOSED_BY = '"'` — handles quoted fields in CSV

---

## Source 2 — Oracle SQL Developer

### What data?
- `customers` table — 10 customer records
- `products` table — 10 product records

### How loaded?
1. Tables created in Oracle SQL Developer
2. Informatica IICS source connection → Oracle
3. IICS target connection → Snowflake RAW_DB
4. Source-to-target mappings built and executed

### Key learning:
- IICS handles schema differences between Oracle and Snowflake
- Oracle uses VARCHAR2, NUMBER — Snowflake uses VARCHAR, NUMBER
- IICS automatically maps compatible data types

---

## Informatica IICS Mappings

### Mapping 1: Oracle Customers → Snowflake RAW_CUSTOMERS
```
Source: Oracle.customers
Target: RAW_DB.PUBLIC.RAW_CUSTOMERS
Transformation: Direct mapping (column rename where needed)
```

### Mapping 2: Oracle Products → Snowflake RAW_PRODUCTS
```
Source: Oracle.products
Target: RAW_DB.PUBLIC.RAW_PRODUCTS
Transformation: Direct mapping
```

### Mapping 3: S3 Orders → Snowflake RAW_ORDERS
```
Source: S3 Stage (orders.csv)
Target: RAW_DB.PUBLIC.RAW_ORDERS
Transformation: Data type conversion (string → date)
```

---

## Star Schema — Views vs Physical Tables

### Why Views?

| Factor | Physical Tables | Views (chosen) |
|--------|----------------|----------------|
| Storage | Occupies storage | Zero storage |
| Freshness | Needs refresh | Always real-time |
| Maintenance | High | Minimal |
| Cost | Higher | Lower |

### Views created:
- `FACT_SALES_VW` — Measurable business metrics
- `DIM_DATE_VW` — Date dimension
- `DIM_CUSTOMER_VW` — Customer dimension
- `DIM_PRODUCT_VW` — Product dimension

---

## Power BI Connection

### Connection type: DirectQuery
- Reason: Live data from Snowflake without refresh delays
- Mode: DirectQuery → Snowflake → ANALYTICS_DB

### Relationships set:
- FACT_SALES_VW[customer_id] → DIM_CUSTOMER_VW[customer_id]
- FACT_SALES_VW[product_id] → DIM_PRODUCT_VW[product_id]
- FACT_SALES_VW[date_key] → DIM_DATE_VW[date_key]

### Visuals created:
- Card: Total Revenue (₹1.78L)
- Bar Chart: Revenue by Product
- Line Chart: Monthly Sales Trend
- Donut Chart: Order Status (80% completed)

---

## Challenges & Solutions

| Challenge | Solution |
|-----------|---------|
| Oracle vs Snowflake data types | IICS automatic type mapping |
| CSV header row loading issue | SKIP_HEADER = 1 in COPY INTO |
| Views showing stale data | DirectQuery ensures real-time |
| Star Schema joins performance | Dimension Views + proper keys |
