-- =============================================================
-- Warehouse Setup Script
-- Creates reporting views consumed by Power BI and Tableau
-- Run once on the reporting SQL Server instance
-- =============================================================

-- ── Finance Reporting View ────────────────────────────────────
CREATE OR ALTER VIEW vw_finance_summary AS
SELECT
    YEAR(r.invoice_date)    AS fiscal_year,
    MONTH(r.invoice_date)   AS fiscal_month,
    d.department_name,
    d.division,
    r.revenue_stream,
    SUM(r.net_revenue_amt)  AS total_revenue,
    COUNT(r.invoice_id)     AS invoice_count,
    b.revised_budget_amt    AS budget_amt,
    SUM(r.net_revenue_amt) - COALESCE(b.revised_budget_amt, 0) AS budget_variance
FROM revenue_ledger r
JOIN departments d    ON r.department_id = d.department_id
LEFT JOIN budget_master b
    ON r.department_id   = b.department_id
   AND YEAR(r.invoice_date)  = b.fiscal_year
   AND MONTH(r.invoice_date) = b.fiscal_month
WHERE r.is_voided = 0
GROUP BY
    YEAR(r.invoice_date), MONTH(r.invoice_date),
    d.department_name, d.division,
    r.revenue_stream, b.revised_budget_amt;
GO

-- ── Operations Reporting View ─────────────────────────────────
CREATE OR ALTER VIEW vw_ops_summary AS
SELECT
    CAST(t.created_at AS DATE)       AS activity_date,
    d.department_name,
    t.service_category,
    t.priority_level,
    COUNT(t.ticket_id)               AS total_tickets,
    SUM(CASE WHEN t.sla_status = 'Met'      THEN 1 ELSE 0 END) AS sla_met,
    SUM(CASE WHEN t.sla_status = 'Breached' THEN 1 ELSE 0 END) AS sla_breached,
    AVG(t.response_time_mins)        AS avg_response_mins,
    AVG(t.resolution_time_hrs)       AS avg_resolution_hrs,
    ROUND(
        SUM(CASE WHEN t.sla_status = 'Met' THEN 1.0 ELSE 0 END) /
        NULLIF(COUNT(t.ticket_id), 0) * 100, 2
    )                                AS compliance_rate_pct
FROM tickets t
JOIN departments d ON t.department_id = d.department_id
GROUP BY
    CAST(t.created_at AS DATE),
    d.department_name,
    t.service_category,
    t.priority_level;
GO

-- ── Student Reporting View ────────────────────────────────────
CREATE OR ALTER VIEW vw_student_summary AS
SELECT
    e.academic_year,
    e.semester,
    p.program_name,
    p.program_level,
    p.department_name,
    COUNT(DISTINCT e.student_id)            AS enrolled_students,
    ROUND(AVG(e.gpa_cumulative), 2)         AS avg_cumulative_gpa,
    ROUND(AVG(e.attendance_rate_pct), 2)    AS avg_attendance_pct,
    SUM(CASE WHEN e.gpa_cumulative < 2.0 THEN 1 ELSE 0 END)     AS at_risk_low_gpa,
    SUM(CASE WHEN e.attendance_rate_pct < 75 THEN 1 ELSE 0 END) AS at_risk_attendance,
    SUM(CASE WHEN s.current_status = 'Active'    THEN 1 ELSE 0 END) AS active_count,
    SUM(CASE WHEN s.current_status = 'Graduated' THEN 1 ELSE 0 END) AS graduated_count,
    SUM(CASE WHEN s.current_status = 'Withdrawn' THEN 1 ELSE 0 END) AS withdrawn_count,
    ROUND(
        SUM(CASE WHEN s.current_status IN ('Active','Graduated') THEN 1.0 ELSE 0 END) /
        NULLIF(COUNT(DISTINCT e.student_id), 0) * 100, 2
    )                                        AS retention_rate_pct
FROM enrollments e
JOIN students s  ON e.student_id = s.student_id
JOIN programs p  ON e.program_id  = p.program_id
GROUP BY
    e.academic_year, e.semester,
    p.program_name, p.program_level, p.department_name;
GO

PRINT 'Reporting views created successfully.';
