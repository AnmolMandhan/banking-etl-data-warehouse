CREATE DATABASE banking_dw;
USE banking_dw;
CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    city VARCHAR(50)
);
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    email VARCHAR(100),
    registration_date DATE,
    branch_id INT,
    FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
);

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    customer_id INT,
    account_type VARCHAR(30),
    balance DECIMAL(15,2),
    account_status VARCHAR(20),
    opening_date DATE,
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);



CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT,
    transaction_type VARCHAR(30),
    amount DECIMAL(15,2),
    transaction_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
);
SHOW TABLES;
DESCRIBE customers;
INSERT INTO branches (branch_id, branch_name, city)
VALUES
(1, 'Karachi Main Branch', 'Karachi'),
(2, 'Sukkur Branch', 'Sukkur'),
(3, 'Lahore Branch', 'Lahore'),
(4, 'Hyderabad Branch', 'Hyderabad');
INSERT INTO customers
(customer_id, customer_name, city, email, registration_date, branch_id)
VALUES
(101, 'Ali Khan', 'Karachi', 'ali@gmail.com', '2024-01-15', 1),
(102, 'Sara Ahmed', 'Sukkur', 'sara@gmail.com', '2024-02-10', 2),
(103, 'Ahmed Raza', 'Lahore', 'ahmed@gmail.com', '2024-03-05', 3),
(104, 'Ayesha Noor', 'Karachi', 'ayesha@gmail.com', '2024-04-20', 1),
(105, 'Usman Ali', 'Hyderabad', 'usman@gmail.com', '2024-05-12', 4),
(106, 'Fatima Khan', 'Sukkur', 'fatima@gmail.com', '2024-06-18', 2),
(107, 'Zain Ahmed', 'Lahore', 'zain@gmail.com', '2024-07-22', 3),
(108, 'Hina Malik', 'Karachi', 'hina@gmail.com', '2024-08-14', 1); 


INSERT INTO accounts
(account_id, customer_id, account_type, balance, account_status, opening_date)
VALUES
(201, 101, 'Savings', 80000.00, 'Active', '2024-01-20'),
(202, 102, 'Current', 40000.00, 'Active', '2024-02-15'),
(203, 101, 'Current', 20000.00, 'Active', '2024-03-01'),
(204, 104, 'Savings', 60000.00, 'Active', '2024-04-25'),
(205, 105, 'Savings', 15000.00, 'Active', '2024-05-20'),
(206, 106, 'Current', 35000.00, 'Active', '2024-06-25'),
(207, 107, 'Savings', 90000.00, 'Inactive', '2024-07-28'),
(208, 108, 'Current', 55000.00, 'Active', '2024-08-20'),
(209, 103, 'Savings', 45000.00, 'Active', '2024-09-10');

INSERT INTO transactions
(transaction_id, account_id, transaction_type, amount, transaction_date, status)
VALUES
(301, 201, 'Deposit', 10000.00, '2024-09-01', 'Success'),
(302, 201, 'Withdrawal', 5000.00, '2024-09-02', 'Success'),
(303, 202, 'Deposit', 15000.00, '2024-09-03', 'Success'),
(304, 203, 'Withdrawal', 3000.00, '2024-09-04', 'Failed'),
(305, 204, 'Deposit', 20000.00, '2024-09-05', 'Success'),
(306, 205, 'Withdrawal', 2000.00, '2024-09-06', 'Success'),
(307, 206, 'Deposit', 12000.00, '2024-09-07', 'Success'),
(308, 207, 'Deposit', 8000.00, '2024-09-08', 'Pending'),
(309, 208, 'Withdrawal', 4000.00, '2024-09-09', 'Success'),
(310, 209, 'Deposit', 18000.00, '2024-09-10', 'Success');


SELECT * FROM branches;
SELECT * FROM customers;

SELECT * FROM accounts;

SELECT * FROM transactions;

SELECT 'branches' AS table_name, COUNT(*) AS total_records FROM branches
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions;

CREATE TABLE stg_branches LIKE branches;
CREATE TABLE stg_customers LIKE customers;
CREATE TABLE stg_accounts LIKE accounts;
CREATE TABLE stg_transactions LIKE transactions;
SHOW TABLES;
INSERT INTO stg_branches
SELECT * FROM branches;

INSERT INTO stg_customers
SELECT * FROM customers;

INSERT INTO stg_accounts
SELECT * FROM accounts;

INSERT INTO stg_transactions
SELECT * FROM transactions;

SELECT * FROM stg_branches;

SELECT * FROM stg_customers;

SELECT
    'branches' AS table_name,
    (SELECT COUNT(*) FROM branches) AS source_count,
    (SELECT COUNT(*) FROM stg_branches) AS staging_count

UNION ALL

SELECT
    'customers',
    (SELECT COUNT(*) FROM customers),
    (SELECT COUNT(*) FROM stg_customers)

UNION ALL

SELECT
    'accounts',
    (SELECT COUNT(*) FROM accounts),
    (SELECT COUNT(*) FROM stg_accounts)

UNION ALL

SELECT
    'transactions',
    (SELECT COUNT(*) FROM transactions),
    (SELECT COUNT(*) FROM stg_transactions);
    
    
    INSERT INTO stg_customers
