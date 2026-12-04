/*
============================================================
Load Silver Layer: ERP Customer Information
============================================================

Purpose:
    Clean, standardize, and transform ERP customer records
    from the Bronze layer before loading them into Silver.

Source:
    bronze.erp_cust_az12

Target:
    silver.erp_cust_az12

Transformations:
    1. Remove the 'NAS' prefix from customer IDs when present
       to align the ID format with the CRM customer keys.
    2. Replace future birthday dates with NULL.
    3. Standardize gender values:
       - F or Female = Female
       - M or Male = Male
       - Other or NULL = Unknown

============================================================
*/

-- Truncate existing records before reloading the table
PRINT '>> Truncating Table : silver.erp_cust_az12';
TRUNCATE TABLE silver.erp_cust_az12

-- Insert transformed data into the Silver layer
PRINT '>> Inserting Data Into : silver.erp_cust_az12';
INSERT INTO silver.erp_cust_az12 (
    cid,
    bdate,
    gen
)

SELECT

    -- Normalize customer IDs by removing the 'NAS' prefix
    -- when present
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
        ELSE cid
    END AS cid,

    -- Replace future birthday dates with NULL
    CASE
        WHEN bdate > GETDATE() THEN NULL
        ELSE bdate
    END AS bdate,

    -- Standardize gender values
    -- F / FEMALE = Female
    -- M / MALE   = Male
    -- Other or NULL values = Unknown
    CASE
        WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
        WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
        ELSE 'Unknown'
    END AS gen

FROM bronze.erp_cust_az12;
