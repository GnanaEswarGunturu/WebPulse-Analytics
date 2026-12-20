
import pandas as pd
import psycopg2
from pathlib import Path
from getpass import getpass
from psycopg2.extras import execute_values

# Project paths
BASE_DIR = Path(__file__).resolve().parent.parent
INPUT_FILE = BASE_DIR / "data" / "processed" / "website_traffic_cleaned.csv"

# Read cleaned dataset
df = pd.read_csv(INPUT_FILE)
df["report_date"] = pd.to_datetime(df["report_date"]).dt.date

# Rename purchases to conversions
df = df.rename(columns={"purchases": "conversions"})

# PostgreSQL connection
password = getpass("Enter PostgreSQL password: ")

try:
    conn = psycopg2.connect(
        host="localhost",
        port=5432,
        database="webpulse_analytics",
        user="postgres",
        password=password
    )

    cursor = conn.cursor()

    # Make the load repeatable for this dataset's date range
    min_date = df["report_date"].min()
    max_date = df["report_date"].max()

    cursor.execute(
        """
        DELETE FROM fact_website_traffic
        WHERE report_date BETWEEN %s AND %s;
        """,
        (min_date, max_date)
    )

    # Prepare rows for insertion
    columns = [
        "report_date", "channel", "device", "country",
        "users", "sessions", "page_views", "conversions"
    ]

    records = list(
        df[columns].itertuples(index=False, name=None)
    )

    insert_query = """
        INSERT INTO fact_website_traffic (
            report_date, channel, device, country,
            users, sessions, page_views, conversions
        )
        VALUES %s
    """

    execute_values(
        cursor,
        insert_query,
        records,
        page_size=1000
    )

    conn.commit()

    print("\nData imported successfully!")
    print("Records inserted:", len(records))

    # Verify database count
    cursor.execute(
        "SELECT COUNT(*) FROM fact_website_traffic;"
    )

    print("Total database records:", cursor.fetchone()[0])

    cursor.close()
    conn.close()

except Exception as error:
    if "conn" in locals():
        conn.rollback()
        conn.close()

    print("\nDatabase import failed!")
    print("Error:", error)
