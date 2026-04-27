USE example_db;
SELECT*
FROM restaurant.restaurants;

USE example_db;
SELECT categories
FROM restaurant.restaurants
WHERE LOWER(CAST(categories AS VARCHAR(MAX))) LIKE '%gluten%';

USE example_db;
SELECT categories
FROM restaurant.restaurants
WHERE LOWER(CAST(categories AS VARCHAR(MAX))) LIKE '%brunch%';

USE example_db;
WITH test AS (
	SELECT
		email_address
	FROM restaurant.restaurants
)
SELECT
	COUNT(*) AS raw_count,
	COUNT(DISTINCT email_address) AS checkstate
FROM test;

--try 1
WITH RawMetrics AS (
    SELECT
        COUNT(*) AS total_rows,
        -- Column: Email
        SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS email_nulls,
        COUNT(DISTINCT email) AS email_unique,
        SUM(CASE WHEN email NOT LIKE '%@%.%' THEN 1 ELSE 0 END) AS email_invalid_format,

        -- Column: Order_Date
        SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS date_nulls,
        SUM(CASE WHEN order_date > CURRENT_DATE THEN 1 ELSE 0 END) AS date_future_errors,

        -- Column: Total_Amount
        SUM(CASE WHEN total_amount < 0 THEN 1 ELSE 0 END) AS amount_negative_errors
    FROM customer_orders
)
SELECT
    'email' AS column_name,
    total_rows,
    (1 - (email_nulls * 1.0 / total_rows)) * 100 AS completeness_score,
    (email_unique * 1.0 / total_rows) * 100 AS uniqueness_score,
    (1 - (email_invalid_format * 1.0 / total_rows)) * 100 AS validity_score
FROM RawMetrics

UNION ALL

SELECT
    'order_date' AS column_name,
    total_rows,
    (1 - (date_nulls * 1.0 / total_rows)) * 100 AS completeness_score,
    NULL AS uniqueness_score, -- Not applicable for dates
    (1 - (date_future_errors * 1.0 / total_rows)) * 100 AS validity_score
FROM RawMetrics;


--try 2
WITH base AS (
   SELECT
       restaurant_id,
       email_address
   FROM restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN email_address IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic email format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
               WHEN email_address IS NOT NULL
                AND email_address LIKE '%@%.%' THEN 1
               ELSE 0
           END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT email_address) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT email_address)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base

SELECT
   c.completeness_pct,
   v.validity_pct,
   u.uniqueness_pct,
   d.duplicate_rate_pct,
   t.timeliness_pct,
   a.accuracy_pct,
   f.conformity_pct,
   r.record_count_variance,
   -- COMPOSITE DATA QUALITY SCORE (equal weights)
   (
       c.completeness_pct +
       v.validity_pct +
       u.uniqueness_pct +
       t.timeliness_pct
   ) / 4 AS data_quality_score
FROM completeness c
CROSS JOIN validity v
CROSS JOIN uniqueness u
CROSS JOIN duplicate_rate d
CROSS JOIN timeliness t
CROSS JOIN accuracy a
CROSS JOIN conformity f
CROSS JOIN reliability r;

--ok actual (start with email)
WITH base AS (
   SELECT
       restaurant_id,
	   --brand_name,
       email_address
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN email_address IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic email format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
               WHEN email_address IS NOT NULL
                AND email_address LIKE '%@%.%' THEN 1
               ELSE 0
           END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT email_address) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT email_address)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS V
CROSS JOIN completeness AS c
;

--test complete begin column checks (restaurant_id)
WITH base AS (
   SELECT
       restaurant_id
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN restaurant_id IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic email format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN CAST(restaurant_id AS INT) IS NOT NULL THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT restaurant_id) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT restaurant_id)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS V
CROSS JOIN completeness AS c;

--test complete begin column checks (COUNTRY)
WITH base AS (
   SELECT
       restaurant_id,
	   country
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN country IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN country IS NOT NULL
			AND country LIKE '[A-Z][A-Za-z0-9 &''./-]%'
			AND country NOT LIKE '' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT country) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT country)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS V
CROSS JOIN completeness AS c;

WITH base AS (
   SELECT
       restaurant_id,
	   brand_name
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN brand_name IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN brand_name IS NOT NULL
			AND brand_name LIKE '[A-Z][A-Za-z0-9 &''./-]%'
			AND brand_name NOT LIKE '' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT brand_name) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT brand_name)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS V
CROSS JOIN completeness AS c;

--CITY
WITH base AS (
   SELECT
       restaurant_id,
	   city
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN city IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN city IS NOT NULL
			AND city LIKE '[A-Z][A-Za-z0-9 &''./-]%'
			AND city NOT LIKE '' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT city) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT city)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS V
CROSS JOIN completeness AS c;


