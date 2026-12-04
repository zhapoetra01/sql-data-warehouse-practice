/*
============================================================
Load Silver Layer: ERP Location Information
============================================================

Purpose:
    Clean, standardize, and transform customer location
    records from the Bronze layer before loading them into Silver.

Source:
    bronze.erp_loc_a101

Target:
    silver.erp_loc_a101

Transformations:
    1. Remove hyphens from customer IDs to align their
       format with CRM customer keys.
    2. Standardize country values:
       - DE = Germany
       - US / USA = United States
       - Empty or NULL values = Unknown
       - Other values retain their trimmed original values.

============================================================
*/

-- Truncate existing records before reloading the table
PRINT '>> Truncating Table : silver.erp_loc_a101';
TRUNCATE TABLE silver.erp_loc_a101

-- Insert transformed data into the Silver layer
PRINT '>> Inserting Data Into : silver.erp_loc_a101';
INSERT INTO silver.erp_loc_a101 (
    cid,
    cntry
)

SELECT

    -- Normalize customer IDs by removing hyphens
    -- to align the format with CRM customer keys
    REPLACE(cid, '-', '') AS cid,

    -- Standardize country names
    CASE
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'Unknown'
        ELSE TRIM(cntry)
    END AS cntry

FROM bronze.erp_loc_a101;
