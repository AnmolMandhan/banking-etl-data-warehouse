# Banking ETL Pipeline & Data Warehouse

## Project Overview

This project focuses on building a banking data integration and analytics solution using Python, MySQL, SQL, and Power BI.

The project extracts banking data, performs data cleaning and validation, identifies invalid records, maintains data quality audit logs, and organizes validated data into a dimensional data warehouse for reporting and analysis.

## Technologies Used

- Python 3.10
- Pandas
- MySQL 8.0
- SQL
- SQLAlchemy
- PyMySQL
- Power BI
- VS Code

## ETL Pipeline Architecture

The project follows an ETL (Extract, Transform, Load) workflow:

**1. Extract**
- Extracted banking data from MySQL source tables.
- Worked with branches, customers, accounts, and transactions.

**2. Transform**
- Performed data cleaning and validation using Python and Pandas.
- Checked missing values, blank values, duplicate records, invalid email formats, and incorrect data.
- Validated account balances, account types, transaction amounts, and transaction statuses.
- Checked referential integrity between related banking tables.

**3. Load**
- Organized extracted data into staging tables.
- Stored valid records in clean tables.
- Stored rejected records with their rejection reasons.
- Maintained data quality audit records.
- Designed a dimensional data warehouse using a star schema.

## Database Design

### Source Tables
- branches
- customers
- accounts
- transactions

### Staging Tables
- stg_branches
- stg_customers
- stg_accounts
- stg_transactions

### Clean Tables
- clean_branches
- clean_customers
- clean_accounts
- clean_transactions

### Data Quality Tables
- rejected_records
- data_quality_audit

### Data Warehouse Tables

**Dimension Tables**
- dim_branch
- dim_customer
- dim_account
- dim_date

**Fact Table**
- fact_transactions

## Data Quality Implementation

Implemented data quality checks for:

- Missing and blank values
- Duplicate records
- Invalid email formats
- Negative account balances
- Unexpected account types
- Missing account statuses
- Zero and negative transaction amounts
- Invalid transaction statuses
- Invalid date values
- Referential integrity checks

## Project Results

| Metric | Result |
|---|---:|
| Source branches | 6 |
| Source customers | 12 |
| Source accounts | 12 |
| Source transactions | 13 |
| Rejected records | 11 |
| Individual audit issues per run | 12 |
| Clean branches | 4 |
| Clean customers | 9 |
| Clean accounts | 9 |
| Clean transactions | 10 |
| Fact transactions | 10 |
| Total transaction amount | 97,000 |
| Orphan fact records | 0 |

## Power BI Dashboard

Created an interactive banking dashboard to analyze:

- Total transaction amount
- Transaction status distribution
- Withdrawal analysis
- Branch-wise transaction performance
- Customer-wise transaction analysis
- Banking transaction trends

## How to Run the Project

**1. Clone the repository**

```bash
git clone https://github.com/AnmolMandhan/banking-etl-data-warehouse.git
```

**2. Navigate to the project folder**

```bash
cd banking-etl-data-warehouse
```

**3. Create and activate a virtual environment**

```bash
python -m venv venv
```

Windows PowerShell:

```powershell
.\venv\Scripts\Activate.ps1
```

**4. Install dependencies**

```bash
pip install -r requirements.txt
```

**5. Configure MySQL**

- Install MySQL Server.
- Create the `banking_dw` database.
- Set up the required database tables.
- Configure your database credentials securely in the connection module.

**6. Run the ETL pipeline**

```bash
python .\ETL\main_pipeline.py
```

## Key Learning Outcomes

- Developed an ETL workflow using Python and SQL.
- Practiced data extraction and transformation.
- Implemented data quality validation and audit logging.
- Designed a banking data warehouse.
- Applied star schema dimensional modeling.
- Built interactive Power BI reports for banking analytics.

## Author

**Anmol Mandhan**

BS Computer Science Graduate

GitHub: [AnmolMandhan](https://github.com/AnmolMandhan)