--SUB-REGION
WITH base AS (
   SELECT
       restaurant_id,
	   subregion
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN subregion IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN subregion IS NOT NULL
			AND subregion LIKE '[A-Z][A-Za-z0-9 &''./-]%'
			AND subregion NOT LIKE '' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT subregion) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT subregion)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--address
WITH base AS (
   SELECT
       restaurant_id,
	   address
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN address IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN address IS NOT NULL
			AND address LIKE '[0-9]%'
			AND address NOT LIKE ''
			AND address LIKE '% [A-Za-z]%' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT address) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT address)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--latitude
WITH base AS (
   SELECT
       restaurant_id,
	   latitude
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN latitude IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN latitude IS NOT NULL
			AND latitude LIKE '[0-9]%'
			AND latitude NOT LIKE ''
			AND TRY_CAST(latitude AS FLOAT) IS NOT NULL 
			AND TRY_CAST(latitude AS FLOAT) BETWEEN -90.0 AND 90.0 THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT latitude) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT latitude)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--LONGITUDE
WITH base AS (
   SELECT
       restaurant_id,
	   longitude
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN longitude IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN longitude IS NOT NULL
			AND longitude LIKE '%[0-9]%'
			AND longitude NOT LIKE ''
			AND TRY_CAST(longitude AS FLOAT) IS NOT NULL 
			AND TRY_CAST(longitude AS FLOAT) BETWEEN -180.0 AND 180.0 THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT longitude) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT longitude)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--categories
