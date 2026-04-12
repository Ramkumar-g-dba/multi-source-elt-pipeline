# Pipeline Architecture — Multi-Source ELT

## Data Flow Diagram

```
┌──────────────────────────────────────────────────────────────────┐
│                        SOURCE LAYER                               │
│                                                                    │
│   ┌──────────────────┐        ┌──────────────────────┐          │
│   │    AWS S3         │        │  Oracle SQL Developer │          │
│   │  (CSV Files)      │        │  (Relational Tables)  │          │
│   │                   │        │                        │          │
│   │  orders.csv       │        │  customers table       │          │
│   │  (15 orders)      │        │  products table        │          │
│   └────────┬──────────┘        └──────────┬────────────┘          │
└────────────│───────────────────────────────│──────────────────────┘
             │                               │
             └───────────────┬───────────────┘
                             │
                   ┌─────────▼──────────┐
                   │  Informatica IICS   │
                   │                     │
                   │  Source-to-Target   │
                   │  Mappings           │
                   │                     │
                   │  S3 Mapping:        │
                   │  orders.csv →       │
                   │  RAW_ORDERS         │
                   │                     │
                   │  Oracle Mapping:    │
                   │  customers →        │
                   │  RAW_CUSTOMERS      │
                   │                     │
                   │  products →         │
                   │  RAW_PRODUCTS       │
                   └─────────┬───────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────────┐
│                   SNOWFLAKE DATA WAREHOUSE                        │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  RAW_DB (Layer 1) — Unmodified Source Data               │   │
│  │                                                            │   │
│  │  RAW_ORDERS     → from AWS S3 (via IICS)                 │   │
│  │  RAW_CUSTOMERS  → from Oracle (via IICS)                 │   │
│  │  RAW_PRODUCTS   → from Oracle (via IICS)                 │   │
│  └───────────────────────────┬────────────────────────────────┘  │
│                               │  SQL Transformations               │
│                               ▼                                    │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  STAGING_DB (Layer 2) — Cleaned & Validated Data         │   │
│  │                                                            │   │
│  │  STG_ORDERS     → cleaned, total_amount calculated       │   │
│  │  STG_CUSTOMERS  → normalized, email lowercased           │   │
│  │  STG_PRODUCTS   → standardized, category uppercased      │   │
│  └───────────────────────────┬────────────────────────────────┘  │
│                               │  Star Schema Views                 │
│                               ▼                                    │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  ANALYTICS_DB (Layer 3) — Star Schema VIEWS              │   │
│  │                                                            │   │
│  │    DIM_DATE_VW ──────┐                                   │   │
│  │  DIM_CUSTOMER_VW ────┼──→ FACT_SALES_VW                  │   │
│  │   DIM_PRODUCT_VW ────┘                                   │   │
│  │                                                            │   │
│  │  ✅ Views = Zero Storage + Real-time + Auto-refresh       │   │
│  └───────────────────────────┬────────────────────────────────┘  │
└───────────────────────────────│──────────────────────────────────┘
                                │  DirectQuery
                                ▼
┌──────────────────────────────────────────────────────────────────┐
│                     REPORTING LAYER                               │
│                                                                    │
│   Power BI Dashboard (Live — DirectQuery)                         │
│   - Total Revenue KPI                                             │
│   - Revenue by Product (Bar Chart)                                │
│   - Monthly Sales Trend (Line Chart)                              │
│   - Order Status (Donut Chart)                                    │
└──────────────────────────────────────────────────────────────────┘
```

## Star Schema Design

```
              ┌──────────────────┐
              │   DIM_DATE_VW    │
              │  - date_key (PK) │
              │  - full_date     │
              │  - year          │
              │  - month_name    │
              │  - quarter       │
              └────────┬─────────┘
                       │
┌──────────────────┐   │   ┌──────────────────────┐
│ DIM_CUSTOMER_VW  │   │   │    FACT_SALES_VW      │
│ - customer_id    │───┼───│ - order_id (PK)       │
│ - full_name      │   │   │ - customer_id (FK)    │
│ - email          │   │   │ - product_id (FK)     │
│ - city           │   │   │ - date_key (FK)       │
│ - country        │   │   │ - quantity            │
└──────────────────┘   │   │ - unit_price          │
                       │   │ - total_revenue       │
┌──────────────────┐   │   │ - status              │
│ DIM_PRODUCT_VW   │───┘   └──────────────────────┘
│ - product_id     │
│ - product_name   │
│ - category       │
│ - unit_cost      │
└──────────────────┘
```

## Key Design Decisions

| Decision | Reason |
|----------|--------|
| Multi-source ingestion | Enterprise-grade simulation |
| Informatica IICS | Industry-standard ETL tool |
| Views over tables | Zero storage cost + real-time data |
| DirectQuery in Power BI | Live dashboards — no stale data |
| Star Schema | Optimized for BI queries |
| 3-layer architecture | Modularity + data quality |
