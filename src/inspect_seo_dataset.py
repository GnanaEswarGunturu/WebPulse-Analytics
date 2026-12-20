
import pandas as pd
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

file_path = (
    BASE_DIR
    / "data"
    / "raw"
    / "RAT_Search_Results_Trends_SEO_2025.csv"
)

print("Inspecting SEO dataset...")

total_rows = 0
missing_values = None
engines = set()
queries = set()
min_date = None
max_date = None
score_min = None
score_max = None
score_sum = 0
score_count = 0

for chunk in pd.read_csv(file_path, chunksize=50000):

    total_rows += len(chunk)

    if missing_values is None:
        missing_values = pd.Series(0, index=chunk.columns)

    missing_values += chunk.isnull().sum()

    if "searchengine" in chunk.columns:
        engines.update(chunk["searchengine"].dropna().unique())

    if "query" in chunk.columns:
        queries.update(chunk["query"].dropna().unique())

    dates = pd.to_datetime(chunk["created_at"], errors="coerce")

    if dates.notna().any():
        current_min = dates.min()
        current_max = dates.max()

        if min_date is None or current_min < min_date:
            min_date = current_min

        if max_date is None or current_max > max_date:
            max_date = current_max

    scores = pd.to_numeric(chunk["seo_score"], errors="coerce").dropna()

    if len(scores) > 0:
        score_sum += scores.sum()
        score_count += len(scores)

        current_min = scores.min()
        current_max = scores.max()

        if score_min is None or current_min < score_min:
            score_min = current_min

        if score_max is None or current_max > score_max:
            score_max = current_max

print("\n========== SEO DATASET REPORT ==========")

print("Total records:", total_rows)
print("Total columns:", len(missing_values))

print("\nDate coverage:")
print("From:", min_date)
print("To:", max_date)

print("\nUnique search engines:", len(engines))
print(sorted(engines))

print("\nUnique search queries:", len(queries))

print("\nSEO score statistics:")
print("Minimum:", score_min)
print("Maximum:", score_max)

if score_count > 0:
    print("Average:", round(score_sum / score_count, 2))

print("\nTop 15 columns with missing values:")
print(missing_values.sort_values(ascending=False).head(15))

print("\nInspection completed!")
