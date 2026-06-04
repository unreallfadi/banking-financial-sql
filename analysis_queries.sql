-- ============================================================
-- ANALYSIS QUERIES: Banking & Finance Database
-- ============================================================


-- ------------------------------------------------------------
-- 1. CUSTOMER ACCOUNT SUMMARY
--    Full overview: customer name, number of accounts, total balance
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    c.city,
    COUNT(a.account_id)                      AS total_accounts,
    SUM(a.balance)                           AS total_balance,
    MAX(a.opened_date)                       AS latest_account_opened
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name, c.city
ORDER BY total_balance DESC;


-- ------------------------------------------------------------
-- 2. TOTAL DEPOSITS VS WITHDRAWALS PER ACCOUNT (2024)
--    Useful for monitoring cash flow per account
-- ------------------------------------------------------------
SELECT
    a.account_number,
    CONCAT(c.first_name, ' ', c.last_name)                          AS customer_name,
    SUM(CASE WHEN t.transaction_type = 'Deposit'    THEN t.amount ELSE 0 END) AS total_deposits,
    SUM(CASE WHEN t.transaction_type = 'Withdrawal' THEN t.amount ELSE 0 END) AS total_withdrawals,
    SUM(CASE WHEN t.transaction_type = 'Deposit'    THEN t.amount ELSE 0 END)
  - SUM(CASE WHEN t.transaction_type = 'Withdrawal' THEN t.amount ELSE 0 END) AS net_flow
FROM transactions t
JOIN accounts a     ON t.account_id   = a.account_id
JOIN customers c    ON a.customer_id  = c.customer_id
WHERE YEAR(t.transaction_date) = 2024
  AND t.status = 'Completed'
GROUP BY a.account_number, customer_name
ORDER BY net_flow DESC;


-- ------------------------------------------------------------
-- 3. BRANCH PERFORMANCE REPORT
--    Total accounts, deposits, and active loans per branch
-- ------------------------------------------------------------
SELECT
    b.branch_name,
    b.city,
    COUNT(DISTINCT a.account_id)    AS total_accounts,
    SUM(a.balance)                  AS total_deposits,
    COUNT(DISTINCT l.loan_id)       AS active_loans,
    SUM(l.principal)                AS total_loan_portfolio,
    ROUND(SUM(l.principal) / NULLIF(SUM(a.balance), 0) * 100, 2) AS loan_to_deposit_ratio
FROM branches b
LEFT JOIN accounts a ON b.branch_id = a.branch_id AND a.status = 'Active'
LEFT JOIN loans   l ON b.branch_id  = l.branch_id AND l.status  = 'Active'
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY total_deposits DESC;


-- ------------------------------------------------------------
-- 4. TOP 5 CUSTOMERS BY TOTAL BALANCE
-- ------------------------------------------------------------
SELECT
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    c.city,
    SUM(a.balance)                           AS total_balance,
    COUNT(a.account_id)                      AS num_accounts
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name, c.city
ORDER BY total_balance DESC
LIMIT 5;


-- ------------------------------------------------------------
-- 5. MONTHLY TRANSACTION VOLUME (2024)
--    Total count and amount of transactions per month
-- ------------------------------------------------------------
SELECT
    DATE_FORMAT(transaction_date, '%Y-%m')  AS month,
    COUNT(*)                                AS transaction_count,
    SUM(amount)                             AS total_amount,
    AVG(amount)                             AS avg_transaction_amount,
    MAX(amount)                             AS largest_transaction
FROM transactions
WHERE YEAR(transaction_date) = 2024
  AND status = 'Completed'
GROUP BY month
ORDER BY month;


-- ------------------------------------------------------------
-- 6. LOAN PORTFOLIO HEALTH
--    Outstanding balance, amount paid, and repayment % per loan
-- ------------------------------------------------------------
SELECT
    l.loan_id,
    CONCAT(c.first_name, ' ', c.last_name)          AS customer_name,
    l.loan_type,
    l.principal,
    l.amount_paid,
    ROUND(l.amount_paid / l.principal * 100, 2)     AS repayment_pct,
    l.principal - l.amount_paid                     AS remaining_balance,
    l.end_date,
    l.status
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
ORDER BY remaining_balance DESC;


