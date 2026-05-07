-- =============================================================
-- Daily Operations Summary
-- Purpose: Aggregate daily operational metrics across departments
-- Refresh: Scheduled daily at 06:00 AM
-- Author: Path to AVE Analytics Team
-- =============================================================

WITH department_activity AS (
    SELECT
        d.department_id,
        d.department_name,
        d.region,
        d.manager_name,
        CAST(a.activity_date AS DATE) AS activity_date,
        COUNT(a.activity_id)          AS total_activities,
        SUM(a.resolved_count)         AS resolved,
        SUM(a.pending_count)          AS pending,
        SUM(a.escalated_count)        AS escalated,
        AVG(a.resolution_time_hrs)    AS avg_resolution_hrs
    FROM departments d
    JOIN department_activity_log a
        ON d.department_id = a.department_id
    WHERE a.activity_date >= DATEADD(DAY, -90, GETDATE())
    GROUP BY
        d.department_id,
        d.department_name,
        d.region,
        d.manager_name,
        CAST(a.activity_date AS DATE)
),

staff_utilization AS (
    SELECT
        department_id,
        CAST(shift_date AS DATE) AS shift_date,
        COUNT(DISTINCT employee_id)          AS staff_on_duty,
        SUM(hours_worked)                    AS total_hours_worked,
        AVG(utilization_pct)                 AS avg_utilization_pct,
        SUM(CASE WHEN overtime_flag = 1 THEN 1 ELSE 0 END) AS overtime_headcount
    FROM staff_shifts
    WHERE shift_date >= DATEADD(DAY, -90, GETDATE())
    GROUP BY department_id, CAST(shift_date AS DATE)
)

SELECT
    da.department_name,
    da.region,
    da.manager_name,
    da.activity_date,
    da.total_activities,
    da.resolved,
    da.pending,
    da.escalated,
    ROUND(da.avg_resolution_hrs, 2)                        AS avg_resolution_hrs,
    ROUND(
        CAST(da.resolved AS FLOAT) / NULLIF(da.total_activities, 0) * 100, 2
    )                                                       AS resolution_rate_pct,
    su.staff_on_duty,
    su.total_hours_worked,
    ROUND(su.avg_utilization_pct, 2)                       AS avg_utilization_pct,
    su.overtime_headcount,
    GETDATE()                                               AS last_refreshed
FROM department_activity da
LEFT JOIN staff_utilization su
    ON da.department_id = su.department_id
    AND da.activity_date = su.shift_date
ORDER BY da.activity_date DESC, da.department_name;
