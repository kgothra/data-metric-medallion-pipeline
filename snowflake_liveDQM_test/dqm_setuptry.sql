/*
********************************************************************************************
* Get started with data quality monitoring. This Worksheet will walk you through how to:
*   - Set up roles and objects with the required access for data quality monitoring.
*   - Define a data metric function (DMF) schedule and setup associations and expectations.
*   - Create a custom DMF to measure data quality.
********************************************************************************************
* Access control setup
********************************************************************************************
*/
-- Ask your account admin to grant the following privileges to set up and review data metric functions (DMF).
grant execute data metric function on account to role ACCOUNTADMIN;
grant database role snowflake.data_metric_user to role ACCOUNTADMIN;
USE ROLE ACCOUNTADMIN;
GRANT USAGE ON DATABASE EXAMPLE_DB TO ROLE ACCOUNTADMIN;
GRANT USAGE ON SCHEMA EXAMPLE_DB.DBO TO ROLE ACCOUNTADMIN;
GRANT CREATE DATA METRIC FUNCTION ON SCHEMA EXAMPLE_DB.DBO TO ROLE ACCOUNTADMIN;
-- grant usage on database <data_metric_function_database> to role ACCOUNTADMIN;
-- grant usage on schema <data_metric_function_database>.<data_metric_function_schema> to role ACCOUNTADMIN;
-- grant create data metric function on schema <data_metric_function_database>.<data_metric_function_schema> to role ACCOUNTADMIN;
/*
******************************************************************************
* Define schedule and add DMF association and expectation to object
******************************************************************************
*/
-- 1) Set a schedule on the target table (runs daily 12:00 UTC)
ALTER TABLE
    EXAMPLE_DB.DBO.RESTAURANTS
SET
    DATA_METRIC_SCHEDULE = 'USING CRON 0 12 * * *  UTC'; 

SHOW PARAMETERS LIKE 'DATA_METRIC_SCHEDULE' IN TABLE EXAMPLE_DB.DBO.RESTAURANTS;

SELECT *
FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
WHERE table_name = 'RESTAURANTS'
ORDER BY measurement_time DESC
LIMIT 50;
    
USE DATABASE EXAMPLE_DB;

CREATE OR REPLACE TASK DBO.TASK_DQ_RESTAURANTS
WAREHOUSE = COMPUTE_WH
SCHEDULE = 'USING CRON * * * * * UTC'





    
    --SET DATA_METRIC_SCHEDULE = 'USING CRON 0 6 * * * UTC';
    -- 2) Attach a system DMF to a column
--ALTER TABLE
    --EXAMPLE_DB.DBO.RESTAURANTS
--ADD
    --DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_PERCENT ON (CATEGORIES);
-- (optional) Add an expectation (pass/fail threshold)
-- ALTER TABLE
--     EXAMPLE_DB.DBO.RESTAURANTS
-- MODIFY
--     DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_PERCENT ON (CATEGORIES)
-- MODIFY
--     EXPECTATION categories_not_nullish (VALUE < 1);
-- Define schedule on a target object (i.e. table, dynamic table, view) to run DMFs.
    -- use EXAMPLE_DB.DBO;
    -- ALTER TABLE RESTAURANTS SET DATA_METRIC_SCHEDULE = <'60 minutes'>;
    -- Associate DMFs for row count, freshness, null count and add an expectation.
    -- Feel free to adjust and use other DMFs as listed here: https://docs.snowflake.com/en/user-guide/data-quality-system-dmfs#system-dmfs  /*==================================
--DQ LAYER 1 - COMPLETENESS
--NULL_PERCENT (initial add, change to modify for updates)
 =====================================*/
