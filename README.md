# Banking & Financial SQL

A production-grade relational database project for a retail banking system.
Built to demonstrate real-world Database Administration skills: schema design, indexing, views, stored procedures, and advanced analytical queries.

---

## Project Structure

```
banking-financial-sql/
│
├── schema.sql               # Tables, constraints, indexes
├── sample_data.sql          # Realistic sample data
├── analysis_queries.sql     # 12 business analysis queries
├── views.sql                # 4 reusable database views
├── stored_procedures.sql    # 3 stored procedures with error handling
├── advanced_queries.sql     # 7 advanced queries: CTEs, window functions
└── README.md
```

---

## Database Schema

### Tables

| Table           | Description                                                     |
|-----------------|-----------------------------------------------------------------|
| `customers`     | Customer personal information                                   |
| `branches`      | Bank branch locations and management                            |
| `accounts`      | Customer accounts (Checking, Savings, Business, Fixed Deposit)  |
| `transactions`  | Full transaction history per account                            |
| `loans`         | Active and closed loan records                                  |
| `loan_payments` | Individual payment records per loan                             |
| `employees`     | Staff records per branch                                        |

### Entity Relationship Overview

```
customers ──< accounts ──< transactions
    │
    └──< loans ──< loan_payments

branches ──< accounts
branches ──< loans
branches ──< employees
```

---

## Views

| View                          | Purpose                                              |
|-------------------------------|------------------------------------------------------|
| `vw_customer_account_summary` | Balances broken down by account type per customer    |
| `vw_branch_performance`       | KPIs: deposits, loans, headcount, salary per branch  |
| `vw_loan_portfolio_health`    | Repayment progress + risk flag per loan              |
| `vw_dormant_accounts`         | Active accounts with 180+ days of inactivity         |

---

## Stored Procedures

| Procedure                      | Purpose                                              |
|--------------------------------|------------------------------------------------------|
| `sp_monthly_transaction_report`| Transaction summary for a given year and month       |
| `sp_customer_risk_profile`     | Full risk assessment for a specific customer         |
| `sp_branch_summary`            | Operational overview for a specific branch           |

All procedures include input validation and error handling via `SIGNAL SQLSTATE`.

**Usage examples:**
```sql
CALL sp_monthly_transaction_report(2024, 3);
CALL sp_customer_risk_profile(1);
CALL sp_branch_summary(2);
```

---

## Analysis Queries

| #  | Query                      | Business Purpose                              |
|----|----------------------------|-----------------------------------------------|
| 1  | Customer Account Summary   | Full balance overview per customer            |
| 2  | Deposits vs Withdrawals    | Cash flow analysis per account                |
| 3  | Branch Performance Report  | Deposits, loans, and loan-to-deposit ratio    |
| 4  | Top 5 Customers by Balance | Identify high-value clients                   |
| 5  | Monthly Transaction Volume | Activity trends across 2024                   |
| 6  | Loan Portfolio Health      | Repayment progress and remaining balances     |
| 7  | Late or Missed Payments    | At-risk customers for collections             |
| 8  | Account Type Distribution  | Balance and count per account type            |
| 9  | Customer Loan Exposure     | Debt-to-savings ratio per customer            |
| 10 | Dormant Accounts           | Accounts inactive for 180+ days               |
| 11 | Employee Salary Report     | Payroll cost per branch                       |
| 12 | High-Value Transactions    | Transactions above 50,000 SAR for compliance  |

---

## Advanced Queries

| #  | Query                              | Technique                        |
|----|------------------------------------|----------------------------------|
| 1  | Customer Balance Ranking           | `RANK()`, `PARTITION BY`         |
| 2  | Running Total of Deposits          | `SUM() OVER`, sliding window     |
| 3  | Late Payment Rate per Branch       | CTE + conditional aggregation    |
| 4  | High-Risk Customer Identification  | Multi-CTE + risk scoring         |
| 5  | Month-over-Month Growth            | CTE + `LAG()`                    |
| 6  | Top Account per Branch             | CTE + `RANK()` + `PARTITION BY`  |
| 7  | Employee Salary Percentile         | `PERCENT_RANK()`, `AVG() OVER`   |

---

## How to Run

```sql
-- 1. Create and select the database
CREATE DATABASE banking_db;
USE banking_db;

-- 2. Build the schema
SOURCE schema.sql;

-- 3. Load sample data
SOURCE sample_data.sql;

-- 4. Create views
SOURCE views.sql;

-- 5. Create stored procedures
SOURCE stored_procedures.sql;

-- 6. Run analysis or advanced queries
SOURCE analysis_queries.sql;
SOURCE advanced_queries.sql;
```

> Compatible with **MySQL 8.0+**

---

## Skills Demonstrated

**Schema Design**
- Normalization, primary keys, foreign keys, CHECK constraints
- ENUM types for controlled data domains
- Indexes for query performance optimization

**Views**
- Abstraction of complex joins for reuse across application and reporting layers
- Conditional aggregation within views

**Stored Procedures**
- Parameterized procedures with input validation
- Error handling with `SIGNAL SQLSTATE`
- Multi-result set procedures for complete entity profiles

**Advanced SQL**
- Window functions: `RANK()`, `LAG()`, `PERCENT_RANK()`, `SUM() OVER`
- Common Table Expressions (CTEs) for readable multi-step logic
- Multi-CTE composition for complex risk scoring

**Business Logic**
- Loan risk flagging and customer risk profiling
- Cash flow analysis and dormancy detection
- Compliance reporting (high-value transaction flagging)
- Branch-level KPI reporting

---

## Tools

- **Database:** MySQL 8.0
- **IDE:** MySQL Workbench / DBeaver
- **Version Control:** Git & GitHub

---

## Author

**Fadi**  
Database Administrator | SQL | MySQL | Database Design  

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue)](https://linkedin.com/in/unreallfadi)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-black)](https://github.com/unreallfadi)
