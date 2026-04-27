
import logging
import os
import tempfile
from pathlib import Path
from typing import Iterable, Optional
from datetime import datetime, date

import pandas as pd
import pymssql
import snowflake.connector
from dotenv import load_dotenv

# SETUP
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

ENV_PATH = Path(__file__).parent / ".env"
if ENV_PATH.exists():
    load_dotenv(dotenv_path=ENV_PATH)

REQUIRED_ENV = [
    "SQL_SERVER", "SQL_DB", "SQL_USER", "SQL_PASSWORD",
    "SF_USER", "SF_PASSWORD", "SF_ACCOUNT",
    "SF_WAREHOUSE", "SF_DATABASE", "SF_SCHEMA",
    "SRC_SCHEMA", "TABLES"
]

missing = [k for k in REQUIRED_ENV if not os.getenv(k)]
if missing:
    raise RuntimeError(f"Missing env vars: {', '.join(missing)}")

SRC_SCHEMA = os.getenv("SRC_SCHEMA")
TABLES = [t.strip() for t in os.getenv("TABLES").split(",")]
CHUNK_SIZE = int(os.getenv("CHUNK_SIZE")) if os.getenv("CHUNK_SIZE", "").isdigit() else None



# INCREMENTAL CONFIG
INCREMENTAL_CONFIG = {
    "restaurant.restaurants": {
        "column": "RESTAURANT_ID",
        "type": "id"
    },
    "rider.riders": {
        "column": "RIDER_ID",
        "type": "id"
    },
    "customer.customers": {
        "column": "FIRST_ORDER_DATE",
        "type": "date"
    }
}


# CONNECTIONS
def get_sqlserver_connection():
    return pymssql.connect(
        server=os.getenv("SQL_SERVER"),
        user=os.getenv("SQL_USER"),
        password=os.getenv("SQL_PASSWORD"),
        database=os.getenv("SQL_DB"),
        timeout=30
    )


def get_snowflake_connection():
    return snowflake.connector.connect(
        user=os.getenv("SF_USER"),
        password=os.getenv("SF_PASSWORD"),
        account=os.getenv("SF_ACCOUNT"),
        warehouse=os.getenv("SF_WAREHOUSE"),
        database=os.getenv("SF_DATABASE"),
        schema=os.getenv("SF_SCHEMA")
    )


# WATERMARK HELPERS
def coerce_watermark_for_sql(table_name: str, raw_value):
    """Convert watermark from Snowflake (string) → correct Python type."""
    if raw_value is None:
        return None

    inc = INCREMENTAL_CONFIG.get(table_name)
    wtype = inc["type"].lower()

    if wtype == "date":
        ts = pd.to_datetime(raw_value, utc=False, errors="coerce")
        return ts.date() if pd.notna(ts) else None

    if wtype == "id":
        return int(raw_value)

    return raw_value


def get_last_watermark(table_name: str):
    sql = """
        SELECT watermark_value
        FROM INGESTION_WATERMARKS
        WHERE table_name = %s
    """
    with get_snowflake_connection() as conn:
        cur = conn.cursor()
        cur.execute(sql, (table_name.upper(),))
        row = cur.fetchone()
        cur.close()
        if not row:
            return None
        return coerce_watermark_for_sql(table_name, row[0])


def update_watermark(table_name: str, watermark_value):
    """Store the final max watermark as a STRING in Snowflake."""
    if watermark_value is None:
        return

    # Normalize output
    if isinstance(watermark_value, (datetime, pd.Timestamp)):
        if pd.isna(watermark_value):
            return 
        out_val = watermark_value.strftime("%Y-%m-%d")

    elif isinstance(watermark_value, date):
        out_val = watermark_value.strftime("%Y-%m-%d")

    else:
        out_val = str(watermark_value)


    sql = """
        MERGE INTO INGESTION_WATERMARKS t
        USING (SELECT %s AS table_name, %s AS watermark_value) s
        ON t.table_name = s.table_name
        WHEN MATCHED THEN
          UPDATE SET watermark_value = s.watermark_value,
                     updated_at = CURRENT_TIMESTAMP
        WHEN NOT MATCHED THEN
          INSERT (table_name, watermark_value)
          VALUES (s.table_name, s.watermark_value)
    """

    with get_snowflake_connection() as conn:
        cur = conn.cursor()
        cur.execute(sql, (table_name.upper(), out_val))
        conn.commit()
        cur.close()

    logging.info(f"Watermark updated for {table_name}: {out_val}")


