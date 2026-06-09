-- ============================================================
-- ADVANCED QUERIES: Banking & Finance Database
-- AUTHOR: Fadi
-- DESC: CTEs, window functions, and complex analytical queries
-- ============================================================


-- ------------------------------------------------------------
-- 1. CUSTOMER BALANCE RANKING (Window Function)
-- Rank all customers by total balance within their city
-- ------------------------------------------------------------
SELECT
    customer_name,
    city,
    total_balance,
    RANK()       OVER (PARTITION BY city ORDER BY total_balance DESC) AS city_rank,
    RANK()       OVER (ORDER BY total_balance DESC)                   AS overall_rank,
    ROUND(
        total_balance / SUM(total_balance) OVER () * 100
    , 2)                                                              AS pct_of_total_deposits
FROM (
    SELECT
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.city,
        SUM(a.balance)                         AS total_balance
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    WHERE a.status = 'Active'
    GROUP BY c.customer_id, c.first_name, c.last_name, c.city
) AS customer_totals
ORDER BY overall_rank;


-- ------------------------------------------------------------
-- 2. RUNNING TOTAL OF DEPOSITS PER ACCOUNT (Window Function)
-- Cumulative deposit amount over time per account
-- ------------------------------------------------------------
SELECT
    a.account_number,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    t.transaction_date,
    t.amount,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.transaction_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                       AS running_deposit_total
FROM transactions t
JOIN accounts  a ON t.account_id    = a.account_id
JOIN customers c ON a.customer_id   = c.customer_id
WHERE t.transaction_type = 'Deposit'
  AND t.status           = 'Completed'
ORDER BY a.account_number, t.transaction_date;


-- ------------------------------------------------------------
-- 3. LATE PAYMENT RATE PER BRANCH (CTE)
-- What percentage of payments per branch are late or missed
-- ------------------------------------------------------------
WITH branch_payment_stats AS (
    SELECT
        b.branch_id,
        b.branch_name,
        COUNT(lp.payment_id)                                        AS total_payments,
        SUM(CASE WHEN lp.status IN ('Late', 'Missed') THEN 1 ELSE 0 END) AS bad_payments
    FROM loan_payments lp
    JOIN loans    l ON lp.loan_id   = l.loan_id
    JOIN branches b ON l.branch_id  = b.branch_id
    GROUP BY b.branch_id, b.branch_name
)
SELECT
    branch_name,
    total_payments,
    bad_payments,
    ROUND(bad_payments / NULLIF(total_payments, 0) * 100, 2) AS late_payment_rate_pct
FROM branch_payment_stats
ORDER BY late_payment_rate_pct DESC;


-- ------------------------------------------------------------
-- 4. HIGH-RISK CUSTOMERS (CTE + Multi-condition)
-- Customers with high debt ratio AND missed payments
-- ------------------------------------------------------------
WITH customer_debt AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name)      AS customer_name,
        c.phone,
        SUM(a.balance)                               AS total_savings,
        SUM(l.principal - l.amount_paid)             AS total_debt,
        ROUND(
            SUM(l.principal - l.amount_paid)
            / NULLIF(SUM(a.balance), 0) * 100
        , 2)                                         AS debt_to_savings_ratio
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id AND a.status = 'Active'
    JOIN loans    l ON c.customer_id = l.customer_id AND l.status = 'Active'
    GROUP BY c.customer_id, c.first_name, c.last_name, c.phone
),
missed_payments AS (
    SELECT
        c.customer_id,
        COUNT(lp.payment_id) AS missed_count
    FROM loan_payments lp
    JOIN loans    l ON lp.loan_id     = l.loan_id
    JOIN customers c ON l.customer_id = c.customer_id
    WHERE lp.status IN ('Late', 'Missed')
    GROUP BY c.customer_id
)
SELECT
    cd.customer_name,
    cd.phone,
    cd.total_savings,
    cd.total_debt,
    cd.debt_to_savings_ratio,
    COALESCE(mp.missed_count, 0)    AS missed_or_late_payments,
    CASE
        WHEN cd.debt_to_savings_ratio > 100 AND COALESCE(mp.missed_count, 0) > 2 THEN 'Critical'
        WHEN cd.debt_to_savings_ratio > 75  AND COALESCE(mp.missed_count, 0) > 0 THEN 'High'
        WHEN cd.debt_to_savings_ratio > 50                                        THEN 'Medium'
        ELSE 'Low'
    END                             AS risk_level
FROM customer_debt cd
LEFT JOIN missed_payments mp ON cd.customer_id = mp.customer_id
ORDER BY cd.debt_to_savings_ratio DESC;


-- ------------------------------------------------------------
-- 5. MONTH-OVER-MONTH TRANSACTION GROWTH (CTE + LAG)
-- Compare each month's volume to the previous month
-- ------------------------------------------------------------
WITH monthly_volume AS (
    SELECT
        DATE_FORMAT(transaction_date, '%Y-%m')  AS month,
        COUNT(*)                                AS transaction_count,
        SUM(amount)                             AS total_amount
    FROM transactions
    WHERE status = 'Completed'
    GROUP BY month
)
SELECT
    month,
    transaction_count,
    total_amount,
    LAG(total_amount) OVER (ORDER BY month)     AS prev_month_amount,
    ROUND(
        (total_amount - LAG(total_amount) OVER (ORDER BY month))
        / NULLIF(LAG(total_amount) OVER (ORDER BY month), 0) * 100
    , 2)                                        AS growth_pct
FROM monthly_volume
ORDER BY month;


-- ------------------------------------------------------------
-- 6. TOP ACCOUNT PER BRANCH (CTE + RANK)
-- Identify the highest-balance account in each branch
-- ------------------------------------------------------------
WITH ranked_accounts AS (
    SELECT
        b.branch_name,
        a.account_number,
        a.account_type,
        a.balance,
        CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
        RANK() OVER (
            PARTITION BY a.branch_id
            ORDER BY a.balance DESC
        )                                        AS branch_rank
    FROM accounts a
    JOIN customers c ON a.customer_id = c.customer_id
    JOIN branches  b ON a.branch_id   = b.branch_id
    WHERE a.status = 'Active'
)
SELECT
    branch_name,
    account_number,
    account_type,
    customer_name,
    balance
FROM ranked_accounts
WHERE branch_rank = 1
ORDER BY balance DESC;


-- ------------------------------------------------------------
-- 7. EMPLOYEE SALARY PERCENTILE PER BRANCH (Window Function)
-- Show where each employee stands within their branch
-- ------------------------------------------------------------
SELECT
    b.branch_name,
    CONCAT(e.first_name, ' ', e.last_name)  AS employee_name,
    e.role,
    e.salary,
    ROUND(
        PERCENT_RANK() OVER (
            PARTITION BY e.branch_id
            ORDER BY e.salary
        ) * 100
    , 2)                                    AS salary_percentile,
    ROUND(AVG(e.salary) OVER (
        PARTITION BY e.branch_id
    ), 2)                                   AS branch_avg_salary
FROM employees e
JOIN branches b ON e.branch_id = b.branch_id
WHERE e.status = 'Active'
ORDER BY b.branch_name, e.salary DESC;
