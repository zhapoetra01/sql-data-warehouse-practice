/*
============================================================
Quality Checks: CRM Product Information
============================================================

Purpose:
    Assess data quality and identify potential issues
    in the Bronze CRM product information table.

Source:
    bronze.crm_prd_info

Tests:
    1. Check for NULLs or duplicate product IDs.
    2. Check for unwanted leading and trailing spaces.
    3. Check for NULL or negative product costs.
    4. Inspect product line values for standardization.
    5. Check for invalid product date sequences.

============================================================
*/

-- =========================================================
-- 1. Check for NULLs or Duplicate Product IDs
-- Expectation: No Result
-- =========================================================

SELECT
    prd_id,
    COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;


-- =========================================================
-- 2. Check for Unwanted Spaces in Product Names
-- Expectation: No Result
-- =========================================================

SELECT
    prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm <> TRIM(prd_nm);


-- =========================================================
-- 3. Check for NULL or Negative Product Costs
-- Expectation: No Result
-- =========================================================

SELECT
    prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;


-- =========================================================
-- 4. Data Standardization and Consistency
-- Purpose: Identify distinct product line values
-- =========================================================

SELECT DISTINCT
    prd_line
FROM bronze.crm_prd_info;


-- =========================================================
-- 5. Check for Invalid Date Orders
-- Purpose: Identify records where the end date
--          is earlier than the start date
-- =========================================================

SELECT *
FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt;
