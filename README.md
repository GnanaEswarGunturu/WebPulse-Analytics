# WebPulse – SEO Intelligence & Digital Marketing Analytics Platform

WebPulse is an end-to-end data analytics project designed to analyze website traffic, search engine performance, keyword optimization, and SEO health using Python, PostgreSQL, SQL, and Power BI.

The platform transforms raw website traffic and SEO datasets into structured data and interactive dashboards, helping users explore digital marketing performance and identify potential SEO improvement opportunities.

## Project Overview

WebPulse combines website traffic analytics and SEO intelligence into a single analytics solution.

The project covers:
- Data collection and inspection
- Data cleaning and preprocessing using Python
- Data loading and storage using PostgreSQL
- SQL-based analysis and business insights
- Interactive dashboard development using Power BI

## Tech Stack

| Category | Technologies |
|---|---|
| Programming | Python |
| Data Analysis | Pandas, NumPy |
| Database | PostgreSQL |
| SQL | PostgreSQL SQL |
| Visualization | Microsoft Power BI |
| Database Management | pgAdmin 4 |
| Development Tools | VS Code, Git, GitHub |

## Project Architecture

```text
Raw Datasets (CSV)
       |
       v
Python Data Cleaning
(Pandas, NumPy)
       |
       v
Processed Datasets
       |
       v
PostgreSQL Database
       |
       v
SQL Analysis
       |
       v
Power BI Dashboards
       |
       v
Business Insights
```

## Datasets

### 1. Website Traffic Dataset

Source: Google Analytics 4 public ecommerce sample dataset from Google BigQuery.

**Coverage:** November 1, 2020 – January 31, 2021

Key attributes:
- Report Date
- Traffic Channel
- Device
- Country
- Users
- Sessions
- Page Views
- Purchases / Conversions

### 2. SEO Intelligence Dataset

Source: Public SEO dataset – RAT Search Results Trends SEO 2025.

**Coverage:** May 28, 2025 – June 11, 2025

Key attributes:
- Search Engine
- Search Query / Keyword
- URL and Domain
- Search Position
- SEO Score
- Keyword Optimization Score
- Technical SEO Score
- Content Quality Score
- Meta Elements Score
- User Experience Score
- Loading Time

**Note:** The SEO dataset contains public search-result and SEO audit information. It does not represent Google Search Console data or the performance of a personally owned website.

The original SEO CSV is excluded from this repository because its size exceeds GitHub's standard 100 MB file limit. The cleaned dataset and processing scripts are included.

## Key Analysis & Insights

### Website Traffic Analysis

- Analyzed 40,536 traffic records.
- Evaluated sessions, page views, and conversions across traffic channels.
- Compared conversion rates across devices and countries.
- Analyzed monthly and daily traffic trends.
- Identified channel-wise performance and weekday versus weekend traffic patterns.

### SEO Intelligence Analysis

- Analyzed 85,872 cleaned SEO records.
- Evaluated SEO performance across three search engines.
- Analyzed 1,519 unique search queries.
- Compared technical SEO, content quality, meta elements, user experience, and keyword optimization.
- Examined search ranking distributions and SEO classifications.
- Identified 3,620 records classified as potential SEO improvement opportunities.

## Power BI Dashboard

The Power BI report contains three analytical pages:

### Page 1 – Executive Overview
- Overall performance KPIs
- Website traffic summary
- SEO performance summary
- High-level business insights

### Page 2 – Website Traffic Analytics
- Daily sessions trend
- Traffic channel performance
- Country-wise conversion rates
- Device-wise conversion analysis
- Weekday versus weekend traffic
- Date range filtering

### Page 3 – SEO & Keyword Intelligence
- Total SEO records
- Average SEO score
- Average keyword optimization score
- SEO opportunity records
- SEO category performance
- SEO classification distribution
- Daily SEO score trends
- Search engine performance
- Keyword ranking distribution

## Project Structure

```text
WebPulse-Analytics/
│
├── data/
│   ├── raw/
│   │   └── website_traffic.csv
│   │
│   └── processed/
│       ├── website_traffic_cleaned.csv
│       └── seo_cleaned.csv
│
├── src/
│   ├── clean_website_traffic.py
│   ├── clean_seo_dataset.py
│   ├── inspect_seo_dataset.py
│   ├── load_website_traffic.py
│   └── load_seo_data.py
│
├── sql/
│   ├── 01_website_traffic_analysis.sql
│   └── 02_seo_intelligence_analysis.sql
│
├── WebPulse_Analytics.pbix
├── .gitignore
└── README.md
```

## How to Run the Project

### Prerequisites

Install the following:
- Python 3.7 or compatible environment
- PostgreSQL
- pgAdmin 4
- Microsoft Power BI Desktop

### 1. Clone the Repository

```bash
git clone https://github.com/GnanaEswarGunturu/WebPulse-Analytics.git
cd WebPulse-Analytics
```

### 2. Install Python Dependencies

```bash
pip install pandas numpy openpyxl psycopg2-binary
```

### 3. Configure PostgreSQL

Create a database named:

```sql
CREATE DATABASE webpulse_analytics;
```

Configure the PostgreSQL connection in the Python loading scripts as required. The scripts prompt for the database password rather than storing it in the repository.

Create the required database tables before running the loading scripts.

### 4. Run Data Processing Scripts

```bash
python src/clean_website_traffic.py
python src/inspect_seo_dataset.py
python src/clean_seo_dataset.py
```

Place the original SEO dataset in `data/raw/` before running the SEO inspection and cleaning scripts.

### 5. Load Data into PostgreSQL

```bash
python src/load_website_traffic.py
python src/load_seo_data.py
```

### 6. Run SQL Analysis

Execute the SQL scripts in pgAdmin 4 or another PostgreSQL client:

```text
sql/01_website_traffic_analysis.sql
sql/02_seo_intelligence_analysis.sql
```

### 7. Open the Power BI Dashboard

Open:

```text
WebPulse_Analytics.pbix
```

Configure the PostgreSQL connection if prompted.

## Key Project Highlights

- End-to-end data analytics workflow
- Data cleaning and preprocessing with Python
- Relational data storage using PostgreSQL
- Business-focused SQL analysis
- Interactive Power BI dashboard development
- Website traffic and SEO performance analysis
- KPI tracking and data-driven insights

## Future Enhancements

- Integrate Google Analytics 4 and Google Search Console APIs.
- Add automated data refresh pipelines.
- Implement scheduled ETL workflows.
- Develop predictive models for traffic and SEO trends.
- Add real-time monitoring and reporting.
- Deploy the analytics platform as a web application.

## Author

**Gnana Eswar Gunturu**

Computer Science and Engineering Student

GitHub: [GnanaEswarGunturu](https://github.com/GnanaEswarGunturu)

Project Repository: [WebPulse-Analytics](https://github.com/GnanaEswarGunturu/WebPulse-Analytics)

---

*WebPulse – Turning Digital Data into Actionable Insights.*
