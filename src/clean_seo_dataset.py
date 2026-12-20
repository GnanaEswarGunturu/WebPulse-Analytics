
import pandas as pd
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

RAW_FILE = BASE_DIR / "data" / "raw" / "RAT_Search_Results_Trends_SEO_2025.csv"

OUTPUT_DIR = BASE_DIR / "data" / "processed"
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

OUTPUT_FILE = OUTPUT_DIR / "seo_cleaned.csv"

print("Reading SEO dataset...")

df = pd.read_csv(RAW_FILE, low_memory=False)

print("Original shape:", df.shape)

# Keep useful columns for SEO analysis
selected_columns = [
    "result",
    "url",
    "main",
    "position",
    "title",
    "description",
    "searchengine",
    "query",
    "created_at",
    "seo_score",
    "category_content_quality",
    "category_meta_elements",
    "category_technical_seo",
    "category_user_experience",
    "keyword_optimization_score",
    "loading_time",
    "seo_classification",
    "title_score",
    "description_score",
    "https",
    "robots_txt",
    "sitemap",
    "viewport",
    "wordpress",
    "external_link_count",
    "internal_link_count"
]

df = df[selected_columns].copy()

# Standardize text columns
text_columns = [
    "url", "main", "title", "description",
    "searchengine", "query", "seo_classification"
]

for col in text_columns:
    df[col] = df[col].astype("string").str.strip()

# Convert date
df["created_at"] = pd.to_datetime(
    df["created_at"], errors="coerce"
)

# Convert numeric columns
numeric_columns = [
    "result", "position", "seo_score",
    "category_content_quality",
    "category_meta_elements",
    "category_technical_seo",
    "category_user_experience",
    "keyword_optimization_score",
    "loading_time",
    "title_score",
    "description_score",
    "robots_txt", "sitemap", "viewport",
    "wordpress", "external_link_count",
    "internal_link_count"
]

for col in numeric_columns:
    df[col] = pd.to_numeric(df[col], errors="coerce")

# Remove rows missing essential information
df = df.dropna(
    subset=[
        "url",
        "query",
        "searchengine",
        "created_at",
        "position",
        "seo_score"
    ]
)

# Remove invalid ranking and SEO scores
df = df[df["position"] > 0]
df = df[df["seo_score"].between(0, 100)]

# Remove exact duplicate rows
df = df.drop_duplicates()

# Save cleaned dataset
df.to_csv(OUTPUT_FILE, index=False)

print("\nSEO cleaning completed!")
print("Final shape:", df.shape)
print("Removed records:", 87201 - len(df))
print("Average SEO score:", round(df["seo_score"].mean(), 2))
print("Search engines:", df["searchengine"].nunique())
print("Unique queries:", df["query"].nunique())
print("Saved to:", OUTPUT_FILE)

print("\nMissing values:")
print(df.isnull().sum())
