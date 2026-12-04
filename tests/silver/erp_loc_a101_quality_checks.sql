/*
============================================================
Quality Checks: ERP Location Information
============================================================

Purpose:
    Assess source data quality and validate customer ID
    relationships and country values before transforming
    and loading location records into Silver.

Source:
    bronze.erp_loc_a101

Reference Table:
    silver.crm_cust_info

Target:
    silver.erp_loc_a101

Tests:
    1. Validate customer ID relationships after normalizing
       ID formats between ERP and CRM systems.
    2. Inspect distinct country values in the source data.
    3. Compare original country values with standardized
       country names.

============================================================
*/


-- =========================================================
-- 1. Check Customer ID Relationships After Normalization
--
-- Purpose:
--     Compare customer ID formats between ERP and CRM.
--
--     ERP format example: AW-00011003
--     CRM format example: AW00011003
--
--     Remove hyphens from ERP customer IDs before comparing
--     them with CRM customer keys.
--
-- Expectation:
--     No Result, assuming all ERP customer IDs should match
--     the corresponding CRM customer keys.
-- =========================================================

SELECT
    REPLACE(cid, '-', '') AS cid,
    cntry
FROM bronze.erp_loc_a101
WHERE REPLACE(cid, '-', '') NOT IN (
    SELECT cst_key
    FROM silver.crm_cust_info
);


-- =========================================================
-- 2. Data Standardization and Consistency
--
-- Purpose:
--     Identify distinct country values in the ERP source
--     to investigate variations and inconsistencies.
-- =========================================================

SELECT DISTINCT
    cntry
FROM bronze.erp_loc_a101;


-- =========================================================
-- 3. Compare Original and Standardized Country Values
--
-- Purpose:
--     Preview the standardized country names and compare
--     them with their original source values.
--
-- Standardization Rules:
--     DE       = Germany
--     US / USA = United States
--     Empty or NULL = Unknown
--     Other values retain their trimmed original values.
--
-- Note:
--     This query is used to inspect the expected
--     transformation results before loading into Silver.
-- =========================================================

SELECT DISTINCT
    cntry AS old_cntry,
    CASE
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'Unknown'
        ELSE TRIM(cntry)
    END AS cntry
FROM bronze.erp_loc_a101
ORDER BY cntry;
