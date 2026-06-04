-- ============================================================
-- SAMPLE DATA: Banking & Finance Database
-- ============================================================

-- ------------------------------------------------------------
-- BRANCHES
-- ------------------------------------------------------------
INSERT INTO branches (branch_name, city, region, manager_name, opened_date) VALUES
('Riyadh Main Branch',      'Riyadh',   'Central',  'Ahmed Al-Otaibi',   '2010-03-15'),
('Jeddah Corniche Branch',  'Jeddah',   'West',     'Sara Al-Ghamdi',    '2012-07-20'),
('Dammam Business Branch',  'Dammam',   'East',     'Khalid Al-Shehri',  '2014-01-10'),
('Madinah Branch',          'Madinah',  'West',     'Nora Al-Harbi',     '2016-05-05'),
('Khobar Branch',           'Khobar',   'East',     'Omar Al-Zahrani',   '2018-09-01');

-- ------------------------------------------------------------
-- CUSTOMERS
-- ------------------------------------------------------------
INSERT INTO customers (first_name, last_name, email, phone, date_of_birth, national_id, city) VALUES
('Mohammed',  'Al-Rashid',  'mo.rashid@email.com',    '0501112233', '1985-04-10', 'SA100001', 'Riyadh'),
('Fatima',    'Al-Qahtani', 'fatima.q@email.com',     '0502223344', '1990-08-22', 'SA100002', 'Jeddah'),
('Abdullah',  'Al-Dossari', 'abdulah.d@email.com',    '0503334455', '1978-12-05', 'SA100003', 'Dammam'),
('Nora',      'Al-Shammari','nora.sh@email.com',      '0504445566', '1995-02-18', 'SA100004', 'Riyadh'),
('Khalid',    'Al-Otaibi',  'khalid.o@email.com',     '0505556677', '1982-07-30', 'SA100005', 'Khobar'),
('Sara',      'Al-Harbi',   'sara.harbi@email.com',   '0506667788', '1992-11-14', 'SA100006', 'Madinah'),
('Tariq',     'Al-Zahrani', 'tariq.z@email.com',      '0507778899', '1975-03-25', 'SA100007', 'Jeddah'),
('Hessa',     'Al-Ghamdi',  'hessa.g@email.com',      '0508889900', '1988-06-09', 'SA100008', 'Riyadh'),
('Faisal',    'Al-Anazi',   'faisal.a@email.com',     '0509990011', '1993-09-17', 'SA100009', 'Dammam'),
('Lina',      'Al-Subaie',  'lina.sub@email.com',     '0501231234', '1997-01-28', 'SA100010', 'Riyadh');

-- ------------------------------------------------------------
-- EMPLOYEES
-- ------------------------------------------------------------
INSERT INTO employees (branch_id, first_name, last_name, role, salary, hire_date) VALUES
(1, 'Rami',    'Al-Mutairi', 'Senior Analyst',   18000.00, '2015-06-01'),
(1, 'Dana',    'Al-Fahad',   'Teller',            8000.00, '2019-03-15'),
(2, 'Yousef',  'Al-Malki',   'Loan Officer',     14000.00, '2017-09-10'),
(3, 'Hind',    'Al-Najdi',   'Account Manager',  12000.00, '2018-04-20'),
(4, 'Bassam',  'Al-Asmari',  'Teller',            8500.00, '2020-01-05'),
(5, 'Rana',    'Al-Osaimi',  'Senior Analyst',   17000.00, '2016-11-22');

-- ------------------------------------------------------------
-- ACCOUNTS
-- ------------------------------------------------------------
INSERT INTO accounts (customer_id, branch_id, account_type, account_number, balance, opened_date) VALUES
(1,  1, 'Checking',      'ACC-1001-0001', 45200.00,   '2015-01-10'),
(1,  1, 'Savings',       'ACC-1001-0002', 120000.00,  '2015-01-10'),
(2,  2, 'Savings',       'ACC-1002-0001', 85000.00,   '2017-03-22'),
(3,  3, 'Business',      'ACC-1003-0001', 320000.00,  '2014-07-05'),
(4,  1, 'Checking',      'ACC-1004-0001', 18500.00,   '2019-09-14'),
(5,  5, 'Fixed Deposit', 'ACC-1005-0001', 500000.00,  '2018-02-28'),
(6,  4, 'Savings',       'ACC-1006-0001', 22000.00,   '2020-06-01'),
(7,  2, 'Checking',      'ACC-1007-0001', 9400.00,    '2016-08-19'),
(8,  1, 'Savings',       'ACC-1008-0001', 67000.00,   '2021-12-10'),
(9,  3, 'Business',      'ACC-1009-0001', 215000.00,  '2013-05-30'),
(10, 1, 'Checking',      'ACC-1010-0001', 5500.00,    '2022-03-07');

