# Data Dictionary — Executive Analytics Suite

> Last updated: 2024 | Owner: Path to AVE Analytics Team

---

## Source Systems

| System | Type | Description |
|--------|------|-------------|
| **ERP** | SQL Server | Core financial and operational data |
| **SIS** | PostgreSQL | Student Information System |
| **HRMS** | SQL Server | Staff and shift data |
| **CRM** | REST API | Ticket and service request data |
| **Budget Module** | Excel → SQL | Annual budget uploads |

---

## Table: `students`

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `student_id` | VARCHAR(10) | Unique student identifier | `STU-00412` |
| `gender` | VARCHAR(10) | Gender identity | `Male`, `Female`, `Non-binary` |
| `age_group` | VARCHAR(20) | Age band | `18-22`, `23-27`, `28+` |
| `state_of_origin` | VARCHAR(50) | State/territory of origin | `Texas` |
| `enrollment_date` | DATE | First enrollment date | `2022-08-15` |
| `graduation_date` | DATE | Actual or expected graduation | `2026-05-10` |
| `withdrawal_date` | DATE | Date of withdrawal (if any) | `NULL` |
| `current_status` | VARCHAR(20) | Active, Graduated, Withdrawn, Deferred | `Active` |

---

## Table: `enrollments`

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `enrollment_id` | INT | Surrogate key | `10042` |
| `student_id` | VARCHAR(10) | FK → students | `STU-00412` |
| `program_id` | INT | FK → programs | `301` |
| `academic_year` | INT | Academic year | `2024` |
| `semester` | VARCHAR(10) | Fall, Spring, Summer | `Fall` |
| `credits_attempted` | INT | Credits registered | `15` |
| `credits_earned` | INT | Credits successfully completed | `12` |
| `gpa_semester` | DECIMAL(3,2) | GPA for the term | `3.45` |
| `gpa_cumulative` | DECIMAL(3,2) | Cumulative GPA | `3.31` |
| `academic_standing` | VARCHAR(20) | Good Standing, Probation, Suspension | `Good Standing` |
| `attendance_rate_pct` | DECIMAL(5,2) | Attendance percentage | `91.5` |
| `scholarship_flag` | BIT | Has scholarship | `1` |
| `financial_aid_flag` | BIT | Receives financial aid | `0` |

---

## Table: `programs`

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `program_id` | INT | Surrogate key | `301` |
| `program_name` | VARCHAR(100) | Full program name | `BS Computer Science` |
| `program_level` | VARCHAR(20) | Undergraduate, Graduate, Doctorate | `Undergraduate` |
| `department_name` | VARCHAR(100) | Offering department | `Engineering` |
| `faculty_name` | VARCHAR(100) | Faculty/school | `Faculty of STEM` |

---

## Table: `tickets`

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `ticket_id` | INT | Surrogate key | `88421` |
| `service_category` | VARCHAR(50) | Type of service | `IT Support`, `Facilities` |
| `priority_level` | VARCHAR(10) | Critical, High, Medium, Low | `High` |
| `created_at` | DATETIME | Ticket creation timestamp | `2024-03-15 09:14:00` |
| `first_response_at` | DATETIME | First agent response | `2024-03-15 09:45:00` |
| `resolved_at` | DATETIME | Resolution timestamp | `2024-03-15 14:30:00` |
| `department_id` | INT | FK → departments | `7` |
| `assigned_agent_id` | INT | FK → staff | `204` |
| `response_time_mins` | INT | Minutes to first response | `31` |
| `resolution_time_hrs` | DECIMAL(6,2) | Hours to resolution | `5.27` |
| `sla_status` | VARCHAR(10) | Met, Breached, Open | `Met` |
| `current_status` | VARCHAR(10) | Open, Closed, Escalated | `Closed` |

---

## Table: `revenue_ledger`

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `invoice_id` | INT | Surrogate key | `INV-20041` |
| `invoice_date` | DATE | Invoice date | `2024-03-01` |
| `revenue_stream` | VARCHAR(50) | Tuition, Grants, Services, Other | `Tuition` |
| `department_id` | INT | FK → departments | `3` |
| `net_revenue_amt` | DECIMAL(12,2) | Net revenue amount | `125000.00` |
| `is_voided` | BIT | Voided invoice flag | `0` |

---

## Table: `budget_master`

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `fiscal_year` | INT | Fiscal year | `2024` |
| `fiscal_month` | INT | Month (1–12) | `3` |
| `department_id` | INT | FK → departments | `3` |
| `cost_center_code` | VARCHAR(20) | Cost center | `CC-FIN-001` |
| `gl_account_code` | VARCHAR(20) | GL account code | `4100-REV` |
| `account_description` | VARCHAR(100) | Account name | `Tuition Revenue` |
| `approved_budget_amt` | DECIMAL(12,2) | Original approved budget | `120000.00` |
| `revised_budget_amt` | DECIMAL(12,2) | Revised budget (if any) | `125000.00` |

---

## Calculated Columns in Power BI Data Model

| Column | Table | Formula (DAX) |
|--------|-------|---------------|
| `month_year` | dim_date | `FORMAT([Date], "MMM YYYY")` |
| `fiscal_quarter` | dim_date | `"Q" & CEILING([fiscal_month]/3, 1)` |
| `age_at_enrollment` | students | `DATEDIFF([enrollment_date], TODAY(), YEAR)` |
| `days_to_resolution` | tickets | `DATEDIFF([created_at], [resolved_at], DAY)` |

---

## Glossary

| Term | Definition |
|------|------------|
| **SLA** | Service Level Agreement — contractual response/resolution time |
| **YTD** | Year-to-date cumulative total |
| **PYTD** | Prior year-to-date for comparison |
| **MoM** | Month-over-month change |
| **YoY** | Year-over-year change |
| **RLS** | Row-Level Security — restricts data visible to each Power BI role |
| **At-Risk Student** | Student with GPA < 2.0 or attendance < 75% |
| **Retention Rate** | % of enrolled students who remain active or graduate |
| **Credit Completion Rate** | Credits earned ÷ Credits attempted |
| **Budget Utilization** | Actual spend ÷ Approved budget |