(customer_id, customer_name, city, email, registration_date, branch_id)
VALUES
(110, 'Ali Khan', 'Karachi', 'ali@gmail.com', '2024-09-16', 1),
(111, 'Mariam Noor', 'Karachi', 'mariam@gmail.com', '2024-09-17', 99);


INSERT INTO stg_accounts
(account_id, customer_id, account_type, balance, account_status, opening_date)
VALUES
(210, 101, 'Savings', -5000.00, 'Active', '2024-09-15'),
(211, 999, 'Current', 25000.00, 'Active', '2024-09-16'),
(212, 102, 'SavingsPlus', 30000.00, 'Active', '2024-09-17');


INSERT INTO stg_transactions
(transaction_id, account_id, transaction_type, amount, transaction_date, status)
VALUES
(311, 201, 'Deposit', 0.00, '2024-09-15', 'Success'),
(312, 201, 'Withdrawal', -2000.00, '2024-09-16', 'Success'),
(313, 999, 'Deposit', 5000.00, '2024-09-17', 'Success'),
(314, 202, 'Deposit', 7000.00, '2024-09-18', 'Completed');


SELECT 'Customers' AS table_name, COUNT(*) AS total_records
FROM stg_customers

UNION ALL

SELECT 'Accounts', COUNT(*)
FROM stg_accounts

UNION ALL

SELECT 'Transactions', COUNT(*)
FROM stg_transactions

UNION ALL

SELECT 'Branches', COUNT(*)
FROM stg_branches;

select * from stg_customers;


SELECT *
FROM stg_customers
WHERE customer_name IS NULL
   OR TRIM(customer_name) = ''
   OR city IS NULL
   OR TRIM(city) = ''
   OR email IS NULL
   OR TRIM(email) = ''
   OR registration_date IS NULL
   OR branch_id IS NULL;
   
   SELECT *
FROM stg_accounts
WHERE account_id IS NULL
   OR customer_id IS NULL
   OR account_type IS NULL
   OR TRIM(account_type) = ''
   OR balance IS NULL
   OR account_status IS NULL
   OR TRIM(account_status) = ''
   OR opening_date IS NULL;
   
   SELECT *
FROM stg_transactions
WHERE transaction_id IS NULL
   OR account_id IS NULL
   OR transaction_type IS NULL
   OR TRIM(transaction_type) = ''
   OR amount IS NULL
   OR transaction_date IS NULL
   OR status IS NULL
   OR TRIM(status) = '';
   
   SELECT *
FROM stg_branches
WHERE branch_id IS NULL
   OR branch_name IS NULL
   OR TRIM(branch_name) = ''
   OR city IS NULL
   OR TRIM(city) = '';
   
   SELECT customer_id, COUNT(*) AS total_records
FROM stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT
    LOWER(TRIM(email)) AS normalized_email,
    COUNT(*) AS total_records
FROM stg_customers
WHERE email IS NOT NULL
  AND TRIM(email) <> ''
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1;

SELECT
    account_id,
    transaction_type,
    amount,
    transaction_date,
    COUNT(*) AS total_records
FROM stg_transactions
GROUP BY
    account_id,
    transaction_type,
    amount,
    transaction_date
HAVING COUNT(*) > 1;

SELECT *
FROM stg_accounts
WHERE balance < 0;

SELECT DISTINCT account_type
FROM stg_accounts;

SELECT *
FROM stg_transactions
WHERE amount <= 0;

SELECT DISTINCT status
FROM stg_transactions;

SELECT DISTINCT account_status
FROM stg_accounts;

SELECT a.*
FROM stg_accounts a
LEFT JOIN stg_customers c
    ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


SELECT c.*
FROM stg_customers c
LEFT JOIN stg_branches b
    ON c.branch_id = b.branch_id
WHERE b.branch_id IS NULL;

SELECT t.*
FROM stg_transactions t
LEFT JOIN stg_accounts a
    ON t.account_id = a.account_id
WHERE a.account_id IS NULL;

SELECT
    a.account_id,
    a.customer_id,
    a.opening_date,
    c.registration_date
FROM stg_accounts a
JOIN stg_customers c
    ON a.customer_id = c.customer_id
WHERE a.opening_date < c.registration_date;

SELECT
    t.transaction_id,
    t.account_id,
    t.transaction_date,
    a.opening_date
FROM stg_transactions t
JOIN stg_accounts a
    ON t.account_id = a.account_id
WHERE t.transaction_date < a.opening_date;

SHOW CREATE TABLE stg_customers;


INSERT INTO customers
(customer_id, customer_name, city, email, registration_date, branch_id)
VALUES
(109, NULL, 'Karachi', 'newcustomer@gmail.com', '2024-09-15', 1),
(110, 'Mariam Noor', 'Karachi', '', '2024-09-16', 1),
(111, 'Bilal Ahmed', '', 'bilal@gmail', '2024-09-17', 2),
(112, 'Sana Ali', 'Sukkur', 'sana@gmail.com', '2024-09-18', 2);

