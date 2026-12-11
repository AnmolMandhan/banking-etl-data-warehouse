
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

# Database connection
connection_url = URL.create(
    "mysql+pymysql",
    username="root",
    password="Banking",
    host="localhost",
    port=3306,
    database="banking_dw"
)

engine = create_engine(connection_url)

# Extract customer data from MySQL
query = "SELECT * FROM customers"

df = pd.read_sql(query, engine)

# Display extracted data
print("Customer Data Extracted Successfully!")
print(df)

# Display total number of records
print("\nTotal Customers:", len(df))
# Check missing values in each column
print("\nMissing Values:")
print(df.isnull().sum())


# Check duplicate customer IDs
duplicate_customers = df[
    df.duplicated(subset=["customer_id"], keep=False)
]

print("\nDuplicate Customer Records:")

if duplicate_customers.empty:
    print("No duplicate customer IDs found.")
else:
    print(duplicate_customers)

# Compare source and clean customer record counts

source_count = len(df)

clean_query = "SELECT * FROM clean_customers"
clean_df = pd.read_sql(clean_query, engine)

print("\nCustomer Data Comparison")
print("------------------------")
print("Source Customers:", source_count)
print("Clean Customers:", len(clean_df))
print("Records not in clean table:", source_count - len(clean_df))

# Get rejected customer records from MySQL

rejected_query = """
SELECT *
FROM rejected_records
WHERE table_name = 'stg_customers'
"""

rejected_df = pd.read_sql(rejected_query, engine)

print("\nRejected Customer Records")
print("-------------------------")
print(rejected_df)

print("\nTotal Rejected Customers:", len(rejected_df))


# Inspect all rejected records

all_rejected_query = """
SELECT *
FROM rejected_records
"""

all_rejected_df = pd.read_sql(all_rejected_query, engine)

print("\nAll Rejected Records:")
print(all_rejected_df)

print("\nRejected Records by Table:")
print(all_rejected_df["table_name"].value_counts())



# Customer ETL reconciliation

source_count = len(df)
clean_count = len(clean_df)
rejected_count = len(rejected_df)

print("\nCUSTOMER RECONCILIATION")
print("----------------------")
print("Source:", source_count)
print("Clean:", clean_count)
print("Rejected:", rejected_count)
print("Total Processed:", clean_count + rejected_count)

if source_count == clean_count + rejected_count:
    print("Reconciliation: PASSED")
else:
    print("Reconciliation: FAILED")