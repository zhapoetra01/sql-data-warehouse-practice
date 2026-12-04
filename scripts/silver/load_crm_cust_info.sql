/*
============================================================
Load Silver Layer: CRM Customer Information
============================================================

Purpose:
    Clean, standardize, and deduplicate customer records
    from the Bronze layer before loading them into Silver.

Source:
    bronze.crm_cust_info

Target:
    silver.crm_cust_info

Transformations:
    1. Remove records with NULL customer IDs.
    2. Remove duplicate customer records by keeping the
       latest record based on cst_create_date.
    3. Remove unwanted leading and trailing spaces from
       customer first and last names.
    4. Standardize marital status:
       - S = Single
       - M = Married
       - Other or NULL = Unknown
    5. Standardize gender:
       - F = Female
       - M = Male
       - Other or NULL = Unknown.
============================================================
*/

-- Truncate existing records before reloading the table
PRINT '>> Truncating Table : silver.crm_cust_info';
TRUNCATE TABLE silver.crm_cust_info

-- Insert transformed data into the Silver layer
PRINT '>> Inserting Data Into : silver.crm_cust_info';
INSERT INTO silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gender,
    cst_create_date
)

SELECT
    cst_id,
    cst_key,

    -- Remove unwanted leading and trailing spaces
    TRIM(cst_firstname) AS cst_firstname,
    TRIM(cst_lastname) AS cst_lastname,

    -- Standardize marital status values
    CASE
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        ELSE 'Unknown'
    END AS cst_marital_status,

    -- Standardize gender values
    CASE
        WHEN UPPER(TRIM(cst_gender)) = 'F' THEN 'Female'
        WHEN UPPER(TRIM(cst_gender)) = 'M' THEN 'Male'
        ELSE 'Unknown'
    END AS cst_gender,

    cst_create_date

FROM
    (
        -- Identify duplicate customer records
        -- Assign a row number to each record within the same customer ID
        -- The latest record receives flag_last = 1
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY cst_id
                ORDER BY cst_create_date DESC
            ) AS flag_last

        FROM bronze.crm_cust_info

        -- Exclude records without a customer ID
        WHERE cst_id IS NOT NULL

    ) t

-- Keep only the latest record for each customer
WHERE flag_last = 1;



    ) t

-- Keep only the latest record for each customer
WHERE flag_last = 1;
