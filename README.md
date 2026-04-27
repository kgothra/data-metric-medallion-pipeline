# Data Metric Medallion Pipeline

> **Note:** All company names, database names, URLs, and identifiers in this repository are placeholders used for demonstration purposes. This project is a proof-of-concept showcasing medallion architecture design, ETL pipeline engineering, Snowflake Data Metric Functions (DMFs), and automated data quality monitoring.

A production-grade, cloud-native data pipeline built for a fictional food delivery platform (**ExampleCo**). This project implements a full **Bronze → Silver → Gold** medallion architecture that ingests live operational data from Azure Blob Storage and Microsoft SQL Server into Snowflake, applies Silver-layer transformations, and surfaces automated data quality scores via a native Snowflake DMF-powered Gold layer.

---

## Architecture Overview

```
Azure Blob Storage        Microsoft SQL Server
       │                         │
       ▼                         ▼
  [Bronze Layer]           [Bronze Layer]
  Orders Ingestion    SQL Server Ingestion
  (Snowflake Task)   (Azure DevOps CI/CD)
       │                         │
       └──────────┬──────────────┘
                  ▼
           [Silver Layer]
     Transformation Notebooks
    (Orders, Riders, Restaurants)
                  │
                  ▼
            [Gold Layer]
   Snowflake Data Metric Functions (DMFs)
   Automated DQ Scorecard & 1–5 Ratings
                  │
                  ▼
        Snowflake Analytics + Power BI
```

**Tech Stack:** Python · SQL · Snowflake · Azure DevOps · Azure Blob Storage · Microsoft SQL Server · Power BI

---

## Features

- **Incremental loading with watermarking** — tracks last ingestion state per table; runs full load on first run, incremental on subsequent runs
- **Chunked extraction** — configurable batch sizes for large table extraction without memory overruns
- **CI/CD automation** — Azure DevOps pipeline triggers daily at 11:00 UTC; secrets managed via Variable Groups
- **Azure Blob ingestion** — historical backfill and scheduled daily task built natively in Snowflake
- **Gold Layer: Live Data Quality Monitoring** — Snowflake native DMFs attached to tables, scoring completeness, uniqueness, and validity per column on a 1–5 scale
- **Silver layer transformations** — Snowflake notebooks cleaning and enriching raw Bronze data for analytics
- **Power BI dashboards** — interactive visuals on Silver-layer Riders data

---

## Repository Structure

```
├── bronze_layer/
│   ├── SQL_connection_script.py          # Core ingestion: SQL Server → Snowflake
│   ├── azure-sql-ingestion-pipeline.yml  # Azure DevOps CI/CD pipeline definition
│   ├── set_up_orders.ipynb               # Azure Blob → Snowflake orders ingestion + task setup
│   └── requirements.txt                  # Python dependencies
│
├── silver_layer/
│   ├── orders_silver.ipynb               # Orders transformation notebook
│   ├── restaurants_transform.ipynb       # Restaurants transformation notebook
│   ├── riders_silver.ipynb               # Riders transformation notebook
│   └── stream_transform.ipynb            # Streaming data transformation
│
├── snowflake_liveDQM_test/               # Gold Layer — Live Data Metric Functions
│   ├── dqm_setuptry.sql                  # Grant permissions, attach DMFs, set schedule
│   ├── load_dq_results.sql               # Load DMF results into DQ_COLUMN_RESULTS table
│   ├── golddqm.sql                       # Gold layer view: column scorecard + 1–5 DQ ratings
│   └── READMEDQM.md                      # DQM setup and usage guide
│
├── DQM_skeleton/
│   └── DQMtest.sql                       # Initial DQ query prototypes (pre-DMF)
│
├── riders_dashboard.pbix                 # Power BI dashboard: Riders Silver layer
└── README.md
```

---

## SQL Server Ingestion Pipeline

Extracts data from Microsoft SQL Server and loads it into Snowflake using the `COPY INTO` mechanism via staged CSV files. Supports both local execution and fully automated Azure DevOps pipeline runs.

### How It Works

1. Reads configuration from environment variables (`.env` locally, Variable Group in Azure DevOps)
2. For each table, retrieves the last ingestion watermark from Snowflake
3. Runs a **full load** if no watermark exists, or an **incremental load** extracting only new/changed rows
4. Extracts data in configurable chunks to handle large tables
5. Stages data as CSV, uploads to Snowflake user stage via `PUT`, loads via `COPY INTO`
6. Updates the watermark table after each successful load

### Required Environment Variables