WITH base AS (
   SELECT
       restaurant_id,
	   categories
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN categories IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN categories IS NOT NULL
			AND ISJSON(CAST(categories AS VARCHAR(MAX))) = 1
			AND categories NOT LIKE '' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(categories AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(categories AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--telephone_number
WITH base AS (
   SELECT
       restaurant_id,
	   telephone_number
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN telephone_number IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN telephone_number IS NOT NULL
			AND ISJSON(CAST(telephone_number AS VARCHAR(MAX))) = 1
			AND telephone_number NOT LIKE '' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(telephone_number AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(telephone_number AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--description

WITH base AS (
   SELECT
       restaurant_id,
	   description
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN description IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN description IS NOT NULL
			AND CAST(description AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(description AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(description AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--operating_hours_mon
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_mon
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_mon IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_mon IS NOT NULL
			AND CAST(operating_hours_mon AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_mon AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_mon AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--operating_hours_tue
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_tue
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_tue IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_tue IS NOT NULL
			AND CAST(operating_hours_tue AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_tue AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_tue AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--operating_hours_wed
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_wed
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_wed IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_wed IS NOT NULL
			AND CAST(operating_hours_wed AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_wed AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_wed AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--operating_hours_thu
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_thu
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_thu IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_thu IS NOT NULL
			AND CAST(operating_hours_thu AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_thu AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_thu AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--operating_hours_fri
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_fri
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_fri IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_fri IS NOT NULL
			AND CAST(operating_hours_fri AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_fri AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_fri AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--operating_hours_sat
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_sat
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_sat IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_sat IS NOT NULL
			AND CAST(operating_hours_sat AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_sat AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_sat AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--operating_hours_sun
WITH base AS (
   SELECT
       restaurant_id,
	   operating_hours_sun
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN operating_hours_sun IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN operating_hours_sun IS NOT NULL
			AND CAST(operating_hours_sun AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(operating_hours_sun AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(operating_hours_sun AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--accepts_credit_card
WITH base AS (
   SELECT
       restaurant_id,
	   accepts_credit_cards
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN accepts_credit_cards IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN accepts_credit_cards IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT accepts_credit_cards) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT accepts_credit_cards)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--has_bar
WITH base AS (
   SELECT
       restaurant_id,
	   has_bar
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN has_bar IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN has_bar IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT has_bar) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT has_bar)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--has_delivery
WITH base AS (
   SELECT
       restaurant_id,
	   has_delivery
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN has_delivery IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN has_delivery IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT has_delivery) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT has_delivery)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--has_outdoor_seating

WITH base AS (
   SELECT
       restaurant_id,
	   has_outdoor_seating
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN has_outdoor_seating IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN has_outdoor_seating IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT has_outdoor_seating) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT has_outdoor_seating)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--has_smoking_area


WITH base AS (
   SELECT
       restaurant_id,
	   has_smoking_area
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN has_smoking_area IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN has_smoking_area IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT has_smoking_area) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT has_smoking_area)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--has_takeout

WITH base AS (
   SELECT
       restaurant_id,
	   has_takeout
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN has_takeout IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN has_takeout IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT has_takeout) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT has_takeout)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--has_tv

WITH base AS (
   SELECT
       restaurant_id,
	   has_tv
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN has_tv IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN has_tv IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT has_tv) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT has_tv)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--kid_friendly
WITH base AS (
   SELECT
       restaurant_id,
	   kid_friendly
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN kid_friendly IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN kid_friendly IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT kid_friendly) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT kid_friendly)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--observed_holidays
WITH base AS (
   SELECT
       restaurant_id,
	   observed_holidays
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN observed_holidays IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN observed_holidays IS NOT NULL
			AND CAST(observed_holidays AS VARCHAR(MAX)) <> ''  THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT CAST(observed_holidays AS VARCHAR(MAX))) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT CAST(observed_holidays AS VARCHAR(MAX)))) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


--offers_delivery
WITH base AS (
   SELECT
       restaurant_id,
	   offers_delivery
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN offers_delivery IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN offers_delivery IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT offers_delivery) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT offers_delivery)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--offers_pickup
WITH base AS (
   SELECT
       restaurant_id,
	   offers_pickup
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN offers_pickup IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN offers_pickup IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT offers_pickup) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT offers_pickup)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_dinner
WITH base AS (
   SELECT
       restaurant_id,
	   serves_dinner
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_dinner IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_dinner IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_dinner) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_dinner)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_gluten_free
WITH base AS (
   SELECT
       restaurant_id,
	   CAST(categories AS VARCHAR(MAX))AS categories_lc,
	   serves_gluten_free
   FROM restaurant.restaurants
),
--CUSTOM CATEGORY CHECKER

gluten_flags AS (
    SELECT
        restaurant_id,
        serves_gluten_free,
        CASE
            WHEN categories_lc IS NULL OR categories_lc = '' THEN 0
            WHEN categories_lc LIKE '%gluten%'        THEN 1  -- broad net
            WHEN categories_lc LIKE '%gluten-free%'   THEN 1
            WHEN categories_lc LIKE '%gluten free%'   THEN 1
            WHEN categories_lc LIKE '%gf%'            THEN 1

-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_gluten_free IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_gluten_free NOT IN (0, 1) THEN 0
			WHEN serves_gluten_free=0 THEN 1
			WHEN serves_gluten_free=1 AND LOWER(categories) LIKE '%gluten%' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_gluten_free) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_gluten_free)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_hala
WITH base AS (
   SELECT
       restaurant_id,
	   serves_hala
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_hala IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_hala IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_hala) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_hala)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_keto
WITH base AS (
   SELECT
       restaurant_id,
	   serves_keto
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_keto IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_keto IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_keto) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_keto)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_kosher
WITH base AS (
   SELECT
       restaurant_id,
	   serves_kosher
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_kosher IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_kosher IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_kosher) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_kosher)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_lunch
WITH base AS (
   SELECT
       restaurant_id,
	   serves_lunch
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_lunch IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_lunch IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_lunch) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_lunch)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_vegan
WITH base AS (
   SELECT
       restaurant_id,
	   serves_vegan
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_vegan IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_vegan IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_vegan) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_vegan)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_vegetarian
WITH base AS (
   SELECT
       restaurant_id,
	   serves_vegetarian
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_vegetarian IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_vegetarian IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_vegetarian) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_vegetarian)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--wheelchair_accessible
WITH base AS (
   SELECT
       restaurant_id,
	   wheelchair_accessible
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN wheelchair_accessible IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN wheelchair_accessible IN (0, 1) THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT wheelchair_accessible) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT wheelchair_accessible)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--zip_code
WITH base AS (
   SELECT
       restaurant_id,
	   zip_code
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN zip_code IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN zip_code LIKE '[0-9]%'
			AND zip_code IS NOT NULL 
			AND LEN(zip_code)=5 THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT zip_code) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT zip_code)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--food_rating
WITH base AS (
   SELECT
       restaurant_id,
	   food_rating
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN food_rating IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN food_rating IS NOT NULL
			AND TRY_CAST(food_rating AS DECIMAL(3,2)) BETWEEN 1.00 AND 5.00
			AND food_rating LIKE '[1-5].[0-9][0-9]' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT food_rating) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT food_rating)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--service_rating
WITH base AS (
   SELECT
       restaurant_id,
	   service_rating
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN service_rating IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN service_rating IS NOT NULL
			AND TRY_CAST(service_rating AS DECIMAL(3,2)) BETWEEN 1.00 AND 5.00
			AND service_rating LIKE '[1-5].[0-9][0-9]' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT service_rating) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT service_rating)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--value_rating
WITH base AS (
   SELECT
       restaurant_id,
	   value_rating
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN value_rating IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN value_rating IS NOT NULL
			AND TRY_CAST(value_rating AS DECIMAL(3,2)) BETWEEN 1.00 AND 5.00
			AND value_rating LIKE '[1-5].[0-9][0-9]' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT value_rating) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT value_rating)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--avg_platform_rating
