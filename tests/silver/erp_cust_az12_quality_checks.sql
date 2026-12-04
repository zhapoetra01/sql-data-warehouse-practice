/*
============================================================
Quality Checks: ERP Customer Information
============================================================

Purpose:
    Assess source data quality and validate customer
    information before transforming and loading it into Silver.

Source:
    bronze.erp_cust_az12

Reference Table:
    silver.crm_cust_info

Target:
    silver.erp_cust_az12

Tests:
    1. Investigate customer ID format inconsistencies
       between ERP and CRM systems.
    2. Validate customer ID relationships after normalization.
    3. Check birthday date boundaries.
    4. Inspect gender values for standardization.

============================================================
*/


-- =========================================================
-- 1. Investigate Customer ID Format Inconsistencies
-- Purpose:
--     Examine customer IDs from the ERP source that may
--     contain additional prefixes compared to CRM customer keys.
--
-- Note:
--     The query filters records ending with 'AW00011000'
--     to investigate a specific example of ID inconsistency.
-- =========================================================

SELECT
    cid,
    bdate,
    gen
FROM bronze.erp_cust_az12
WHERE cid LIKE '%AW00011000';


-- =========================================================
-- 2. Check Customer ID Relationships After Normalization
-- Purpose:
--     Remove the 'NAS' prefix from ERP customer IDs when present,
--     then identify IDs that cannot be found in the CRM customer
--     information table.
--
-- Expectation:
--     No Result, assuming all ERP customer IDs should match
--     the corresponding CRM customer keys.
-- =========================================================

SELECT
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
        ELSE cid
    END AS CID,
    bdate,
    gen
FROM bronze.erp_cust_az12
WHERE
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
        ELSE cid
    END NOT IN (
        SELECT DISTINCT cst_key
        FROM silver.crm_cust_info
    );


-- =========================================================
-- 3. Check Birthday Date Boundaries
-- Purpose:
--     Identify potentially invalid birthday values:
--     - Birthdays earlier than January 1, 1924.
--     - Birthdays later than the current date.
--
-- Note:
--     Future birthday values should be replaced with NULL
--     during the transformation process.
--     Very old birthdays should be investigated.
-- =========================================================

SELECT
    bdate
FROM bronze.erp_cust_az12
WHERE
    bdate < '1924-01-01'
    OR bdate > GETDATE();


-- =========================================================
-- 4. Data Standardization and Consistency
-- Purpose:
--     Identify distinct gender values in the ERP source
--     to investigate inconsistent or non-standard values.
-- =========================================================

SELECT DISTINCT
    gen
FROM bronze.erp_cust_az12;