INSERT INTO accounts
(account_id, customer_id, account_type, balance, account_status, opening_date)
VALUES
(210, 101, 'Savings', -5000.00, 'Active', '2024-09-15'),
(211, 102, 'SavingsPlus', 30000.00, 'Active', '2024-09-16'),
(212, 104, 'Current', 25000.00, NULL, '2024-09-17');

INSERT INTO transactions
(transaction_id, account_id, transaction_type, amount, transaction_date, status)
VALUES
(311, 201, 'Deposit', 0.00, '2024-09-15', 'Success'),
(312, 202, 'Withdrawal', -2000.00, '2024-09-16', 'Success'),
(313, 203, 'Deposit', 7000.00, '2024-09-17', 'Completed');


INSERT INTO branches
(branch_id, branch_name, city)
VALUES
(5, NULL, 'Karachi'),
(6, 'Multan Branch', '');



SELECT * FROM customers WHERE customer_id >= 109;

SELECT * FROM accounts WHERE account_id >= 210;

SELECT * FROM transactions WHERE transaction_id >= 311;

SELECT * FROM branches WHERE branch_id >= 5;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM stg_transactions;

DELETE FROM stg_accounts;

DELETE FROM stg_customers;

DELETE FROM stg_branches;



SELECT 'Customers - Source' AS table_name, COUNT(*) AS total_records
FROM customers
UNION ALL
SELECT 'Customers - Staging', COUNT(*)
FROM stg_customers
UNION ALL
SELECT 'Accounts - Source', COUNT(*)
FROM accounts
UNION ALL
SELECT 'Accounts - Staging', COUNT(*)
FROM stg_accounts
UNION ALL
SELECT 'Transactions - Source', COUNT(*)
FROM transactions
UNION ALL
SELECT 'Transactions - Staging', COUNT(*)
FROM stg_transactions
UNION ALL
SELECT 'Branches - Source', COUNT(*)
FROM branches
UNION ALL
SELECT 'Branches - Staging', COUNT(*)
FROM stg_branches;

INSERT INTO stg_branches
SELECT * FROM branches;

INSERT INTO stg_customers
SELECT * FROM customers;

INSERT INTO stg_accounts
SELECT * FROM accounts;

INSERT INTO stg_transactions
SELECT * FROM transactions;


SELECT *
FROM stg_customers
WHERE customer_id IS NULL
   OR customer_name IS NULL
   OR TRIM(customer_name) = ''
   OR city IS NULL
   OR TRIM(city) = ''
   OR email IS NULL
   OR TRIM(email) = ''
   OR registration_date IS NULL
   OR branch_id IS NULL;
   
   
   
   SELECT *
FROM stg_accounts
WHERE account_id IS NULL
   OR customer_id IS NULL
   OR account_type IS NULL
   OR TRIM(account_type) = ''
   OR balance IS NULL
   OR account_status IS NULL
   OR TRIM(account_status) = ''
   OR opening_date IS NULL;
   
   SELECT *
FROM stg_transactions
WHERE transaction_id IS NULL
   OR account_id IS NULL
   OR transaction_type IS NULL
   OR TRIM(transaction_type) = ''
   OR amount IS NULL
   OR transaction_date IS NULL
   OR status IS NULL
   OR TRIM(status) = '';
   
   SELECT *
FROM stg_branches
WHERE branch_id IS NULL
   OR branch_name IS NULL
   OR TRIM(branch_name) = ''
   OR city IS NULL
   OR TRIM(city) = '';
   
   
   SELECT customer_id, customer_name, email
FROM stg_customers
WHERE email  Not LIKE '%_@_%._%';

SELECT *
FROM stg_accounts
WHERE account_id IS NULL
   OR customer_id IS NULL
   OR account_type IS NULL
   OR TRIM(account_type) = ''
   OR balance IS NULL
   OR account_status IS NULL
   OR TRIM(account_status) = ''
   OR opening_date IS NULL;
   
   
   SELECT *
FROM stg_transactions
WHERE transaction_id IS NULL
   OR account_id IS NULL
   OR transaction_type IS NULL
   OR TRIM(transaction_type) = ''
   OR amount IS NULL
   OR transaction_date IS NULL
   OR status IS NULL
   OR TRIM(status) = '';
   
   SELECT *
FROM stg_branches
WHERE branch_id IS NULL
   OR branch_name IS NULL
   OR TRIM(branch_name) = ''
   OR city IS NULL
   OR TRIM(city) = '';
   
   
   SELECT *
FROM stg_accounts
WHERE balance < 0;

SELECT DISTINCT account_type
FROM stg_accounts;

SELECT *
FROM stg_accounts
WHERE account_type = 'SavingsPlus';

SELECT *
FROM stg_transactions
WHERE amount <= 0;

SELECT DISTINCT status
FROM stg_transactions;

SELECT *
FROM stg_transactions
WHERE status = 'Completed';

SELECT DISTINCT account_status
FROM stg_accounts;

SELECT *
FROM stg_accounts
WHERE account_status IS NULL
   OR TRIM(account_status) = '';
   
   
   
   SELECT
    customer_id,
    COUNT(*) AS total_records
FROM stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


SELECT
    LOWER(TRIM(email)) AS normalized_email,
    COUNT(*) AS total_records
FROM stg_customers
WHERE email IS NOT NULL
  AND TRIM(email) <> ''
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1;


