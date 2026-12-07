/*
============================================================
Create Gold Layer View: Product Dimension
============================================================

Purpose:
    Create a consolidated Product Dimension by combining
    current product information from CRM with product category
    attributes from ERP.

Source Tables:
    silver.crm_prd_info
    silver.erp_px_cat_g1v2

Target:
    gold.dim_products

Transformations:
    1. Generate a sequential product key using ROW_NUMBER().
    2. Select product attributes from the CRM product table.
    3. Enrich product records with category, subcategory, and
       maintenance information from the ERP category table.
    4. Exclude historical product versions by retaining only
       records with a NULL product end date.

Note:
    ROW_NUMBER() creates a query-time surrogate key. Because
    this is a view, the generated key is not permanently stored
    and may change when the underlying data changes.
============================================================
*/

CREATE OR ALTER VIEW gold.dim_products AS
SELECT
    -- Generate a sequential product key for the dimension
    ROW_NUMBER() OVER (
        ORDER BY pi.prd_start_dt, pi.prd_key
    ) AS product_key,

    -- Product identifiers and descriptive attributes from CRM
    pi.prd_id AS product_id,
    pi.prd_key AS product_number,
    pi.prd_nm AS product_name,

    -- Product category attributes from ERP
    pi.cat_id AS category_id,
    pc.cat AS category,
    pc.subcat AS subcategory,
    pc.maintenance,

    -- Additional product attributes from CRM
    pi.prd_cost AS cost,
    pi.prd_line AS product_line,
    pi.prd_start_dt AS start_date

FROM silver.crm_prd_info AS pi

-- Enrich product information with its category details
LEFT JOIN silver.erp_px_cat_g1v2 AS pc
    ON pi.cat_id = pc.id

-- Keep only the current version of each product
-- Historical product records have a non-NULL end date
WHERE pi.prd_end_dt IS NULL;