WITH base AS (
   SELECT
       restaurant_id,
	   avg_platform_rating
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN avg_platform_rating IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN avg_platform_rating IS NOT NULL
			AND TRY_CAST(avg_platform_rating AS DECIMAL(3,2)) BETWEEN 1.00 AND 5.00
			AND avg_platform_rating LIKE '[1-5].[0-9][0-9]' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT avg_platform_rating) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT avg_platform_rating)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--avg_experience_rating
WITH base AS (
   SELECT
       restaurant_id,
	   avg_experience_rating
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN avg_experience_rating IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN avg_experience_rating IS NOT NULL
			AND TRY_CAST(avg_experience_rating AS DECIMAL(3,2)) BETWEEN 1.00 AND 5.00
			AND avg_experience_rating LIKE '[1-5].[0-9][0-9]' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT avg_experience_rating) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT avg_experience_rating)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--instagram
WITH base AS (
   SELECT
       restaurant_id,
	   instagram
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN instagram IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN instagram IS NOT NULL
			AND CAST(instagram AS VARCHAR(MAX)) LIKE 'https://instagram.com/%'THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT instagram) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT instagram)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--facebook
WITH base AS (
   SELECT
       restaurant_id,
	   facebook
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN facebook IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN facebook IS NOT NULL
			AND CAST(facebook AS VARCHAR(MAX)) LIKE 'https://facebook.com/%'THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT facebook) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT facebook)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--twitter
WITH base AS (
   SELECT
       restaurant_id,
	   twitter
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN twitter IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN twitter IS NOT NULL
			AND CAST(twitter AS VARCHAR(MAX)) LIKE 'https://twitter.com/%'THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT twitter) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT twitter)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--restaurant_website
WITH base AS (
   SELECT
       restaurant_id,
	   restaurant_website
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN restaurant_website IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN restaurant_website IS NOT NULL
			AND CAST(restaurant_website AS VARCHAR(MAX)) LIKE 'http%.com%'THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT restaurant_website) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT restaurant_website)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;

--serves_halal
WITH base AS (
   SELECT
       restaurant_id,
	   CAST(categories AS VARCHAR(MAX))AS categories,
	   serves_halal
   FROM restaurant.restaurants
),
-- COMPLETENESS
completeness AS (
   SELECT
       100.0 * SUM(CASE WHEN serves_halal IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*)
           AS completeness_pct
   FROM base
),
-- VALIDITY (basic string format check)
validity AS (
   SELECT
       100.0 * SUM(
           CASE
			WHEN serves_halal NOT IN (0, 1) THEN 0
			WHEN serves_halal=0 THEN 1
			WHEN serves_halal=1 AND LOWER(categories) LIKE '%halal%' THEN 1
			ELSE 0
		END
       ) / COUNT(*) AS validity_pct
   FROM base
),
-- UNIQUENESS
uniqueness AS (
   SELECT
       100.0 * COUNT(DISTINCT serves_halal) / COUNT(*) AS uniqueness_pct
   FROM base
),
-- DUPLICATE RATE
duplicate_rate AS (
   SELECT
       100.0 * (COUNT(*) - COUNT(DISTINCT serves_halal)) / COUNT(*)
           AS duplicate_rate_pct
   FROM base
)
SELECT
	d.duplicate_rate_pct,
	u.uniqueness_pct,
	v.validity_pct,
	c.completeness_pct,
	(u.uniqueness_pct +
	v.validity_pct +
	c.completeness_pct)/3 AS agg_score
FROM duplicate_rate AS d
CROSS JOIN uniqueness AS u
CROSS JOIN validity AS v
CROSS JOIN completeness AS c;


SELECT
  SUM(CASE WHEN serves_gluten_free = 0
            AND LOWER(CAST(categories AS VARCHAR(MAX))) LIKE '%gluten%'
           THEN 1 ELSE 0 END) AS should_be_1_count,
  SUM(CASE WHEN serves_gluten_free = 1
            AND (categories IS NULL
                 OR LOWER(CAST(categories AS VARCHAR(MAX))) NOT LIKE '%gluten%')
           THEN 1 ELSE 0 END) AS should_be_0_count
FROM restaurant.restaurants;
SELECT
	LOWER(CAST(categories AS VARCHAR(MAX))
FROM ;


SELECT COUNT(*) AS should_be_1_count
FROM restaurant.restaurants
WHERE TRY_CAST(serves_gluten_free AS INT) = 0
  AND LOWER(CAST(categories AS VARCHAR(MAX))) LIKE '%gluten%';

-- B: flag = 1 but gluten absent (should be 0)
SELECT COUNT(*) AS should_be_0_count
FROM restaurant.restaurants
WHERE TRY_CAST(serves_gluten_free AS INT) = 1
  AND (
       categories IS NULL
    OR LOWER(CAST(categories AS VARCHAR(MAX))) NOT LIKE '%gluten%'
  );
