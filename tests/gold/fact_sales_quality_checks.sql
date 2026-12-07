/*
============================================================
Quality Checks: Gold Fact Sales
============================================================

Purpose:
    Validate referential integrity, grain, completeness, and
    measure consistency in the Gold Sales Fact view.

Source:
    gold.fact_sales

Reference Dimensions:
    gold.dim_customers
    gold.dim_products

Underlying Source:
    silver.crm_sales_details

Tests:
    1. Validate customer dimension references.
    2. Validate product dimension references.
    3. Check uniqueness of dimension business keys.
    4. Check fact row count against the Silver source.
    5. Investigate duplicate rows at the expected fact grain.
    6. Validate sales measures and their arithmetic consistency.
    7. Check transaction date sequence.
    8. Profile fact table records and measures.

============================================================
*/


-- =========================================================
-- 1. Check Fact Table Referential Integrity: Customer Dimension
-- Purpose:
--     Identify fact records without a matching customer
--     record in gold.dim_customers.
-- Expectation: No Result.
-- =========================================================

SELECT
    f.*
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
    ON c.customer_key = f.customer_key
WHERE c.customer_key IS NULL;


-- =========================================================
-- 2. Check Fact Table Referential Integrity: Product Dimension
-- Purpose:
--     Identify fact records without a matching product
--     record in gold.dim_products.
-- Expectation: No Result.
-- =========================================================

SELECT
    f.*
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
    ON p.product_key = f.product_key
WHERE p.product_key IS NULL;


-- =========================================================
-- 3. Check Customer Dimension Business Key Uniqueness
-- Purpose:
--     Ensure each customer ID appears only once in the
--     customer dimension before it is used by the fact view.
-- Expectation: No Result.
-- =========================================================

SELECT
    customer_id,
    COUNT(*) AS record_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1 OR customer_id IS NULL;


-- =========================================================
-- 4. Check Product Dimension Business Key Uniqueness
-- Purpose:
--     Ensure each product number appears only once in the
--     product dimension before it is used by the fact view.
-- Expectation: No Result.
-- =========================================================

SELECT
    product_number,
    COUNT(*) AS record_count
FROM gold.dim_products
GROUP BY product_number
HAVING COUNT(*) > 1 OR product_number IS NULL;


-- =========================================================
-- 5. Compare Source and Fact Table Row Counts
-- Purpose:
--     Verify that joining the dimension views has not
--     unintentionally increased or reduced the number of
--     sales records.
-- Expected Result:
--     Source and fact row counts should match when each
--     dimension business key is unique.
-- =========================================================

SELECT
    (SELECT COUNT(*) FROM silver.crm_sales_details) AS source_row_count,
    (SELECT COUNT(*) FROM gold.fact_sales) AS fact_row_count;


-- =========================================================
-- 6. Check Duplicate Records at the Expected Fact Grain
-- Purpose:
--     Investigate whether an order contains repeated rows
--     for the same product.
--
-- Assumed Grain:
--     One row represents one product line within a sales order.
--
-- Note:
--     Treat returned rows as potential duplicates only after
--     confirming that (order_number, product_key) is expected
--     to be unique in the source business process.
-- =========================================================

SELECT
    order_number,
    product_key,
    COUNT(*) AS record_count
FROM gold.fact_sales
GROUP BY
    order_number,
    product_key
HAVING COUNT(*) > 1;


-- =========================================================
-- 7. Check Missing or Invalid Measures
-- Purpose:
--     Identify sales records with missing or non-positive
--     sales amount, quantity, or price values.
-- Expectation:
--     No Result if the business rules require all three
--     measures to be positive and populated.
-- =========================================================

SELECT
    *
FROM gold.fact_sales
WHERE
    sales_amount IS NULL OR sales_amount <= 0 OR
    quantity IS NULL OR quantity <= 0 OR
    price IS NULL OR price <= 0;


-- =========================================================
-- 8. Check Sales Amount Consistency
-- Business Rule:
--     Sales Amount = Quantity * Price
--
-- Purpose:
--     Identify records where the stored sales amount does
--     not equal quantity multiplied by price.
--
-- Note:
--     If the business allows discounts, taxes, or rounding,
--     adapt this rule to the actual sales calculation logic.
-- =========================================================

SELECT
    order_number,
    product_key,
    sales_amount,
    quantity,
    price,
    quantity * price AS calculated_sales_amount
FROM gold.fact_sales
WHERE
    sales_amount IS NOT NULL
    AND quantity IS NOT NULL
    AND price IS NOT NULL
    AND sales_amount <> quantity * price;


-- =========================================================
-- 9. Check Transaction Date Sequence
-- Purpose:
--     Identify records where the order date occurs after
--     the shipping date or due date.
-- Expectation: No Result for valid chronological records.
-- =========================================================

SELECT
    order_number,
    order_date,
    shipping_date,
    due_date
FROM gold.fact_sales
WHERE
    order_date > shipping_date OR
    order_date > due_date;




-- =========================================================
-- 10. Inspect Missing Transaction Dates
-- Purpose:
--     Identify sales records with missing order, shipping,
--     or due dates after date conversion in the Silver layer.
--
-- Note:
--     Review the business rules before treating missing dates
--     as errors. Some date fields may be optional in the source.
-- =========================================================

SELECT
    order_number,
    order_date,
    shipping_date,
    due_date
FROM gold.fact_sales
WHERE
    order_date IS NULL OR
    shipping_date IS NULL OR
    due_date IS NULL;


-- =========================================================
-- 11. Profile Fact Table Records and Measures
-- Purpose:
--     Provide a high-level overview of fact table volume,
--     distinct orders, sales, and quantities.
-- Note:
--     This is a profiling query, not a pass/fail test.
-- =========================================================

SELECT
    COUNT(*) AS fact_row_count,
    COUNT(DISTINCT order_number) AS distinct_order_count,
    SUM(sales_amount) AS total_sales_amount,
    SUM(quantity) AS total_quantity,
    AVG(CAST(price AS DECIMAL(18, 2))) AS average_unit_price
FROM gold.fact_sales;
