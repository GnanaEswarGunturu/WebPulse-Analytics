
import pandas as pd
from pathlib import Path

# 1. Project directories
BASE_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = BASE_DIR / "data" / "raw"
PROCESSED_DIR = BASE_DIR / "data" / "processed"

PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

# 2. Locate source file
files = list(RAW_DIR.glob("website_traffic*"))

if not files:
    raise FileNotFoundError("Website traffic file not found!")

file_path = files[0]

# 3. Read CSV or Excel
if file_path.suffix.lower() in [".xlsx", ".xls"]:
    df = pd.read_excel(file_path)
else:
    df = pd.read_csv(file_path)

print("Original shape:", df.shape)

# 4. Standardize column names
df.columns = df.columns.str.strip().str.lower()

# 5. Convert date
df["report_date"] = pd.to_datetime(
    df["report_date"], errors="coerce"
)

# 6. Clean text columns
for col in ["channel", "device", "country"]:
    df[col] = df[col].astype(str).str.strip()

# 7. Convert numeric columns
numeric_cols = [
    "users", "sessions", "page_views", "purchases"
]

for col in numeric_cols:
    df[col] = pd.to_numeric(df[col], errors="coerce")

# 8. Check missing values
print("\nMissing values before cleaning:")
print(df.isnull().sum())

# 9. Remove invalid records
df = df.dropna(
    subset=["report_date"] + numeric_cols
)

# 10. Remove exact duplicates
df = df.drop_duplicates()

# 11. Validate numerical values
for col in numeric_cols:
    df = df[df[col] >= 0]

# 12. Save processed dataset
output_path = PROCESSED_DIR / "website_traffic_cleaned.csv"

df.to_csv(output_path, index=False)

# 13. Display results
print("\nCleaning completed successfully!")
print("Final shape:", df.shape)
print("Saved to:", output_path)

print("\nFirst five records:")
print(df.head())

print("\nData types:")
print(df.dtypes)
