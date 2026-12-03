/*
===============================================================================
Script Name    : Create Silver Layer Tables
Project        : Modern Data Warehouse with SQL Server
Layer          : Silver
Purpose        : Create destination tables for cleaned and standardized
                 CRM and ERP data from the Bronze Layer.
===============================================================================

SCRIPT OVERVIEW:
This script creates six tables within the Silver schema.

The tables are designed to store processed data originating from the
Bronze Layer, after undergoing data cleansing, validation, and
standardization.

SOURCE SYSTEMS:

1. CRM (Customer Relationship Management)
   - bronze.crm_cust_info
   - bronze.crm_prd_info
   - bronze.crm_sales_details

2. ERP (Enterprise Resource Planning)
   - bronze.erp_cust_az12
   - bronze.erp_loc_a101
   - bronze.erp_px_cat_g1v2

DESIGN PRINCIPLES:
- Silver tables serve as the destination for transformed Bronze data.
- Data is expected to be cleaned, validated, and standardized.
- Column names and data types follow the current project design.
- A DWH metadata column (dwh_create_date) is added to track
  when records are inserted into the Silver tables.
- No Primary Key or Foreign Key constraints are defined at this stage.

EXECUTION LOGIC:
Before creating each table, the script checks whether the table already exists.
If it exists, the existing table is dropped and recreated.
If it does not exist, a new table is created.

WARNING:
- Running this script will DROP all six Silver tables if they already exist.
- All existing records stored in those tables will be permanently deleted.
- The tables will be recreated as empty tables.
- This script does NOT create a backup before dropping existing tables.
- Do not execute this script if you need to preserve previously loaded data.
- The dwh_create_date column uses GETDATE() as its default value when
  a record is inserted without explicitly providing this column.

IMPORTANT:
This script only creates table structures.
It does NOT perform data cleansing, transformation, or data loading.
Those processes will be handled by the Silver Layer loading procedure.

PREREQUISITES:
- Database 'DataWarehouse' must already exist.
- Schema 'silver' must already exist.
- SQL Server database access is required.

===============================================================================
*/


USE DataWarehouse;
GO


-- ============================================================================
-- SECTION 1: CRM (Customer Relationship Management)
-- ============================================================================

/*
===============================================================================
Table Name : silver.crm_cust_info
Purpose    : Store processed customer information from the Bronze Layer.

Columns:
- cst_id             : Customer identifier
- cst_key            : Customer key
- cst_firstname      : Customer first name
- cst_lastname       : Customer last name
- cst_marital_status : Customer marital status
- cst_gender         : Customer gender
- cst_create_date    : Customer creation date
- dwh_create_date    : Date and time when the record was inserted into
                       the Silver table.

Upstream Table: bronze.crm_cust_info
===============================================================================
*/

-- Create Table crm_cust_info

