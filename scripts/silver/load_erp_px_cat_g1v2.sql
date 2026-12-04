/*
============================================================
Load Silver Layer: ERP Product Category Information
============================================================

Purpose:
    Load product category information from the Bronze layer
    into Silver after performing source data quality checks.

Source:
    bronze.erp_px_cat_g1v2

Target:
    silver.erp_px_cat_g1v2

Transformations:
    No additional transformations are applied.
    Source values are transferred directly into the
    corresponding Silver columns.

Columns:
    - id
    - cat
    - subcat
    - maintenance

============================================================
*/

-- Truncate existing records before reloading the table
PRINT '>> Truncating Table : silver.erp_px_cat_g1v2';
TRUNCATE TABLE silver.erp_px_cat_g1v2

-- Insert transformed data into the Silver layer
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