# EXTRACT
def extract_table(table_name: str, chunksize: Optional[int]) -> Iterable[pd.DataFrame]:

    inc = INCREMENTAL_CONFIG.get(table_name)
    watermark = get_last_watermark(table_name)

    where_clause = ""
    params = None
    order_col = "1"

    if inc and watermark is not None:
        where_clause = f"WHERE {inc['column']} > %s"
        params = [watermark]
        order_col = inc["column"]
        logging.info(f"Incremental load for {table_name}: {inc['column']} > {watermark}")
    else:
        logging.info(f"Full load for {table_name}")

    base_sql = f"SELECT * FROM {table_name} {where_clause}"

    with get_sqlserver_connection() as conn:
        if chunksize:
            offset = 0
            while True:
                sql = f"""
                    {base_sql}
                    ORDER BY {order_col}
                    OFFSET {offset} ROWS FETCH NEXT {chunksize} ROWS ONLY
                """
                df = pd.read_sql(sql, conn, params=params)
                if df.empty:
                    break
                yield df
                offset += chunksize
        else:
            df = pd.read_sql(base_sql, conn, params=params)
            if not df.empty:
                yield df



# LOAD
def load_to_snowflake_via_copy(df: pd.DataFrame, target_table: str):
    if df.empty:
        logging.info(f"No rows to load for {target_table}")
        return

    df.columns = [c.upper() for c in df.columns]

    with tempfile.NamedTemporaryFile(mode="w", suffix=".csv", delete=False) as f:
        csv_path = f.name
        df.to_csv(csv_path, index=False, encoding="utf-8", lineterminator="\n")

    stage_file = os.path.basename(csv_path)
    local_path = Path(csv_path).resolve().as_posix()

    with get_snowflake_connection() as conn:
        cur = conn.cursor()
        try:
            put_sql = f"PUT file:///{local_path} @~ AUTO_COMPRESS=TRUE"
            cur.execute(put_sql)

            copy_sql = f"""
                COPY INTO {target_table}
                FROM @~ 
                PATTERN = '^{stage_file}.*'
                FILE_FORMAT = (
                    TYPE = 'CSV'
                    FIELD_DELIMITER = ','
                    SKIP_HEADER = 1
                    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
                    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE
                )
                ON_ERROR = 'ABORT_STATEMENT'
            """
            cur.execute(copy_sql)

            logging.info(f"COPY INTO completed for {target_table}")

        finally:
            cur.close()
            os.remove(csv_path)


# MAIN
if __name__ == "__main__":
    logging.info(f"Starting ingestion for tables: {', '.join(TABLES)}")

    for source_table in TABLES:

        target_table = source_table.split(".")[-1].upper()
        inc = INCREMENTAL_CONFIG.get(source_table)
        max_seen = None

        for df in extract_table(source_table, CHUNK_SIZE):

            # Normalize casing early
            df.columns = [c.upper() for c in df.columns]

            load_to_snowflake_via_copy(df, target_table)

            # Track watermark per chunk (in case of issue)
            if inc:
                col = inc["column"].upper()
                
                if inc["type"].lower() == "date":
                    chunk_max = pd.to_datetime(df[col], errors="coerce").max()

                    # Skip NaT
                    if pd.isna(chunk_max):
                        continue

                    chunk_max = chunk_max.date()

                else:
                    if df[col].isna().all():
                        continue
                    chunk_max = int(df[col].max())

                if (max_seen is None) or (chunk_max > max_seen):
                    max_seen = chunk_max

        # One update per table
        if max_seen is not None:
            update_watermark(source_table, max_seen)

    logging.info("Ingestion completed successfully.")
