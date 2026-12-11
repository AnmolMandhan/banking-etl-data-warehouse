from sqlalchemy import create_engine
from sqlalchemy.engine import URL

connection_url = URL.create(
    "mysql+pymysql",
    username="root",
    password="your password here",
    host="localhost",
    port=3306,
    database="banking_dw"
)

engine = create_engine(connection_url)

try:
    with engine.connect() as connection:
        print("Successfully connected to MySQL!")
        print("Database: banking_dw")

except Exception as e:
    print("Connection failed:", e)