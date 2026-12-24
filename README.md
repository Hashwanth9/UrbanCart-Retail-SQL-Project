# UrbanCart Retail India – SQL Data Warehousing & ETL Project

## Project Overview

This project demonstrates an end-to-end ETL pipeline using MySQL 8.0. It combines sales data from five different source systems, cleans and transforms the data, enriches it using dimension tables, and loads it into a centralized fact table for analysis.

## Source Systems

- Store Billing
- Website Orders
- Mobile App Sales
- Partner Marketplace
- Corporate Bulk Orders

## Technologies Used

- MySQL 8.0
- MySQL Workbench
- SQL

## Key Concepts Implemented

- Database and table creation
- Data cleaning and transformation
- Stored procedures
- Common Table Expressions (CTEs)
- UNION ALL
- Joins
- Fact and dimension tables
- ETL pipeline automation
- Batch processing
- ETL execution logging
- Data validation

## ETL Workflow

1. Load data into raw tables.
2. Clean data from each source using stored procedures.
3. Combine data from all five sources.
4. Enrich the data using customer, product and store dimensions.
5. Load the processed records into the final fact table.
6. Record pipeline execution details in the ETL log.
7. Validate the final data.

## Final Results

- 5 source systems integrated.
- 10 sample records processed.
- 5 source-specific cleaning procedures implemented.
- Automated ETL pipeline created.
- Duplicate batch execution checked.
- Data quality validations completed.

## Database Tables

**Raw Tables:**
- `raw_store_billing`
- `raw_website_orders`
- `raw_mobile_app_sales`
- `raw_partner_marketplace`
- `raw_corporate_bulk_orders`

**Dimension Tables:**
- `dim_customers`
- `dim_products`
- `dim_stores`

**Staging Tables:**
- `stg_cleaned_orders`
- `stg_enriched_orders`

**Fact Table:**
- `fact_sales_summary`

**Log Table:**
- `etl_run_log`

## Objective

To build a centralized sales data warehouse that integrates multiple sales channels and supports business analysis through SQL.