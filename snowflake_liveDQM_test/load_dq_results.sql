USE DATABASE EXAMPLE_DB;

INSERT INTO DBO.DQ_COLUMN_RESULTS
WITH src AS (
    SELECT
        measurement_time,
        table_database,
        table_schema,
        table_name,
        ARGUMENT_NAMES[0]::STRING AS column_name,
        metric_name,
        VALUE::NUMBER AS metric_count
    FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
    WHERE table_database = 'EXAMPLE_DB'
      AND table_schema   = 'DBO'
      AND table_name     = 'RESTAURANTS'
      AND measurement_time >= DATEADD(hour, -2, CURRENT_TIMESTAMP)
),

rowcount AS (
    SELECT
        MAX(VALUE::NUMBER) AS row_count
    FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
    WHERE table_database = 'EXAMPLE_DB'
      AND table_schema   = 'DBO'
      AND table_name     = 'RESTAURANTS'
      AND metric_name ILIKE '%ROW_COUNT%'
      AND measurement_time >= DATEADD(hour, -2, CURRENT_TIMESTAMP)
)

SELECT
    s.measurement_time,
    s.table_database,
    s.table_schema,
    s.table_name,
    s.column_name,

    CASE
        WHEN s.metric_name ILIKE 'DQ_VALID%'     THEN 'VALIDITY'
        WHEN s.metric_name ILIKE 'DQ_NULLCOUNT%' THEN 'NULL'
        WHEN s.metric_name ILIKE 'DQ_DUPCOUNT%' THEN 'DUPLICATE'
        ELSE s.metric_name
    END AS metric_name,

    r.row_count           AS total_rows,
    s.metric_count,

    ROUND(
        s.metric_count / NULLIF(r.row_count, 0) * 100,
        2
    ) AS metric_pct,

    CURRENT_TIMESTAMP AS load_ts

FROM src s
CROSS JOIN rowcount r
WHERE s.column_name IS NOT NULL
  AND s.metric_name NOT ILIKE '%ROW_COUNT%';

SELECT
    column_name,
    metric_name,
    metric_count,
    metric_pct,
    measurement_time,
    load_ts
FROM DBO.DQ_COLUMN_RESULTS
ORDER BY load_ts DESC, column_name, metric_name
LIMIT 200;