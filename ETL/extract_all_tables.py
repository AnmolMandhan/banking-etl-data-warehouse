
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL


# =========================================================
# 1. DATABASE CONNECTION
# =========================================================

connection_url = URL.create(
    "mysql+pymysql",
    username="root",
    password="Banking",
    host="localhost",
    port=3306,
    database="banking_dw"
)

engine = create_engine(connection_url)


# =========================================================
# 2. DATA EXTRACTION
# =========================================================

def extract_data(table_name):
    query = f"SELECT * FROM {table_name}"
    df = pd.read_sql(query, engine)

    print(f"\nExtracted table: {table_name}")
    print("Total records:", len(df))

    return df


branches_df = extract_data("branches")
customers_df = extract_data("customers")
accounts_df = extract_data("accounts")
transactions_df = extract_data("transactions")


print("\nETL EXTRACTION SUMMARY")
print("----------------------")
print("Branches:", len(branches_df))
print("Customers:", len(customers_df))
print("Accounts:", len(accounts_df))
print("Transactions:", len(transactions_df))


# =========================================================
# 3. INSPECT DATA TYPES
# =========================================================

print("\nCUSTOMERS DATA TYPES")
print(customers_df.dtypes)

print("\nACCOUNTS DATA TYPES")
print(accounts_df.dtypes)

print("\nTRANSACTIONS DATA TYPES")
print(transactions_df.dtypes)

print("\nBRANCHES DATA TYPES")
print(branches_df.dtypes)


# =========================================================
# 4. DATE CONVERSION
# =========================================================

customers_df["registration_date"] = pd.to_datetime(
    customers_df["registration_date"],
    errors="coerce"
)

accounts_df["opening_date"] = pd.to_datetime(
    accounts_df["opening_date"],
    errors="coerce"
)

transactions_df["transaction_date"] = pd.to_datetime(
    transactions_df["transaction_date"],
    errors="coerce"
)


print("\nUPDATED DATE DATA TYPES")

print(
    "Customer registration date:",
    customers_df["registration_date"].dtype
)

print(
    "Account opening date:",
    accounts_df["opening_date"].dtype
)

print(
    "Transaction date:",
    transactions_df["transaction_date"].dtype
)


# =========================================================
# 5. INVALID OR MISSING DATE CHECK
# =========================================================

print("\nINVALID DATE CHECK")

print(
    "Customer registration dates:",
    customers_df["registration_date"].isna().sum()
)

print(
    "Account opening dates:",
    accounts_df["opening_date"].isna().sum()
)

print(
    "Transaction dates:",
    transactions_df["transaction_date"].isna().sum()
)


# =========================================================
# 6. MISSING VALUE CHECK
# =========================================================

def check_missing_values(df, table_name):

    print(f"\nMissing Value Report: {table_name}")
    print("------------------------------")

    missing = df.isnull().sum()

    print(missing)

    total_missing = missing.sum()

    print("Total Missing Values:", total_missing)


check_missing_values(branches_df, "Branches")
check_missing_values(customers_df, "Customers")
check_missing_values(accounts_df, "Accounts")
check_missing_values(transactions_df, "Transactions")


# =========================================================
# 7. BLANK VALUE CHECK
# =========================================================

def check_blank_values(df, table_name):

    print(f"\nBlank Value Report: {table_name}")
    print("-----------------------------")

    blank_counts = {}

    for column in df.select_dtypes(include=["object"]).columns:

        blank_count = (
            df[column]
            .fillna("")
            .astype(str)
            .str.strip()
            .eq("")
            .sum()
        )

        blank_counts[column] = blank_count

    print(pd.Series(blank_counts))

    print("Total Blank Values:", sum(blank_counts.values()))


check_blank_values(branches_df, "Branches")
check_blank_values(customers_df, "Customers")
check_blank_values(accounts_df, "Accounts")
check_blank_values(transactions_df, "Transactions")


# =========================================================
# 8. DUPLICATE ID CHECK
# =========================================================

def check_duplicates(df, column, table_name):

    print(f"\nDuplicate Check: {table_name}")
    print("-----------------------------")

    duplicate_count = df[column].duplicated().sum()

    print("Duplicate Records:", duplicate_count)


check_duplicates(branches_df, "branch_id", "Branches")
check_duplicates(customers_df, "customer_id", "Customers")
check_duplicates(accounts_df, "account_id", "Accounts")
check_duplicates(transactions_df, "transaction_id", "Transactions")


