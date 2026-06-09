-- ============================================================
-- STORED PROCEDURES: Banking & Finance Database
-- AUTHOR: Fadi
-- DESC: Reusable business logic procedures for DBA operations
-- ============================================================

DELIMITER $$


-- ------------------------------------------------------------
-- 1. sp_monthly_transaction_report
-- Returns transaction summary for a given year and month
-- Usage: CALL sp_monthly_transaction_report(2024, 3);
-- ------------------------------------------------------------
CREATE PROCEDURE sp_monthly_transaction_report(
    IN p_year  INT,
    IN p_month INT
)
BEGIN
    -- Validate inputs
    IF p_month < 1 OR p_month > 12 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid month. Must be between 1 and 12.';
    END IF;

    SELECT
        t.transaction_type,
        COUNT(*)                    AS transaction_count,
        SUM(t.amount)               AS total_amount,
        ROUND(AVG(t.amount), 2)     AS avg_amount,
        MIN(t.amount)               AS min_amount,
        MAX(t.amount)               AS max_amount
    FROM transactions t
    WHERE
        YEAR(t.transaction_date)  = p_year
        AND MONTH(t.transaction_date) = p_month
        AND t.status = 'Completed'
    GROUP BY t.transaction_type
    ORDER BY total_amount DESC;
END$$


-- ------------------------------------------------------------
-- 2. sp_customer_risk_profile
-- Returns full risk assessment for a specific customer
-- Usage: CALL sp_customer_risk_profile(1);
-- ------------------------------------------------------------
CREATE PROCEDURE sp_customer_risk_profile(
    IN p_customer_id INT
)
BEGIN
    DECLARE v_customer_exists INT;

    -- Check customer exists
    SELECT COUNT(*) INTO v_customer_exists
    FROM customers
    WHERE customer_id = p_customer_id;

    IF v_customer_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer not found.';
    END IF;

    -- Customer basic info
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
        c.email,
        c.phone,
        c.city,
        c.created_at                             AS member_since
    FROM customers c
    WHERE c.customer_id = p_customer_id;

    -- Account summary
    SELECT
        COUNT(a.account_id)         AS total_accounts,
        SUM(a.balance)              AS total_balance,
        MIN(a.opened_date)          AS first_account_date
    FROM accounts a
    WHERE a.customer_id = p_customer_id
      AND a.status = 'Active';

    -- Loan exposure
    SELECT
        COUNT(l.loan_id)                                AS total_loans,
        SUM(l.principal)                                AS total_borrowed,
        SUM(l.amount_paid)                              AS total_paid,
        SUM(l.principal - l.amount_paid)                AS total_remaining_debt,
        ROUND(
            SUM(l.amount_paid) / NULLIF(SUM(l.principal), 0) * 100
        , 2)                                            AS overall_repayment_pct
    FROM loans l
    WHERE l.customer_id = p_customer_id
      AND l.status = 'Active';

    -- Late or missed payments
    SELECT
        COUNT(*)                    AS total_missed_or_late,
        MAX(lp.payment_date)        AS last_bad_payment_date
    FROM loan_payments lp
    JOIN loans l ON lp.loan_id = l.loan_id
    WHERE l.customer_id = p_customer_id
      AND lp.status IN ('Late', 'Missed');

    -- Last 5 transactions
    SELECT
        t.transaction_type,
        t.amount,
        t.transaction_date,
        t.status
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE a.customer_id = p_customer_id
    ORDER BY t.transaction_date DESC
    LIMIT 5;
END$$


-- ------------------------------------------------------------
-- 3. sp_branch_summary
-- Returns a full operational summary for a given branch
-- Usage: CALL sp_branch_summary(1);
-- ------------------------------------------------------------
CREATE PROCEDURE sp_branch_summary(
    IN p_branch_id INT
)
BEGIN
    DECLARE v_branch_exists INT;

    SELECT COUNT(*) INTO v_branch_exists
    FROM branches
    WHERE branch_id = p_branch_id;

    IF v_branch_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Branch not found.';
    END IF;

    -- Branch info
    SELECT
        branch_id,
        branch_name,
        city,
        region,
        manager_name,
        opened_date
    FROM branches
    WHERE branch_id = p_branch_id;

    -- Account stats
    SELECT
        COUNT(*)                        AS total_accounts,
        SUM(balance)                    AS total_deposits,
        ROUND(AVG(balance), 2)          AS avg_account_balance,
        SUM(CASE WHEN status = 'Active'   THEN 1 ELSE 0 END) AS active_accounts,
        SUM(CASE WHEN status = 'Frozen'   THEN 1 ELSE 0 END) AS frozen_accounts,
        SUM(CASE WHEN status = 'Closed'   THEN 1 ELSE 0 END) AS closed_accounts
    FROM accounts
    WHERE branch_id = p_branch_id;

    -- Loan stats
    SELECT
        COUNT(*)                                        AS total_loans,
        SUM(principal)                                  AS total_loan_portfolio,
        SUM(amount_paid)                                AS total_repaid,
        SUM(principal - amount_paid)                    AS total_outstanding,
        SUM(CASE WHEN status = 'Defaulted' THEN 1 ELSE 0 END) AS defaulted_loans
    FROM loans
    WHERE branch_id = p_branch_id;

    -- Employee stats
    SELECT
        COUNT(*)                        AS total_employees,
        SUM(salary)                     AS total_salary_expense,
        ROUND(AVG(salary), 2)           AS avg_salary,
        MAX(salary)                     AS highest_salary
    FROM employees
    WHERE branch_id = p_branch_id
      AND status = 'Active';
END$$


DELIMITER ;