-- ------------------------------------------------------------
-- 7. LATE OR MISSED LOAN PAYMENTS
--    Identify at-risk customers for collections team
-- ------------------------------------------------------------
SELECT
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    c.phone,
    l.loan_type,
    l.principal,
    lp.amount_paid,
    lp.payment_date,
    lp.status                                AS payment_status,
    DATEDIFF(CURRENT_DATE, lp.payment_date)  AS days_since_payment
FROM loan_payments lp
JOIN loans     l ON lp.loan_id     = l.loan_id
JOIN customers c ON l.customer_id  = c.customer_id
WHERE lp.status IN ('Late', 'Missed')
ORDER BY days_since_payment DESC;


-- ------------------------------------------------------------
-- 8. ACCOUNT TYPE DISTRIBUTION
--    How many accounts and total balance per account type
-- ------------------------------------------------------------
SELECT
    account_type,
    COUNT(*)                                AS total_accounts,
    SUM(balance)                            AS total_balance,
    ROUND(AVG(balance), 2)                  AS avg_balance,
    MIN(balance)                            AS min_balance,
    MAX(balance)                            AS max_balance
FROM accounts
WHERE status = 'Active'
GROUP BY account_type
ORDER BY total_balance DESC;


-- ------------------------------------------------------------
-- 9. CUSTOMER LOAN EXPOSURE
--    Customers who have both savings and active loans (risk view)
-- ------------------------------------------------------------
SELECT
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    SUM(a.balance)                           AS total_savings,
    SUM(l.principal - l.amount_paid)        AS total_debt,
    ROUND(
        SUM(l.principal - l.amount_paid) / NULLIF(SUM(a.balance), 0) * 100
    , 2)                                     AS debt_to_savings_ratio
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id AND a.status = 'Active'
JOIN loans    l ON c.customer_id = l.customer_id AND l.status  = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY debt_to_savings_ratio DESC;


-- ------------------------------------------------------------
-- 10. DORMANT ACCOUNTS
--     Accounts with no transactions in the last 180 days
-- ------------------------------------------------------------
SELECT
    a.account_number,
    a.account_type,
    a.balance,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    MAX(t.transaction_date)                  AS last_transaction_date,
    DATEDIFF(CURRENT_DATE, MAX(t.transaction_date)) AS days_since_last_txn
FROM accounts a
JOIN customers c    ON a.customer_id = c.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
WHERE a.status = 'Active'
GROUP BY a.account_id, a.account_number, a.account_type, a.balance, customer_name
HAVING days_since_last_txn > 180
    OR last_transaction_date IS NULL
ORDER BY days_since_last_txn DESC;


-- ------------------------------------------------------------
-- 11. EMPLOYEE SALARY REPORT PER BRANCH
-- ------------------------------------------------------------
SELECT
    b.branch_name,
    COUNT(e.employee_id)    AS total_employees,
    SUM(e.salary)           AS total_salary_expense,
    ROUND(AVG(e.salary), 2) AS avg_salary,
    MIN(e.salary)           AS min_salary,
    MAX(e.salary)           AS max_salary
FROM employees e
JOIN branches b ON e.branch_id = b.branch_id
WHERE e.status = 'Active'
GROUP BY b.branch_id, b.branch_name
ORDER BY total_salary_expense DESC;


-- ------------------------------------------------------------
-- 12. HIGH-VALUE TRANSACTIONS (above 50,000 SAR)
--     For fraud monitoring or compliance review
-- ------------------------------------------------------------
SELECT
    t.transaction_id,
    t.reference_number,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    a.account_number,
    t.transaction_type,
    t.amount,
    t.transaction_date,
    t.status
FROM transactions t
JOIN accounts  a ON t.account_id  = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.amount >= 50000
ORDER BY t.amount DESC;