# =========================================================
# 9. COLLECT DATA QUALITY ISSUES
# =========================================================

data_quality_issues = []


# ---------------------------------------------------------
# 9.1 ACCOUNT BALANCE VALIDATION
# ---------------------------------------------------------

print("\nACCOUNT BALANCE VALIDATION")
print("--------------------------")

negative_balances = accounts_df[
    accounts_df["balance"] < 0
]

for _, row in negative_balances.iterrows():

    data_quality_issues.append({
        "table_name": "accounts",
        "record_id": row["account_id"],
        "rejection_reason": "Negative account balance"
    })

print("Negative Balance Records:")
print(negative_balances)

print("Total Invalid Balances:", len(negative_balances))


# ---------------------------------------------------------
# 9.2 ACCOUNT TYPE VALIDATION
# ---------------------------------------------------------

print("\nACCOUNT TYPE VALIDATION")
print("-----------------------")

valid_account_types = ["Savings", "Current", "Deposit"]

invalid_account_types = accounts_df[
    ~accounts_df["account_type"].isin(valid_account_types)
]

for _, row in invalid_account_types.iterrows():

    data_quality_issues.append({
        "table_name": "accounts",
        "record_id": row["account_id"],
        "rejection_reason": "Unexpected account type"
    })

print("Unexpected account type:")
print(invalid_account_types)

print("Total Unexpected account type:", len(invalid_account_types))


# ---------------------------------------------------------
# 9.3 ACCOUNT STATUS VALIDATION
# ---------------------------------------------------------

print("\nACCOUNT STATUS VALIDATION")
print("-------------------------")

valid_account_statuses = ["Active", "Inactive", "Closed"]

invalid_account_statuses = accounts_df[
    ~accounts_df["account_status"].isin(valid_account_statuses)
]

for _, row in invalid_account_statuses.iterrows():

    data_quality_issues.append({
        "table_name": "accounts",
        "record_id": row["account_id"],
        "rejection_reason": "Missing account status"
    })

print("Invalid Account Status Records:")
print(invalid_account_statuses)

print("Total Invalid Account Statuses:", len(invalid_account_statuses))


# ---------------------------------------------------------
# 9.4 TRANSACTION AMOUNT VALIDATION
# ---------------------------------------------------------

print("\nTRANSACTION AMOUNT VALIDATION")
print("-----------------------------")

invalid_amounts = transactions_df[
    transactions_df["amount"] <= 0
]

for _, row in invalid_amounts.iterrows():

    if row["amount"] == 0:
        rejection_reason = "Zero transaction amount"
    else:
        rejection_reason = "Negative transaction amount"

    data_quality_issues.append({
        "table_name": "transactions",
        "record_id": row["transaction_id"],
        "rejection_reason": rejection_reason
    })

print("Invalid Transaction Records:")
print(invalid_amounts)

print("Total Invalid Transactions:", len(invalid_amounts))


# ---------------------------------------------------------
# 9.5 TRANSACTION STATUS VALIDATION
# ---------------------------------------------------------

print("\nTRANSACTION STATUS VALIDATION")
print("------------------------------")

valid_transaction_statuses = ["Success", "Failed", "Pending"]

invalid_transaction_statuses = transactions_df[
    ~transactions_df["status"].isin(valid_transaction_statuses)
]

for _, row in invalid_transaction_statuses.iterrows():

    data_quality_issues.append({
        "table_name": "transactions",
        "record_id": row["transaction_id"],
        "rejection_reason": "Invalid transaction status"
    })

print("Invalid Transaction Status Records:")
print(invalid_transaction_statuses)

print("Total Invalid Transaction Statuses:",
      len(invalid_transaction_statuses))


# ---------------------------------------------------------
# 9.6 CUSTOMER NAME VALIDATION
# ---------------------------------------------------------

print("\nCUSTOMER NAME VALIDATION")
print("------------------------")

invalid_customer_names = customers_df[
    customers_df["customer_name"]
    .fillna("")
    .astype(str)
    .str.strip()
    .eq("")
]

for _, row in invalid_customer_names.iterrows():

    data_quality_issues.append({
        "table_name": "customers",
        "record_id": row["customer_id"],
        "rejection_reason": "Missing customer name"
    })

print("Customers with Missing Names:")
print(invalid_customer_names[["customer_id", "customer_name"]])

print("Total Missing Customer Names:",
      len(invalid_customer_names))