--restaurant_id
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_RESTAURANT_ID
(
  ARG_T TABLE (restaurant_id NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE restaurant_id IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_RESTAURANT_ID
    ON (RESTAURANT_ID);

    
--brand_name----------------------------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_BRAND_NAME
(
  ARG_T TABLE (brand_name STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE brand_name IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_BRAND_NAME
    ON (BRAND_NAME);
 --country--------------------------------------------------
 
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_COUNTRY
(
  ARG_T TABLE (country STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE country IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_COUNTRY
    ON (COUNTRY);
    
--subregion-------------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SUBREGION
(
  ARG_T TABLE (subregion STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE subregion IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SUBREGION
    ON (SUBREGION);
--city------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_CITY
(
  ARG_T TABLE (city STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE city IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_CITY
    ON (CITY);
--area--------------------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_AREA
(
  ARG_T TABLE (area STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE area IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_AREA
    ON (AREA);
--address-----------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_ADDRESS
(
  ARG_T TABLE (address STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE address IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_ADDRESS
    ON (ADDRESS);

--latitude---------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_LATITUDE
(
  ARG_T TABLE (latitude NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
      WHERE latitude IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_LATITUDE
    ON (LATITUDE);
    
--longitude-----------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_LONGITUDE
(
  ARG_T TABLE (longitude NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE longitude IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_LONGITUDE
    ON (LONGITUDE);
    
--categories---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_CATEGORIES
(
  ARG_T TABLE (categories STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE categories IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_CATEGORIES
    ON (CATEGORIES);
    
--telephone_number-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_TELEPHONE_NUMBER
(
  ARG_T TABLE (telephone_number STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE telephone_number IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_TELEPHONE_NUMBER
    ON (TELEPHONE_NUMBER);

--description-------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_DESCRIPTION
(
  ARG_T TABLE (description STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE description IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_DESCRIPTION
    ON (DESCRIPTION);
    
--operating_hours_mon-------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_MON
(
  ARG_T TABLE (operating_hours_mon STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_mon IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_MON
    ON (OPERATING_HOURS_MON);

--operating_hours_tue---------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_TUE
(
  ARG_T TABLE (operating_hours_tue STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_tue IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_TUE
    ON (OPERATING_HOURS_TUE);
    
--operating_hours_wed------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_WED
(
  ARG_T TABLE (operating_hours_wed STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_wed IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_WED
    ON (OPERATING_HOURS_WED);
    
--operating_hours_thu----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_THU
(
  ARG_T TABLE (operating_hours_thu STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_thu IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_THU
    ON (OPERATING_HOURS_THU);

--operating_hours_fri-----------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_FRI
(
  ARG_T TABLE (operating_hours_fri STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_fri IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_FRI
    ON (OPERATING_HOURS_FRI);
    
--operating_hours_sat---------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_SAT
(
  ARG_T TABLE (operating_hours_sat STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_sat IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_SAT
    ON (OPERATING_HOURS_SAT);

--operating_hours_sun---------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_SUN
(
  ARG_T TABLE (operating_hours_sun STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_sun IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OPERATING_HOURS_SUN
    ON (OPERATING_HOURS_SUN);

--accepts_credit_cards-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_ACCEPTS_CREDIT_CARDS
(
  ARG_T TABLE (accepts_credit_cards BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE accepts_credit_cards IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_ACCEPTS_CREDIT_CARDS
    ON (ACCEPTS_CREDIT_CARDS);
    
--has_bar-------------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_BAR
(
  ARG_T TABLE (has_bar BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_bar IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_BAR
    ON (HAS_BAR);
    
--has_delivery------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_DELIVERY
(
  ARG_T TABLE (has_delivery BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_delivery IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_DELIVERY
    ON (HAS_DELIVERY);

--has_outdoor_seating-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_OUTDOOR_SEATING
(
  ARG_T TABLE (has_outdoor_seating BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_outdoor_seating IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_OUTDOOR_SEATING
    ON (HAS_OUTDOOR_SEATING);
    
--has_smoking_area---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_SMOKING_AREA
(
  ARG_T TABLE (has_smoking_area BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_smoking_area IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_SMOKING_AREA
    ON (HAS_SMOKING_AREA);

--has_takeout---------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_TAKEOUT
(
  ARG_T TABLE (has_takeout BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_takeout IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_TAKEOUT
    ON (HAS_TAKEOUT);
    
--has_tv---------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_TV
(
  ARG_T TABLE (has_tv BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_tv IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_HAS_TV
    ON (HAS_TV);
    
--kid_friendly---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_KID_FRIENDLY
(
  ARG_T TABLE (kid_friendly BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE kid_friendly IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_KID_FRIENDLY
    ON (KID_FRIENDLY);
    
--observed_holidays------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OBSERVED_HOLIDAYS
(
  ARG_T TABLE (observed_holidays STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE observed_holidays IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OBSERVED_HOLIDAYS
    ON (OBSERVED_HOLIDAYS);
    
--offers_delivery-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OFFERS_DELIVERY
(
  ARG_T TABLE (offers_delivery BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE offers_delivery IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OFFERS_DELIVERY
    ON (OFFERS_DELIVERY);
    
--offers_pickup--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OFFERS_PICKUP
(
  ARG_T TABLE (offers_pickup BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE offers_pickup IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_OFFERS_PICKUP
    ON (OFFERS_PICKUP);
    
--serves_dinner---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_DINNER
(
  ARG_T TABLE (serves_dinner BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_dinner IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_DINNER
    ON (SERVES_DINNER);
    
--serves_gluten_free-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_GLUTEN_FREE
(
  ARG_T TABLE (serves_gluten_free BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_gluten_free IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_GLUTEN_FREE
    ON (SERVES_GLUTEN_FREE);
    
--serves_hala------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_HALA
(
  ARG_T TABLE (serves_hala BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_hala IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_HALA
    ON (SERVES_HALA);
    
--serves_keto--------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_KETO
(
  ARG_T TABLE (serves_keto BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_keto IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_KETO
    ON (SERVES_KETO);
    
--serves_kosher--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_KOSHER
(
  ARG_T TABLE (serves_kosher BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_kosher IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_KOSHER
    ON (SERVES_KOSHER);
    
--serves_lunch--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_LUNCH
(
  ARG_T TABLE (serves_lunch BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_lunch IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_LUNCH
    ON (SERVES_LUNCH);

--serves_vegan-------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_VEGAN
(
  ARG_T TABLE (serves_vegan BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_vegan IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_VEGAN
    ON (SERVES_VEGAN);

--serves_vegetarian--------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_VEGETARIAN
(
  ARG_T TABLE (serves_vegetarian BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_vegetarian IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_VEGETARIAN
    ON (SERVES_VEGETARIAN);
    
--wheelchair_accessible---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_WHEELCHAIR_ACCESSIBLE
(
  ARG_T TABLE (wheelchair_accessible BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE wheelchair_accessible IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_WHEELCHAIR_ACCESSIBLE
    ON (WHEELCHAIR_ACCESSIBLE);
    
--zip_code----------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_ZIP_CODE
(
  ARG_T TABLE (zip_code STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE zip_code IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_ZIP_CODE
    ON (ZIP_CODE);
    
--food_rating----------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_FOOD_RATING
(
  ARG_T TABLE (food_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE food_rating IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_FOOD_RATING
    ON (FOOD_RATING);
    
--service_rating---------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVICE_RATING
(
  ARG_T TABLE (service_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE service_rating IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVICE_RATING
    ON (SERVICE_RATING);
    
--value_rating--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_VALUE_RATING
(
  ARG_T TABLE (value_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE value_rating IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_VALUE_RATING
    ON (VALUE_RATING);
   
--avg_platform_rating------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_AVG_PLATFORM_RATING
(
  ARG_T TABLE (avg_platform_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE avg_platform_rating IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_AVG_PLATFORM_RATING
    ON (AVG_PLATFORM_RATING);
    
--avg_experience_rating---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_AVG_EXPERIENCE_RATING
(
  ARG_T TABLE (avg_experience_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE avg_experience_rating IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_AVG_EXPERIENCE_RATING
    ON (AVG_EXPERIENCE_RATING);
    
--email_address----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_EMAIL_ADDRESS
(
  ARG_T TABLE (email_address STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE email_address IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_EMAIL_ADDRESS
    ON (EMAIL_ADDRESS);
    
--instagram--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_INSTAGRAM
(
  ARG_T TABLE (instagram STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE instagram IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_INSTAGRAM
    ON (INSTAGRAM);

--facebook---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_FACEBOOK
(
  ARG_T TABLE (facebook STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE facebook IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_FACEBOOK
    ON (FACEBOOK);
    
--twitter--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_TWITTER
(
  ARG_T TABLE (twitter STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE twitter IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_TWITTER
    ON (TWITTER);
    
--restaurant_website---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_RESTAURANT_WEBSITE
(
  ARG_T TABLE (restaurant_website STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE restaurant_website IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_RESTAURANT_WEBSITE
    ON (RESTAURANT_WEBSITE);
    
--serves_halal----------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_HALAL
(
  ARG_T TABLE (serves_halal BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_halal IS NOT NULL
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_NULLCOUNT_SERVES_HALAL
    ON (SERVES_HALAL);
    
    /*==================================================
    DQ LAYER 2 - UNIQUENESS/DUPLICATES (KEYS ONLY)
    ====================================================*/

--restaurant_id
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_RESTAURANT_ID
(
  ARG_T TABLE (restaurant_id NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(restaurant_id) - COUNT(DISTINCT restaurant_id)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_RESTAURANT_ID
    ON (RESTAURANT_ID);

    
--brand_name----------------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_BRAND_NAME
(
  ARG_T TABLE (brand_name STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(brand_name) - COUNT(DISTINCT brand_name)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_BRAND_NAME
    ON (BRAND_NAME);
    
 --country--------------------------------------------------
 
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_COUNTRY
(
  ARG_T TABLE (country STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(country) - COUNT(DISTINCT country)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_COUNTRY
    ON (COUNTRY);
    
--subregion-------------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SUBREGION
(
  ARG_T TABLE (subregion STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(subregion) - COUNT(DISTINCT subregion)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SUBREGION
    ON (SUBREGION);
    
--city------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_CITY
(
  ARG_T TABLE (city STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(city) - COUNT(DISTINCT city)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_CITY
    ON (CITY);
    
--area--------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_AREA
(
  ARG_T TABLE (area STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(area) - COUNT(DISTINCT area)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_AREA
    ON (AREA);
    
--address-----------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_ADDRESS
(
  ARG_T TABLE (address STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(address) - COUNT(DISTINCT address)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_ADDRESS
    ON (ADDRESS);

--latitude---------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_LATITUDE
(
  ARG_T TABLE (latitude NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(latitude) - COUNT(DISTINCT latitude)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_LATITUDE
    ON (LATITUDE);
    
--longitude-----------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_LONGITUDE
(
  ARG_T TABLE (longitude NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(longitude) - COUNT(DISTINCT longitude)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_LONGITUDE
    ON (LONGITUDE);
    
--categories---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_CATEGORIES
(
  ARG_T TABLE (categories STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(categories) - COUNT(DISTINCT categories)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_CATEGORIES
    ON (CATEGORIES);
    
--telephone_number-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_TELEPHONE_NUMBER
(
  ARG_T TABLE (telephone_number STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(telephone_number) - COUNT(DISTINCT telephone_number)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_TELEPHONE_NUMBER
    ON (TELEPHONE_NUMBER);

--description-------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_DESCRIPTION
(
  ARG_T TABLE (description STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(description) - COUNT(DISTINCT description)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_DESCRIPTION
    ON (DESCRIPTION);
    
--operating_hours_mon-------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_MON
(
  ARG_T TABLE (operating_hours_mon STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_mon) - COUNT(DISTINCT operating_hours_mon)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_MON
    ON (OPERATING_HOURS_MON);

--operating_hours_tue---------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_TUE
(
  ARG_T TABLE (operating_hours_tue STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_tue) - COUNT(DISTINCT operating_hours_tue)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_TUE
    ON (OPERATING_HOURS_TUE);
    
--operating_hours_wed------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_WED
(
  ARG_T TABLE (operating_hours_wed STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_wed) - COUNT(DISTINCT operating_hours_wed)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_WED
    ON (OPERATING_HOURS_WED);
    
--operating_hours_thu----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_THU
(
  ARG_T TABLE (operating_hours_thu STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_thu) - COUNT(DISTINCT operating_hours_thu)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_THU
    ON (OPERATING_HOURS_THU);

--operating_hours_fri-----------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_FRI
(
  ARG_T TABLE (operating_hours_fri STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_fri) - COUNT(DISTINCT operating_hours_fri)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_FRI
    ON (OPERATING_HOURS_FRI);
    
--operating_hours_sat---------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_SAT
(
  ARG_T TABLE (operating_hours_sat STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_sat) - COUNT(DISTINCT operating_hours_sat)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_SAT
    ON (OPERATING_HOURS_SAT);

--operating_hours_sun---------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_SUN
(
  ARG_T TABLE (operating_hours_sun STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(operating_hours_sun) - COUNT(DISTINCT operating_hours_sun)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OPERATING_HOURS_SUN
    ON (OPERATING_HOURS_SUN);

--accepts_credit_cards-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_ACCEPTS_CREDIT_CARDS
(
  ARG_T TABLE (accepts_credit_cards BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(accepts_credit_cards) - COUNT(DISTINCT accepts_credit_cards)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_ACCEPTS_CREDIT_CARDS
    ON (ACCEPTS_CREDIT_CARDS);
    
--has_bar-------------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_BAR
(
  ARG_T TABLE (has_bar BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(has_bar) - COUNT(DISTINCT has_bar)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_BAR
    ON (HAS_BAR);
    
--has_delivery------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_DELIVERY
(
  ARG_T TABLE (has_delivery BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(has_delivery) - COUNT(DISTINCT has_delivery)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_DELIVERY
    ON (HAS_DELIVERY);

--has_outdoor_seating-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_OUTDOOR_SEATING
(
  ARG_T TABLE (has_outdoor_seating BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(has_outdoor_seating) - COUNT(DISTINCT has_outdoor_seating)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_OUTDOOR_SEATING
    ON (HAS_OUTDOOR_SEATING);
    
--has_smoking_area---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_SMOKING_AREA
(
  ARG_T TABLE (has_smoking_area BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(has_smoking_area) - COUNT(DISTINCT has_smoking_area)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_SMOKING_AREA
    ON (HAS_SMOKING_AREA);
    
--has_tv---------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_TV
(
  ARG_T TABLE (has_tv BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(has_tv) - COUNT(DISTINCT has_tv)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_TV
    ON (HAS_TV);

-----has_takeout------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_TAKEOUT
(
  ARG_T TABLE (has_takeout BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(has_takeout) - COUNT(DISTINCT has_takeout)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_HAS_TAKEOUT
    ON (HAS_TAKEOUT);
    
--kid_friendly---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_KID_FRIENDLY
(
  ARG_T TABLE (kid_friendly BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(kid_friendly) - COUNT(DISTINCT kid_friendly)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_KID_FRIENDLY
    ON (KID_FRIENDLY);
    
--observed_holidays------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OBSERVED_HOLIDAYS
(
  ARG_T TABLE (observed_holidays STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(observed_holidays) - COUNT(DISTINCT observed_holidays)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OBSERVED_HOLIDAYS
    ON (OBSERVED_HOLIDAYS);
    
--offers_delivery-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OFFERS_DELIVERY
(
  ARG_T TABLE (offers_delivery BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(offers_delivery) - COUNT(DISTINCT offers_delivery)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OFFERS_DELIVERY
    ON (OFFERS_DELIVERY);
    
--offers_pickup--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OFFERS_PICKUP
(
  ARG_T TABLE (offers_pickup BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(offers_pickup) - COUNT(DISTINCT offers_pickup)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_OFFERS_PICKUP
    ON (OFFERS_PICKUP);
    
--serves_dinner---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_DINNER
(
  ARG_T TABLE (serves_dinner BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_dinner) - COUNT(DISTINCT serves_dinner)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_DINNER
    ON (SERVES_DINNER);
    
--serves_gluten_free-----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_GLUTEN_FREE
(
  ARG_T TABLE (serves_gluten_free BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_gluten_free) - COUNT(DISTINCT serves_gluten_free)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_GLUTEN_FREE
    ON (SERVES_GLUTEN_FREE);
    
--serves_hala------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_HALA
(
  ARG_T TABLE (serves_hala BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_hala) - COUNT(DISTINCT serves_hala)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_HALA
    ON (SERVES_HALA);
    
--serves_keto--------------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_KETO
(
  ARG_T TABLE (serves_keto BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_keto) - COUNT(DISTINCT serves_keto)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_KETO
    ON (SERVES_KETO);
    
--serves_kosher--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_KOSHER
(
  ARG_T TABLE (serves_kosher BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_kosher) - COUNT(DISTINCT serves_kosher)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_KOSHER
    ON (SERVES_KOSHER);
    
--serves_lunch--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_LUNCH
(
  ARG_T TABLE (serves_lunch BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_lunch) - COUNT(DISTINCT serves_lunch)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_LUNCH
    ON (SERVES_LUNCH);

--serves_vegan-------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_VEGAN
(
  ARG_T TABLE (serves_vegan BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_vegan) - COUNT(DISTINCT serves_vegan)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_VEGAN
    ON (SERVES_VEGAN);

--serves_vegetarian--------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_VEGETARIAN
(
  ARG_T TABLE (serves_vegetarian BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_vegetarian) - COUNT(DISTINCT serves_vegetarian)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_VEGETARIAN
    ON (SERVES_VEGETARIAN);
    
--wheelchair_accessible---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_WHEELCHAIR_ACCESSIBLE
(
  ARG_T TABLE (wheelchair_accessible BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(wheelchair_accessible) - COUNT(DISTINCT wheelchair_accessible)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_WHEELCHAIR_ACCESSIBLE
    ON (WHEELCHAIR_ACCESSIBLE);
    
--zip_code----------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_ZIP_CODE
(
  ARG_T TABLE (zip_code STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(zip_code) - COUNT(DISTINCT zip_code)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_ZIP_CODE
    ON (ZIP_CODE);
    
--food_rating----------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_FOOD_RATING
(
  ARG_T TABLE (food_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(food_rating) - COUNT(DISTINCT food_rating)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_FOOD_RATING
    ON (FOOD_RATING);
    
--service_rating---------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVICE_RATING
(
  ARG_T TABLE (service_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(service_rating) - COUNT(DISTINCT service_rating)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVICE_RATING
    ON (SERVICE_RATING);
    
--value_rating--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_VALUE_RATING
(
  ARG_T TABLE (value_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(value_rating) - COUNT(DISTINCT value_rating)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_VALUE_RATING
    ON (VALUE_RATING);
   
--avg_platform_rating------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_AVG_PLATFORM_RATING
(
  ARG_T TABLE (avg_platform_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(avg_platform_rating) - COUNT(DISTINCT avg_platform_rating)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_AVG_PLATFORM_RATING
    ON (AVG_PLATFORM_RATING);
    
--avg_experience_rating---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_AVG_EXPERIENCE_RATING
(
  ARG_T TABLE (avg_experience_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(avg_experience_rating) - COUNT(DISTINCT avg_experience_rating)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_AVG_EXPERIENCE_RATING
    ON (AVG_EXPERIENCE_RATING);
    
--email_address----------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_EMAIL_ADDRESS
(
  ARG_T TABLE (email_address STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(email_address) - COUNT(DISTINCT email_address)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_EMAIL_ADDRESS
    ON (EMAIL_ADDRESS);
    
--instagram--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_INSTAGRAM
(
  ARG_T TABLE (instagram STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(instagram) - COUNT(DISTINCT instagram)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_INSTAGRAM
    ON (INSTAGRAM);

--facebook---------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_FACEBOOK
(
  ARG_T TABLE (facebook STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(facebook) - COUNT(DISTINCT facebook)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_FACEBOOK
    ON (FACEBOOK);
    
--twitter--------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_TWITTER
(
  ARG_T TABLE (twitter STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(twitter) - COUNT(DISTINCT twitter)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_TWITTER
    ON (TWITTER);
    
--restaurant_website---------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_RESTAURANT_WEBSITE
(
  ARG_T TABLE (restaurant_website STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(restaurant_website) - COUNT(DISTINCT restaurant_website)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_RESTAURANT_WEBSITE
    ON (RESTAURANT_WEBSITE);
    
--serves_halal----------------------------------------------------------

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_HALAL
(
  ARG_T TABLE (serves_halal BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(serves_halal) - COUNT(DISTINCT serves_halal)
  FROM ARG_T
$$;
--------------------------------------
--add to table
-------------------------------------
ALTER TABLE EXAMPLE_DB.DBO.RESTAURANTS
ADD DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_DUPCOUNT_SERVES_HALAL
    ON (SERVES_HALAL);


    /*===================================================
    DQ LAYER 3
    VALIDATION (RULES BASED ON DATA TYPE PER COLUMN)
    ====================================================*/
 --restaurant_id-------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_RESTAURANT_ID_INT
(
  ARG_T TABLE (restaurant_id NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE restaurant_id IS NOT NULL
    AND REGEXP_LIKE(restaurant_id, '^[0-9]+$')
$$;
/*----------------------------
add to table
-----------------------------*/


ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_RESTAURANT_ID_INT ON (RESTAURANT_ID);

-------------------------------------------------------------------
--brand_name
-----------------------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_BRAND_NAME
(
  ARG_T TABLE (brand_name STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE brand_name IS NOT NULL
    AND REGEXP_LIKE(brand_name, '^[A-Z].*')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_BRAND_NAME
    ON (BRAND_NAME);
-----------------------------------------------------------
-- country -------------------------------------------------
--******************************--
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_COUNTRY
(
  ARG_T TABLE (country STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE country IS NOT NULL
    AND country = 'United States'
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_COUNTRY
    ON (COUNTRY);

-------------------------------------------------------
--subregion
--====================================================

CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SUBREGION
(
  ARG_T TABLE (subregion STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE subregion IS NOT NULL
    AND subregion = 'NY'
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SUBREGION
    ON (SUBREGION);
-------------------------------------------------------------
--city
-------------------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_CITY
(
  ARG_T TABLE (city STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE city IS NOT NULL
    AND REGEXP_LIKE(city, '^[A-Z].*')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_CITY
    ON (CITY);
------------------------------------------------------
--area
--------------========================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_AREA
(
  ARG_T TABLE (area STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE area IS NOT NULL
    AND REGEXP_LIKE(area, '^[A-Z].*')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_AREA
    ON (AREA);
------------------------------------------------------------------
--address
---****************************************************----
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_ADDRESS
(
  ARG_T TABLE (address STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE address IS NOT NULL
    AND REGEXP_LIKE(address,'^[0-9]+\\s+[A-Z].*')
$$;
/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_ADDRESS
    ON (ADDRESS);
----------------------------------------------------------
--latitude
--=========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_LATITUDE
(
  ARG_T TABLE (latitude NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE latitude IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_LATITUDE
    ON (LATITUDE);
-------------------------------------------------------------
--longitude
--===========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_LONGITUDE
(
  ARG_T TABLE (longitude NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE longitude IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_LONGITUDE
    ON (LONGITUDE);
-----------------------------------------------------------------
-- categories -------------------------------------------------
--=============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_CATEGORIES
(
  ARG_T TABLE (categories STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE categories IS NOT NULL
    AND REGEXP_LIKE(categories, '^\\s*\\[.*\".*\".*\\]\\s*$')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_CATEGORIES
    ON (CATEGORIES);
---------------------------------------------------------------
-- telephone_number -----------------------------------------
--=============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_TELEPHONE_NUMBER
(
  ARG_T TABLE (telephone_number STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE telephone_number IS NOT NULL
    AND REGEXP_LIKE(telephone_number, '^\\s*\\[.*[0-9].*\\]\\s*$')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_TELEPHONE_NUMBER
    ON (TELEPHONE_NUMBER);
-----------------------------------------------------------------
-- description -------------------------------------------------
--================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_DESCRIPTION
(
  ARG_T TABLE (description STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE description IS NOT NULL
    AND REGEXP_LIKE(description, '.*[A-Za-z].*')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_DESCRIPTION
    ON (DESCRIPTION);
------------------------------------------------------------------
-- operating_hours_mon --------------------------------------
--===============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_MON
(
  ARG_T TABLE (operating_hours_mon STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_mon IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_MON
    ON (OPERATING_HOURS_MON);
----------------------------------------------------------------------
--operating_hours_tue
--====================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_TUE
(
  ARG_T TABLE (operating_hours_tue STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_tue IS NOT NULL
$$;

ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_TUE
ON (OPERATING_HOURS_TUE);
--------------------------------------------------------------------
--operating_hours_wed
--===================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_WED
(
  ARG_T TABLE (operating_hours_wed STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_wed IS NOT NULL
$$;

ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_WED
ON (OPERATING_HOURS_WED);
------------------------------------------------------------------
--operating_hours_thu
--================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_THU
(
  ARG_T TABLE (operating_hours_thu STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_thu IS NOT NULL
$$;

ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_THU
ON (OPERATING_HOURS_THU);
-------------------------------------------------------------
--operating_hours_fri
--===========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_FRI
(
  ARG_T TABLE (operating_hours_fri STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_fri IS NOT NULL
$$;

ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_FRI
ON (OPERATING_HOURS_FRI);
---------------------------------------------------------------
--operating_hours_sat
--==============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_SAT
(
  ARG_T TABLE (operating_hours_sat STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_sat IS NOT NULL
$$;

ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_SAT
ON (OPERATING_HOURS_SAT);
------------------------------------------------------------------
--operating_hours_sun
--================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OPERATING_HOURS_SUN
(
  ARG_T TABLE (operating_hours_sun STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE operating_hours_sun IS NOT NULL
$$;

ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_OPERATING_HOURS_SUN
ON (OPERATING_HOURS_SUN);
---------------------------------------------------------------
--accepts_credit_cards
--=============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_ACCEPTS_CREDIT_CARDS
(
  ARG_T TABLE (accepts_credit_cards BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE accepts_credit_cards IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_ACCEPTS_CREDIT_CARDS
    ON (ACCEPTS_CREDIT_CARDS);

----------------------------------------------------------------
--has_bar
--===============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_HAS_BAR
(
  ARG_T TABLE (has_bar BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_bar IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_HAS_BAR
    ON (HAS_BAR);
---------------------------------------------------------------------
--has_delivery
--===================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_HAS_DELIVERY
(
  ARG_T TABLE (has_delivery BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_delivery IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_HAS_DELIVERY
    ON (HAS_DELIVERY);
--------------------------------------------------------------------
--has_outdoor_seating
--==================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_HAS_OUTDOOR_SEATING
(
  ARG_T TABLE (has_outdoor_seating BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_outdoor_seating IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_HAS_OUTDOOR_SEATING
    ON (HAS_OUTDOOR_SEATING);

----------------------------------------------------------------
--has_smoking_area
--==============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_HAS_SMOKING_AREA
(
  ARG_T TABLE (has_smoking_area BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_smoking_area IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_HAS_SMOKING_AREA
    ON (HAS_SMOKING_AREA);
-----------------------------------------------------------------
--has_takeout
--===============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_HAS_TAKEOUT
(
  ARG_T TABLE (has_takeout BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_takeout IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_HAS_TAKEOUT
    ON (HAS_TAKEOUT);
---------------------------------------------------------
--has_tv
--=======================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_HAS_TV
(
  ARG_T TABLE (has_tv BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE has_tv IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_HAS_TV
    ON (HAS_TV);
------------------------------------------------------------
--kid_friendly
--==========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_KID_FRIENDLY
(
  ARG_T TABLE (kid_friendly BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE kid_friendly IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_KID_FRIENDLY
    ON (KID_FRIENDLY);
-------------------------------------------------------
--observed_holidays
--=====================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OBSERVED_HOLIDAYS
(
  ARG_T TABLE (observed_holidays STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE observed_holidays IS NOT NULL
    AND REGEXP_LIKE(observed_holidays, '^\\s*\\[.*\".*\".*\\]\\s*$')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_OBSERVED_HOLIDAYS
    ON (OBSERVED_HOLIDAYS);
--------------------------------------------------------------
--offers_delivery
--============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OFFERS_DELIVERY
(
  ARG_T TABLE (offers_delivery BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE offers_delivery IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_OFFERS_DELIVERY
    ON (OFFERS_DELIVERY);
-----------------------------------------------------------------
--offers_pickup
--===============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_OFFERS_PICKUP
(
  ARG_T TABLE (offers_pickup BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE offers_pickup IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_OFFERS_PICKUP
    ON (OFFERS_PICKUP);
-----------------------------------------------------------------
--serves_dinner
--===============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_DINNER
(
  ARG_T TABLE (serves_dinner BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_dinner IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_DINNER
    ON (SERVES_DINNER);
---------------------------------------------------------
--serves_gluten_free
--=======================================================
-- serves_gluten_free <= categories --------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_GLUTEN_FREE
(
  ARG_T TABLE (
    serves_gluten_free BOOLEAN,
    categories         STRING
  )
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE
        categories IS NOT NULL
     OR NOT REGEXP_LIKE(categories, '(?i)gluten')
     OR (
          REGEXP_LIKE(categories, '(?i)gluten')
          AND serves_gluten_free = TRUE
        )
$$;
/* No gluten token → always valid (don’t penalize missing/variable categories) */
/* Gluten token present → the flag must be TRUE */
/*add to table*/
ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_GLUTEN_FREE
ON (SERVES_GLUTEN_FREE, CATEGORIES);
-------------------------------------------------------------------
--serves_hala
--=================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_HALA
(
  ARG_T TABLE (serves_hala BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_hala IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_HALA
    ON (SERVES_HALA);
---------------------------------------------------------------------
--serves_keto
--============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_KETO
(
  ARG_T TABLE (
    serves_keto BOOLEAN,
    categories  STRING
  )
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE
        categories IS NOT NULL
     OR NOT REGEXP_LIKE(categories, '(?i)keto')
     OR (
          REGEXP_LIKE(categories, '(?i)keto')
          AND serves_keto = TRUE
        )
$$;
/* No keto token → always valid (don’t penalize incomplete categories) */
/* Keto token present → the flag must be TRUE */


/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_KETO
    ON (SERVES_KETO, CATEGORIES);
-------------------------------------------------------------
--serves_kosher
--===========================================================
-- serves_kosher <= categories --------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_KOSHER
(
  ARG_T TABLE (
    serves_kosher BOOLEAN,
    categories    STRING
  )
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE
        categories IS NOT NULL
     OR NOT REGEXP_LIKE(categories, '(?i)kosher')
     OR (
          REGEXP_LIKE(categories, '(?i)kosher')
          AND serves_kosher = TRUE
        )
$$;
/* No kosher token → always valid (don't penalize incomplete categories) */
/* Kosher token present → the flag must be TRUE */


/*----------------------------
add to table (only if not already attached)
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_KOSHER
    ON (SERVES_KOSHER, CATEGORIES);
------------------------------------------------------------------
--serves_lunch
--================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_LUNCH
(
  ARG_T TABLE (serves_lunch BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_lunch IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_LUNCH
    ON (SERVES_LUNCH);
-----------------------------------------------------------
--serves_vegan
--=========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_VEGAN
(
  ARG_T TABLE (
    serves_vegan BOOLEAN,
    categories   STRING
  )
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE
        categories IS NOT NULL
     OR NOT REGEXP_LIKE(categories, '(?i)vegan')
     OR (
          REGEXP_LIKE(categories, '(?i)vegan')
          AND serves_vegan = TRUE
        )
$$;
/* No vegan token → always valid */
/* Vegan token present → flag must be TRUE */

/*----------------------------
add to table
-----------------------------*/
ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_VEGAN
    ON (SERVES_VEGAN, CATEGORIES);
-----------------------------------------------------------------
--serves_vegetarian
--===============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_VEGETARIAN
(
  ARG_T TABLE (
    serves_vegetarian BOOLEAN,
    categories        STRING
  )
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE categories IS NOT NULL
    AND (
          NOT REGEXP_LIKE(categories, '(?i)vegetarian')
          OR (REGEXP_LIKE(categories, '(?i)vegetarian') AND serves_vegetarian = TRUE)
        )
$$;
-- No vegetarian token → valid
-- Vegetarian token present → flag must be TRUE


-- Attach to table
ALTER TABLE DBO.RESTAURANTS
ADD DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_VEGETARIAN
ON (SERVES_VEGETARIAN, CATEGORIES);
---------------------------------------------------------------
--wheelchair_accessible
--=============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_WHEELCHAIR_ACCESSIBLE
(
  ARG_T TABLE (wheelchair_accessible BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE wheelchair_accessible IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_WHEELCHAIR_ACCESSIBLE
    ON (WHEELCHAIR_ACCESSIBLE);
-----------------------------------------------------------------
--zip_code
--==============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_ZIP_CODE
(
  ARG_T TABLE (zip_code STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE zip_code IS NOT NULL
    AND REGEXP_LIKE(zip_code, '^[0-9]{5}$')
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_ZIP_CODE
    ON (ZIP_CODE);
-------------------------------------------------------------------
--food_rating
--=================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_FOOD_RATING
(
  ARG_T TABLE (food_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE food_rating IS NOT NULL
    AND food_rating BETWEEN 1 AND 5
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_FOOD_RATING
    ON (FOOD_RATING);
------------------------------------------------------------------
--service_rating
--================================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVICE_RATING
(
  ARG_T TABLE (service_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE service_rating IS NOT NULL
    AND service_rating BETWEEN 1 AND 5
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVICE_RATING
    ON (SERVICE_RATING);
-------------------------------------------------------------
--value_rating
--========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_VALUE_RATING
(
  ARG_T TABLE (value_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE value_rating IS NOT NULL
    AND value_rating BETWEEN 1 AND 5
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_VALUE_RATING
    ON (VALUE_RATING);
-------------------------------------------------------
--avg_platform_rating
--=====================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_AVG_PLATFORM_RATING
(
  ARG_T TABLE (avg_platform_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE avg_platform_rating IS NOT NULL
    AND avg_platform_rating BETWEEN 1 AND 5
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_AVG_PLATFORM_RATING
    ON (AVG_PLATFORM_RATING);
----------------------------------------------------------------
--avg_experience_rating
--==============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_AVG_EXPERIENCE_RATING
(
  ARG_T TABLE (avg_experience_rating NUMBER)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE avg_experience_rating IS NOT NULL
    AND avg_experience_rating BETWEEN 1 AND 5
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_AVG_EXPERIENCE_RATING
    ON (AVG_EXPERIENCE_RATING);
--------------------------------------------------------------
--email_address
--------------------------------------------------------------
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_EMAIL_ADDRESS
(
  ARG_T TABLE (email_address STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE email_address IS NOT NULL
    AND REGEXP_LIKE(
          email_address,
          '^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$'
        )
$$;
--add to table
ALTER TABLE DBO.RESTAURANTS
ADD
  DATA METRIC FUNCTION DBO.DQ_VALID_EMAIL_ADDRESS
  ON (EMAIL_ADDRESS);
----------------------------------------------------
--instagram
--==================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_INSTAGRAM
(
  ARG_T TABLE (instagram STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE instagram IS NOT NULL
    AND REGEXP_LIKE(
          instagram,
          '^https://(www\.)?instagram\.com/.+'
        )
$$;
--add to table
ALTER TABLE DBO.RESTAURANTS
ADD
  DATA METRIC FUNCTION DBO.DQ_VALID_INSTAGRAM
  ON (INSTAGRAM);
---------------------------------------------------------------
--facebook
--==============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_FACEBOOK
(
  ARG_T TABLE (facebook STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE facebook IS NOT NULL
    AND REGEXP_LIKE(
          facebook,
          '^https://(www\.)?facebook\.com/.+'
        )
$$;

--add to table

ALTER TABLE DBO.RESTAURANTS
ADD
  DATA METRIC FUNCTION DBO.DQ_VALID_FACEBOOK
  ON (FACEBOOK);
----------------------------------------------------------
--twitter
--========================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_TWITTER
(
  ARG_T TABLE (twitter STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE twitter IS NOT NULL
    AND REGEXP_LIKE(
          twitter,
          '^https://(www\.)?twitter\.com/.+'
        )
$$;

--add to table

ALTER TABLE DBO.RESTAURANTS
ADD
  DATA METRIC FUNCTION DBO.DQ_VALID_TWITTER
  ON (TWITTER);
---------------------------------------------------------------
--restaurant_website
--=============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_RESTAURANT_WEBSITE
(
  ARG_T TABLE (restaurant_website STRING)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE restaurant_website IS NOT NULL
    AND REGEXP_LIKE(
          restaurant_website,
          '^https?://.+\..+'
        )
$$;
--add to table
ALTER TABLE DBO.RESTAURANTS
ADD
  DATA METRIC FUNCTION DBO.DQ_VALID_RESTAURANT_WEBSITE
  ON (RESTAURANT_WEBSITE);
-------------------------------------------------------------
--serves_halal
--============================================================
CREATE OR REPLACE DATA METRIC FUNCTION EXAMPLE_DB.DBO.DQ_VALID_SERVES_HALAL
(
  ARG_T TABLE (serves_halal BOOLEAN)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT(*)
  FROM ARG_T
  WHERE serves_halal IS NOT NULL
$$;

/*----------------------------
add to table
-----------------------------*/

ALTER TABLE
    DBO.RESTAURANTS
ADD
    DATA METRIC FUNCTION DBO.DQ_VALID_SERVES_HALAL
    ON (SERVES_HALAL);
------------------------------------------------------------------
--**************************************************************===



    











    
--*****************************************************************
-------------------------------------------------------------------
--checker-----------------------------------------------------------
GRANT APPLICATION ROLE SNOWFLAKE.DATA_QUALITY_MONITORING_VIEWER TO ROLE ACCOUNTADMIN


SELECT
    measurement_time,
    COUNT(*) AS test
FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
WHERE table_database = 'EXAMPLE_DB'
  AND table_schema   = 'DBO'
  AND table_name     = 'RESTAURANTS'
GROUP BY measurement_time
ORDER BY measurement_time DESC;

SELECT
    measurement_time,
    metric_name,
    ARGUMENT_NAMES,
    VALUE
FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
WHERE table_database = 'EXAMPLE_DB'
  AND table_schema   = 'DBO'
  AND table_name     = 'RESTAURANTS'
ORDER BY measurement_time DESC;



SELECT
  *
FROM TABLE(
  INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_REFERENCES(
    REF_ENTITY_NAME   => 'EXAMPLE_DB.DBO.RESTAURANTS',
    REF_ENTITY_DOMAIN => 'TABLE'
  )
);
---------------------------------------------------------------







---------------------------------
--TEST
-- ----------------------------------
-- ALTER TABLE
--     EXAMPLE_DB.DBO.restaurants
-- ADD
--     DATA METRIC FUNCTION SNOWFLAKE.CORE.DUPLICATE_COUNT ON (restaurant_id) EXPECTATION no_dupes (VALUE = 0);
-- -- no duplicates
-- ALTER TABLE
--     EXAMPLE_DB.DBO.restaurants
-- ADD
--     DATA METRIC FUNCTION SNOWFLAKE.CORE.FRESHNESS ON (ingest_timestamp) EXPECTATION within_24h (VALUE <= 24);
-- -- <= 24 hours old
    /*
    ******************************************************************************
    * Create a DMF
    ******************************************************************************
    */
    -- The following is an example to validate referential integrity as defined by a primary key/foreign key relationship.
    -- In this case, you can create a DMF to validate that all records in a source table have corresponding records in the referenced table.
    -- This user-defined DMF returns the number of records where the value of a column in a table does not have a corresponding value in the column of another table:
    --RATINGS CHECK
--     CREATE
--     OR REPLACE DATA METRIC FUNCTION dq_bad_rating_2dp_range(ARG_T TABLE (rating STRING)) RETURNS NUMBER AS $$
--   SELECT COUNT(*)
--   FROM ARG_T
--   WHERE NOT (
--     rating RLIKE '^[0-9]+\\.[0-9]{2}$'
--     AND TRY_TO_DECIMAL(rating, 10, 2) BETWEEN 1.00 AND 5.00
--   )
-- $$;
-- ALTER TABLE
--     EXAMPLE_DB.DBO.restaurants
-- ADD
--     DATA METRIC FUNCTION dq_bad_rating_2dp_range ON (food_rating) EXPECTATION ratings_clean (VALUE = 0);
-- -- no invalid ratings
--     `` --URL
--     CREATE
--     OR REPLACE DATA METRIC FUNCTION dq_bad_http_com_url(ARG_T TABLE (u STRING)) RETURNS NUMBER AS $$
--   SELECT COUNT(*)
--   FROM ARG_T
--   WHERE TO_VARCHAR(u) NOT LIKE 'http%.com%'
-- $$;
-- ALTER TABLE
--     EXAMPLE_DB.DBO.restaurants
-- ADD
--     DATA METRIC FUNCTION dq_bad_http_com_url ON (website_url) EXPECTATION urls_ok (VALUE = 0);
-- --STRING CHECK
--     CREATE
--     OR REPLACE DATA METRIC FUNCTION dq_flag_matches_token(
--         ARG_T TABLE (flag NUMBER, categories STRING, token STRING)
--     ) RETURNS NUMBER AS $$
--   SELECT COUNT(*)
--   FROM ARG_T
--   WHERE flag IN (0,1) AND (
--          (flag = 1 AND LOWER(categories) NOT LIKE '%' || LOWER(token) || '%')
--       OR (flag = 0 AND LOWER(categories)     LIKE '%' || LOWER(token) || '%')
--   )
-- $$;
-- -- gluten example
-- ALTER TABLE
--     EXAMPLE_DB.DBO..restaurants
-- ADD
--     DATA METRIC FUNCTION dq_flag_matches_token ON (serves_gluten_free, categories, 'gluten') EXPECTATION gluten_equivalence (VALUE = 0);
--     /*
--     ******************************************************************************
--     * Congrats! You have successfully set up your first DMFs.
--     * Navigate to the table data quality page to review DMF results.
--     ******************************************************************************
--     */
--     -- SELECT
--     --   measurement_time,
--     --   metric_database, metric_schema, metric_name,
--     --   ref_entity_database, ref_entity_schema, ref_entity_name,
--     --   arguments, value
--     -- FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
--     -- ORDER BY measurement_time DESC
--     -- LIMIT 200;
--     USE DATABASE EXAMPLE_DB;
-- SELECT
--     *
-- FROM
--     INFORMATION_SCHEMA.DATA_METRIC_FUNCTIONS
-- WHERE
--     FUNCTION_SCHEMA = '<schema>';
-- ``
-- SELECT
--     *
-- FROM
--     TABLE(
--         SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS(
--             REF_ENTITY_NAME => 'EXAMPLE_DB.DBO.RESTAURANTS'
--         )
--     )
-- ORDER BY
--     EXPECTATION_VIOLATED DESC;

   