-- ============================================================
-- PROJECT: Banking & Finance Database
-- AUTHOR:  Fadi
-- DESC:    Core schema for a retail banking system
-- ============================================================

-- ------------------------------------------------------------
-- CUSTOMERS
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id     INT             PRIMARY KEY AUTO_INCREMENT,
    first_name      VARCHAR(50)     NOT NULL,
    last_name       VARCHAR(50)     NOT NULL,
    email           VARCHAR(100)    NOT NULL UNIQUE,
    phone           VARCHAR(20),
    date_of_birth   DATE            NOT NULL,
    national_id     VARCHAR(20)     NOT NULL UNIQUE,
    city            VARCHAR(50),
    country         VARCHAR(50)     DEFAULT 'Saudi Arabia',
    created_at      DATETIME        DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- BRANCHES
-- ------------------------------------------------------------
CREATE TABLE branches (
    branch_id       INT             PRIMARY KEY AUTO_INCREMENT,
    branch_name     VARCHAR(100)    NOT NULL,
    city            VARCHAR(50)     NOT NULL,
    region          VARCHAR(50),
    manager_name    VARCHAR(100),
    opened_date     DATE
);

-- ------------------------------------------------------------
-- ACCOUNTS
-- ------------------------------------------------------------
CREATE TABLE accounts (
    account_id      INT             PRIMARY KEY AUTO_INCREMENT,
    customer_id     INT             NOT NULL,
    branch_id       INT             NOT NULL,
    account_type    ENUM('Checking', 'Savings', 'Fixed Deposit', 'Business') NOT NULL,
    account_number  VARCHAR(20)     NOT NULL UNIQUE,
    balance         DECIMAL(15, 2)  NOT NULL DEFAULT 0.00,
    currency        VARCHAR(3)      DEFAULT 'SAR',
    status          ENUM('Active', 'Inactive', 'Frozen', 'Closed') DEFAULT 'Active',
    opened_date     DATE            NOT NULL,
    closed_date     DATE,

    CONSTRAINT fk_account_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_account_branch   FOREIGN KEY (branch_id)   REFERENCES branches(branch_id),
    CONSTRAINT chk_balance         CHECK (balance >= 0)
);

-- ------------------------------------------------------------
-- TRANSACTIONS
-- ------------------------------------------------------------
CREATE TABLE transactions (
    transaction_id      INT             PRIMARY KEY AUTO_INCREMENT,
    account_id          INT             NOT NULL,
    transaction_type    ENUM('Deposit', 'Withdrawal', 'Transfer', 'Payment', 'Fee') NOT NULL,
    amount              DECIMAL(15, 2)  NOT NULL,
    balance_after       DECIMAL(15, 2)  NOT NULL,
    description         VARCHAR(255),
    reference_number    VARCHAR(30)     UNIQUE,
    transaction_date    DATETIME        DEFAULT CURRENT_TIMESTAMP,
    status              ENUM('Completed', 'Pending', 'Failed', 'Reversed') DEFAULT 'Completed',

    CONSTRAINT fk_txn_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    CONSTRAINT chk_amount     CHECK (amount > 0)
);

-- ------------------------------------------------------------
-- LOANS
-- ------------------------------------------------------------
CREATE TABLE loans (
    loan_id         INT             PRIMARY KEY AUTO_INCREMENT,
    customer_id     INT             NOT NULL,
    branch_id       INT             NOT NULL,
    loan_type       ENUM('Personal', 'Mortgage', 'Auto', 'Business') NOT NULL,
    principal       DECIMAL(15, 2)  NOT NULL,
    interest_rate   DECIMAL(5, 2)   NOT NULL,   -- annual %
    term_months     INT             NOT NULL,
    monthly_payment DECIMAL(15, 2)  NOT NULL,
    amount_paid     DECIMAL(15, 2)  DEFAULT 0.00,
    start_date      DATE            NOT NULL,
    end_date        DATE            NOT NULL,
    status          ENUM('Active', 'Closed', 'Defaulted', 'Restructured') DEFAULT 'Active',

    CONSTRAINT fk_loan_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_loan_branch   FOREIGN KEY (branch_id)   REFERENCES branches(branch_id)
);

-- ------------------------------------------------------------
-- LOAN PAYMENTS
-- ------------------------------------------------------------
CREATE TABLE loan_payments (
    payment_id      INT             PRIMARY KEY AUTO_INCREMENT,
    loan_id         INT             NOT NULL,
    amount_paid     DECIMAL(15, 2)  NOT NULL,
    payment_date    DATE            NOT NULL,
    payment_method  ENUM('Bank Transfer', 'Cash', 'Auto Debit') DEFAULT 'Bank Transfer',
    status          ENUM('On Time', 'Late', 'Missed') DEFAULT 'On Time',

    CONSTRAINT fk_payment_loan FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

-- ------------------------------------------------------------
-- EMPLOYEES
-- ------------------------------------------------------------
CREATE TABLE employees (
    employee_id     INT             PRIMARY KEY AUTO_INCREMENT,
    branch_id       INT             NOT NULL,
    first_name      VARCHAR(50)     NOT NULL,
    last_name       VARCHAR(50)     NOT NULL,
    role            VARCHAR(50)     NOT NULL,
    salary          DECIMAL(10, 2)  NOT NULL,
    hire_date       DATE            NOT NULL,
    status          ENUM('Active', 'Resigned', 'Terminated') DEFAULT 'Active',

    CONSTRAINT fk_emp_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

-- ------------------------------------------------------------
-- INDEXES FOR PERFORMANCE
-- ------------------------------------------------------------
CREATE INDEX idx_transactions_date    ON transactions(transaction_date);
CREATE INDEX idx_transactions_account ON transactions(account_id);
CREATE INDEX idx_accounts_customer    ON accounts(customer_id);
CREATE INDEX idx_loans_customer       ON loans(customer_id);
CREATE INDEX idx_loans_status         ON loans(status);
