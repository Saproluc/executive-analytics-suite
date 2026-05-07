-- =============================================================
-- Student Enrollment Analytics
-- Purpose: Track enrollment trends, demographics, and retention
-- Refresh: Daily at 05:00 AM
-- =============================================================

WITH enrollment_base AS (
    SELECT
        s.student_id,
        s.gender,
        s.age_group,
        s.state_of_origin,
        s.enrollment_date,
        s.graduation_date,
        s.withdrawal_date,
        s.current_status,           -- Active, Graduated, Withdrawn, Deferred
        p.program_name,
        p.program_level,            -- Undergraduate, Graduate, Doctorate
        p.department_name,
        p.faculty_name,
        e.academic_year,
        e.semester,
        e.credits_attempted,
        e.credits_earned,
        e.gpa_semester,
        e.scholarship_flag,
        e.financial_aid_flag
    FROM students s
    JOIN enrollments e   ON s.student_id    = e.student_id
    JOIN programs p      ON e.program_id    = p.program_id
    WHERE e.academic_year >= YEAR(GETDATE()) - 5
),

cohort_retention AS (
    SELECT
        academic_year           AS cohort_year,
        program_level,
        COUNT(DISTINCT student_id)                                  AS cohort_size,
        SUM(CASE WHEN current_status = 'Active'    THEN 1 ELSE 0 END) AS currently_active,
        SUM(CASE WHEN current_status = 'Graduated' THEN 1 ELSE 0 END) AS graduated,
        SUM(CASE WHEN current_status = 'Withdrawn' THEN 1 ELSE 0 END) AS withdrawn,
        ROUND(
            SUM(CASE WHEN current_status IN ('Active','Graduated') THEN 1.0 ELSE 0 END)
            / NULLIF(COUNT(DISTINCT student_id), 0) * 100, 2
        )                                                           AS retention_rate_pct
    FROM enrollment_base
    GROUP BY academic_year, program_level
)

SELECT
    eb.academic_year,
    eb.semester,
    eb.program_level,
    eb.program_name,
    eb.department_name,
    eb.faculty_name,
    COUNT(DISTINCT eb.student_id)           AS enrolled_students,
    AVG(eb.gpa_semester)                    AS avg_gpa,
    AVG(CAST(eb.credits_attempted AS FLOAT))AS avg_credits_attempted,
    AVG(CAST(eb.credits_earned AS FLOAT))   AS avg_credits_earned,
    ROUND(
        AVG(CAST(eb.credits_earned AS FLOAT)) /
        NULLIF(AVG(CAST(eb.credits_attempted AS FLOAT)), 0) * 100, 2
    )                                       AS credit_completion_rate,
    SUM(CASE WHEN eb.scholarship_flag  = 1 THEN 1 ELSE 0 END) AS scholarship_recipients,
    SUM(CASE WHEN eb.financial_aid_flag= 1 THEN 1 ELSE 0 END) AS financial_aid_recipients,
    cr.cohort_size,
    cr.retention_rate_pct
FROM enrollment_base eb
LEFT JOIN cohort_retention cr
    ON eb.academic_year  = cr.cohort_year
   AND eb.program_level  = cr.program_level
GROUP BY
    eb.academic_year,
    eb.semester,
    eb.program_level,
    eb.program_name,
    eb.department_name,
    eb.faculty_name,
    cr.cohort_size,
    cr.retention_rate_pct
ORDER BY eb.academic_year DESC, eb.semester, eb.department_name;