SELECT
    account_id,
    transaction_type,
    amount,
    transaction_date,
    COUNT(*) AS total_records
FROM stg_transactions
GROUP BY
    account_id,
    transaction_type,
    amount,
    transaction_date
HAVING COUNT(*) > 1;


SELECT a.*
FROM stg_accounts a
LEFT JOIN stg_customers c
    ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


SELECT c.*
FROM stg_customers c
LEFT JOIN stg_branches b
    ON c.branch_id = b.branch_id
WHERE b.branch_id IS NULL;


SELECT
    a.account_id,
    a.customer_id,
    a.opening_date,
    c.registration_date
FROM stg_accounts a
INNER JOIN stg_customers c
    ON a.customer_id = c.customer_id
WHERE a.opening_date < c.registration_date;

SELECT
    t.transaction_id,
    t.account_id,
    t.transaction_date,
    a.opening_date
FROM stg_transactions t
INNER JOIN stg_accounts a
    ON t.account_id = a.account_id
WHERE t.transaction_date < a.opening_date;

CREATE TABLE data_quality_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50),
    issue_description VARCHAR(255),
    affected_records INT,
    audit_date DATE
);
INSERT INTO data_quality_audit
(table_name, issue_description, affected_records, audit_date)
VALUES
('stg_customers', 'Missing customer name', 1, CURDATE()),
('stg_customers', 'Empty email', 1, CURDATE()),
('stg_customers', 'Empty city', 1, CURDATE()),
('stg_customers', 'Invalid email format', 1, CURDATE());
ALTER TABLE data_quality_audit
ADD COLUMN record_id INT AFTER table_name;
SELECT *
FROM data_quality_audit;
INSERT INTO data_quality_audit
(table_name, record_id, issue_description, affected_records, audit_date)
VALUES
('stg_accounts', 210, 'Negative account balance', 1, CURDATE()),
('stg_accounts', 211, 'Unexpected account type', 1, CURDATE()),
('stg_accounts', 212, 'Missing account status', 1, CURDATE());

SELECT *
FROM data_quality_audit
WHERE table_name = 'stg_accounts';

UPDATE data_quality_audit
SET record_id = CASE audit_id
    WHEN 1 THEN 109
    WHEN 2 THEN 110
    WHEN 3 THEN 111
    WHEN 4 THEN 111
END
WHERE audit_id IN (1, 2, 3, 4);


INSERT INTO data_quality_audit
(table_name, record_id, issue_description, affected_records, audit_date)
VALUES
('stg_transactions', 311, 'Zero transaction amount', 1, CURDATE()),
('stg_transactions', 312, 'Negative transaction amount', 1, CURDATE()),
('stg_transactions', 313, 'Unexpected transaction status', 1, CURDATE());


SELECT *
FROM data_quality_audit
WHERE table_name = 'stg_transactions';


INSERT INTO data_quality_audit
(table_name, record_id, issue_description, affected_records, audit_date)
VALUES
('stg_branches', 5, 'Missing branch name', 1, CURDATE()),
('stg_branches', 6, 'Empty branch city', 1, CURDATE());

SELECT *
FROM data_quality_audit
WHERE table_name = 'stg_branches';


SELECT
    table_name,
    record_id,
    issue_description,
    affected_records,
    audit_date
FROM data_quality_audit
ORDER BY table_name, record_id;


CREATE TABLE rejected_records (
    reject_id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50),
    record_id INT,
    rejection_reason VARCHAR(255),
    rejected_date DATE
);

SELECT
    customer_id,
    customer_name,
    city,
    email,
    registration_date,
    branch_id
FROM stg_customers
WHERE customer_name IS NULL
   OR TRIM(customer_name) = ''
   OR city IS NULL
   OR TRIM(city) = ''
   OR email IS NULL
   OR TRIM(email) = ''
   OR email NOT LIKE '%_@_%._%';
   
   
   SELECT *
FROM rejected_records;

SELECT
    account_id,
    customer_id,
    account_type,
    balance,
    account_status
FROM stg_accounts
WHERE balance < 0
   OR account_type NOT IN ('Savings', 'Current')
   OR account_status IS NULL
   OR TRIM(account_status) = '';
   
   
   INSERT INTO rejected_records
(table_name, record_id, rejection_reason, rejected_date)
VALUES
('stg_accounts', 210, 'Negative account balance', CURDATE()),
('stg_accounts', 211, 'Unexpected account type', CURDATE()),
('stg_accounts', 212, 'Missing account status', CURDATE());



SELECT *
FROM rejected_records
WHERE table_name = 'stg_accounts';



SELECT
    transaction_id,
    account_id,
    transaction_type,
    amount,
    status
FROM stg_transactions
WHERE amount <= 0
   OR status NOT IN ('Success', 'Failed', 'Pending')
   OR status IS NULL
   OR TRIM(status) = '';
   
   INSERT INTO rejected_records
(table_name, record_id, rejection_reason, rejected_date)
VALUES
('stg_transactions', 311, 'Zero transaction amount', CURDATE()),
('stg_transactions', 312, 'Negative transaction amount', CURDATE()),
('stg_transactions', 313, 'Unexpected transaction status', CURDATE());


