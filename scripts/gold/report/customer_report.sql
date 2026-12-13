/*
============================================================================
Customer Report
============================================================================
Purpose:
    - Consolidates key customer metrics and purchasing behavior.

Highlights:
    1. Retrieves customer information and transaction details.
    2. Segments customers into VIP, Regular, and New categories.
    3. Groups customers based on age.
    4. Calculates customer-level metrics:
        - Total Orders
        - Total Sales
        - Total Quantity Purchased
        - Total Unique Products Purchased
        - Customer Lifespan
    5. Calculates valuable KPIs:
        - Recency
        - Average Order Value (AOV)
        - Average Monthly Spend

============================================================================
*/

CREATE OR ALTER VIEW gold.vw_customer_report AS

WITH base_query AS (
    -- Retrieve customer information and transaction details
    SELECT
        c.customer_key,
        c.customer_number,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,

        DATEDIFF(YEAR, c.birthdate, GETDATE())
        -
        CASE
            WHEN DATEADD(
                YEAR,
                DATEDIFF(YEAR, c.birthdate, GETDATE()),
                c.birthdate
            ) > GETDATE()
            THEN 1
            ELSE 0
        END AS age,

        s.order_number,
        s.product_key,
        s.order_date,
        s.sales_amount,
        s.quantity

    FROM gold.fact_sales AS s

    INNER JOIN gold.dim_customers AS c
        ON s.customer_key = c.customer_key

    WHERE s.order_date IS NOT NULL
),

customer_aggregation AS (
    -- Aggregate transaction metrics at the customer level
    SELECT
        customer_key,
        customer_number,
        customer_name,
        age,

        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        COUNT(DISTINCT product_key) AS total_products,

        MAX(order_date) AS last_order,

        DATEDIFF(
            MONTH,
            MIN(order_date),
            MAX(order_date)
        ) AS lifespan

    FROM base_query

    GROUP BY
        customer_key,
        customer_number,
        customer_name,
        age
)

-- Calculate customer segments and additional KPIs
SELECT
    customer_key,
    customer_number,
    customer_name,
    age,

    -- Customer Segmentation
    CASE
        WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN lifespan >= 12 AND total_sales <= 5000 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment,

    -- Customer Age Group
    CASE
        WHEN age IS NULL THEN 'Unknown'
        WHEN age > 50 THEN 'Above 50'
        WHEN age BETWEEN 41 AND 50 THEN '41 - 50'
        WHEN age BETWEEN 31 AND 40 THEN '31 - 40'
        WHEN age BETWEEN 21 AND 30 THEN '21 - 30'
        WHEN age BETWEEN 0 AND 20 THEN '0 - 20'
        ELSE 'Unknown'
    END AS age_group,

    total_orders,
    total_sales,
    total_quantity,
    total_products,
    lifespan,

    -- Recency: Months since the last order
    DATEDIFF(MONTH, last_order, GETDATE()) AS recency,

    -- Average Order Value
    CAST(
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE CAST(total_sales AS DECIMAL(18,2))
             / total_orders
    END AS DECIMAL(18,2)) AS avg_order_value,

    -- Average Monthly Spend
    CAST(
    CASE
        WHEN lifespan = 0
            THEN CAST(total_sales AS DECIMAL(18,2))
        ELSE CAST(total_sales AS DECIMAL(18,2))
             / lifespan
    END
    AS DECIMAL(18,2)) AS avg_monthly_spend

FROM customer_aggregation;

