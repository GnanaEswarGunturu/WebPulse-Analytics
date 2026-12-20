
import pandas as pd
import psycopg2
from psycopg2.extras import execute_values
from pathlib import Path
from getpass import getpass

BASE_DIR = Path(__file__).resolve().parent.parent
CSV_PATH = BASE_DIR / "data" / "processed" / "seo_cleaned.csv"

print("Reading cleaned SEO dataset...")
df = pd.read_csv(CSV_PATH, low_memory=False)

# Map CSV columns to PostgreSQL columns
column_mapping = {
    "result": "source_result_id",
    "url": "url",
    "main": "main_domain",
    "position": "position",
    "title": "title",
    "description": "description",
    "searchengine": "search_engine",
    "query": "keyword",
    "created_at": "created_at",
    "seo_score": "seo_score",
    "category_content_quality": "content_quality_score",
    "category_meta_elements": "meta_elements_score",
    "category_technical_seo": "technical_seo_score",
    "category_user_experience": "user_experience_score",
    "keyword_optimization_score": "keyword_optimization_score",
    "loading_time": "loading_time",
    "seo_classification": "seo_classification",
    "title_score": "title_score",
    "description_score": "description_score",
    "https": "https",
    "robots_txt": "robots_txt",
    "sitemap": "sitemap",
    "viewport": "viewport",
    "wordpress": "wordpress",
    "external_link_count": "external_link_count",
    "internal_link_count": "internal_link_count"
}

df = df[list(column_mapping.keys())].rename(columns=column_mapping)

# Convert date and missing values
df["created_at"] = pd.to_datetime(df["created_at"], errors="coerce")
df = df.where(pd.notnull(df), None)

columns = list(column_mapping.values())
records = [tuple(row) for row in df[columns].values]

print("Records ready:", len(records))

password = getpass("Enter PostgreSQL password: ")

conn = psycopg2.connect(
    host="localhost",
    port="5432",
    database="webpulse_analytics",
    user="postgres",
    password=password
)

try:
    with conn.cursor() as cur:
        cur.execute("TRUNCATE TABLE fact_seo_audit RESTART IDENTITY")

        insert_sql = """
            INSERT INTO fact_seo_audit
            ({})
            VALUES %s
        """.format(", ".join(columns))

        execute_values(
            cur,
            insert_sql,
            records,
            page_size=1000
        )

    conn.commit()
    print("SEO data imported successfully!")

    with conn.cursor() as cur:
        cur.execute("SELECT COUNT(*) FROM fact_seo_audit")
        print("Total records in database:", cur.fetchone()[0])

except Exception as error:
    conn.rollback()
    print("Import failed:", error)

finally:
    conn.close()