SELECT *
FROM rejected_records
WHERE table_name = 'stg_transactions';


SELECT
    branch_id,
    branch_name,
    city
FROM stg_branches
WHERE branch_name IS NULL
   OR TRIM(branch_name) = ''
   OR city IS NULL
   OR TRIM(city) = '';
   INSERT INTO rejected_records
(table_name, record_id, rejection_reason, rejected_date)
VALUES
('stg_branches', 5, 'Missing branch name', CURDATE()),
('stg_branches', 6, 'Empty branch city', CURDATE());


SELECT *
FROM rejected_records
WHERE table_name = 'stg_branches';


SELECT
    table_name,
    record_id,
    rejection_reason,
    rejected_date
FROM rejected_records
ORDER BY table_name, record_id;



CREATE TABLE clean_branches LIKE branches;

CREATE TABLE clean_customers LIKE customers;

CREATE TABLE clean_accounts LIKE accounts;

CREATE TABLE clean_transactions LIKE transactions;


SELECT COUNT(*) AS total_records FROM clean_branches;

SELECT COUNT(*) AS total_records FROM clean_customers;

SELECT COUNT(*) AS total_records FROM clean_accounts;

SELECT COUNT(*) AS total_records FROM clean_transactions;



INSERT INTO clean_branches
(branch_id, branch_name, city)
SELECT
    branch_id,
    branch_name,
    city
FROM stg_branches
WHERE branch_name IS NOT NULL
  AND TRIM(branch_name) <> ''
  AND city IS NOT NULL
  AND TRIM(city) <> '';
  
  SELECT *
FROM clean_branches;


INSERT INTO clean_customers
(customer_id, customer_name, city, email, registration_date, branch_id)
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.email,
    c.registration_date,
    c.branch_id
FROM stg_customers c
INNER JOIN clean_branches b
    ON c.branch_id = b.branch_id
WHERE c.customer_name IS NOT NULL
  AND TRIM(c.customer_name) <> ''
  AND c.city IS NOT NULL
  AND TRIM(c.city) <> ''
  AND c.email IS NOT NULL
  AND TRIM(c.email) <> ''
  AND c.email LIKE '%_@_%._%';
  
  
  SELECT *
FROM clean_customers;


INSERT INTO clean_accounts
(account_id, customer_id, account_type, balance, account_status, opening_date)
SELECT
    a.account_id,
    a.customer_id,
    a.account_type,
    a.balance,
    a.account_status,
    a.opening_date
FROM stg_accounts a
INNER JOIN clean_customers c
    ON a.customer_id = c.customer_id
WHERE a.balance >= 0
  AND a.account_type IN ('Savings', 'Current')
  AND a.account_status IN ('Active', 'Inactive');
  
  
  SELECT *
FROM clean_accounts;


SELECT COUNT(*) AS total_clean_accounts
FROM clean_accounts;


INSERT INTO clean_transactions
(transaction_id, account_id, transaction_type, amount, transaction_date, status)
SELECT
    t.transaction_id,
    t.account_id,
    t.transaction_type,
    t.amount,
    t.transaction_date,
    t.status
FROM stg_transactions t
INNER JOIN clean_accounts a
    ON t.account_id = a.account_id
WHERE t.amount > 0
  AND t.status IN ('Success', 'Failed', 'Pending');
  
  
  SELECT *
FROM clean_transactions;


SELECT 'clean_branches' AS table_name,
       COUNT(*) AS total_records
FROM clean_branches

UNION ALL

SELECT 'clean_customers',
       COUNT(*)
FROM clean_customers

UNION ALL

SELECT 'clean_accounts',
       COUNT(*)
FROM clean_accounts

UNION ALL

SELECT 'clean_transactions',
       COUNT(*)
FROM clean_transactions;



SELECT 'clean_branches' AS table_name, COUNT(*) AS total_records
FROM clean_branches

UNION ALL

SELECT 'clean_customers', COUNT(*)
FROM clean_customers

UNION ALL

SELECT 'clean_accounts', COUNT(*)
FROM clean_accounts

UNION ALL

SELECT 'clean_transactions', COUNT(*)
FROM clean_transactions;

SELECT 'branches' AS table_name,
       (SELECT COUNT(*) FROM branches) AS source_count,
       (SELECT COUNT(*) FROM stg_branches) AS staging_count

UNION ALL

SELECT 'customers',
       (SELECT COUNT(*) FROM customers),
       (SELECT COUNT(*) FROM stg_customers)

UNION ALL

SELECT 'accounts',
       (SELECT COUNT(*) FROM accounts),
       (SELECT COUNT(*) FROM stg_accounts)

UNION ALL

SELECT 'transactions',
       (SELECT COUNT(*) FROM transactions),
       (SELECT COUNT(*) FROM stg_transactions);
       
       
       SELECT
    'branches' AS table_name,
    (SELECT COUNT(*) FROM stg_branches) AS staging_count,
    (SELECT COUNT(*) FROM clean_branches) AS clean_count,
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_branches') AS rejected_count

UNION ALL

SELECT
    'customers',
    (SELECT COUNT(*) FROM stg_customers),
    (SELECT COUNT(*) FROM clean_customers),
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_customers')

