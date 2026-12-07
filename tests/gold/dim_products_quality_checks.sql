/*
============================================================
Quality Checks: Product Dimension
============================================================

Purpose:
    Validate product records and relationships between CRM
    product information and ERP product category information
    before creating the Gold Product Dimension.

Source Tables:
    silver.crm_prd_info
    silver.erp_px_cat_g1v2

Target:
    gold.dim_products

Tests:
    1. Filter out historical product records and select
       only the current product versions.
    2. Check for duplicate product keys after joining
       product information with product category data.

============================================================
*/


-- =========================================================
-- 1. Filter Out Historical Product Records
--
-- Purpose:
--     Select only the current version of each product.
--
--     Records with a non-NULL end date represent historical
--     product versions and are excluded from the current
--     Product Dimension.
--
-- Expected Result:
--     Only active/current product records are returned.
-- =========================================================

SELECT
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt
FROM silver.crm_prd_info
WHERE prd_end_dt IS NULL;


-- =========================================================
-- 2. Check for Duplicate Product Keys After JOIN
--
-- Purpose:
--     Validate product uniqueness after joining CRM product
--     information with ERP product category information.
--
--     The JOIN uses cat_id from CRM and id from ERP.
--
-- Expectation:
--     Each current product key should appear only once.
--     No Result.
-- =========================================================

SELECT
    prd_key,
    COUNT(*) AS record_count
FROM (
    SELECT
        pi.prd_id,
        pi.cat_id,
        pi.prd_key,
        pi.prd_nm,
        pi.prd_cost,
        pi.prd_line,
        pi.prd_start_dt,
        pc.cat,
        pc.subcat,
        pc.maintenance
    FROM silver.crm_prd_info AS pi
    LEFT JOIN silver.erp_px_cat_g1v2 AS pc
        ON pi.cat_id = pc.id
    WHERE pi.prd_end_dt IS NULL
) t
GROUP BY prd_key
HAVING COUNT(*) > 1;


-- =========================================================
-- 3. Check for Unmatched Product Categories
--
-- Purpose:
--     Identify current products whose category IDs
--     do not exist in the ERP product category table.
--
-- Expectation:
--     No Result.
-- =========================================================

SELECT
    pi.prd_id,
    pi.prd_key,
    pi.cat_id
FROM silver.crm_prd_info AS pi
LEFT JOIN silver.erp_px_cat_g1v2 AS pc
    ON pi.cat_id = pc.id
WHERE
    pi.prd_end_dt IS NULL
    AND pc.id IS NULL;


-- =========================================================
-- 4. Check for Duplicate Product Category IDs
--
-- Purpose:
--     Ensure each category ID is unique in the ERP
--     product category table.
--
-- Expectation:
--     No Result.
-- =========================================================

SELECT
    id,
    COUNT(*) AS record_count
FROM silver.erp_px_cat_g1v2
GROUP BY id
HAVING COUNT(*) > 1 OR id IS NULL;
