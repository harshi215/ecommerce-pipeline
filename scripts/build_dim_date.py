import os  # Reads environment settings
from urllib.parse import quote_plus  # Makes special characters in the password safe
import pandas as pd  # Builds and writes tables
from dotenv import load_dotenv  # Reads the .env file
from sqlalchemy import create_engine  # Connects pandas to PostgreSQL

load_dotenv()  # Load the database settings

password = quote_plus(os.getenv("PG_PASSWORD"))  # Encode the password, as in the loader
url = (
    f"postgresql+psycopg2://{os.getenv('PG_USER')}:{password}"
    f"@{os.getenv('PG_HOST')}:{os.getenv('PG_PORT')}/{os.getenv('PG_DB')}"
)
engine = create_engine(url)  # The database connection

# Read the first and last order dates from the orders table
bounds = pd.read_sql(
    "SELECT MIN(order_purchase_timestamp::timestamp)::date AS first_day, "
    "MAX(order_purchase_timestamp::timestamp)::date AS last_day FROM orders",
    engine,
)
first_day = bounds.loc[0, "first_day"]
last_day = bounds.loc[0, "last_day"]

# One row for every day between the first and last order
days = pd.DataFrame({"full_date": pd.date_range(first_day, last_day, freq="D")})
days["date_key"] = days["full_date"].dt.strftime("%Y%m%d").astype(int)  # e.g. 20171114
days["year"] = days["full_date"].dt.year
days["month"] = days["full_date"].dt.month
days["month_name"] = days["full_date"].dt.strftime("%B")  # e.g. November
days["day_of_week"] = days["full_date"].dt.day_of_week + 1  # 1 = Monday, 7 = Sunday
days["is_weekend"] = days["day_of_week"].isin([6, 7])  # Saturday and Sunday

# Write the table. "replace" rebuilds it each time the script runs.
days.to_sql("dim_date", engine, if_exists="replace", index=False)
print(f"dim_date: {len(days)} rows")
