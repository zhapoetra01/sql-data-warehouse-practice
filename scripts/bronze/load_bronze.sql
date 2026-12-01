/*
===============================================================================
Script Name    : Load Bronze Layer
Project        : Modern Data Warehouse with SQL Server
Layer          : Bronze
Procedure      : bronze.load_bronze
Purpose        : Load raw data from CRM and ERP CSV files into Bronze tables.
Loading Method : Full Load using TRUNCATE TABLE and BULK INSERT.
===============================================================================

DESCRIPTION:
This Stored Procedure handles the complete data loading process for the
Bronze Layer by extracting raw data from six CSV files belonging to two
source systems:

1. CRM (Customer Relationship Management)
   - crm_cust_info
   - crm_prd_info
   - crm_sales_details

2. ERP (Enterprise Resource Planning)
   - erp_cust_az12
   - erp_loc_a101
   - erp_px_cat_g1v2

PROCESS OVERVIEW:
- Truncate existing records from each Bronze table.
- Load fresh data from the corresponding CSV source.
- Measure and display individual table loading durations.
- Measure and display the total batch execution duration.
- Handle errors using TRY...CATCH.

WARNING:
- This procedure performs a FULL LOAD.
- TRUNCATE TABLE permanently removes all existing records before loading.
- Running this procedure again will replace the existing Bronze data.
- This procedure does not create a backup before truncating tables.
- If an error occurs after TRUNCATE, the affected table may remain empty.
- Previously loaded tables may also remain updated if a later operation fails.
- Ensure all source CSV files are accessible by the SQL Server service account.

PREREQUISITES:
- Database 'DataWarehouse' must exist.
- Bronze schema and all six Bronze tables must already exist.
- SQL Server must have permission to read the source CSV files.

===============================================================================
*/


-- ============================================================================
-- STEP 1: Define Stored Procedure
-- ============================================================================

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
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
        PRINT 'Loading Bronze Layer';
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

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : bronze.crm_cust_info';
        TRUNCATE TABLE bronze.crm_cust_info;

        PRINT '>> Inserting Data Into : bronze.crm_cust_info';

        BULK INSERT bronze.crm_cust_info
        FROM 'G:\My Drive\Hard Reset\Study\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = GETDATE();

        -- Display CRM customer table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- CRM Product Information
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : bronze.crm_prd_info';
        TRUNCATE TABLE bronze.crm_prd_info;

        PRINT '>> Inserting Data Into : bronze.crm_prd_info';

        BULK INSERT bronze.crm_prd_info
        FROM 'G:\My Drive\Hard Reset\Study\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = GETDATE();

        -- Display CRM product table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- CRM Sales Details
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : bronze.crm_sales_details';
        TRUNCATE TABLE bronze.crm_sales_details;

        PRINT '>> Inserting Data Into : bronze.crm_sales_details';

        BULK INSERT bronze.crm_sales_details
        FROM 'G:\My Drive\Hard Reset\Study\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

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

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : bronze.erp_cust_az12';
        TRUNCATE TABLE bronze.erp_cust_az12;

        PRINT '>> Inserting Data Into : bronze.erp_cust_az12';

        BULK INSERT bronze.erp_cust_az12
        FROM 'G:\My Drive\Hard Reset\Study\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = GETDATE();

        -- Display ERP customer table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- ERP Location Information
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : bronze.erp_loc_a101';
        TRUNCATE TABLE bronze.erp_loc_a101;

        PRINT '>> Inserting Data Into : bronze.erp_loc_a101';

        BULK INSERT bronze.erp_loc_a101
        FROM 'G:\My Drive\Hard Reset\Study\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = GETDATE();

        -- Display ERP location table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- --------------------------------------------------------------------
        -- ERP Product Category Information
        -- --------------------------------------------------------------------

        SET @start_time = GETDATE();

        PRINT '>> Truncating Table : bronze.erp_px_cat_g1v2';
        TRUNCATE TABLE bronze.erp_px_cat_g1v2;

        PRINT '>> Inserting Data Into : bronze.erp_px_cat_g1v2';

        BULK INSERT bronze.erp_px_cat_g1v2
        FROM 'G:\My Drive\Hard Reset\Study\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        SET @end_time = GETDATE();

        -- Display ERP product category table loading duration.
        PRINT '>>Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' Seconds';
        PRINT '>> ____________________________________________________________________';


        -- ====================================================================
        -- STEP 4: Display Total Batch Execution Duration
        -- ====================================================================

        SET @batch_end_time = GETDATE();

        PRINT '==================================================================';
        PRINT 'Loading Bronze Layer is Completed';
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
        PRINT 'ERROR OCCURRED DURING LOADING BRONZE LAYER';

        -- Display error details.
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR);

        PRINT '==================================================================';

    END CATCH
END;
GO


-- ============================================================================
-- STEP 6: Execute Stored Procedure
-- ============================================================================

EXEC bronze.load_bronze;
GO
