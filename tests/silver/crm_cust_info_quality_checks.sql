/*
===============================================================================
Script Name : CRM Customer Information Quality Checks
Project     : Modern Data Warehouse with SQL Server
Layer       : Silver
Purpose     : Identify data quality issues in customer information
               before loading data into the Silver Layer.
Source      : bronze.crm_cust_info

TESTING SCOPE:
1. Duplicate and NULL Checks
2. Whitespace Checks
3. NULL and Empty Value Checks
4. Data Standardization and Consistency
5. Date Validation
6. Data Profiling

EXPECTATION:
Each test is designed to identify potential data quality issues.
Results should be investigated before applying transformations.

===============================================================================
*/


-- ============================================================================
-- TEST 1: Duplicate and NULL Checks
-- ============================================================================

-- Check for NULLs or Duplicate Customer IDs
-- Expectation: No Result

SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1
    OR cst_id IS NULL;


-- Check for NULL Customer Keys
-- Expectation: No Result (subject to business rules)

SELECT *
FROM bronze.crm_cust_info
WHERE cst_key IS NULL;


-- Check for Duplicate Customer Keys
-- Expectation: Investigate duplicate records

SELECT
    cst_key,
    COUNT(*) AS duplicate_count
FROM bronze.crm_cust_info
GROUP BY cst_key
HAVING COUNT(*) > 1;


-- ============================================================================
-- TEST 2: Whitespace Checks
-- ============================================================================

-- Check for Unwanted Spaces in First Names
-- Expectation: No Result

SELECT
    cst_firstname
FROM bronze.crm_cust_info
WHERE cst_firstname <> TRIM(cst_firstname);


-- Check for Unwanted Spaces in Last Names
-- Expectation: No Result

SELECT
    cst_lastname
FROM bronze.crm_cust_info
WHERE cst_lastname <> TRIM(cst_lastname);


-- Check for Unwanted Spaces in Customer Keys
-- Expectation: No Result

SELECT
    cst_key
FROM bronze.crm_cust_info
WHERE cst_key <> TRIM(cst_key);


-- ============================================================================
-- TEST 3: NULL and Empty Value Checks
-- ============================================================================

-- Check for NULL or Empty First Names
-- Expectation: Investigate missing customer names

SELECT *
FROM bronze.crm_cust_info
WHERE cst_firstname IS NULL
    OR TRIM(cst_firstname) = '';


-- Check for NULL or Empty Last Names
-- Expectation: Investigate missing customer names

SELECT *
FROM bronze.crm_cust_info
WHERE cst_lastname IS NULL
    OR TRIM(cst_lastname) = '';


-- Check for NULL Customer Creation Dates
-- Expectation: Investigate missing dates

SELECT *
FROM bronze.crm_cust_info
WHERE cst_create_date IS NULL;


-- ============================================================================
-- TEST 4: Data Standardization and Consistency
-- ============================================================================

-- Identify Distinct Marital Status Values
-- Expectation: Identify all available values

SELECT DISTINCT
    cst_marital_status
FROM bronze.crm_cust_info;


-- Identify Distinct Gender Values
-- Expectation: Identify all available values

SELECT DISTINCT
    cst_gender
FROM bronze.crm_cust_info;


-- Check for NULL Marital Status
-- Expectation: Investigate missing values

SELECT *
FROM bronze.crm_cust_info
WHERE cst_marital_status IS NULL;


-- Check for NULL Gender
-- Expectation: Investigate missing values

SELECT *
FROM bronze.crm_cust_info
WHERE cst_gender IS NULL;


-- ============================================================================
-- TEST 5: Date Validation
-- ============================================================================

-- Check for Future Customer Creation Dates
-- Expectation: Investigate dates later than the current date

SELECT *
FROM bronze.crm_cust_info
WHERE cst_create_date > GETDATE();


-- Identify Minimum and Maximum Customer Creation Dates
-- Expectation: Understand the date range of customer records

SELECT
    MIN(cst_create_date) AS earliest_creation_date,
    MAX(cst_create_date) AS latest_creation_date
FROM bronze.crm_cust_info;


-- ============================================================================
-- TEST 6: Data Profiling
-- ============================================================================

-- Count Total Customer Records and Unique Customer IDs
-- Expectation: Total records should match unique customer IDs
-- if cst_id is intended to uniquely identify each customer.

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT cst_id) AS unique_customer_ids,
    COUNT(*) - COUNT(DISTINCT cst_id) AS potential_duplicate_or_null_count
FROM bronze.crm_cust_info;


-- Identify Customer Distribution by Marital Status

SELECT
    cst_marital_status,
    COUNT(*) AS total_customers
FROM bronze.crm_cust_info
GROUP BY cst_marital_status
ORDER BY total_customers DESC;


-- Identify Customer Distribution by Gender

SELECT
    cst_gender,
    COUNT(*) AS total_customers
FROM bronze.crm_cust_info
GROUP BY cst_gender
ORDER BY total_customers DESC;


-- ============================================================================
-- END OF DATA QUALITY CHECKS
-- ============================================================================
