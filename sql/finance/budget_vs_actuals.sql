-- =============================================================
-- Budget vs Actuals Report
-- Purpose: Compare approved budgets against actual expenditures
-- Refresh: Daily at 07:00 AM
-- Granularity: Department × Cost Center × Month
-- =============================================================

WITH budget_data AS (
    SELECT
        fiscal_year,
        fiscal_month,
        department_id,
        cost_center_code,
        gl_account_code,
        account_description,
        approved_budget_amt,
        revised_budget_amt
    FROM budget_master
    WHERE fiscal_year IN (YEAR(GETDATE()), YEAR(GETDATE()) - 1)
),

actuals_data AS (
    SELECT
        YEAR(transaction_date)   AS fiscal_year,
        MONTH(transaction_date)  AS fiscal_month,
        department_id,
        cost_center_code,
        gl_account_code,
        SUM(debit_amount)  - SUM(credit_amount) AS actual_amount
    FROM general_ledger
    WHERE transaction_date >= DATEFROMPARTS(YEAR(GETDATE()) - 1, 1, 1)
      AND is_posted = 1
    GROUP BY
        YEAR(transaction_date),
        MONTH(transaction_date),
        department_id,
        cost_center_code,
        gl_account_code
),

combined AS (
    SELECT
        b.fiscal_year,
        b.fiscal_month,
        d.department_name,
        d.division,
        b.cost_center_code,
        b.account_description,
        COALESCE(b.revised_budget_amt, b.approved_budget_amt) AS budget_amt,
        COALESCE(a.actual_amount, 0)                          AS actual_amt
    FROM budget_data b
    JOIN departments d ON b.department_id = d.department_id
    LEFT JOIN actuals_data a
        ON b.fiscal_year      = a.fiscal_year
       AND b.fiscal_month     = a.fiscal_month
       AND b.department_id    = a.department_id
       AND b.cost_center_code = a.cost_center_code
       AND b.gl_account_code  = a.gl_account_code
)

SELECT
    fiscal_year,
    fiscal_month,
    DATENAME(MONTH, DATEFROMPARTS(fiscal_year, fiscal_month, 1)) AS month_name,
    department_name,
    division,
    cost_center_code,
    account_description,
    ROUND(budget_amt, 2)                                    AS budget_amt,
    ROUND(actual_amt, 2)                                    AS actual_amt,
    ROUND(actual_amt - budget_amt, 2)                       AS variance_amt,
    ROUND(
        (actual_amt - budget_amt) / NULLIF(ABS(budget_amt), 0) * 100, 2
    )                                                       AS variance_pct,
    CASE
        WHEN actual_amt > budget_amt * 1.10 THEN 'Over Budget (>10%)'
        WHEN actual_amt > budget_amt        THEN 'Over Budget'
        WHEN actual_amt < budget_amt * 0.80 THEN 'Under Utilized (<80%)'
        ELSE 'On Track'
    END                                                     AS budget_status,
    GETDATE()                                               AS last_refreshed
FROM combined
ORDER BY fiscal_year DESC, fiscal_month DESC, department_name;
