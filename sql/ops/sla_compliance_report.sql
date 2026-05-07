-- =============================================================
-- SLA Compliance Report
-- Purpose: Track SLA adherence across all service categories
-- Refresh: Hourly
-- =============================================================

WITH sla_targets AS (
    SELECT
        service_category,
        priority_level,
        target_resolution_hrs,
        target_response_mins
    FROM sla_definitions
    WHERE is_active = 1
),

ticket_metrics AS (
    SELECT
        t.ticket_id,
        t.service_category,
        t.priority_level,
        t.created_at,
        t.first_response_at,
        t.resolved_at,
        t.department_id,
        t.assigned_agent_id,
        DATEDIFF(MINUTE, t.created_at, t.first_response_at) AS response_time_mins,
        DATEDIFF(HOUR,   t.created_at, t.resolved_at)       AS resolution_time_hrs,
        CASE
            WHEN t.resolved_at IS NULL THEN 'Open'
            WHEN DATEDIFF(HOUR, t.created_at, t.resolved_at) <= s.target_resolution_hrs THEN 'Met'
            ELSE 'Breached'
        END AS sla_status,
        CASE
            WHEN DATEDIFF(MINUTE, t.created_at, t.first_response_at) <= s.target_response_mins THEN 1
            ELSE 0
        END AS response_sla_met
    FROM tickets t
    JOIN sla_targets s
        ON t.service_category = s.service_category
        AND t.priority_level  = s.priority_level
    WHERE t.created_at >= DATEADD(MONTH, -3, GETDATE())
)

SELECT
    CAST(created_at AS DATE)    AS report_date,
    service_category,
    priority_level,
    COUNT(ticket_id)            AS total_tickets,
    SUM(CASE WHEN sla_status = 'Met'      THEN 1 ELSE 0 END) AS sla_met,
    SUM(CASE WHEN sla_status = 'Breached' THEN 1 ELSE 0 END) AS sla_breached,
    SUM(CASE WHEN sla_status = 'Open'     THEN 1 ELSE 0 END) AS sla_open,
    ROUND(
        SUM(CASE WHEN sla_status = 'Met' THEN 1.0 ELSE 0 END) /
        NULLIF(COUNT(ticket_id), 0) * 100, 2
    )                           AS compliance_rate_pct,
    SUM(response_sla_met)       AS response_sla_met_count,
    AVG(response_time_mins)     AS avg_response_mins,
    AVG(resolution_time_hrs)    AS avg_resolution_hrs
FROM ticket_metrics
GROUP BY
    CAST(created_at AS DATE),
    service_category,
    priority_level
ORDER BY report_date DESC, priority_level;