UNION ALL

SELECT
    'accounts',
    (SELECT COUNT(*) FROM stg_accounts),
    (SELECT COUNT(*) FROM clean_accounts),
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_accounts')

UNION ALL

SELECT
    'transactions',
    (SELECT COUNT(*) FROM stg_transactions),
    (SELECT COUNT(*) FROM clean_transactions),
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_transactions');
     
     
     SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.email
FROM stg_customers c
LEFT JOIN clean_customers cc
    ON c.customer_id = cc.customer_id
LEFT JOIN rejected_records r
    ON c.customer_id = r.record_id
    AND r.table_name = 'stg_customers'
WHERE cc.customer_id IS NULL
  AND r.record_id IS NULL;
  
  
  INSERT INTO rejected_records
(table_name, record_id, rejection_reason, rejected_date)
VALUES
('stg_customers', 109, 'Missing customer name', CURDATE()),
('stg_customers', 110, 'Empty email', CURDATE()),
('stg_customers', 111, 'Empty city and invalid email', CURDATE());


SELECT *
FROM rejected_records
WHERE table_name = 'stg_customers';



SELECT
    'branches' AS table_name,
    (SELECT COUNT(*) FROM stg_branches) AS staging_count,
    (SELECT COUNT(*) FROM clean_branches) AS clean_count,
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_branches') AS rejected_count

UNION ALL

SELECT
    'customers',
    (SELECT COUNT(*) FROM stg_customers),
    (SELECT COUNT(*) FROM clean_customers),
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_customers')

UNION ALL

SELECT
    'accounts',
    (SELECT COUNT(*) FROM stg_accounts),
    (SELECT COUNT(*) FROM clean_accounts),
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_accounts')

UNION ALL

SELECT
    'transactions',
    (SELECT COUNT(*) FROM stg_transactions),
    (SELECT COUNT(*) FROM clean_transactions),
    (SELECT COUNT(*) FROM rejected_records
     WHERE table_name = 'stg_transactions');
     
     
     
     CREATE TABLE dim_branch (
    branch_key INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT,
    branch_name VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO dim_branch
(branch_id, branch_name, city)
SELECT
    branch_id,
    branch_name,
    city
FROM clean_branches;



SELECT *
FROM dim_branch;


CREATE TABLE dim_customer (
    customer_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    email VARCHAR(100),
    registration_date DATE,
    branch_key INT
);



INSERT INTO dim_customer
(
    customer_id,
    customer_name,
    city,
    email,
    registration_date,
    branch_key
)
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.email,
    c.registration_date,
    b.branch_key
FROM clean_customers c
INNER JOIN dim_branch b
    ON c.branch_id = b.branch_id;
    
    
    SELECT *
FROM dim_customer;


CREATE TABLE dim_account (
    account_key INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT,
    customer_key INT,
    account_type VARCHAR(30),
    balance DECIMAL(15,2),
    account_status VARCHAR(20),
    opening_date DATE
);


INSERT INTO dim_account
(
    account_id,
    customer_key,
    account_type,
    balance,
    account_status,
    opening_date
)
SELECT
    a.account_id,
    c.customer_key,
    a.account_type,
    a.balance,
    a.account_status,
    a.opening_date
FROM clean_accounts a
INNER JOIN dim_customer c
    ON a.customer_id = c.customer_id;
    
    
    SELECT *
FROM dim_date;

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE,
    day INT,
    month INT,
    month_name VARCHAR(20),
    quarter INT,
    year INT
);



INSERT INTO dim_date
(
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year
)
SELECT DISTINCT
    DATE_FORMAT(transaction_date, '%Y%m%d') + 0,
    transaction_date,
    DAY(transaction_date),
    MONTH(transaction_date),
    MONTHNAME(transaction_date),
    QUARTER(transaction_date),
    YEAR(transaction_date)
FROM clean_transactions;


SELECT *
FROM dim_date
ORDER BY full_date;


CREATE TABLE fact_transactions (
    transaction_key INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT,
    account_key INT,
    customer_key INT,
    branch_key INT,
    date_key INT,
    transaction_type VARCHAR(30),
    amount DECIMAL(15,2),
    status VARCHAR(20)
);


INSERT INTO fact_transactions
(
    transaction_id,
    account_key,
    customer_key,
    branch_key,
    date_key,
    transaction_type,
    amount,
    status
)
SELECT
    t.transaction_id,
    a.account_key,
    c.customer_key,
    c.branch_key,
    d.date_key,
    t.transaction_type,
    t.amount,
    t.status
FROM clean_transactions t
INNER JOIN dim_account a
    ON t.account_id = a.account_id
INNER JOIN dim_customer c
    ON a.customer_id = c.customer_id
INNER JOIN dim_date d
    ON t.transaction_date = d.full_date;
    
    
    
    SELECT *
FROM fact_transactions;



DESCRIBE dim_account;


INSERT INTO fact_transactions
(
    transaction_id,
    account_key,
    customer_key,
    branch_key,
    date_key,
    transaction_type,
    amount,
    status
)
SELECT
    t.transaction_id,
    a.account_key,
    c.customer_key,
    c.branch_key,
    d.date_key,
    t.transaction_type,
    t.amount,
    t.status