IF OBJECT_ID ('silver.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_cust_info;
GO

CREATE TABLE silver.crm_cust_info (
    cst_id INT,
    cst_key NVARCHAR (50),
    cst_firstname NVARCHAR (50),
    cst_lastname NVARCHAR (50),
    cst_marital_status NVARCHAR (50),
    cst_gender NVARCHAR (50),
    cst_create_date DATE,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO


/*
===============================================================================
Table Name : silver.crm_prd_info
Purpose    : Store processed product information from the Bronze Layer.

Columns:
- prd_id          : Product identifier
- prd_key         : Product key
- prd_nm          : Product name
- prd_cost        : Product cost
- prd_line        : Product line
- prd_start_dt    : Product start date
- prd_end_dt      : Product end date
- dwh_create_date : Date and time when the record was inserted into
                    the Silver table.

Upstream Table: bronze.crm_prd_info
===============================================================================
*/

-- Create Table crm_prd_info

IF OBJECT_ID ('silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_prd_info;
GO

CREATE TABLE silver.crm_prd_info (
    prd_id INT,
    cat_id NVARCHAR (50),
    prd_key NVARCHAR (50),
    prd_nm NVARCHAR (50),
    prd_cost INT,
    prd_line NVARCHAR (50),
    prd_start_dt DATE,
    prd_end_dt DATE,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO


/*
===============================================================================
Table Name : silver.crm_sales_details
Purpose    : Store processed sales transaction details from the Bronze Layer.

Columns:
- sls_ord_num     : Sales order number
- sls_prd_key     : Product key
- sls_cust_id     : Customer identifier
- sls_order_dt    : Order date (YYYYMMDD format)
- sls_ship_dt     : Shipping date (YYYYMMDD format)
- sls_due_dt      : Due date (YYYYMMDD format)
- sls_sales       : Sales amount
- sls_quantity    : Sales quantity
- sls_price       : Product selling price
- dwh_create_date : Date and time when the record was inserted into
                    the Silver table.

Upstream Table: bronze.crm_sales_details
===============================================================================
*/

-- Create Table crm_sales_details

IF OBJECT_ID ('silver.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE silver.crm_sales_details;
GO

CREATE TABLE silver.crm_sales_details (
    sls_ord_num NVARCHAR (50),
    sls_prd_key NVARCHAR (50),
    sls_cust_id INT,
    sls_order_dt DATE,
    sls_ship_dt DATE,
    sls_due_dt DATE,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO


-- ============================================================================
-- SECTION 2: ERP (Enterprise Resource Planning)
-- ============================================================================

/*
===============================================================================
Table Name : silver.erp_cust_az12
Purpose    : Store processed customer-related information from the Bronze Layer.

Columns:
- cid             : Customer identifier
- bdate           : Customer birth date
- gen             : Customer gender
- dwh_create_date : Date and time when the record was inserted into
                    the Silver table.

Upstream Table: bronze.erp_cust_az12
===============================================================================
*/

-- Create Table erp_cust_az12

IF OBJECT_ID ('silver.erp_cust_az12', 'U') IS NOT NULL
    DROP TABLE silver.erp_cust_az12;
GO

CREATE TABLE silver.erp_cust_az12 (
    cid NVARCHAR (50),
    bdate DATE,
    gen NVARCHAR (50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO


/*
===============================================================================
Table Name : silver.erp_loc_a101
Purpose    : Store processed customer location information from the Bronze Layer.

Columns:
- cid             : Customer identifier
- cntry           : Customer country
- dwh_create_date : Date and time when the record was inserted into
                    the Silver table.

Upstream Table: bronze.erp_loc_a101
===============================================================================
*/

-- Create Table erp_loc_a101

IF OBJECT_ID ('silver.erp_loc_a101', 'U') IS NOT NULL
    DROP TABLE silver.erp_loc_a101;
GO

CREATE TABLE silver.erp_loc_a101 (
    cid NVARCHAR (50),
    cntry NVARCHAR (50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO


/*
===============================================================================
Table Name : silver.erp_px_cat_g1v2
Purpose    : Store processed product category information from the Bronze Layer.

Columns:
- id             : Product identifier
- cat            : Product category
- subcat         : Product subcategory
- maintenance    : Product maintenance information
- dwh_create_date: Date and time when the record was inserted into
                   the Silver table.

Upstream Table: bronze.erp_px_cat_g1v2
===============================================================================
*/

-- Create Table erp_px_cat_g1v2

IF OBJECT_ID ('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
    DROP TABLE silver.erp_px_cat_g1v2;
GO

CREATE TABLE silver.erp_px_cat_g1v2 (
    id NVARCHAR (50),
    cat NVARCHAR (50),
    subcat NVARCHAR (50),
    maintenance NVARCHAR (50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO


/*
===============================================================================
END OF SCRIPT

RESULT:
- 3 CRM tables created.
- 3 ERP tables created.
- 6 destination tables are now available in the Silver schema.
- Each table includes a DWH metadata column for record insertion tracking.

NEXT STEP:
Develop the Silver Layer data loading process to clean, standardize,
validate, and transform data from the Bronze Layer.

===============================================================================
*/
