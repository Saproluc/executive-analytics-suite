# Executive Analytics Suite

> **Path to AVE** · 2024

Power BI dashboards consolidating ops, finance, and student data — replacing weekly reporting cycles with live insight.

---

## Project Overview

Designed and deployed an enterprise-grade executive analytics suite that unified **operational**, **financial**, and **student** data into a single, live reporting platform. Eliminated manual weekly reporting cycles by enabling real-time insight through interactive dashboards distributed across leadership roles.

The suite serves **C-suite executives**, **finance managers**, **department heads**, and **academic leadership** — each with role-specific views enforced through Row-Level Security.

---

## Tech Stack

| Tool | Role |
|------|------|
| **Power BI** | Dashboard design, semantic model, RLS, scheduled refresh |
| **SQL** | Data extraction, transformation, reporting views, ETL |
| **DAX** | KPI measures, calculated columns, time-intelligence formulas |
| **Tableau** | Supplementary geographic maps and peer benchmarking views |
| **SQL Server** | Data warehouse, SSIS ETL pipelines |
| **Azure AD** | Authentication and Power BI Gateway access |

---

## Dashboards

| # | Dashboard | Audience | Refresh |
|---|-----------|----------|---------|
| 1 | **Executive Summary** | C-Suite, VP | Every 4 hours |
| 2 | **Finance Operations** | CFO, Finance Managers | Daily 07:30 AM |
| 3 | **Operational Performance** | COO, Dept Heads | Hourly |
| 4 | **Student Analytics** | Dean, Registrar | Daily 05:30 AM |

> Full layout specifications, visual types, and RLS roles: [`dashboards/dashboard_specifications.md`](dashboards/dashboard_specifications.md)

---

## Repository Structure

```
executive-analytics-suite/
│
├── sql/
│   ├── ops/
│   │   ├── daily_operations_summary.sql     # Dept activity + staff utilization
│   │   └── sla_compliance_report.sql        # SLA adherence by category/priority
│   ├── finance/
│   │   ├── budget_vs_actuals.sql            # Budget vs spend by dept/GL account
│   │   └── revenue_trend_analysis.sql       # MoM and YoY revenue trends
│   └── student/
│       ├── enrollment_analytics.sql         # Enrollment, retention, demographics
│       └── academic_performance_kpis.sql    # GPA, at-risk flags, pass rates
│
├── dax/
│   ├── finance_measures.dax                 # Revenue, budget, expense DAX measures
│   ├── ops_measures.dax                     # SLA, ticket, staff utilization measures
│   └── student_measures.dax                 # Enrollment, GPA, retention measures
│
├── dashboards/
│   └── dashboard_specifications.md          # Full layout + visual specifications
│
├── docs/
│   ├── data_dictionary.md                   # Table/column definitions + glossary
│   └── architecture.md                      # End-to-end solution architecture
│
├── scripts/
│   └── setup_warehouse.sql                  # Reporting views for Power BI / Tableau
│
├── data/
│   └── sample/
│       └── sample_schema.sql                # Anonymized sample data for dev/testing
│
└── README.md
```

---

## Architecture

The solution follows a classic **star schema** data warehouse pattern:

```
Source Systems (ERP · SIS · HRMS · Budget)
        ↓
SSIS ETL Pipelines (Extract → Transform → Load)
        ↓
SQL Server Data Warehouse (Staging → Core → Reporting Views)
        ↓
Power BI Semantic Model (Shared Dataset + RLS)
        ↓
4 Published Dashboards + 2 Tableau Views
        ↓
Stakeholders (Web · Mobile · Embedded · Portal)
```

> Full architecture diagram and data model: [`docs/architecture.md`](docs/architecture.md)

---

## Key DAX Measures

### Finance
- `Revenue YTD` / `Revenue PYTD` / `Revenue YoY %`
- `Budget Variance` / `Budget Variance %` / `Budget Status`
- `Operating Margin %` / `Expense Ratio`

### Operations
- `SLA Compliance %` / `SLA Traffic Light`
- `Avg Response Time (mins)` / `Avg Resolution Time (hrs)`
- `Tickets WoW Change` / `Overtime Rate %`

### Student
- `Active Students` / `Retention Rate %` / `Enrollment YoY Change`
- `Avg Cumulative GPA` / `Credit Completion Rate`
- `At Risk Students` / `At Risk %` / `At Risk Alert`

> All measures with full DAX syntax: [`dax/`](dax/)

---

## Key Outcomes

| Outcome | Detail |
|---------|--------|
| Reporting lag eliminated | Replaced weekly manual reports with live, auto-refreshing dashboards |
| Data unification | Consolidated 4 siloed source systems into a single semantic model |
| Executive visibility | C-suite KPI view with drill-through to department and individual level |
| At-risk identification | Automated flagging of students with GPA < 2.0 or attendance < 75% |
| Budget transparency | Real-time variance tracking against approved budgets by GL account |
| Role-based access | 5 RLS roles ensuring each stakeholder sees only authorized data |

---

## Data Sources

| Source | System | Data Type |
|--------|--------|-----------|
| ERP | SQL Server | Financial transactions, GL entries |
| SIS | PostgreSQL | Student records, enrollments, academic standing |
| HRMS | SQL Server | Staff shifts, utilization, overtime |
| CRM | REST API | Service tickets, SLA tracking |
| Budget Module | Excel → SQL | Approved and revised budget figures |

> Column-level definitions and source mappings: [`docs/data_dictionary.md`](docs/data_dictionary.md)

---

## Local Development Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/Saproluc/executive-analytics-suite.git
   cd executive-analytics-suite
   ```

2. **Load the sample schema** (SQL Server or compatible)
   ```bash
   sqlcmd -S localhost -d dev_db -i data/sample/sample_schema.sql
   ```

3. **Create reporting views**
   ```bash
   sqlcmd -S localhost -d dev_db -i scripts/setup_warehouse.sql
   ```

4. **Connect Power BI Desktop** to `localhost\dev_db` and import the reporting views.

5. **Paste DAX measures** from the `dax/` folder into the Power BI data model.

---

## License

This project is for portfolio and educational demonstration purposes.
