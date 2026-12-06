/*
===============================================================================
Quality Checks: Gold Customer Dimension
===============================================================================

Purpose:
    Validate source-table relationships and customer attribute integration
    before and after creating the Gold customer dimension view.

Source Tables:
    silver.crm_cust_info
    silver.erp_cust_az12
    silver.erp_loc_a101

Target:
    gold.dim_customers

Checks:
    1. Detect duplicate customer records after joining the Silver tables.
    2. Verify that ERP customer IDs are unique before joining.
    3. Compare gender values from CRM and ERP.
    4. Preview the gender integration rule.
    5. Validate the Gold customer dimension after the view is created.

Integration Rule:
    CRM gender is preferred when it contains a known value.
    ERP gender is used as a fallback when CRM gender is 'Unknown'.
===============================================================================
*/


-- ============================================================================
-- BEFORE CREATING THE GOLD VIEW
-- Validate source relationships and attribute integration in Silver.
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 1. Check for Duplicate Customers After Joining the Silver Tables
-- Purpose:
--     Ensure that joining the CRM customer table with the ERP customer
--     information and location tables does not produce multiple rows
--     for the same customer.
-- Expectation:
--     No Result. Each CRM customer should appear only once.
-- ---------------------------------------------------------------------------

SELECT
    cst_id,
    COUNT(*) AS record_count
FROM
(
    SELECT
        ci.cst_id
    FROM silver.crm_cust_info AS ci
    LEFT JOIN silver.erp_cust_az12 AS ca
        ON ci.cst_key = ca.cid
    LEFT JOIN silver.erp_loc_a101 AS la
        ON ci.cst_key = la.cid
) AS joined_customers
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;


-- ---------------------------------------------------------------------------
-- 2. Check for Duplicate or NULL Customer IDs in ERP Customer Information
-- Purpose:
--     Verify that each ERP customer ID identifies no more than one record
--     before joining it to the CRM customer table.
-- Expectation:
--     No Result if the ERP table is intended to contain one row per customer.
-- ---------------------------------------------------------------------------

SELECT
    cid,
    COUNT(*) AS record_count
FROM silver.erp_cust_az12
GROUP BY cid
HAVING COUNT(*) > 1 OR cid IS NULL;


-- ---------------------------------------------------------------------------
-- 3. Check for Duplicate or NULL Customer IDs in ERP Location Information
-- Purpose:
--     Verify that each ERP location customer ID identifies no more than
--     one record before joining it to the CRM customer table.
-- Expectation:
--     No Result if the ERP table is intended to contain one row per customer.
-- ---------------------------------------------------------------------------

SELECT
    cid,
    COUNT(*) AS record_count
FROM silver.erp_loc_a101
GROUP BY cid
HAVING COUNT(*) > 1 OR cid IS NULL;


-- ---------------------------------------------------------------------------
-- 4. Compare Gender Values Between CRM and ERP
-- Purpose:
--     Inspect the combinations of gender values from both source systems
--     and identify potential differences.
-- Note:
--     The location table is not required for this comparison, so it is
--     intentionally excluded from this join.
-- ---------------------------------------------------------------------------

SELECT DISTINCT
    ci.cst_gender AS crm_gender,
    ca.gen AS erp_gender
FROM silver.crm_cust_info AS ci
LEFT JOIN silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.cid
ORDER BY 1, 2;


-- ---------------------------------------------------------------------------
-- 5. Identify Conflicting Known Gender Values
-- Purpose:
--     Return customers whose CRM and ERP gender values are both known
--     but do not agree.
-- Note:
--     'Unknown' and NULL values are excluded from this conflict check.
-- ---------------------------------------------------------------------------

SELECT
    ci.cst_id,
    ci.cst_key,
    ci.cst_gender AS crm_gender,
    ca.gen AS erp_gender
FROM silver.crm_cust_info AS ci
INNER JOIN silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.cid
WHERE
    ci.cst_gender IS NOT NULL
    AND ca.gen IS NOT NULL
    AND ci.cst_gender <> 'Unknown'
    AND ca.gen <> 'Unknown'
    AND ci.cst_gender <> ca.gen;


-- ---------------------------------------------------------------------------
-- 6. Preview the Gender Integration Rule
-- Purpose:
--     Apply the source-priority rule and inspect the resulting gender value
--     before creating the Gold customer dimension.
-- Business Rule:
--     Use CRM gender when it is known; otherwise, use ERP gender.
--     If neither source provides a known value, return 'Unknown'.
-- ---------------------------------------------------------------------------

SELECT DISTINCT
    ci.cst_gender AS crm_gender,
    ca.gen AS erp_gender,
    CASE
        WHEN ci.cst_gender <> 'Unknown' THEN ci.cst_gender
        ELSE COALESCE(ca.gen, 'Unknown')
    END AS resolved_gender
FROM silver.crm_cust_info AS ci
LEFT JOIN silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.cid
ORDER BY 1, 2;


-- ============================================================================
-- AFTER CREATING THE GOLD VIEW
-- Validate the output of gold.dim_customers.
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 7. Check for Duplicate or NULL Customer IDs in the Gold Dimension
-- Purpose:
--     Ensure that the Gold customer dimension contains one row per customer.
-- Expectation:
--     No Result.
-- Note:
--     This query assumes the view exposes the source customer ID as
--     customer_id. Adjust the column name if the view uses another alias.
-- ---------------------------------------------------------------------------

SELECT
    customer_id,
    COUNT(*) AS record_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1 OR customer_id IS NULL;


-- ---------------------------------------------------------------------------
-- 8. Inspect Distinct Gender Values in the Gold Dimension
-- Purpose:
--     Review the final integrated gender values.
-- Expected Values:
--     Female, Male, Unknown
-- ---------------------------------------------------------------------------

SELECT DISTINCT
    gender
FROM gold.dim_customers
ORDER BY gender;


-- ---------------------------------------------------------------------------
-- 9. Validate Standardized Gender Values in the Gold Dimension
-- Purpose:
--     Identify NULL or unexpected gender values in the final dimension.
-- Expectation:
--     No Result, assuming the documented standardization rule is applied.
-- ---------------------------------------------------------------------------

SELECT
    gender,
    COUNT(*) AS record_count
FROM gold.dim_customers
WHERE
    gender IS NULL
    OR gender NOT IN ('Female', 'Male', 'Unknown')
GROUP BY gender;


-- ---------------------------------------------------------------------------
-- 10. Compare Customer Record Counts Between Silver and Gold
-- Purpose:
--     Compare the source CRM customer count with the final Gold dimension.
-- Note:
--     Counts are expected to match when the Gold view includes every CRM
--     customer and the joins do not filter or multiply customer records.
-- ---------------------------------------------------------------------------

SELECT
    'silver.crm_cust_info' AS table_name,
    COUNT(*) AS total_records
FROM silver.crm_cust_info

UNION ALL

SELECT
    'gold.dim_customers' AS table_name,
    COUNT(*) AS total_records
FROM gold.dim_customers;
