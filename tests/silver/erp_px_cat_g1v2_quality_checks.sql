/*
============================================================
Quality Checks: ERP Product Category Information
============================================================

Purpose:
    Assess source data quality and identify inconsistencies
    before transforming and loading product category records
    into the Silver layer.

Source:
    bronze.erp_px_cat_g1v2

Target:
    silver.erp_px_cat_g1v2

Tests:
    1. Check for unwanted leading and trailing spaces in
       category, subcategory, and maintenance columns.
    2. Inspect distinct category values.
    3. Inspect distinct subcategory values.
    4. Inspect distinct maintenance values.

============================================================
*/


-- =========================================================
-- 1. Check for Unwanted Spaces
-- Purpose:
--     Identify leading or trailing spaces in category,
--     subcategory, and maintenance values.
--
-- Expectation: No Result
-- =========================================================

SELECT *
FROM bronze.erp_px_cat_g1v2
WHERE
    cat <> TRIM(cat) OR
    subcat <> TRIM(subcat) OR
    maintenance <> TRIM(maintenance);


-- =========================================================
-- 2. Data Standardization and Consistency
-- Purpose:
--     Identify distinct values in each column to inspect
--     potential inconsistencies and variations.
-- =========================================================

-- Check distinct category values
SELECT DISTINCT
    cat
FROM bronze.erp_px_cat_g1v2;


-- Check distinct subcategory values
SELECT DISTINCT
    subcat
FROM bronze.erp_px_cat_g1v2;


-- Check distinct maintenance values
SELECT DISTINCT
    maintenance
FROM bronze.erp_px_cat_g1v2;