-- ------------------------------------------------------------
-- TRANSACTIONS
-- ------------------------------------------------------------
INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description, reference_number, transaction_date) VALUES
(1, 'Deposit',    10000.00, 45200.00,  'Salary deposit',        'TXN-20240101-001', '2024-01-01 09:00:00'),
(1, 'Withdrawal',  2000.00, 43200.00,  'ATM withdrawal',        'TXN-20240105-002', '2024-01-05 14:30:00'),
(1, 'Transfer',    5000.00, 38200.00,  'Transfer to savings',   'TXN-20240110-003', '2024-01-10 11:00:00'),
(2, 'Deposit',     5000.00,120000.00,  'Transfer from checking','TXN-20240110-004', '2024-01-10 11:01:00'),
(3, 'Deposit',    20000.00, 85000.00,  'Monthly savings',       'TXN-20240102-005', '2024-01-02 10:15:00'),
(4, 'Deposit',    50000.00,320000.00,  'Business revenue',      'TXN-20240103-006', '2024-01-03 08:45:00'),
(4, 'Payment',    15000.00,305000.00,  'Supplier payment',      'TXN-20240115-007', '2024-01-15 13:00:00'),
(5, 'Withdrawal',  3000.00, 15500.00,  'Utility payment',       'TXN-20240107-008', '2024-01-07 16:20:00'),
(6, 'Deposit',   500000.00,500000.00,  'Fixed deposit funding', 'TXN-20240201-009', '2024-02-01 09:30:00'),
(7, 'Deposit',     8000.00, 22000.00,  'Salary deposit',        'TXN-20240101-010', '2024-01-01 09:05:00'),
(8, 'Withdrawal',  1200.00,  8200.00,  'Online purchase',       'TXN-20240112-011', '2024-01-12 20:10:00'),
(9, 'Deposit',    30000.00, 67000.00,  'Freelance payment',     'TXN-20240104-012', '2024-01-04 14:00:00'),
(10,'Deposit',    80000.00,215000.00,  'Business revenue',      'TXN-20240106-013', '2024-01-06 10:00:00'),
(11,'Deposit',     4000.00,  5500.00,  'Salary deposit',        'TXN-20240101-014', '2024-01-01 09:10:00'),
(11,'Fee',           25.00,  5475.00,  'Monthly account fee',   'TXN-20240131-015', '2024-01-31 00:01:00');

-- ------------------------------------------------------------
-- LOANS
-- ------------------------------------------------------------
INSERT INTO loans (customer_id, branch_id, loan_type, principal, interest_rate, term_months, monthly_payment, amount_paid, start_date, end_date) VALUES
(1, 1, 'Mortgage',  800000.00, 4.50, 240, 5066.00,  60792.00, '2019-06-01', '2039-06-01'),
(2, 2, 'Auto',       80000.00, 6.00,  60, 1546.00,  27828.00, '2021-03-01', '2026-03-01'),
(3, 3, 'Business',  500000.00, 5.50, 120, 5428.00,  97704.00, '2020-01-01', '2030-01-01'),
(5, 5, 'Personal',   30000.00, 7.00,  36,  926.00,  11112.00, '2022-09-01', '2025-09-01'),
(7, 2, 'Mortgage',  350000.00, 4.75, 180, 2718.00,   0.00,    '2024-01-01', '2039-01-01'),
(9, 3, 'Business',  200000.00, 6.50,  84, 2985.00,  35820.00, '2021-07-01', '2028-07-01');

-- ------------------------------------------------------------
-- LOAN PAYMENTS
-- ------------------------------------------------------------
INSERT INTO loan_payments (loan_id, amount_paid, payment_date, payment_method, status) VALUES
(1, 5066.00, '2024-01-01', 'Auto Debit',     'On Time'),
(1, 5066.00, '2024-02-01', 'Auto Debit',     'On Time'),
(1, 5066.00, '2024-03-01', 'Auto Debit',     'On Time'),
(2, 1546.00, '2024-01-05', 'Bank Transfer',  'On Time'),
(2, 1546.00, '2024-02-05', 'Bank Transfer',  'On Time'),
(3, 5428.00, '2024-01-10', 'Auto Debit',     'On Time'),
(3, 5428.00, '2024-02-10', 'Auto Debit',     'On Time'),
(4, 926.00,  '2024-01-15', 'Bank Transfer',  'On Time'),
(4, 926.00,  '2024-03-15', 'Bank Transfer',  'Late'),
(5, 2718.00, '2024-01-20', 'Auto Debit',     'On Time'),
(6, 2985.00, '2024-01-10', 'Auto Debit',     'On Time'),
(6, 2985.00, '2024-02-10', 'Auto Debit',     'On Time');