FROM clean_transactions t
INNER JOIN dim_account a
    ON t.account_id = a.account_id
INNER JOIN dim_customer c
    ON a.customer_key = c.customer_key
INNER JOIN dim_date d
    ON t.transaction_date = d.full_date;
    
    SELECT *
FROM fact_transactions;



SELECT
    f.transaction_id,
    c.customer_name,
    b.branch_name,
    a.account_type,
    d.full_date,
    f.transaction_type,
    f.amount,
    f.status
FROM fact_transactions f
INNER JOIN dim_account a
    ON f.account_key = a.account_key
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
INNER JOIN dim_branch b
    ON f.branch_key = b.branch_key
INNER JOIN dim_date d
    ON f.date_key = d.date_key;
    
    
    
    SELECT
    SUM(amount) AS total_deposits
FROM fact_transactions
WHERE transaction_type = 'Deposit'
  AND status = 'Success';
  
  
  SELECT
    SUM(amount) AS total_withdrawals
FROM fact_transactions
WHERE transaction_type = 'Withdrawal'
  AND status = 'Success';
  
  
  
  SELECT
    transaction_type,
    SUM(amount) AS total_amount,
    COUNT(*) AS total_transactions
FROM fact_transactions
WHERE status = 'Success'
GROUP BY transaction_type;


SELECT
    b.branch_name,
    COUNT(f.transaction_id) AS total_transactions,
    SUM(f.amount) AS total_amount
FROM fact_transactions f
INNER JOIN dim_branch b
    ON f.branch_key = b.branch_key
WHERE f.status = 'Success'
GROUP BY b.branch_name
ORDER BY total_amount DESC;


SELECT
    d.year,
    d.month_name,
    f.transaction_type,
    COUNT(f.transaction_id) AS total_transactions,
    SUM(f.amount) AS total_amount
FROM fact_transactions f
INNER JOIN dim_date d
    ON f.date_key = d.date_key
WHERE f.status = 'Success'
GROUP BY
    d.year,
    d.month,
    d.month_name,
    f.transaction_type
ORDER BY
    d.year,
    d.month;
    
    
    
    SELECT
    c.customer_name,
    COUNT(f.transaction_id) AS total_transactions,
    SUM(f.amount) AS total_amount
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'Success'
GROUP BY
    c.customer_key,
    c.customer_name
ORDER BY total_amount DESC;


SELECT
    status,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM fact_transactions
GROUP BY status
ORDER BY total_transactions DESC;

SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN status = 'Success' THEN 1
        ELSE 0
    END) AS successful_transactions,
    ROUND(
        SUM(CASE
            WHEN status = 'Success' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS success_rate_percentage
FROM fact_transactions;


SELECT
    status,
    COUNT(*) AS total_transactions
FROM fact_transactions
GROUP BY status
ORDER BY status;



SELECT
    transaction_id,
    transaction_type,
    amount,
    status
FROM fact_transactions
ORDER BY transaction_id;



SELECT
    transaction_id,
    transaction_type,
    amount,
    status,
    CASE
        WHEN status = 'Success'
            THEN 'Successful'
        WHEN status = 'Failed'
            THEN 'Unsuccessful'
        WHEN status = 'Pending'
            THEN 'Awaiting Processing'
        ELSE 'Unknown'
    END AS transaction_category
FROM fact_transactions
ORDER BY transaction_id;



SELECT
    b.branch_name,
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN f.status = 'Success' THEN 1
        ELSE 0
    END) AS successful_transactions,
    ROUND(
        SUM(CASE
            WHEN f.status = 'Success' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS success_rate
FROM fact_transactions f
INNER JOIN dim_branch b
    ON f.branch_key = b.branch_key
GROUP BY
    b.branch_key,
    b.branch_name
ORDER BY success_rate DESC;


SELECT
    c.customer_name,
    COUNT(f.transaction_id) AS total_transactions,
    SUM(f.amount) AS total_amount
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'Success'
GROUP BY
    c.customer_key,
    c.customer_name
ORDER BY total_amount DESC
LIMIT 5;



SELECT
    b.branch_name,
    COUNT(*) AS total_transactions,
    ROUND(AVG(f.amount), 2) AS average_transaction_amount
FROM fact_transactions f
INNER JOIN dim_branch b
    ON f.branch_key = b.branch_key
WHERE f.status = 'Success'
GROUP BY
    b.branch_key,
    b.branch_name
ORDER BY average_transaction_amount DESC;



SELECT
    a.account_id,
    c.customer_name,
    a.account_type,
    a.account_status
FROM dim_account a
INNER JOIN dim_customer c
    ON a.customer_key = c.customer_key
LEFT JOIN fact_transactions f
    ON a.account_key = f.account_key
    AND f.status = 'Success'
WHERE f.transaction_id IS NULL;



SELECT
    c.customer_name,
    COUNT(f.transaction_id) AS total_deposits,
    SUM(f.amount) AS total_deposit_amount
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.transaction_type = 'Deposit'
  AND f.status = 'Success'
GROUP BY
    c.customer_key,
    c.customer_name
ORDER BY total_deposit_amount DESC;



SELECT
    c.customer_name,
    COUNT(a.account_key) AS total_accounts
FROM dim_customer c
INNER JOIN dim_account a
    ON c.customer_key = a.customer_key
GROUP BY
    c.customer_key,
    c.customer_name
HAVING COUNT(a.account_key) > 1
ORDER BY total_accounts DESC;


SELECT
    c.customer_name,
    f.transaction_id,
    f.amount,
    ROW_NUMBER() OVER (
        ORDER BY f.amount DESC
    ) AS row_num
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'Success';



SELECT
    c.customer_name,
    f.transaction_id,
    f.amount,
    RANK() OVER (
        ORDER BY f.amount DESC
    ) AS transaction_rank
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'Success';


SELECT
    c.customer_name,
    f.transaction_id,
    f.amount,
    DENSE_RANK() OVER (
        ORDER BY f.amount DESC
    ) AS dense_rank_number
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'Success';
SHOW TABLES;
SELECT *
FROM data_quality_audit
ORDER BY audit_id;
SELECT
    transaction_id,
    amount,
    transaction_rank
FROM (
    SELECT
        transaction_id,
        amount,
        DENSE_RANK() OVER (
            ORDER BY amount DESC
        ) AS transaction_rank
    FROM fact_transactions
    WHERE status = 'Success'
) AS ranked_transactions
WHERE transaction_rank = 2;


SELECT MAX(amount) AS second_highest_amount
FROM fact_transactions
WHERE status = 'Success'
  AND amount < (
      SELECT MAX(amount)
      FROM fact_transactions
      WHERE status = 'Success'
  );
  
  SELECT
    c.customer_name,
    f.transaction_id,
    f.amount,
    ROW_NUMBER() OVER (
        PARTITION BY c.customer_key
        ORDER BY f.amount DESC
    ) AS customer_transaction_rank
FROM fact_transactions f
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'Success'
ORDER BY c.customer_name, customer_transaction_rank;




SELECT
    table_name,
    record_id,
    rejection_reason,
    rejected_date
FROM rejected_records
ORDER BY table_name, record_id;


SELECT
    table_name,
    COUNT(*) AS rejected_count
FROM rejected_records
GROUP BY table_name
ORDER BY table_name;


SELECT COUNT(*) AS total_rejected_records
FROM rejected_records;


SELECT *
FROM rejected_records
ORDER BY reject_id;



DESCRIBE data_quality_audit;


SELECT *
FROM data_quality_audit
ORDER BY audit_id;
SELECT COUNT(*) AS total_audit_records
FROM data_quality_audit;


SELECT table_name, COUNT(*) AS issue_count
FROM data_quality_audit
GROUP BY table_name
ORDER BY table_name;



SELECT COUNT(*) AS total_audit_records
FROM data_quality_audit;


SELECT table_name, COUNT(*) AS issue_count
FROM data_quality_audit
GROUP BY table_name
ORDER BY table_name;





SELECT 'branches' AS table_name, COUNT(*) AS total_records FROM branches
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'stg_branches', COUNT(*) FROM stg_branches
UNION ALL
SELECT 'stg_customers', COUNT(*) FROM stg_customers
UNION ALL
SELECT 'stg_accounts', COUNT(*) FROM stg_accounts
UNION ALL
SELECT 'stg_transactions', COUNT(*) FROM stg_transactions
UNION ALL
SELECT 'rejected_records', COUNT(*) FROM rejected_records
UNION ALL
SELECT 'data_quality_audit', COUNT(*) FROM data_quality_audit;


SHOW TABLES;


SELECT 'clean_branches' AS table_name, COUNT(*) AS total_records FROM clean_branches
UNION ALL
SELECT 'clean_customers', COUNT(*) FROM clean_customers
UNION ALL
SELECT 'clean_accounts', COUNT(*) FROM clean_accounts
UNION ALL
SELECT 'clean_transactions', COUNT(*) FROM clean_transactions;



SELECT 'dim_branch' AS table_name, COUNT(*) AS total_records FROM dim_branch
UNION ALL
SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL
SELECT 'dim_account', COUNT(*) FROM dim_account
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'fact_transactions', COUNT(*) FROM fact_transactions;




SELECT
    'clean_transactions' AS table_name,
    COUNT(*) AS total_records,
    SUM(amount) AS total_amount
FROM clean_transactions

UNION ALL

SELECT
    'fact_transactions',
    COUNT(*),
    SUM(amount)
FROM fact_transactions;




SELECT
    COUNT(*) AS orphan_branch_records
FROM fact_transactions f
LEFT JOIN dim_branch d
    ON f.branch_key = d.branch_key
WHERE d.branch_key IS NULL;

SELECT
    COUNT(*) AS orphan_customer_records
FROM fact_transactions f
LEFT JOIN dim_customer d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL;

SELECT
    COUNT(*) AS orphan_account_records
FROM fact_transactions f
LEFT JOIN dim_account d
    ON f.account_key = d.account_key
WHERE d.account_key IS NULL;

SELECT
    COUNT(*) AS orphan_date_records
FROM fact_transactions f
LEFT JOIN dim_date d
    ON f.date_key = d.date_key
WHERE d.date_key IS NULL;