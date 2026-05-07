# Solution Architecture — Executive Analytics Suite

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         SOURCE SYSTEMS                              │
│                                                                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────────────┐   │
│  │   ERP    │  │   SIS    │  │  HRMS    │  │  Budget Module   │   │
│  │SQL Server│  │PostgreSQL│  │SQL Server│  │  (Excel → SQL)   │   │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────────┬─────────┘   │
└───────┼─────────────┼─────────────┼─────────────────┼─────────────┘
        │             │             │                 │
        ▼             ▼             ▼                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    DATA INTEGRATION LAYER                           │
│                                                                     │
│   SQL Server Integration Services (SSIS) — ETL Pipelines           │
│   ┌──────────────────────────────────────────────────────────────┐  │
│   │  Extract → Transform → Load                                  │  │
│   │  • Incremental loads (daily/hourly)                          │  │
│   │  • Data cleansing & validation rules                         │  │
│   │  • Error logging & retry logic                               │  │
│   └──────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────┬───────────────────────────────────┘
                                  │
                                  ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      DATA WAREHOUSE (SQL Server)                    │
│                                                                     │
│   ┌────────────────┐    ┌────────────────┐    ┌────────────────┐   │
│   │  Staging Layer │───▶│  Core/ODS Layer│───▶│  Reporting     │   │
│   │  (stg_*)       │    │  (normalized)  │    │  Views (vw_*)  │   │
│   └────────────────┘    └────────────────┘    └───────┬────────┘   │
└──────────────────────────────────────────────────────┼─────────────┘
                                                        │
                    ┌───────────────────────────────────┤
                    │                                   │
                    ▼                                   ▼
┌──────────────────────────┐             ┌─────────────────────────┐
│   POWER BI SERVICE       │             │   TABLEAU SERVER        │
│                          │             │                         │
│  ┌────────────────────┐  │             │  ┌───────────────────┐  │
│  │ Shared Semantic    │  │             │  │ Geographic Map    │  │
│  │ Model (Dataset)    │  │             │  │ Benchmark Views   │  │
│  │ • Import + DirectQ │  │             │  └───────────────────┘  │
│  └────────────────────┘  │             └─────────────────────────┘
│                          │
│  ┌──────────────────────┐│
│  │  4 Published Reports ││
│  │  + Row-Level Security││
│  └──────────────────────┘│
└──────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        CONSUMERS                                    │
│                                                                     │
│   C-Suite       Finance Team     Dept Heads     Academic Leadership │
│   (Web/Mobile)  (Power BI App)   (Embedded)     (SIS Portal)       │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Data Model (Star Schema)

```
                        ┌──────────────┐
                        │   dim_date   │
                        │──────────────│
                        │ date_key     │
                        │ date         │
                        │ fiscal_year  │
                        │ fiscal_month │
                        │ quarter      │
                        └──────┬───────┘
                               │
          ┌────────────────────┼────────────────────┐
          │                    │                    │
          ▼                    ▼                    ▼
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│  fact_finance   │  │  fact_ops       │  │  fact_student   │
│─────────────────│  │─────────────────│  │─────────────────│
│ date_key (FK)   │  │ date_key (FK)   │  │ date_key (FK)   │
│ dept_key (FK)   │  │ dept_key (FK)   │  │ program_key(FK) │
│ budget_amt      │  │ ticket_count    │  │ enrollment_cnt  │
│ actual_amt      │  │ resolved_count  │  │ avg_gpa         │
│ revenue_amt     │  │ sla_met_count   │  │ retention_rate  │
│ expense_amt     │  │ avg_res_hrs     │  │ at_risk_count   │
└────────┬────────┘  └────────┬────────┘  └────────┬────────┘
         │                    │                    │
         └────────────────────┼────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │  dim_department │
                    │─────────────────│
                    │ dept_key        │
                    │ dept_name       │
                    │ division        │
                    │ region          │
                    │ manager_name    │
                    └─────────────────┘
```

---

## Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| Source | SQL Server, PostgreSQL | Operational databases |
| Integration | SSIS | ETL pipelines |
| Warehouse | SQL Server | Centralized reporting store |
| Semantic Model | Power BI Premium | Shared dataset with RLS |
| Dashboards | Power BI Service | Primary reporting layer |
| Visualization | Tableau Server | Geographic & benchmark views |
| Scheduling | SQL Server Agent | Automated refresh jobs |
| Version Control | Git / GitHub | Query and DAX versioning |

---

## Refresh & Performance Strategy

- **Incremental Refresh:** Finance and Ops tables use incremental refresh policies (90-day rolling window for full refresh, current month for incremental)
- **DirectQuery:** Real-time ticket data uses DirectQuery to avoid stale SLA counts
- **Import Mode:** Student and budget data use Import mode for faster rendering
- **Aggregation Tables:** Pre-aggregated monthly rollup tables reduce query times by ~70%
- **Query Folding:** All Power Query transformations are verified to fold back to SQL

---

## Security Model

- **Transport:** All data connections use TLS 1.2+
- **Authentication:** Azure AD service principal for Power BI Gateway
- **RLS:** Dynamic RLS using `USERPRINCIPALNAME()` matched against a role mapping table
- **Audit Logging:** All dataset refreshes and report access logged to Azure Monitor
