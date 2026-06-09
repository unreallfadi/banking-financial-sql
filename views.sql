-- ============================================================
-- VIEWS: Banking & Finance Database
-- AUTHOR: Fadi
-- DESC: Reusable views for reporting and application layers
-- ============================================================


-- ------------------------------------------------------------
-- 1. CUSTOMER ACCOUNT SUMMARY
-- Full overview per customer: accounts, balances, status
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_customer_account_summary AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    c.email,
    c.city,
    COUNT(a.account_id)                      AS total_accounts,
    SUM(a.balance)                           AS total_balance,
    SUM(CASE WHEN a.account_type = 'Savings'       THEN a.balance ELSE 0 END) AS savings_balance,
    SUM(CASE WHEN a.account_type = 'Checking'      THEN a.balance ELSE 0 END) AS checking_balance,
    SUM(CASE WHEN a.account_type = 'Fixed Deposit' THEN a.balance ELSE 0 END) AS fixed_deposit_balance,
    SUM(CASE WHEN a.account_type = 'Business'      THEN a.balance ELSE 0 END) AS business_balance,
    MAX(a.opened_date)                       AS latest_account_date
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.city;


-- ------------------------------------------------------------
-- 2. BRANCH PERFORMANCE
-- KPIs per branch: deposits, loans, loan-to-deposit ratio
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_branch_performance AS
SELECT
    b.branch_id,
    b.branch_name,
    b.city,
    b.region,
    b.manager_name,
    COUNT(DISTINCT a.account_id)                                                AS total_accounts,
    COALESCE(SUM(a.balance), 0)                                                 AS total_deposits,
    COUNT(DISTINCT e.employee_id)                                               AS total_employees,
    COALESCE(SUM(e.salary), 0)                                                  AS total_salary_expense,
    COUNT(DISTINCT l.loan_id)                                                   AS active_loans,
    COALESCE(SUM(l.principal), 0)                                               AS total_loan_portfolio,
    ROUND(
        COALESCE(SUM(l.principal), 0) / NULLIF(COALESCE(SUM(a.balance), 0), 0) * 100
    , 2)                                                                        AS loan_to_deposit_ratio
FROM branches b
LEFT JOIN accounts  a ON b.branch_id = a.branch_id AND a.status = 'Active'
LEFT JOIN loans     l ON b.branch_id = l.branch_id AND l.status = 'Active'
LEFT JOIN employees e ON b.branch_id = e.branch_id AND e.status = 'Active'
GROUP BY
    b.branch_id,
    b.branch_name,
    b.city,
    b.region,
    b.manager_name;


-- ------------------------------------------------------------
-- 3. LOAN PORTFOLIO HEALTH
-- Per-loan repayment progress, remaining balance, risk flag
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_loan_portfolio_health AS
SELECT
    l.loan_id,
    CONCAT(c.first_name, ' ', c.last_name)          AS customer_name,
    c.phone,
    b.branch_name,
    l.loan_type,
    l.principal,
    l.interest_rate,
    l.term_months,
    l.monthly_payment,
    l.amount_paid,
    ROUND(l.amount_paid / l.principal * 100, 2)     AS repayment_pct,
    l.principal - l.amount_paid                     AS remaining_balance,
    l.start_date,
    l.end_date,
    DATEDIFF(l.end_date, CURRENT_DATE)              AS days_to_maturity,
    l.status,
    CASE
        WHEN l.status = 'Defaulted'                                  THEN 'High Risk'
        WHEN DATEDIFF(l.end_date, CURRENT_DATE) < 90
             AND (l.principal - l.amount_paid) > 0                   THEN 'Near Maturity'
        WHEN l.amount_paid / l.principal < 0.25
             AND DATEDIFF(CURRENT_DATE, l.start_date) > 180          THEN 'Slow Repayment'
        ELSE 'Healthy'
    END                                             AS risk_flag
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN branches  b ON l.branch_id   = b.branch_id;


-- ------------------------------------------------------------
-- 4. DORMANT ACCOUNTS
-- Active accounts with no transaction activity in 180+ days
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_dormant_accounts AS
SELECT
    a.account_id,
    a.account_number,
    a.account_type,
    a.balance,
    a.opened_date,
    CONCAT(c.first_name, ' ', c.last_name)              AS customer_name,
    c.email,
    c.phone,
    b.branch_name,
    MAX(t.transaction_date)                             AS last_transaction_date,
    DATEDIFF(CURRENT_DATE, MAX(t.transaction_date))     AS days_inactive
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
JOIN branches  b ON a.branch_id   = b.branch_id
LEFT JOIN transactions t ON a.account_id = t.account_id
WHERE a.status = 'Active'
GROUP BY
    a.account_id,
    a.account_number,
    a.account_type,
    a.balance,
    a.opened_date,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    b.branch_name
HAVING
    days_inactive > 180
    OR last_transaction_date IS NULL
ORDER BY days_inactive DESC;
