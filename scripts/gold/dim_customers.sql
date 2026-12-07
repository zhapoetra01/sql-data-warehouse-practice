/*
===============================================================================
Gold Layer: Customer Dimension
===============================================================================

Object:
    gold.dim_customers (VIEW)

Purpose:
    Integrate customer information from CRM and ERP Silver tables
    into a single, business-friendly customer dimension.

Source Tables:
    silver.crm_cust_info
    silver.erp_cust_az12
    silver.erp_loc_a101

Transformations:
    1. Generate a sequential customer key using ROW_NUMBER().
    2. Rename source columns with business-friendly aliases.
    3. Retrieve customer country from the ERP location table.
    4. Resolve gender values using CRM as the preferred source
       and ERP as a fallback when CRM contains 'Unknown'.
    5. Retrieve customer birthdate from the ERP customer table.

Join Logic:
    crm_cust_info.cst_key = erp_cust_az12.cid
    crm_cust_info.cst_key = erp_loc_a101.cid

Important Notes:
    - The generated customer_key is a query-time sequence, not a
      persisted or database-enforced primary key.
    - ROW_NUMBER() values can change when the underlying data changes.
    - Source tables should be checked for duplicate customer keys
      before joining to avoid multiplying customer records.
===============================================================================
*/

IF OBJECT_ID ('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;

GO

CREATE VIEW gold.dim_customers AS
SELECT
    -- Generate a sequential key for the customer dimension.
    -- Note: This value is recalculated whenever the view is queried.
    ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key,

    -- Customer identifiers and personal information from CRM
    ci.cst_id AS customer_id,
    ci.cst_key AS customer_number,
    ci.cst_firstname AS first_name,
    ci.cst_lastname AS last_name,

    -- Customer country from the ERP location table
    la.cntry AS country,

    -- Customer marital status from CRM
    ci.cst_marital_status AS marital_status,

    -- Use CRM gender as the preferred source.
    -- If CRM gender is 'Unknown', use ERP gender as a fallback.
    -- If ERP gender is also NULL, return 'Unknown'.
    CASE
        WHEN ci.cst_gender <> 'Unknown' THEN ci.cst_gender
        ELSE COALESCE(ca.gen, 'Unknown')
    END AS gender,

    -- Additional customer information from ERP
    ca.bdate AS birthdate,

    -- Customer record creation date from CRM
    ci.cst_create_date AS create_date

FROM silver.crm_cust_info AS ci

-- Enrich CRM customer records with birthdate and gender from ERP
LEFT JOIN silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.cid

-- Enrich CRM customer records with country information from ERP
LEFT JOIN silver.erp_loc_a101 AS la
    ON ci.cst_key = la.cid;
GO
