-- =============================================================
-- Academic Performance KPIs
-- Purpose: GPA distribution, pass rates, at-risk student flags
-- Refresh: Weekly (Monday 04:00 AM)
-- =============================================================

WITH student_performance AS (
    SELECT
        s.student_id,
        s.current_status,
        p.program_name,
        p.program_level,
        p.department_name,
        e.academic_year,
        e.semester,
        e.gpa_semester,
        e.gpa_cumulative,
        e.credits_earned,
        e.credits_attempted,
        e.academic_standing,         -- Good Standing, Probation, Suspension
        e.attendance_rate_pct,
        CASE
            WHEN e.gpa_cumulative < 2.0                        THEN 'At Risk - Low GPA'
            WHEN e.attendance_rate_pct < 75                    THEN 'At Risk - Attendance'
            WHEN e.credits_earned < e.credits_attempted * 0.5  THEN 'At Risk - Credit Completion'
            ELSE 'On Track'
        END AS risk_flag
    FROM students s
    JOIN enrollments e ON s.student_id = e.student_id
    JOIN programs p    ON e.program_id = p.program_id
    WHERE s.current_status = 'Active'
      AND e.academic_year = YEAR(GETDATE())
),

gpa_distribution AS (
    SELECT
        department_name,
        program_level,
        academic_year,
        SUM(CASE WHEN gpa_cumulative >= 3.5 THEN 1 ELSE 0 END) AS distinction,       -- 3.5+
        SUM(CASE WHEN gpa_cumulative >= 3.0 AND gpa_cumulative < 3.5 THEN 1 ELSE 0 END) AS merit,
        SUM(CASE WHEN gpa_cumulative >= 2.5 AND gpa_cumulative < 3.0 THEN 1 ELSE 0 END) AS pass,
        SUM(CASE WHEN gpa_cumulative >= 2.0 AND gpa_cumulative < 2.5 THEN 1 ELSE 0 END) AS low_pass,
        SUM(CASE WHEN gpa_cumulative  < 2.0 THEN 1 ELSE 0 END) AS fail_probation,
        COUNT(student_id)                                        AS total_students
    FROM student_performance
    GROUP BY department_name, program_level, academic_year
)

SELECT
    sp.department_name,
    sp.program_name,
    sp.program_level,
    sp.academic_year,
    sp.semester,
    COUNT(sp.student_id)                   AS total_active_students,
    ROUND(AVG(sp.gpa_semester), 2)         AS avg_semester_gpa,
    ROUND(AVG(sp.gpa_cumulative), 2)       AS avg_cumulative_gpa,
    ROUND(AVG(sp.attendance_rate_pct), 2)  AS avg_attendance_pct,
    SUM(CASE WHEN sp.risk_flag != 'On Track' THEN 1 ELSE 0 END) AS at_risk_count,
    ROUND(
        SUM(CASE WHEN sp.risk_flag != 'On Track' THEN 1.0 ELSE 0 END)
        / NULLIF(COUNT(sp.student_id), 0) * 100, 2
    )                                       AS at_risk_pct,
    gd.distinction,
    gd.merit,
    gd.pass,
    gd.low_pass,
    gd.fail_probation
FROM student_performance sp
LEFT JOIN gpa_distribution gd
    ON sp.department_name = gd.department_name
   AND sp.program_level   = gd.program_level
   AND sp.academic_year   = gd.academic_year
GROUP BY
    sp.department_name,
    sp.program_name,
    sp.program_level,
    sp.academic_year,
    sp.semester,
    gd.distinction, gd.merit, gd.pass, gd.low_pass, gd.fail_probation
ORDER BY sp.department_name, sp.program_level;
