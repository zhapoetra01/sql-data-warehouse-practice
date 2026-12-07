






/*
============================================================================
Gold Layer: Fact Sales
============================================================================

Purpose:
    Create the Sales Fact View by combining sales transaction records
    with the Customer and Product dimensions.

Source Table:
    silver.crm_sales_details

Dimension Views:
    gold.dim_products
    gold.dim_customers

Grain:
    One row represents one product line within a sales order.

Columns:
    - order_number: Sales order identifier.
    - product_key: Surrogate key from the Product Dimension.
    - customer_key: Surrogate key from the Customer Dimension.
    - order_date, shipping_date, due_date: Transaction-related dates.
    - sales_amount, quantity, price: Sales measures.

Notes:
    - LEFT JOIN is used to retain sales records even when a matching
      dimension record cannot be found.
    - If a dimension lookup fails, the corresponding dimension key
      will be NULL and should be investigated during data validation.
    - The Product Dimension currently contains only the latest product
      version. Historical sales will therefore be associated with the
      current product attributes, rather than historical product versions.
============================================================================
*/

CREATE OR ALTER VIEW gold.fact_sales AS
SELECT
    -- ====================================================================
    -- Dimension Identifiers
    -- ====================================================================
    sd.sls_ord_num AS order_number,  -- Sales order identifier (degenerate dimension)
    pr.product_key,                 -- Surrogate key from Product Dimension
    cu.customer_key,                -- Surrogate key from Customer Dimension

    -- ====================================================================
    -- Transaction Dates
    -- ====================================================================
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt AS shipping_date,
    sd.sls_due_dt AS due_date,

    -- ====================================================================
    -- Sales Measures
    -- ====================================================================
    sd.sls_sales AS sales_amount,
    sd.sls_quantity AS quantity,
    sd.sls_price AS price

FROM silver.crm_sales_details AS sd

-- Match each sales record with its corresponding product dimension record
LEFT JOIN gold.dim_products AS pr
    ON sd.sls_prd_key = pr.product_number

-- Match each sales record with its corresponding customer dimension record
LEFT JOIN gold.dim_customers AS cu
    ON sd.sls_cust_id = cu.customer_id;
