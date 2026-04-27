# Introduction 
This is the setup for data quality matrix within the Snowflake pipeline and its a live matrix which updates daily. This uses latest Snoiwflake features to compile to a gold layer view for data quality metrics.

1) This data quality matrix operates using custom Data Metric Functions (DMFs) mapped specifically to the restaurants table in the data. It is scheduled to ingest daily at 7 AM and run uniqueness, completeness, and validity checks per column for the entire table.

2) Our primary 3 quality metrics are defined by our team as such:
    
    -Uniqueness is a % of how many records are not duplicated

    -Completeness is a % of non-null records
    
    -Validity is a % of valid records as based on parameters derived from the           column data type and historical data

These 3 metrics are then weighed to calculate an aggregate score. At the moment we have them weighed equally, but for certain columns consideration could be given to change weights based on what information is important to know for that column's data health. From the aggregate score, we break it down into a 1-5 scale based providing a quick visual indicator of column health and potential areas of concern.

3) Running the dqm_setuptry will grant permissions and allow you to attach the custom DMFs to the restaurants table post-ingestion, and it is where the schedule is set/can be adjusted. The file is well-commented to help ease-of-access and understanding of what code is being used to accomplish our metrics values.

4) These values need to be loaded into a table, which is initially set up in dqm_table_create and then the values are loaded with the code in load_dq_results.

5) For the final view and matrix, run the file golddqm to populate the latest data matrix. It can be called anytime after creation as it exists as the view DBO.VW_DQ_COLUMN_SCORECARD.