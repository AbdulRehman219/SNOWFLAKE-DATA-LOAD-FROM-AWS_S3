create database PROJECT_DB;
USE DATABASE  PROJECT_DB;

CREATE TABLE CUSTOMER_DETAILS(
first_name string,
last_name string,
address string,
state string,
city string

)

-- create file format for pipe sperated data  load

create or replace file format file_format_cli
  type = 'CSV' --use CSV for any flat file
  field_delimiter = '|' --pipe or vertical bar
  skip_header = 1  --1 header row

--create stage
create or replace stage snow_cli_stage
file_format = file_format_cli;

-- for info about stage
desc stage snow_cli_stage;
list @snow_cli_stage

-- load data into the stage
-- make sure jo file desktop lilocation m save h wohi path ayega 

--PUT 'file://C:/Users/hp/Downloads/customer_detail.csv'
  --  @snow_cli_stage
    --AUTO_COMPRESS=TRUE;
-- paste it to the snowflake cli

-- copt stage data into the table

copy into customer_details
from @snow_cli_stage
file_format =file_format_cli
on_error = 'skip_file'

-- create table 
CREATE OR REPLACE TABLE TESLA_STOCKS(
    date DATE,
    open_value DOUBLE,
    high_vlaue DOUBLE,
    low_value DOUBLE,
    close_vlaue DOUBLE,
    adj_close_value DOUBLE,
    volume BIGINT
);

-- external stage creation
--load data from aws s3 bucket
CREATE OR REPLACE STAGE BULK_COPY_TESLA_STOCKS
URL = "s3://faizan-bucket-p1/input-data/TSLAmodified.csv"
CREDENTIALS = (AWS_KEY_ID='****************', AWS_SECRET_KEY='********');

-- second and secure way to load data
-- giving privileges
USE ROLE ACCOUNTADMIN;
GRANT CREATE INTEGRATION ON ACCOUNT TO SYSADMIN;
USE ROLE SYSADMIN;

-- storage integration
CREATE OR REPLACE STORAGE INTEGRATION S3_INTEGRATION
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::747771850036:role/snowflake_role'
  ENABLED = TRUE
  STORAGE_ALLOWED_LOCATIONS = ('s3://faizan-bucket-p1');

-- giving privileges
USE ROLE ACCOUNTADMIN;
GRANT USAGE ON INTEGRATION S3_INTEGRATION TO ROLE SYSADMIN;
USE ROLE SYSADMIN;

-- valdating integration
DESC INTEGRATION S3_INTEGRATION;

-- creating stage
CREATE OR REPLACE STAGE S3_INTEGRATION_BULK_COPY_TESLA_STOCKS
  STORAGE_INTEGRATION = S3_INTEGRATION
  URL = 's3://faizan-bucket-p1/input-data/TSLAmodified.csv'
  FILE_FORMAT = (TYPE = 'CSV', FIELD_DELIMITER=',', SKIP_HEADER=1);

  truncate table tesla_stocks;
  select * from tesla_stocks;
  
 -- drop STORAGE INTEGRATION S3_INTEGRATION;
  

  COPY INTO TESLA_STOCKS FROM @S3_INTEGRATION_BULK_COPY_TESLA_STOCKS;

  -- creating pipe
  use role accountadmin

  CREATE OR REPLACE PIPE S3_TESLA_PIPE
AUTO_INGEST=TRUE
AS
COPY INTO TESLA_STOCKS FROM @S3_INTEGRATION_BULK_COPY_TESLA_STOCKS;

-- Configure cloud event / call snow pipe rest API (S3_TESLA_EVENT_NOTICTATION)
SHOW PIPES;

-- Data should be there auotmatically
SELECT * FROM TESLA_STOCKS;

-- DROPPING PIPE
DROP PIPE S3_TESLA_PIPE;

LIST @S3_INTEGRATION_BULK_COPY_TESLA_STOCKS;

 