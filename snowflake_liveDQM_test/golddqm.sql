USE DATABASE EXAMPLE_DB;

CREATE OR REPLACE VIEW DBO.VW_DQ_COLUMN_SCORECARD AS
WITH latest AS (
    SELECT
        table_database,
        table_schema,
        table_name,
        column_name,
        metric_name,
        metric_pct,
        measurement_time,
        ROW_NUMBER() OVER (
            PARTITION BY 
                table_database,
                table_schema,
                table_name,
                column_name,
                metric_name
            ORDER BY measurement_time DESC
        ) AS rn
    FROM DBO.DQ_COLUMN_RESULTS
),

pivoted AS (
    SELECT
        table_database,
        table_schema,
        table_name,
        column_name,

        /* Completeness percentage (non-null %) */
        MAX(
            CASE WHEN metric_name = 'NULL' 
                 THEN metric_pct 
            END
        ) AS completeness_pct,

        /* Uniqueness percentage (100 - dup_pct) */
        MAX(
            CASE WHEN metric_name = 'DUPLICATE' 
                 THEN 100 - metric_pct 
            END
        ) AS uniqueness_pct,

        /* Validity percentage */
        MAX(
            CASE WHEN metric_name = 'VALIDITY' 
                 THEN metric_pct 
            END
        ) AS validity_pct

    FROM latest
    WHERE rn = 1
    GROUP BY 
        table_database,
        table_schema,
        table_name,
        column_name
)

SELECT
    table_database,
    table_schema,
    table_name,
    column_name,

    completeness_pct,
    uniqueness_pct,
    validity_pct,

    /* Overall % score */
    ROUND(
        (
            COALESCE(completeness_pct, 100)
          + COALESCE(uniqueness_pct, 100)
          + COALESCE(validity_pct, 100)
        ) / 3,
        2
    ) AS dq_overall_score,

    /* 1–5 score: 0–60=1, 60–80=4, 80–100=5 etc */
    CASE 
        WHEN (
            COALESCE(completeness_pct, 100)
          + COALESCE(uniqueness_pct, 100)
          + COALESCE(validity_pct, 100)
        ) / 3 >= 80 THEN 5
        WHEN (
            COALESCE(completeness_pct, 100)
          + COALESCE(uniqueness_pct, 100)
          + COALESCE(validity_pct, 100)
        ) / 3 >= 60 THEN 4
        WHEN (
            COALESCE(completeness_pct, 100)
          + COALESCE(uniqueness_pct, 100)
          + COALESCE(validity_pct, 100)
        ) / 3 >= 40 THEN 3
        WHEN (
            COALESCE(completeness_pct, 100)
          + COALESCE(uniqueness_pct, 100)
          + COALESCE(validity_pct, 100)
        ) / 3 >= 20 THEN 2
        ELSE 1
    END AS dq_score_1_to_5,

    CURRENT_TIMESTAMP AS score_calculated_ts

FROM pivoted;


SELECT * FROM DBO.VW_DQ_COLUMN_SCORECARD;


SELECT *
FROM TABLE(
  EXAMPLE_DB.INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_REFERENCES(
    REF_ENTITY_NAME   => 'EXAMPLE_DB.DBO.RESTAURANTS',
    REF_ENTITY_DOMAIN => 'TABLE'
  )
);

CREATE OR REPLACE VIEW DBO.VW_DQ_RESTAURANT_SCORE AS
SELECT
    'RESTAURANTS' AS table_name,
    ROUND(AVG(dq_overall_score), 2) AS table_dq_overall_score,
    CEIL(AVG(dq_overall_score) / 20) AS table_dq_score_1_to_5,
    CURRENT_TIMESTAMP AS score_generated_ts
FROM DBO.VW_DQ_COLUMN_SCORECARD;

CREATE OR REPLACE VIEW DBO.VW_RESTAURANT_WITH_DQ AS
SELECT
    r.restaurant_id,
    dq.table_dq_overall_score,
    dq.table_dq_score_1_to_5,
    dq.score_generated_ts
FROM DBO.RESTAURANTS r
CROSS JOIN DBO.VW_DQ_RESTAURANT_SCORE dq;

SELECT * FROM DBO.VW_RESTAURANT_WITH_DQ;
