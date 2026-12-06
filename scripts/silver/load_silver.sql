/*
===============================================================================
Stored Procedure: Silver Layer Full Load
===============================================================================

Purpose:
    Load and transform data from the Bronze layer into all six Silver tables.
    Each target table is truncated before its transformed data is inserted.

Procedure:
    silver.load_silver

Source Tables:
    1. bronze.crm_cust_info
    2. bronze.crm_prd_info
    3. bronze.crm_sales_details
    4. bronze.erp_cust_az12
    5. bronze.erp_loc_a101
    6. bronze.erp_px_cat_g1v2

Target Tables:
    Corresponding tables in the Silver layer.

Loading Strategy:
    Full Load: existing rows in each Silver table are removed before
    the transformed source data is inserted again.

Execution Monitoring:
    - Track the loading duration of each table.
    - Track the total batch execution duration.
    - Display error details if an error occurs.

Important:
    This learning-project version uses TRY...CATCH for error reporting,
    but does not use an explicit transaction or rollback. If a failure
    occurs partway through the procedure, earlier table loads may already
    have completed and later tables may remain empty or unchanged.
===============================================================================
*/

-- ============================================================================
-- STEP 1: Define or Alter the Silver Layer Stored Procedure
-- ============================================================================
CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    -- Declare variables for individual table and total batch execution timing.
    DECLARE @start_time DATETIME,
            @end_time DATETIME,
            @batch_start_time DATETIME,
            @batch_end_time DATETIME;

    -- Handle loading errors using TRY...CATCH.
    BEGIN TRY

        -- Start measuring total batch execution time.
        SET @batch_start_time = GETDATE();

        PRINT '======================================================================';
        PRINT 'Loading Silver Layer';
        PRINT '======================================================================';


        -- ====================================================================
        -- STEP 2: Load CRM Source Tables
        -- ====================================================================

        PRINT '______________________________________________________________________';
        PRINT 'Loading CRM Tables';
        PRINT '______________________________________________________________________';


        -- --------------------------------------------------------------------
        -- CRM Customer Information
        -- --------------------------------------------------------------------
        -- Full-load process:
        -- 1. Remove existing records from the Silver customer table.
        -- 2. Insert cleaned and standardized customer records from Bronze.
        -- 3. Keep the latest record for each non-NULL customer ID.
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : silver.crm_cust_info';
        TRUNCATE TABLE silver.crm_cust_info;

        PRINT '>> Inserting Data Into : silver.crm_cust_info';
        INSERT INTO silver.crm_cust_info (
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_marital_status,
            cst_gender,
            cst_create_date
        )
        SELECT
            cst_id,
            cst_key,
            TRIM(cst_firstname) AS cst_firstname,
            TRIM(cst_lastname) AS cst_lastname,
            CASE
                WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
                WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
                ELSE 'Unknown'
            END AS cst_marital_status,
            CASE
                WHEN UPPER(TRIM(cst_gender)) = 'F' THEN 'Female'
                WHEN UPPER(TRIM(cst_gender)) = 'M' THEN 'Male'
                ELSE 'Unknown'
            END AS cst_gender,
            cst_create_date
        FROM
        (
            -- Rank records for each customer ID, with the latest record first.
            SELECT
                *,
                ROW_NUMBER() OVER (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC
                ) AS flag_last
            FROM bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        ) t
        WHERE flag_last = 1;

        SET @end_time = GETDATE();

        -- Display CRM customer table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- CRM Product Information
        -- --------------------------------------------------------------------
        -- Full-load process:
        -- 1. Remove existing records from the Silver product table.
        -- 2. Split the original product key into category ID and product key.
        -- 3. Replace NULL costs and standardize product line values.
        -- 4. Derive each product version's end date from the next start date.
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : silver.crm_prd_info';
        TRUNCATE TABLE silver.crm_prd_info;

        PRINT '>> Inserting Data Into : silver.crm_prd_info';
        INSERT INTO silver.crm_prd_info (
            prd_id,
            cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT
            prd_id,
            REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
            SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
            prd_nm,
            ISNULL(prd_cost, 0) AS prd_cost,
            CASE UPPER(TRIM(prd_line))
                WHEN 'M' THEN 'Mountain'
                WHEN 'R' THEN 'Road'
                WHEN 'S' THEN 'Other Sales'
                WHEN 'T' THEN 'Touring'
                ELSE 'Unknown'
            END AS prd_line,
            CAST(prd_start_dt AS DATE) AS prd_start_dt,
            CAST(
                LEAD(prd_start_dt) OVER (
                    PARTITION BY prd_key
                    ORDER BY prd_start_dt
                ) - 1 AS DATE
            ) AS prd_end_dt
        FROM bronze.crm_prd_info;

        SET @end_time = GETDATE();

        -- Display CRM product table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- CRM Sales Details
        -- --------------------------------------------------------------------
        -- Full-load process:
        -- 1. Remove existing records from the Silver sales table.
        -- 2. Convert YYYYMMDD date values into DATE values; invalid-length
        --    or zero dates are replaced with NULL.
        -- 3. Recalculate invalid sales values using quantity and absolute price.
        -- 4. Derive non-positive or NULL prices from sales and quantity.
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : silver.crm_sales_details';
        TRUNCATE TABLE silver.crm_sales_details;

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
            CASE
                WHEN sls_order_dt = 0 OR LEN(sls_order_dt) <> 8
                THEN NULL
                ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
            END AS sls_order_dt,
            CASE
                WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) <> 8
                THEN NULL
                ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
            END AS sls_ship_dt,
            CASE
                WHEN sls_due_dt = 0 OR LEN(sls_due_dt) <> 8
                THEN NULL
                ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
            END AS sls_due_dt,
            CASE
                WHEN sls_sales IS NULL
                    OR sls_sales <= 0
                    OR sls_sales <> sls_quantity * ABS(sls_price)
                THEN sls_quantity * ABS(sls_price)
                ELSE sls_sales
            END AS sls_sales,
            sls_quantity,
            CASE
                WHEN sls_price IS NULL OR sls_price <= 0
                THEN sls_sales / NULLIF(sls_quantity, 0)
                ELSE sls_price
            END AS sls_price
        FROM bronze.crm_sales_details;

        SET @end_time = GETDATE();

        -- Display CRM sales table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- ====================================================================
        -- STEP 3: Load ERP Source Tables
        -- ====================================================================

        PRINT '______________________________________________________________________';
        PRINT 'Loading ERP Tables';
        PRINT '______________________________________________________________________';


        -- --------------------------------------------------------------------
        -- ERP Customer Information
        -- --------------------------------------------------------------------
        -- Full-load process:
        -- 1. Remove existing records from the Silver ERP customer table.
        -- 2. Remove the 'NAS' prefix from customer IDs when present.
        -- 3. Replace future birthday dates with NULL.
        -- 4. Standardize gender values.
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : silver.erp_cust_az12';
        TRUNCATE TABLE silver.erp_cust_az12;

        PRINT '>> Inserting Data Into : silver.erp_cust_az12';
        INSERT INTO silver.erp_cust_az12 (
            cid,
            bdate,
            gen
        )
        SELECT
            CASE
                WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
                ELSE cid
            END AS cid,
            CASE
                WHEN bdate > GETDATE() THEN NULL
                ELSE bdate
            END AS bdate,
            CASE
                WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
                WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
                ELSE 'Unknown'
            END AS gen
        FROM bronze.erp_cust_az12;

        SET @end_time = GETDATE();

        -- Display ERP customer table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- ERP Location Information
        -- --------------------------------------------------------------------
        -- Full-load process:
        -- 1. Remove existing records from the Silver ERP location table.
        -- 2. Remove hyphens from customer IDs to align them with CRM keys.
        -- 3. Standardize country codes and handle empty or NULL values.
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : silver.erp_loc_a101';
        TRUNCATE TABLE silver.erp_loc_a101;

        PRINT '>> Inserting Data Into : silver.erp_loc_a101';
        INSERT INTO silver.erp_loc_a101 (
            cid,
            cntry
        )
        SELECT
            REPLACE(cid, '-', '') AS cid,
            CASE
                WHEN TRIM(cntry) = 'DE' THEN 'Germany'
                WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
                WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'Unknown'
                ELSE TRIM(cntry)
            END AS cntry
        FROM bronze.erp_loc_a101;

        SET @end_time = GETDATE();

        -- Display ERP location table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- ERP Product Category Information
        -- --------------------------------------------------------------------
        -- Full-load process:
        -- 1. Remove existing records from the Silver product category table.
        -- 2. Insert category, subcategory, and maintenance values directly
        --    from Bronze because no additional transformation is applied here.
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : silver.erp_px_cat_g1v2';
        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        PRINT '>> Inserting Data Into : silver.erp_px_cat_g1v2';
        INSERT INTO silver.erp_px_cat_g1v2 (
            id,
            cat,
            subcat,
            maintenance
        )
        SELECT
            id,
            cat,
            subcat,
            maintenance
        FROM bronze.erp_px_cat_g1v2;

        SET @end_time = GETDATE();

        -- Display ERP product category table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- ====================================================================
        -- STEP 4: Display Total Batch Execution Duration
        -- ====================================================================

        SET @batch_end_time = GETDATE();

        PRINT '==================================================================';
        PRINT 'Loading Silver Layer is Completed';
        PRINT '    - Total Load Duration: '
            + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR)
            + ' Seconds';
        PRINT '==================================================================';


    -- ========================================================================
    -- STEP 5: Handle Errors
    -- ========================================================================
    END TRY
    BEGIN CATCH

        PRINT '==================================================================';
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';

        -- Display error details for troubleshooting.
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR);

        PRINT '==================================================================';

        -- Note: This CATCH block reports the error but does not roll back
        -- previously completed table loads or re-throw the error.

    END CATCH;
END;
GO

-- Execute the Silver Layer full-load stored procedure.
EXEC silver.load_silver;
GO
