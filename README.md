# Multi-Source ELT Analytics Pipeline

> **Tech Stack:** AWS S3 (CSV) + Oracle SQL Developer → Informatica IICS → Snowflake → Star Schema Views → Power BI

![Snowflake](https://img.shields.io/badge/Snowflake-Advanced-29B5E8?style=flat&logo=snowflake)
![Informatica](https://img.shields.io/badge/Informatica-IICS-FF0000?style=flat)
![Power BI](https://img.shields.io/badge/PowerBI-Dashboard-F2C811?style=flat&logo=powerbi)
![AWS](https://img.shields.io/badge/AWS-S3-FF9900?style=flat&logo=amazonaws)
![Oracle](https://img.shields.io/badge/Oracle-SQL-F80000?style=flat&logo=oracle)

---

## Project Overview

This project demonstrates an **enterprise-grade multi-source ELT pipeline** that ingests data from two heterogeneous sources — AWS S3 (CSV flat files) and Oracle SQL Developer — integrates them using Informatica IICS, loads into Snowflake, applies Star Schema modeling using Views, and delivers live dashboards via Power BI DirectQuery.

---

## Pipeline Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     SOURCE LAYER                             │
│                                                              │
│   ┌──────────────────┐      ┌──────────────────────┐       │
│   │    AWS S3         │      │  Oracle SQL Developer │       │
│   │  (CSV Files)      │      │  (Relational Tables)  │       │
│   │  - orders.csv     │      │  - customers          │       │
│   └────────┬─────────┘      │  - products           │       │
│            │                 └──────────┬────────────┘       │
└────────────│────────────────────────────│────────────────────┘
             │                            │
             └────────────┬───────────────┘
                          │
                 Informatica IICS
               (Source-to-Target Mappings)
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                SNOWFLAKE DATA WAREHOUSE                      │
│                                                              │
│  RAW_DB → STAGING_DB → ANALYTICS_DB (Star Schema Views)    │
│                                                              │
│  FACT_SALES_VW + DIM_DATE_VW + DIM_CUSTOMER_VW +           │
│  DIM_PRODUCT_VW                                             │
└─────────────────────────────────────────────────────────────┘
                          │
                   DirectQuery
                          │
                          ▼
              Power BI Live Dashboard
```

---

## Tech Stack

| Tool | Purpose | Level |
|------|---------|-------|
| AWS S3 | Flat file (CSV) source storage | Intermediate |
| Oracle SQL Developer | Relational database source | Intermediate |
| Informatica IICS | Multi-source ETL mappings | Intermediate |
| Snowflake | Cloud Data Warehouse | Advanced |
| Power BI | Business Intelligence | Intermediate |
| SQL | Transformations & Views | Advanced |

---

## Key Features

### 1. Multi-Source Ingestion
- **AWS S3** — CSV flat files (orders data)
- **Oracle SQL Developer** — Relational data (customers, products)

### 2. Informatica IICS Integration
- Source-to-target mappings for both sources
- Handles schema differences between heterogeneous sources
- Loads into Snowflake RAW layer

### 3. Star Schema with Views
- Used **Snowflake Views** instead of physical tables
- Zero storage cost — real-time accuracy
- Fact View + 3 Dimension Views

### 4. Why Views Instead of Physical Tables?

| Aspect | Physical Tables | Views |
|--------|----------------|-------|
| Storage Cost | High | Zero |
| Real-time Data | No | Yes |
| Maintenance | High | Low |

### 5. Power BI Dashboard
- Connected via DirectQuery — live data
- KPIs: Total Revenue, Order Count, Product Performance

---

## Project Structure

```
multi-source-elt-pipeline/
│
├── README.md                        ← Project documentation
├── architecture.md                  ← Detailed architecture diagram
│
├── sql/
│   ├── 01_snowflake_setup.sql       ← Databases & schemas
│   ├── 02_oracle_source_tables.sql  ← Oracle source tables & data
│   ├── 03_staging_layer.sql         ← Staging transformations
│   ├── 04_star_schema_views.sql     ← Fact & Dimension views
│   └── 05_s3_stage_setup.sql        ← AWS S3 stage config
│
├── data/
│   └── orders.csv                   ← Sample orders data (S3 source)
│
└── docs/
    └── pipeline_notes.md            ← Implementation notes
```

---

## Setup Guide

### Prerequisites
- Snowflake account (free trial: snowflake.com)
- AWS account with S3 bucket
- Oracle SQL Developer installed
- Informatica IICS account
- Power BI Desktop

### Step 1: Oracle Setup
```sql
-- Run sql/02_oracle_source_tables.sql
-- Creates customers & products tables with sample data
```

### Step 2: AWS S3 Setup
```bash
# Upload data/orders.csv to your S3 bucket
# Path: s3://your-bucket/project2/orders/orders.csv
```

### Step 3: Snowflake Setup
```sql
-- Run in order:
-- sql/01_snowflake_setup.sql   → Create databases
-- sql/05_s3_stage_setup.sql    → Configure S3 stage
```

### Step 4: Informatica IICS
1. Create source connections — Oracle + S3
2. Create target connection — Snowflake RAW_DB
3. Build source-to-target mappings
4. Run mapping tasks

### Step 5: Star Schema Views
```sql
-- Run sql/03_staging_layer.sql
-- Run sql/04_star_schema_views.sql
```

### Step 6: Power BI Connection
1. Get Data → Snowflake
2. Server: `your-account.snowflakecomputing.com`
3. Database: `ANALYTICS_DB`
4. Mode: DirectQuery

---

## Results

- Multi-source pipeline unifying 2 heterogeneous sources
- Zero storage cost using Snowflake Views
- Real-time Power BI dashboards via DirectQuery
- Production-grade Star Schema modeling

---

## Author

**Ramkumar G**
- LinkedIn: [linkedin.com/in/ramdba](https://linkedin.com/in/ramdba)
- GitHub: [github.com/Ramkumar-g-dba](https://github.com/Ramkumar-g-dba)
- Portfolio: [ramkumar-g-dba.github.io/ramkumar-portfolio](https://ramkumar-g-dba.github.io/ramkumar-portfolio)
