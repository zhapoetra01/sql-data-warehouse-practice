/*
============================================================
Quality Checks: CRM Sales Details
============================================================

Purpose:
    Assess source data quality and validate relationships
    before transforming and loading sales records into Silver.

Source:
    bronze.crm_sales_details

Reference Tables:
    silver.crm_prd_info
    silver.crm_cust_info

Target:
    silver.crm_sales_details

Tests:
    1. Check for unwanted spaces in sales order numbers.
    2. Validate product key relationships.
    3. Validate customer ID relationships.
    4. Identify invalid date values and formats.
    5. Check date boundaries.
    6. Validate chronological order of transaction dates.
    7. Check consistency between sales, quantity, and price.

Note:
    These queries are used to investigate source data quality
    and identify potential issues before transformation.
============================================================
*/


-- =========================================================
-- 1. Check for Unwanted Spaces in Sales Order Numbers
-- Purpose: Identify leading or trailing spaces
-- =========================================================

SELECT *
FROM bronze.crm_sales_details
WHERE sls_ord_num <> TRIM(sls_ord_num);


-- =========================================================
-- 2. Check for Invalid Product Key Relationships
-- Purpose: Identify product keys that do not exist
--          in the Silver product information table.
-- Expectation: No Result
-- =========================================================

SELECT *
FROM bronze.crm_sales_details
WHERE sls_prd_key NOT IN (
    SELECT prd_key
    FROM silver.crm_prd_info
);


-- =========================================================
-- 3. Check for Invalid Customer ID Relationships
-- Purpose: Identify customer IDs that do not exist
--          in the Silver customer information table.
-- Expectation: No Result
-- =========================================================

SELECT *
FROM bronze.crm_sales_details
WHERE sls_cust_id NOT IN (
    SELECT cst_id
    FROM silver.crm_cust_info
);


-- =========================================================
-- 4. Check for Invalid Date Values
-- Purpose: Identify invalid date values, including:
--          - Zero or negative values.
--          - Values that do not contain 8 digits.
--
-- Note:
--     NULLIF converts zero values into NULL for inspection.
-- =========================================================

SELECT
    NULLIF(sls_order_dt, 0) AS sls_order_dt
FROM bronze.crm_sales_details
WHERE
    sls_order_dt <= 0 OR
    LEN(sls_order_dt) <> 8;


-- =========================================================
-- 5. Check Date Boundaries
-- Purpose: Identify dates outside the expected range.
--
-- Expected Range:
--     Minimum: 19000101
--     Maximum: 20500101
-- =========================================================

SELECT
    NULLIF(sls_order_dt, 0) AS sls_order_dt
FROM bronze.crm_sales_details
WHERE
    sls_order_dt > 20500101 OR
    sls_order_dt < 19000101;


-- =========================================================
-- 6. Check for Invalid Date Orders
-- Purpose: Ensure the order date does not occur after
--          the shipping date or due date.
-- =========================================================

SELECT *
FROM bronze.crm_sales_details
WHERE
    sls_order_dt > sls_ship_dt OR
    sls_order_dt > sls_due_dt;


-- =========================================================
-- 7. Check Data Consistency:
--    Between Sales, Quantity, and Price
--
-- Business Rule:
--     Sales = Quantity * Price
--
-- Expected Conditions:
--     - Sales must not be NULL, zero, or negative.
--     - Quantity must not be NULL, zero, or negative.
--     - Price must not be NULL, zero, or negative.
--     - Sales must be consistent with Quantity * Price.
--
-- Purpose:
--     Identify inconsistent transaction values and
--     investigate possible correction strategies.
-- =========================================================

SELECT DISTINCT
    sls_sales AS old_sls_sales,
    sls_quantity,
    sls_price AS old_sls_price,

    -- Derive sales from quantity and absolute price
    -- when the original sales value is invalid
    CASE
        WHEN sls_sales IS NULL
            OR sls_sales <= 0
            OR sls_sales <> sls_quantity * ABS(sls_price)
        THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,

    -- Derive price from sales and quantity
    -- when the original price is NULL or non-positive
    CASE
        WHEN sls_price IS NULL OR sls_price <= 0
        THEN sls_sales / NULLIF(sls_quantity, 0)
        ELSE sls_price
    END AS sls_price

FROM bronze.crm_sales_details

WHERE
    sls_sales <> sls_quantity * sls_price OR
    sls_sales IS NULL OR
    sls_quantity IS NULL OR
    sls_price IS NULL OR
    sls_sales <= 0 OR
    sls_quantity <= 0 OR
    sls_price <= 0

ORDER BY
    sls_sales,
    sls_quantity;


-- =========================================================
-- Data Quality Remediation Strategies
-- =========================================================

-- If bad data quality is identified:

-- Solution 1:
-- Fix the data directly in the source system.

-- Solution 2:
-- Fix the data during the Data Warehouse transformation process.


-- Business Rules (If Solution 2 Is Selected):
--
-- 1. If sales is negative, zero, or NULL,
--    derive sales using Quantity * ABS(Price).
--
-- 2. If price is zero or NULL,
--    calculate price using Sales / Quantity.
--
-- 3. If price is negative,
--    convert it to a positive value using ABS().
--
-- =========================================================
