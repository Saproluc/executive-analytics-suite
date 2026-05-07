# Dashboard Specifications — Executive Analytics Suite

## Overview

The suite consists of **4 interconnected Power BI dashboards** and **2 Tableau supplementary views**, all connected to a shared semantic model. Dashboards are role-filtered via Row-Level Security (RLS) so each stakeholder sees only their authorized data.

---

## Dashboard 1 — Executive Summary (Home)

**Audience:** C-Suite, VP-level  
**Refresh:** Every 4 hours  
**File:** `dashboards/Executive_Summary.pbix`

### Layout

```
┌─────────────────────────────────────────────────────────┐
│  LOGO   Executive Analytics Suite   [Date Slicer] [Dept]│
├──────────┬──────────┬──────────┬──────────┬─────────────┤
│ Revenue  │ Budget   │Enrolled  │SLA Score │ Op Surplus  │
│ YTD KPI  │Variance  │Students  │  %       │             │
├──────────┴──────────┴──────────┴──────────┴─────────────┤
│              Revenue vs Budget (Line + Bar Combo)        │
├──────────────────────────┬──────────────────────────────┤
│  Enrollment Trend (Area) │  SLA Compliance Gauge        │
├──────────────────────────┼──────────────────────────────┤
│  Top 5 Departments by    │  At-Risk Student Alert Table │
│  Budget Variance (Bar)   │                              │
└──────────────────────────┴──────────────────────────────┘
```

### Key Visuals
| Visual | Type | Measure Used |
|--------|------|-------------|
| Revenue YTD | KPI Card | `Revenue YTD`, `Revenue PYTD` |
| Budget Variance | KPI Card | `Budget Variance %` |
| Active Students | KPI Card | `Active Students` |
| SLA Compliance | Gauge | `SLA Compliance %` |
| Revenue vs Budget | Line + Clustered Column | `Total Revenue`, `Total Budget` |
| Enrollment Trend | Area Chart | `Total Enrolled` by month |
| Budget Variance by Dept | Bar Chart | `Budget Variance` |
| At-Risk Table | Table | `At Risk Students`, `At Risk %` |

---

## Dashboard 2 — Finance Operations

**Audience:** CFO, Finance Managers, Budget Officers  
**Refresh:** Daily at 07:30 AM  
**File:** `dashboards/Finance_Operations.pbix`

### Layout

```
┌─────────────────────────────────────────────────────────┐
│  Finance Operations Dashboard        [FY] [Quarter] [Dept]│
├──────────┬──────────┬──────────┬──────────┬─────────────┤
│ Total    │ Total    │Operating │YoY       │ Budget      │
│ Revenue  │ Expenses │ Margin % │ Growth % │ Utilization │
├──────────┴──────────┴──────────┴──────────┴─────────────┤
│         Budget vs Actuals by Month (Waterfall Chart)     │
├──────────────────────────┬──────────────────────────────┤
│ Revenue by Stream        │ Expense Breakdown by GL      │
│ (Donut Chart)            │ Account (Treemap)            │
├──────────────────────────┼──────────────────────────────┤
│ MoM Revenue Trend        │ Departments Over Budget      │
│ (Sparkline Table)        │ (Conditional Format Table)   │
└──────────────────────────┴──────────────────────────────┘
```

### Conditional Formatting Rules
- **Budget Status:** Green = On Track | Amber = Over Budget | Red = Over Budget >10%
- **YoY Change:** Blue positive arrows | Red negative arrows
- **Variance %:** Color scale from green (−20%) → red (+20%)

---

## Dashboard 3 — Operational Performance

**Audience:** COO, Department Heads, Operations Managers  
**Refresh:** Hourly  
**File:** `dashboards/Operational_Performance.pbix`

### Layout

```
┌─────────────────────────────────────────────────────────┐
│  Operational Performance              [Dept] [Priority]  │
├──────────┬──────────┬──────────┬──────────┬─────────────┤
│ Open     │Resolution│ Avg Res. │SLA       │ Staff Util. │
│ Tickets  │ Rate %   │ Time hrs │ Status   │ %           │
├──────────┴──────────┴──────────┴──────────┴─────────────┤
│         SLA Compliance by Category (Stacked Bar)         │
├──────────────────────────┬──────────────────────────────┤
│ Ticket Volume Heatmap    │ Resolution Time Distribution │
│ (Day × Hour Matrix)      │ (Histogram)                  │
├──────────────────────────┼──────────────────────────────┤
│ Staff Utilization by     │ Escalated Tickets Drillthrough│
│ Department (Bar)         │ Table                        │
└──────────────────────────┴──────────────────────────────┘
```

### Drill-Through Pages
- **Ticket Detail:** Click any department → see all tickets with status, agent, and timeline
- **Agent Performance:** Click any agent → see individual KPIs and ticket history

---

## Dashboard 4 — Student Analytics

**Audience:** Academic Dean, Registrar, Student Affairs  
**Refresh:** Daily at 05:30 AM  
**File:** `dashboards/Student_Analytics.pbix`

### Layout

```
┌─────────────────────────────────────────────────────────┐
│  Student Analytics                [Year] [Program] [Dept]│
├──────────┬──────────┬──────────┬──────────┬─────────────┤
│ Enrolled │Avg GPA   │Retention │At-Risk   │ Scholarship │
│ Students │          │ Rate %   │ Count    │ Recipients  │
├──────────┴──────────┴──────────┴──────────┴─────────────┤
│     Enrollment Trend by Program Level (Area Chart)       │
├──────────────────────────┬──────────────────────────────┤
│ GPA Distribution         │ At-Risk Students by Dept     │
│ (Histogram)              │ (Bar + Alert Icons)           │
├──────────────────────────┼──────────────────────────────┤
│ Cohort Retention Funnel  │ Credit Completion Rate Table │
│ (Funnel Chart)           │ by Program                   │
└──────────────────────────┴──────────────────────────────┘
```

---

## Supplementary Tableau Views

### Tableau View 1 — Geographic Enrollment Map
- **Purpose:** Student state-of-origin geographic distribution
- **Visual:** Filled map with enrollment density choropleth
- **Data Source:** Tableau extract from `student_enrollment_analytics` view

### Tableau View 2 — Financial Benchmarking
- **Purpose:** Compare institutional financials against peer benchmarks
- **Visual:** Bullet charts, scatter plots
- **Data Source:** External benchmark dataset joined to internal finance data

---

## Row-Level Security (RLS) Roles

| Role | Access |
|------|--------|
| `rls_executive` | All departments, all data |
| `rls_finance` | Finance data + aggregated ops |
| `rls_operations` | Own department ops data only |
| `rls_academic` | Student data + academic finance |
| `rls_dept_manager` | Own department only |

---

## Refresh Schedule Summary

| Dashboard | Frequency | Time |
|-----------|-----------|------|
| Executive Summary | Every 4 hours | 06:00, 10:00, 14:00, 18:00 |
| Finance Operations | Daily | 07:30 AM |
| Operational Performance | Hourly | :00 |
| Student Analytics | Daily | 05:30 AM |
