/*
============================================================
Load Silver Layer: CRM Product Information
============================================================

Purpose:
    Clean, standardize, and transform product records
    from the Bronze layer before loading them into Silver.

Source:
    bronze.crm_prd_info

Target:
    silver.crm_prd_info

Transformations:
    1. Extract category ID (cat_id) from the original product key.
    2. Replace the hyphen (-) in the category ID with an
       underscore (_).
    3. Extract the product key (prd_key) separately from
       the original product key.
    4. Replace NULL product costs with 0.
    5. Standardize product line codes into descriptive values.
    6. Convert product start dates into DATE format.
    7. Calculate product end dates based on the next product
       start date within the same original product key.
       The end date is set to one day before the next start date.

Important Notes:
    - The Silver table includes an additional cat_id column.
    - The original Bronze product key contains both category
      information and product key information.
    - The latest product record has a NULL end date because
      there is no subsequent start date.

============================================================
*/

-- Truncate existing records before reloading the table
PRINT '>> Truncating Table : silver.crm_prd_info';
TRUNCATE TABLE silver.crm_prd_info

-- Insert transformed data into the Silver layer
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

    -- Extract category ID from the first five characters
    -- Replace hyphens with underscores
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,

    -- Extract product key, excluding the category ID prefix
    SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,

    prd_nm,

    -- Replace NULL product costs with 0
    ISNULL(prd_cost, 0) AS prd_cost,

    -- Standardize product line codes
    CASE UPPER(TRIM(prd_line))
        WHEN 'M' THEN 'Mountain'
        WHEN 'R' THEN 'Road'
        WHEN 'S' THEN 'Other Sales'
        WHEN 'T' THEN 'Touring'
        ELSE 'Unknown'
    END AS prd_line,

    -- Convert product start date to DATE format
    CAST(prd_start_dt AS DATE) AS prd_start_dt,

    -- Calculate product end date:
    -- The end date is one day before the next start date
    -- within the same original product key
    CAST(
        LEAD(prd_start_dt) OVER (
            PARTITION BY prd_key
            ORDER BY prd_start_dt
        ) - 1 AS DATE
    ) AS prd_end_dt

FROM bronze.crm_prd_info;