# ---------------------------------------------------------
# 9.7 CUSTOMER EMAIL VALIDATION
# ---------------------------------------------------------

print("\nCUSTOMER EMAIL VALIDATION")
print("-------------------------")

valid_email_pattern = (
    r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"
)

invalid_emails = customers_df[
    ~customers_df["email"]
    .fillna("")
    .str.strip()
    .str.match(valid_email_pattern)
]

for _, row in invalid_emails.iterrows():

    city_is_blank = (
        pd.isna(row["city"])
        or str(row["city"]).strip() == ""
    )

    email_is_blank = (
        pd.isna(row["email"])
        or str(row["email"]).strip() == ""
    )

    if city_is_blank and not email_is_blank:
        rejection_reason = "Empty city and invalid email"

    elif email_is_blank:
        rejection_reason = "Empty email"

    else:
        rejection_reason = "Invalid customer email"

    data_quality_issues.append({
        "table_name": "customers",
        "record_id": row["customer_id"],
        "rejection_reason": rejection_reason
    })

print("Invalid Email Records:")
print(invalid_emails[["customer_id", "customer_name", "email"]])

print("Total Invalid Emails:", len(invalid_emails))


# ---------------------------------------------------------
# 9.8 CUSTOMER BRANCH REFERENCE VALIDATION
# ---------------------------------------------------------

print("\nCUSTOMER BRANCH REFERENCE VALIDATION")
print("------------------------------------")

invalid_customer_branches = customers_df[
    ~customers_df["branch_id"].isin(branches_df["branch_id"])
]

for _, row in invalid_customer_branches.iterrows():

    data_quality_issues.append({
        "table_name": "customers",
        "record_id": row["customer_id"],
        "rejection_reason": "Invalid branch reference"
    })

print("Customers with Invalid Branch IDs:")

print(
    invalid_customer_branches[
        ["customer_id", "customer_name", "branch_id"]
    ]
)

print("Total Invalid Branch References:",
      len(invalid_customer_branches))


# ---------------------------------------------------------
# 9.9 ACCOUNT CUSTOMER REFERENCE VALIDATION
# ---------------------------------------------------------

print("\nACCOUNT CUSTOMER REFERENCE VALIDATION")
print("-------------------------------------")

invalid_account_customers = accounts_df[
    ~accounts_df["customer_id"].isin(customers_df["customer_id"])
]

for _, row in invalid_account_customers.iterrows():

    data_quality_issues.append({
        "table_name": "accounts",
        "record_id": row["account_id"],
        "rejection_reason": "Invalid customer reference"
    })

print("Accounts with Invalid Customer IDs:")

print(
    invalid_account_customers[
        ["account_id", "customer_id", "account_type"]
    ]
)

print("Total Invalid Customer References:",
      len(invalid_account_customers))


# ---------------------------------------------------------
# 9.10 TRANSACTION ACCOUNT REFERENCE VALIDATION
# ---------------------------------------------------------

print("\nTRANSACTION ACCOUNT REFERENCE VALIDATION")
print("-----------------------------------------")

invalid_transaction_accounts = transactions_df[
    ~transactions_df["account_id"].isin(accounts_df["account_id"])
]

for _, row in invalid_transaction_accounts.iterrows():

    data_quality_issues.append({
        "table_name": "transactions",
        "record_id": row["transaction_id"],
        "rejection_reason": "Invalid account reference"
    })

print("Transactions with Invalid Account IDs:")

print(
    invalid_transaction_accounts[
        ["transaction_id", "account_id", "amount"]
    ]
)

print("Total Invalid Account References:",
      len(invalid_transaction_accounts))


# ---------------------------------------------------------
# 9.11 TRANSACTION TYPE VALIDATION
# ---------------------------------------------------------

print("\nTRANSACTION TYPE VALIDATION")
print("---------------------------")

valid_transaction_types = ["Deposit", "Withdrawal"]

invalid_transaction_types = transactions_df[
    ~transactions_df["transaction_type"].isin(valid_transaction_types)
]

print("Invalid Transaction Types:")

print(
    invalid_transaction_types[
        ["transaction_id", "transaction_type", "amount"]
    ]
)

print("Total Invalid Transaction Types:",
      len(invalid_transaction_types))


# ---------------------------------------------------------
# 9.12 BRANCH NAME VALIDATION
# ---------------------------------------------------------

print("\nBRANCH NAME VALIDATION")
print("----------------------")

