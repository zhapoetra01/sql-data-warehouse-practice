# SQL Data Warehouse Practice Project

A hands-on SQL Server project that builds a modern data warehouse using the **Medallion Architecture**. The project integrates CRM and ERP source data, transforms raw records into clean and standardized datasets, and organizes the results into a business-ready **Gold Layer Star Schema** for analytical use.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Data Flow](#data-flow)
- [Source Systems](#source-systems)
- [Medallion Layers](#medallion-layers)
- [Data Integration Model](#data-integration-model)
- [Gold Layer: Star Schema](#gold-layer-star-schema)
- [Data Quality and Testing](#data-quality-and-testing)
- [Repository Structure](#repository-structure)
- [Tools and Technologies](#tools-and-technologies)
- [Execution Overview](#execution-overview)
- [Current Scope and Limitations](#current-scope-and-limitations)

---

## Project Overview

The purpose of this project is to practice designing and implementing a SQL-based data warehouse that combines data from two business systems:

- **CRM (Customer Relationship Management):** customer, product, and sales transaction data.
- **ERP (Enterprise Resource Planning):** additional customer, location, and product category information.

The data warehouse follows a three-layer Medallion Architecture:

1. **Bronze Layer:** stores raw source data.
2. **Silver Layer:** cleans, standardizes, and enriches the data.
3. **Gold Layer:** provides business-ready views arranged into a Star Schema.

The final Gold Layer contains three analytical objects:

| Gold Object | Type | Purpose |
|---|---|---|
| `gold.dim_customers` | Dimension view | Provides customer profile and demographic information. |
| `gold.dim_products` | Dimension view | Provides product details and category information. |
| `gold.fact_sales` | Fact view | Provides sales transaction measures and links to customer and product dimensions. |

## Architecture

The diagram below shows the overall architecture, from CRM and ERP CSV files through the Bronze, Silver, and Gold layers to analytical consumers.

![Data Warehouse Architecture](docs/Architecture%20DWH%20Design.png)

## Data Flow

The data flow diagram shows how the six source tables move through the warehouse layers and are organized into the three Gold Layer business objects.

![Data Warehouse Data Flow](docs/Data%20Flow%20Diagram.png)

## Source Systems

The project uses CSV files from two source systems.

### CRM

| Source Table | Description |
|---|---|
| `crm_cust_info` | Customer master information. |
| `crm_prd_info` | Product information, including product attributes and product history. |
| `crm_sales_details` | Sales order and transaction details. |

### ERP

| Source Table | Description |
|---|---|
| `erp_cust_az12` | Additional customer information, including birthdate and gender. |
| `erp_loc_a101` | Customer location information, including country. |
| `erp_px_cat_g1v2` | Product category, subcategory, and maintenance information. |

## Medallion Layers

### 1. Bronze Layer

**Purpose:** Preserve source data in its raw form.

- Loads CRM and ERP CSV files into SQL Server tables.
- Retains the original source structure and values.
- Uses batch processing with a full-load approach.
- Uses `TRUNCATE` followed by `BULK INSERT` when reloading source tables.
- Does not apply business transformations.

**Object type:** Tables

### 2. Silver Layer

**Purpose:** Clean, standardize, and enrich source data before analytical modeling.

The Silver Layer contains transformed versions of the six Bronze tables.

Key transformations include:

- Removing unwanted leading and trailing spaces.
- Standardizing customer, product, and country values.
- Removing duplicate customer records.
- Normalizing customer and product identifiers across CRM and ERP.
- Converting date values into SQL `DATE` types and handling invalid date values.
- Validating sales, quantity, and price consistency.
- Enriching customer and product data for downstream integration.

The six Silver tables are loaded through the `silver.load_silver` stored procedure. The current implementation uses batch full loads with `TRUNCATE` and `INSERT`.

**Object type:** Tables

### 3. Gold Layer

**Purpose:** Present integrated, business-ready data for reporting and analytical queries.

The Gold Layer combines the cleaned Silver data into three views:

- `gold.dim_customers`
- `gold.dim_products`
- `gold.fact_sales`

The views apply data integration, business rules, and analytical modeling. They are designed around a Star Schema.

**Object type:** Views

## Data Integration Model

The Integration Model documents how the six Silver tables relate to one another before they are combined into the Gold Layer.

![Data Integration Model](docs/Integration%20Model.png)

The main relationships are:

| Source Table | Related Table | Join Columns | Purpose |
|---|---|---|---|
| `crm_sales_details` | `crm_cust_info` | `sls_cust_id = cst_id` | Connects sales transactions to customers. |
| `crm_sales_details` | `crm_prd_info` | `sls_prd_key = prd_key` | Connects sales transactions to products. |
| `crm_cust_info` | `erp_cust_az12` | `cst_key = cid` | Adds customer birthdate and gender information. |
| `crm_cust_info` | `erp_loc_a101` | `cst_key = cid` | Adds customer country information. |
| `crm_prd_info` | `erp_px_cat_g1v2` | `cat_id = id` | Adds product category and subcategory information. |

The customer integration uses CRM gender as the preferred source. ERP gender is used as a fallback when the CRM value is `Unknown`.

## Gold Layer: Star Schema

The Gold Layer is organized as a Sales Data Mart using a Star Schema. The fact view is at the center and connects to the customer and product dimension views.

![Sales Data Mart Star Schema](docs/Star%20Schema.png)

### Dimension Views

| View | Description | Main Source Tables |
|---|---|---|
| `gold.dim_customers` | Customer profile enriched with birthdate, gender, and country information. | `silver.crm_cust_info`, `silver.erp_cust_az12`, `silver.erp_loc_a101` |
| `gold.dim_products` | Current product information enriched with category and subcategory attributes. | `silver.crm_prd_info`, `silver.erp_px_cat_g1v2` |

### Fact View

| View | Description | Main Source Table |
|---|---|---|
| `gold.fact_sales` | Sales transaction details linked to customer and product dimension keys. | `silver.crm_sales_details`, `gold.dim_customers`, `gold.dim_products` |

**Fact table grain:** One row is intended to represent one product line within a sales order.

### Relationships

- `gold.fact_sales.customer_key` links to `gold.dim_customers.customer_key`.
- `gold.fact_sales.product_key` links to `gold.dim_products.product_key`.

The dimension views provide descriptive context, while the fact view contains transaction dates and measures such as sales amount, quantity, and price.

For column-level definitions, refer to [`docs/data_catalog.md`](docs/data_catalog.md).

## Data Quality and Testing

SQL validation scripts are maintained separately from the transformation scripts.

Testing covers both source data assessment before transformation and output validation after loading or creating Gold views.

Examples of checks include:

- NULL and duplicate identifier checks.
- Unwanted whitespace checks.
- Standardization and consistency checks.
- Date validity and date sequence checks.
- Customer and product relationship checks.
- Duplicate checks after joins.
- Fact-to-dimension key integrity.
- Sales, quantity, and price consistency.
- Source-to-target row count comparisons.

The test scripts are organized by the layer or data model being validated.

## Repository Structure

```text
sql-data-warehouse-practice/
│
├── datasets/
│   ├── source_crm/
│   └── source_erp/
│
├── docs/
│   ├── Architecture DWH Design.png
│   ├── Architecture DWH Design.drawio
│   ├── Data Flow Diagaram.png
│   ├── Data Flow Diagaram.drawio
│   ├── Integration Model.png
│   ├── Integration Model.drawio
│   ├── Star Schema.png
│   ├── Star Schema.drawio
│   └── data_catalog.md
│
├── scripts/
│   ├── init_database.sql
│   │
│   ├── bronze/
│   │   ├── ddl_bronze_tables.sql
│   │   └── load_bronze.sql
│   │
│   ├── silver/
│   │   ├── ddl_silver_tables.sql
│   │   ├── load_crm_cust_info.sql
│   │   ├── load_crm_prd_info.sql
│   │   ├── load_crm_sales_details.sql
│   │   ├── load_erp_cust_az12.sql
│   │   ├── load_erp_loc_a101.sql
│   │   ├── load_erp_px_cat_g1v2.sql
│   │   └── load_silver.sql
│   │
│   └── gold/
│       ├── dim_customers.sql
│       ├── dim_products.sql
│       └── fact_sales.sql
│
├── tests/
│   ├── silver/
│   │   ├── crm_cust_info_quality_checks.sql
│   │   ├── crm_prd_info_quality_checks.sql
│   │   ├── crm_sales_details_quality_checks.sql
│   │   ├── erp_cust_az12_quality_checks.sql
│   │   ├── erp_loc_a101_quality_checks.sql
│   │   └── erp_px_cat_g1v2_quality_checks.sql
│   │
│   └── gold/
│       ├── dim_customers_quality_checks.sql
│       ├── dim_products_quality_checks.sql
│       └── fact_sales_quality_checks.sql
│
├── README.md
└── LICENSE
```

## Tools and Technologies

- **Microsoft SQL Server** — relational database and data warehouse platform.
- **T-SQL** — database definition, data loading, transformation, stored procedures, and views.
- **SQL Server Management Studio (SSMS)** — SQL development and execution environment.
- **Draw.io (diagrams.net)** — architecture, data flow, integration, and Star Schema diagrams.
- **Git and GitHub** — source control and project documentation.
- **Markdown** — repository documentation and data catalog.

## Execution Overview

The following is the intended high-level execution sequence:

1. Run `scripts/init_database.sql` to initialize the database and schemas.
2. Run `scripts/bronze/ddl_bronze_tables.sql` to create the Bronze tables.
3. Configure the source CSV file paths and permissions required by SQL Server.
4. Create and execute the Bronze loading process in `scripts/bronze/load_bronze.sql`.
5. Run `scripts/silver/ddl_silver_tables.sql` to create the Silver tables.
6. Create and execute `silver.load_silver` using `scripts/silver/load_silver.sql`.
7. Run the relevant SQL checks in `tests/silver/`.
8. Create the Gold views using the scripts in `scripts/gold/`. Create the dimension views before `fact_sales`.
9. Run the relevant SQL checks in `tests/gold/`.

> **Note:** The loading scripts use full-load logic. `TRUNCATE` removes existing rows from the target table before reloading data. Review the configured file paths and database context before execution.

## Current Scope and Limitations

This repository is a learning and practice project focused on SQL-based data warehouse development.

The current implementation includes:

- Batch-based full loading for Bronze and Silver.
- Data cleansing, standardization, normalization, and enrichment in Silver.
- Gold views organized as a Star Schema.
- Data quality checks for Silver tables and Gold views.

The current implementation does not include incremental loading, Change Data Capture (CDC), automated orchestration, or persistent Slowly Changing Dimension (SCD) Type 2 history. The product dimension currently selects the latest product version from the Silver product table.

These are potential areas for future development.
