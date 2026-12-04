/*
============================================================
Load Silver Layer: CRM Sales Details
============================================================

Purpose:
    Clean, standardize, and transform sales transaction
    records from the Bronze layer before loading them into Silver.

Source:
    bronze.crm_sales_details

Target:
    silver.crm_sales_details

Transformations:
    1. Convert order, shipping, and due dates from YYYYMMDD
       integer format into DATE data type.
    2. Replace invalid date values (zero or incorrect length)
       with NULL.
    3. Validate and correct sales values based on quantity
       and absolute price.
    4. Calculate price from sales and quantity when the
       original price is NULL or non-positive.

Business Rules:
    - If sales is NULL, zero, negative, or inconsistent
      with quantity multiplied by absolute price,
      derive sales using Quantity * ABS(Price).
    - If price is NULL, zero, or negative,
      calculate price using Sales / Quantity.

============================================================
*/

-- Truncate existing records before reloading the table
PRINT '>> Truncating Table : silver.crm_sales_details';
TRUNCATE TABLE silver.crm_sales_details

-- Insert transformed data into the Silver layer
PRINT '>> Inserting Data Into : silver.crm_sales_details';
INSERT INTO silver.crm_sales_details (
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)

SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,

    -- Convert order date from YYYYMMDD integer format to DATE
    -- Replace zero or invalid-length values with NULL
    CASE
        WHEN sls_order_dt = 0 OR LEN(sls_order_dt) <> 8
        THEN NULL
        ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
    END AS sls_order_dt,

    -- Convert shipping date from YYYYMMDD integer format to DATE
    -- Replace zero or invalid-length values with NULL
    CASE
        WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) <> 8
        THEN NULL
        ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
    END AS sls_ship_dt,

    -- Convert due date from YYYYMMDD integer format to DATE
    -- Replace zero or invalid-length values with NULL
    CASE
        WHEN sls_due_dt = 0 OR LEN(sls_due_dt) <> 8
        THEN NULL
        ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
    END AS sls_due_dt,

    -- Validate and correct sales values
    -- Derive sales using quantity multiplied by absolute price
    -- when the original sales value is NULL, non-positive,
    -- or inconsistent with the calculated amount
    CASE
        WHEN sls_sales IS NULL
            OR sls_sales <= 0
            OR sls_sales <> sls_quantity * ABS(sls_price)
        THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,

    sls_quantity,

    -- Validate and correct product price
    -- Derive price using sales divided by quantity
    -- when the original price is NULL or non-positive
    -- NULLIF prevents division by zero
    CASE
        WHEN sls_price IS NULL OR sls_price <= 0
        THEN sls_sales / NULLIF(sls_quantity, 0)
        ELSE sls_price
    END AS sls_price

FROM bronze.crm_sales_details;