invalid_branch_names = branches_df[
    branches_df["branch_name"]
    .fillna("")
    .astype(str)
    .str.strip()
    .eq("")
]

for _, row in invalid_branch_names.iterrows():

    data_quality_issues.append({
        "table_name": "branches",
        "record_id": row["branch_id"],
        "rejection_reason": "Missing branch name"
    })

print("Branches with Missing Names:")
print(invalid_branch_names[["branch_id", "branch_name"]])

print("Total Missing Branch Names:",
      len(invalid_branch_names))


# ---------------------------------------------------------
# 9.13 BRANCH CITY VALIDATION
# ---------------------------------------------------------

print("\nBRANCH CITY VALIDATION")
print("----------------------")

invalid_branch_cities = branches_df[
    branches_df["city"]
    .fillna("")
    .astype(str)
    .str.strip()
    .eq("")
]

for _, row in invalid_branch_cities.iterrows():

    data_quality_issues.append({
        "table_name": "branches",
        "record_id": row["branch_id"],
        "rejection_reason": "Empty branch city"
    })

print("Branches with Missing or Empty Cities:")
print(invalid_branch_cities[["branch_id", "city"]])

print("Total Missing or Empty Branch Cities:",
      len(invalid_branch_cities))


# =========================================================
# 10. PREPARE DATA QUALITY ISSUES
# =========================================================

print("\nCOLLECTED DATA QUALITY ISSUES")
print("--------------------------------")

issues_df = pd.DataFrame(data_quality_issues)

print(issues_df)

print("\nTOTAL COLLECTED ISSUES:", len(data_quality_issues))


# =========================================================
# 11. MAP SOURCE TABLE NAMES TO STAGING TABLE NAMES
# =========================================================

table_name_mapping = {
    "accounts": "stg_accounts",
    "branches": "stg_branches",
    "customers": "stg_customers",
    "transactions": "stg_transactions"
}

if not issues_df.empty:

    issues_df["table_name"] = issues_df["table_name"].map(
        table_name_mapping
    )

    print("\nPREPARED REJECTED RECORDS")
    print("-------------------------")

    print(issues_df)

    print("\nISSUES BY TABLE")
    print("---------------")

    print(issues_df["table_name"].value_counts())

else:

    print("\nNo data quality issues found.")


# =========================================================
# 12. CLOSE DATABASE CONNECTION
# =========================================================

engine.dispose()

print("\nDATABASE CONNECTION CLOSED")



# Save new rejected records into MySQL

existing_rejections = pd.read_sql(
    "SELECT table_name, record_id FROM rejected_records",
    engine
)

# Create a set of existing table and record combinations
existing_keys = set(
    zip(
        existing_rejections["table_name"],
        existing_rejections["record_id"]
    )
)

# Select only records that do not already exist
new_rejections = issues_df[
    [
        (table, record_id) not in existing_keys
        for table, record_id in zip(
            issues_df["table_name"],
            issues_df["record_id"]
        )
    ]
].copy()

if not new_rejections.empty:

    new_rejections["rejected_date"] = pd.Timestamp.today().date()

    new_rejections.to_sql(
        name="rejected_records",
        con=engine,
        if_exists="append",
        index=False
    )

    print("New rejected records inserted:", len(new_rejections))

else:
    print("No new rejected records found.")
    print("All rejected records already exist in MySQL.")

# =========================================================
# 10. PREPARE DATA QUALITY ISSUES
# =========================================================

print("\nCOLLECTED DATA QUALITY ISSUES")
print("--------------------------------")

issues_df = pd.DataFrame(data_quality_issues)

print(issues_df)

print("\nTOTAL COLLECTED ISSUES:", len(data_quality_issues))


# =========================================================
# 11. MAP SOURCE TABLE NAMES TO STAGING TABLE NAMES
# =========================================================

table_name_mapping = {
    "accounts": "stg_accounts",
    "branches": "stg_branches",
    "customers": "stg_customers",
    "transactions": "stg_transactions"
}

if not issues_df.empty:

    issues_df["table_name"] = issues_df["table_name"].map(
        table_name_mapping
    )

    print("\nPREPARED REJECTED RECORDS")
    print("-------------------------")

    print(issues_df)

    print("\nISSUES BY TABLE")
    print("---------------")

    print(issues_df["table_name"].value_counts())

else:
    print("\nNo data quality issues found.")


# =========================================================
# 12. SAVE NEW REJECTED RECORDS INTO MYSQL
# =========================================================

