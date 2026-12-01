/*
===============================================================================
Script Name    : Create Bronze Layer Tables
Project        : Modern Data Warehouse with SQL Server
Layer          : Bronze
Purpose        : Create raw data tables for CRM and ERP source systems
===============================================================================

SCRIPT OVERVIEW:
This script creates six tables within the Bronze schema.

The tables are designed to store raw data extracted from two source systems:

1. CRM (Customer Relationship Management)
   - crm_cust_info
   - crm_prd_info
   - crm_sales_details

2. ERP (Enterprise Resource Planning)
   - erp_cust_az12
   - erp_loc_a101
   - erp_px_cat_g1v2

DESIGN PRINCIPLES:
- Preserve the original column names from the source CSV files.
- Maintain the original structure and characteristics of source data.
- Avoid data cleansing and transformation at this stage.
- Store raw data before processing in the Silver Layer.
- No Primary Key or Foreign Key constraints are defined in these tables.

EXECUTION LOGIC:
Before creating each table, the script checks whether the table already exists.
If it exists, the existing table is dropped and recreated.
If it does not exist, a new table is created.

WARNING:
- Running this script will DROP all six tables listed below if they already exist.
- All data stored in those tables will be permanently deleted.
- The tables will be recreated as empty tables.
- This script does NOT create a backup before dropping existing tables.
- Do not execute this script if you need to preserve the existing data.

PREREQUISITES:
- Database 'DataWarehouse' must already exist.
- Schema 'bronze' must already exist.
- SQL Server database access is required.

===============================================================================
*/


-- ============================================================================
-- SECTION 1: CRM (Customer Relationship Management)
-- ============================================================================

/*
===============================================================================
Table Name : bronze.crm_cust_info
Purpose    : Store raw customer information extracted from the CRM source.

Columns:
- cst_id             : Customer identifier
- cst_key            : Customer key
- cst_firstname      : Customer first name
- cst_lastname       : Customer last name
- cst_marital_status : Customer marital status
- cst_gender         : Customer gender
- cst_create_date    : Customer creation date

Source File: cust_info.csv
===============================================================================
*/

-- Create Table crm_cust_info

IF OBJECT_ID ('bronze.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE bronze.crm_cust_info;
GO

CREATE TABLE bronze.crm_cust_info (
    cst_id INT,
    cst_key NVARCHAR (50),
    cst_firstname NVARCHAR (50),
    cst_lastname NVARCHAR (50),
    cst_marital_status NVARCHAR (50),
    cst_gender NVARCHAR (50),
    cst_create_date DATE
);

GO


/*
===============================================================================
Table Name : bronze.crm_prd_info
Purpose    : Store raw product information extracted from the CRM source.

Columns:
- prd_id       : Product identifier
- prd_key      : Product key
- prd_nm       : Product name
- prd_cost     : Product cost
- prd_line     : Product line
- prd_start_dt : Product start date
- prd_end_dt   : Product end date

Source File: prd_info.csv
===============================================================================
*/

-- Create Table crm_prd_info

IF OBJECT_ID ('bronze.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE bronze.crm_prd_info;
GO

CREATE TABLE bronze.crm_prd_info (
    prd_id INT,
    prd_key NVARCHAR (50),
    prd_nm NVARCHAR (50),
    prd_cost INT,
    prd_line NVARCHAR (50),
    prd_start_dt DATETIME,
    prd_end_dt DATETIME
);

GO


/*
===============================================================================
Table Name : bronze.crm_sales_details
Purpose    : Store raw sales transaction details extracted from the CRM source.

Columns:
- sls_ord_num  : Sales order number
- sls_prd_key  : Product key
- sls_cust_id  : Customer identifier
- sls_order_dt : Order date (YYYYMMDD format)
- sls_ship_dt  : Shipping date (YYYYMMDD format)
- sls_due_dt   : Due date (YYYYMMDD format)
- sls_sales    : Sales amount
- sls_quantity : Sales quantity
- sls_price    : Product selling price

Source File: sales_details.csv
===============================================================================
*/

-- Create Table crm_sales_details

IF OBJECT_ID ('bronze.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE bronze.crm_sales_details;
GO

CREATE TABLE bronze.crm_sales_details (
    sls_ord_num NVARCHAR (50),
    sls_prd_key NVARCHAR (50),
    sls_cust_id INT,
    sls_order_dt INT,
    sls_ship_dt INT,
    sls_due_dt INT,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT
);

GO


-- ============================================================================
-- SECTION 2: ERP (Enterprise Resource Planning)
-- ============================================================================

/*
===============================================================================
Table Name : bronze.erp_cust_az12
Purpose    : Store raw customer-related information from the ERP source.

Columns:
- cid   : Customer identifier
- bdate : Customer birth date
- gen   : Customer gender

Source File: CUST_AZ12.csv
===============================================================================
*/

-- Create Table erp_cust_az12

IF OBJECT_ID ('bronze.erp_cust_az12', 'U') IS NOT NULL
    DROP TABLE bronze.erp_cust_az12;
GO

CREATE TABLE bronze.erp_cust_az12 (
    cid NVARCHAR (50),
    bdate DATE,
    gen NVARCHAR (50)
);

GO


/*
===============================================================================
Table Name : bronze.erp_loc_a101
Purpose    : Store raw customer location information from the ERP source.

Columns:
- cid    : Customer identifier
- cntry  : Customer country

Source File: LOC_A101.csv
===============================================================================
*/

-- Create Table erp_loc_a101

IF OBJECT_ID ('bronze.erp_loc_a101', 'U') IS NOT NULL
    DROP TABLE bronze.erp_loc_a101;
GO

CREATE TABLE bronze.erp_loc_a101 (
    cid NVARCHAR (50),
    cntry NVARCHAR (50)
);

GO


/*
===============================================================================
Table Name : bronze.erp_px_cat_g1v2
Purpose    : Store raw product category information from the ERP source.

Columns:
- id          : Product identifier
- cat         : Product category
- subcat      : Product subcategory
- maintenance : Product maintenance information

Source File: PX_CAT_G1V2.csv
===============================================================================
*/

-- Create Table erp_px_cat_g1v2

IF OBJECT_ID ('bronze.erp_px_cat_g1v2', 'U') IS NOT NULL
    DROP TABLE bronze.erp_px_cat_g1v2;
GO

CREATE TABLE bronze.erp_px_cat_g1v2 (
    id NVARCHAR (50),
    cat NVARCHAR (50),
    subcat NVARCHAR (50),
    maintenance NVARCHAR (50)
);

GO


/*
===============================================================================
END OF SCRIPT

Result:
- 3 CRM tables created.
- 3 ERP tables created.
- 6 raw data tables are now available in the Bronze schema.

Next Step:
Prepare and execute the Bronze Layer data ingestion process.
===============================================================================
*/
