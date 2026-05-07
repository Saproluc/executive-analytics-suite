-- =============================================================
-- Revenue Trend Analysis
-- Purpose: Monthly revenue trends with YoY and MoM comparison
-- Refresh: Daily
-- =============================================================

WITH monthly_revenue AS (
    SELECT
        YEAR(invoice_date)  AS fiscal_year,
        MONTH(invoice_date) AS fiscal_month,
        revenue_stream,
        department_id,
        SUM(net_revenue_amt) AS total_revenue,
        COUNT(invoice_id)    AS invoice_count,
        AVG(net_revenue_amt) AS avg_invoice_value
    FROM revenue_ledger
    WHERE invoice_date >= DATEADD(YEAR, -2, GETDATE())
      AND is_voided = 0
    GROUP BY
        YEAR(invoice_date),
        MONTH(invoice_date),
        revenue_stream,
        department_id
),

with_comparisons AS (
    SELECT
        curr.fiscal_year,
        curr.fiscal_month,
        curr.revenue_stream,
        d.department_name,
        curr.total_revenue                      AS current_revenue,
        prev_month.total_revenue                AS prev_month_revenue,
        prev_year.total_revenue                 AS prev_year_revenue,
        curr.invoice_count,
        curr.avg_invoice_value,

        -- MoM
        curr.total_revenue - COALESCE(prev_month.total_revenue, 0) AS mom_change,
        ROUND(
            (curr.total_revenue - COALESCE(prev_month.total_revenue, 0))
            / NULLIF(ABS(prev_month.total_revenue), 0) * 100, 2
        )                                       AS mom_change_pct,

        -- YoY
        curr.total_revenue - COALESCE(prev_year.total_revenue, 0) AS yoy_change,
        ROUND(
            (curr.total_revenue - COALESCE(prev_year.total_revenue, 0))
            / NULLIF(ABS(prev_year.total_revenue), 0) * 100, 2
        )                                       AS yoy_change_pct
    FROM monthly_revenue curr
    JOIN departments d ON curr.department_id = d.department_id
    LEFT JOIN monthly_revenue prev_month
        ON curr.department_id   = prev_month.department_id
       AND curr.revenue_stream  = prev_month.revenue_stream
       AND curr.fiscal_year     = CASE WHEN curr.fiscal_month = 1
                                        THEN prev_month.fiscal_year + 1
                                        ELSE prev_month.fiscal_year END
       AND curr.fiscal_month    = CASE WHEN curr.fiscal_month = 1
                                        THEN prev_month.fiscal_month - 11
                                        ELSE prev_month.fiscal_month + 1 END
    LEFT JOIN monthly_revenue prev_year
        ON curr.department_id   = prev_year.department_id
       AND curr.revenue_stream  = prev_year.revenue_stream
       AND curr.fiscal_year - 1 = prev_year.fiscal_year
       AND curr.fiscal_month    = prev_year.fiscal_month
)

SELECT
    fiscal_year,
    fiscal_month,
    DATENAME(MONTH, DATEFROMPARTS(fiscal_year, fiscal_month, 1)) AS month_name,
    department_name,
    revenue_stream,
    ROUND(current_revenue, 2)   AS current_revenue,
    ROUND(prev_month_revenue, 2)AS prev_month_revenue,
    ROUND(prev_year_revenue, 2) AS prev_year_revenue,
    ROUND(mom_change, 2)        AS mom_change,
    mom_change_pct,
    ROUND(yoy_change, 2)        AS yoy_change,
    yoy_change_pct,
    invoice_count,
    ROUND(avg_invoice_value, 2) AS avg_invoice_value
FROM with_comparisons
ORDER BY fiscal_year DESC, fiscal_month DESC, department_name;