print("\nSAVING REJECTED RECORDS")
print("-----------------------")

existing_rejections = pd.read_sql(
    "SELECT table_name, record_id FROM rejected_records",
    engine
)

existing_keys = set(
    zip(
        existing_rejections["table_name"],
        existing_rejections["record_id"]
    )
)

if not issues_df.empty:

    new_rejections = issues_df[
        [
            (table, record_id) not in existing_keys
            for table, record_id in zip(
                issues_df["table_name"],
                issues_df["record_id"]
            )
        ]
    ].copy()

else:
    new_rejections = pd.DataFrame()

if not new_rejections.empty:

    new_rejections["rejected_date"] = pd.Timestamp.today().date()

    new_rejections.to_sql(
        name="rejected_records",
        con=engine,
        if_exists="append",
        index=False
    )

    print("New rejected records inserted:", len(new_rejections))

else:

    print("No new rejected records found.")
    print("All rejected records already exist in MySQL.")


# =========================================================
# 13. COLLECT INDIVIDUAL DATA QUALITY AUDIT ISSUES
# =========================================================

data_quality_audit = []


def add_audit_records(df, table_name, id_column, description):

    for _, row in df.iterrows():

        data_quality_audit.append({
            "table_name": table_name,
            "record_id": row[id_column],
            "issue_description": description,
            "affected_records": 1
        })


# Account audit issues

add_audit_records(
    negative_balances,
    "stg_accounts",
    "account_id",
    "Negative account balance"
)

add_audit_records(
    invalid_account_types,
    "stg_accounts",
    "account_id",
    "Unexpected account type"
)

add_audit_records(
    invalid_account_statuses,
    "stg_accounts",
    "account_id",
    "Missing account status"
)


# Transaction audit issues

for _, row in invalid_amounts.iterrows():

    if row["amount"] == 0:
        description = "Zero transaction amount"
    else:
        description = "Negative transaction amount"

    data_quality_audit.append({
        "table_name": "stg_transactions",
        "record_id": row["transaction_id"],
        "issue_description": description,
        "affected_records": 1
    })


add_audit_records(
    invalid_transaction_statuses,
    "stg_transactions",
    "transaction_id",
    "Unexpected transaction status"
)


# Customer audit issues

add_audit_records(
    invalid_customer_names,
    "stg_customers",
    "customer_id",
    "Missing customer name"
)


# Empty customer emails

empty_customer_emails = customers_df[
    customers_df["email"]
    .fillna("")
    .astype(str)
    .str.strip()
    .eq("")
]

add_audit_records(
    empty_customer_emails,
    "stg_customers",
    "customer_id",
    "Empty email"
)


# Empty customer cities

empty_customer_cities = customers_df[
    customers_df["city"]
    .fillna("")
    .astype(str)
    .str.strip()
    .eq("")
]

add_audit_records(
    empty_customer_cities,
    "stg_customers",
    "customer_id",
    "Empty city"
)


# Invalid customer email formats (excluding blanks)

invalid_email_formats = customers_df[
    customers_df["email"]
    .fillna("")
    .astype(str)
    .str.strip()
    .ne("")
    &
    ~customers_df["email"]
    .fillna("")
    .astype(str)
    .str.strip()
    .str.match(valid_email_pattern)
]

add_audit_records(
    invalid_email_formats,
    "stg_customers",
    "customer_id",
    "Invalid email format"
)


# Branch audit issues

add_audit_records(
    invalid_branch_names,
    "stg_branches",
    "branch_id",
    "Missing branch name"
)

add_audit_records(
    invalid_branch_cities,
    "stg_branches",
    "branch_id",
    "Empty branch city"
)


# =========================================================
# 14. SAVE AUDIT HISTORY INTO MYSQL
# =========================================================

print("\nDATA QUALITY AUDIT")
print("-------------------")

audit_df = pd.DataFrame(data_quality_audit)

print(audit_df)

print("\nTotal individual audit issues:", len(audit_df))


if not audit_df.empty:

    audit_df["audit_date"] = pd.Timestamp.today().date()

    audit_df.to_sql(
        name="data_quality_audit",
        con=engine,
        if_exists="append",
        index=False
    )

    print(
        "Audit records inserted:",
        len(audit_df)
    )

else:

    print("No audit issues found.")


# =========================================================
# 15. CLOSE DATABASE CONNECTION
# =========================================================

engine.dispose()

print("\nDATABASE CONNECTION CLOSED")
