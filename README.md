# Banking & Finance SQL Project

A complete relational database project for a retail banking system, built to demonstrate real-world SQL skills including schema design, data modeling, and business analysis.

---

## Project Structure

```
banking-finance-sql/
│
├── schema.sql            # Database design: tables, constraints, indexes
├── sample_data.sql       # Realistic sample data for all tables
├── analysis_queries.sql  # 12 business analysis queries
└── README.md
```

---

## Database Schema

### Tables

| Table | Description |
|---|---|
| `customers` | Customer personal information |
| `branches` | Bank branch locations and management |
| `accounts` | Customer accounts (Checking, Savings, Business, Fixed Deposit) |
| `transactions` | Full transaction history per account |
| `loans` | Active and closed loan records |
| `loan_payments` | Individual payment records per loan |
| `employees` | Staff records per branch |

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

## Analysis Queries

| # | Query | Business Purpose |
|---|---|---|
| 1 | Customer Account Summary | Full balance overview per customer |
| 2 | Deposits vs Withdrawals | Cash flow analysis per account |
| 3 | Branch Performance Report | Deposits, loans, and loan-to-deposit ratio |
| 4 | Top 5 Customers by Balance | Identify high-value clients |
| 5 | Monthly Transaction Volume | Activity trends across 2024 |
| 6 | Loan Portfolio Health | Repayment progress and remaining balances |
| 7 | Late or Missed Payments | At-risk customers for collections |
| 8 | Account Type Distribution | Balance and count per account type |
| 9 | Customer Loan Exposure | Debt-to-savings ratio per customer |
| 10 | Dormant Accounts | Accounts inactive for 180+ days |
| 11 | Employee Salary Report | Payroll cost per branch |
| 12 | High-Value Transactions | Transactions above 50,000 SAR for compliance |

---

## How to Run

1. Create a new database:
   ```sql
   CREATE DATABASE banking_db;
   USE banking_db;
   ```

2. Run the schema file:
   ```sql
   SOURCE schema.sql;
   ```

3. Load sample data:
   ```sql
   SOURCE sample_data.sql;
   ```

4. Run any analysis query from:
   ```sql
   SOURCE analysis_queries.sql;
   ```

> Compatible with **MySQL 8.0+**

---

## Skills Demonstrated

- Relational database design and normalization
- Primary keys, foreign keys, and constraints
- ENUM types and CHECK constraints
- Indexes for query performance
- Aggregate functions: `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`
- Conditional aggregation with `CASE WHEN`
- Multi-table `JOIN` operations
- `GROUP BY`, `HAVING`, `ORDER BY`
- Date functions: `DATE_FORMAT`, `DATEDIFF`, `YEAR`
- NULL handling with `NULLIF`
- Subquery-free, readable query structure

---

## Tools

- **Database:** MySQL 8.0
- **IDE:** MySQL Workbench / DBeaver
- **Version Control:** Git & GitHub

---

## Author

**Fadi**
SQL Developer | Database Design | Data Analysis

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue)](https://linkedin.com)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-black)](https://github.com)