| Variable | Description |
|---|---|
| `SQL_SERVER` | SQL Server hostname |
| `SQL_DB` | Database name |
| `SQL_USER` | SQL Server username |
| `SQL_PASSWORD` | SQL Server password |
| `SF_USER` | Snowflake username |
| `SF_PASSWORD` | Snowflake password |
| `SF_ACCOUNT` | Snowflake account identifier |
| `SF_WAREHOUSE` | Snowflake warehouse |
| `SF_DATABASE` | Snowflake database |
| `SF_SCHEMA` | Snowflake target schema |
| `SRC_SCHEMA` | SQL Server source schema prefix |
| `TABLES` | Comma-separated list of tables to ingest |
| `CHUNK_SIZE` | *(Optional)* Batch size for chunked extraction |

### Prerequisites — Snowflake Tables

Ensure the following tables exist before running:

- `INGESTION_WATERMARKS`
- `CUSTOMERS`
- `RIDERS`
- `RESTAURANTS`

### Running Locally

```bash
# 1. Clone the repository
git clone <repo-url>
cd bronze_layer

# 2. Create a .env file with the required variables (see table above)

# 3. Install dependencies
pip install -r requirements.txt

# 4. Run the ingestion script
python SQL_connection_script.py
```

### Running via Azure DevOps

1. Ensure the Variable Group `sql_snowflake_secrets` contains all required variables
2. The pipeline runs automatically daily at **11:00 UTC** on the `bronze` branch
3. To trigger manually: navigate to Pipelines → select `azure-sql-ingestion-pipeline.yml` → Run Pipeline

---

## Azure Blob Orders Ingestion

Ingests CSV order files from Azure Blob Storage into the Snowflake `Orders` table. Performs a full historical backfill on setup, then schedules a daily incremental load.

### Setup

1. Log in to your Snowflake account
2. Go to **Ingestion → Add Data → Microsoft Azure Blob Storage**
3. Create a stage named `Orders` using database `EXAMPLE_DB`, schema `DBO`
4. Enter the Blob Storage URL: `https://<your-storage-account>.blob.core.windows.net/<your-container>`
5. Authenticate with your Azure SAS Token

### Running the Notebook

1. In Snowflake, go to **Projects → Workspaces**
2. Connect to this repository using a Personal Access Token (PAT)
3. Open `bronze_layer/set_up_orders.ipynb` and select **Run All**

This will backfill all historical orders and create a scheduled Snowflake task running daily at **11:00 UTC**.

To suspend the scheduled task:

```sql
ALTER TASK load_orders_data SUSPEND;
```

---

## Silver Layer

Transformation notebooks in `silver_layer/` clean, enrich, and restructure Bronze data for downstream analytics consumption. Each notebook handles a specific domain entity (Orders, Restaurants, Riders) alongside streaming data transformations.

---

## Gold Layer — Data Metric Functions (DMF) Scorecard

The Gold layer is the original contribution at the heart of this project. It uses **Snowflake's native Data Metric Functions** — a modern, serverless approach to data quality monitoring — to produce a live, per-column quality scorecard updated on a daily schedule.

### How It Works

1. **`dqm_setuptry.sql`** — Grants the necessary DMF privileges, attaches custom DMFs to the target table columns, and sets the measurement schedule
2. **`load_dq_results.sql`** — Reads from `SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS` (Snowflake's internal DMF results table) and loads the latest measurements into `DBO.DQ_COLUMN_RESULTS`
3. **`golddqm.sql`** — Creates `DBO.VW_DQ_COLUMN_SCORECARD`, a pivoted view that aggregates completeness, uniqueness, and validity into a weighted overall score and a **1–5 health rating** per column

### Quality Metrics

| Metric | Definition |
|---|---|
| **Completeness** | % of non-null values |
| **Uniqueness** | % of non-duplicate values |
| **Validity** | % of values passing format/range checks |

The three metrics are averaged into a `dq_overall_score` (0–100), then mapped to a 1–5 scale for at-a-glance column health monitoring:

| Score | Rating |
|---|---|
| ≥ 80% | 5 — Excellent |
| 60–79% | 4 — Good |
| 40–59% | 3 — Fair |
| 20–39% | 2 — Poor |
| < 20% | 1 — Critical |

Additional views (`VW_DQ_RESTAURANT_SCORE`, `VW_RESTAURANT_WITH_DQ`) roll up column-level scores to table-level ratings and join DQ metadata directly onto the business data for downstream consumption.

---

## DQM Skeleton

`DQM_skeleton/DQMtest.sql` contains the initial prototype DQ queries written before the DMF implementation — manual SQL checks covering email format validation, date range checks (no future dates), and negative value detection on financial columns. Retained for reference.

---

## Dashboards

### Riders Dashboard (`riders_dashboard.pbix`)

A Power BI dashboard built on the Silver-layer Riders data, providing operational visibility into rider activity and performance metrics. Open in Power BI Desktop and point the data source at your Snowflake Silver schema to refresh.

---

## Security

Credentials are managed via environment variables only. The `bronze_layer/.gitignore` excludes `.env` files from version control. No secrets, passwords, or account identifiers are committed to this repository.
