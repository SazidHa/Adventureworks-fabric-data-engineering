# AdventureWorks Retail Data Engineering Platform

An end-to-end retail data engineering project built with **Microsoft Fabric, PySpark, Delta Lake, dbt, Fabric Warehouse, and Power BI**.

The project demonstrates a production-style data platform covering ingestion, Bronze–Silver–Gold transformation, incremental processing, data quality validation, dbt dimensional modelling, orchestration, monitoring, failure handling, and business intelligence reporting.

---

## Architecture

```text
AdventureWorks CSV Files
        │
        ▼
Microsoft Fabric Data Pipeline
        │
        ▼
┌─────────────────────────────┐
│ Bronze Lakehouse            │
│ Raw ingestion + metadata    │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ Silver Lakehouse            │
│ PySpark + Delta Lake        │
│ Cleaning & validation       │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ dbt Transformation Layer    │
│ Staging + tests + macros    │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ Fabric Warehouse — Gold     │
│ Dimensional data model      │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ Power BI                    │
│ Semantic model + dashboards │
└─────────────────────────────┘
```

The complete workflow is orchestrated through Microsoft Fabric pipelines with validation, audit logging, monitoring, and success/failure handling.

---

## Technology Stack

| Layer | Technology |
|---|---|
| Data Platform | Microsoft Fabric |
| Storage | OneLake, Fabric Lakehouse |
| Processing | PySpark, Python, SQL |
| Table Format | Delta Lake |
| Orchestration | Fabric Data Factory / Data Pipelines |
| Transformation | dbt |
| Gold Layer | Fabric Warehouse |
| Data Modelling | Star Schema |
| Data Quality | PySpark validation + dbt tests |
| Monitoring | Audit tables + monitoring notebooks |
| BI | Power BI, DAX |
| Version Control | Git, GitHub |

---

## Dataset

The project uses AdventureWorks retail data covering sales, customers, products, product hierarchies, territories, returns, and calendar data.

| Silver Table | Rows |
|---|---:|
| Sales | 56,046 |
| Customers | 18,148 |
| Products | 293 |
| Product Subcategories | 37 |
| Product Categories | 4 |
| Territories | 10 |
| Returns | 1,809 |
| Calendar | 912 |

Sales data spans multiple source files and is processed through a reusable ingestion and transformation workflow.

---

## Medallion Architecture

### Bronze Layer

The Bronze layer preserves source data while adding operational metadata for traceability.

Examples include:

- `source_file`
- `batch_id`
- `ingestion_timestamp`

Source-to-Bronze row-count reconciliation is performed to detect ingestion issues.

### Silver Layer

PySpark transformations create standardized Delta tables for:

- sales
- customers
- products
- product categories
- product subcategories
- territories
- returns
- calendar

The Silver layer includes schema standardization, datatype conversion, duplicate validation, null checks, referential integrity checks, numeric validation, and reconciliation.

### Gold Layer

dbt transforms trusted Silver data into analytics-ready dimensional models stored in the Fabric Warehouse.

---

## Incremental Processing

The project implements incremental sales processing using the composite business key:

```text
(order_number, order_line_item)
```

Historical and incremental sales loads were validated for idempotency and duplicate prevention.

A controlled MERGE test confirmed that an existing order line could be updated correctly without creating duplicate business keys.

A dbt incremental model also demonstrates timestamp-based incremental processing:

```sql
{% if is_incremental() %}

where ingestion_timestamp > (
    select max(ingestion_timestamp)
    from {{ this }}
)

{% endif %}
```

This allows subsequent runs to process only records newer than those already loaded.

---

## Data Quality Framework

A reusable PySpark data-quality framework validates the Silver layer before downstream processing.

Validation includes:

- duplicate business-key detection
- critical NULL checks
- referential integrity
- positive quantity checks
- non-negative financial values
- calendar continuity
- source-to-target reconciliation

A successful validation run executed:

**31 checks — 0 failures**

with the overall Silver quality gate passing.

![Data Quality Validation](docs/screenshots/04-data-quality-validation.png)

---

## dbt Transformation Layer

dbt provides modular SQL transformation, dependency management, testing, documentation, and reusable business logic.

### Staging Models

The staging layer contains:

```text
stg_sales
stg_customers
stg_products
stg_product_subcategories
stg_product_categories
stg_territories
stg_returns
stg_calendar
```

These models expose trusted Silver data to downstream dimensional models.

### Gold Models

The primary analytics models are:

```text
dim_customer
dim_product
dim_territory
dim_date
fct_sales
fct_returns
```

The resulting structure supports a star-schema semantic model for Power BI.

---

## dbt Testing

Generic dbt tests validate:

- `not_null`
- `unique`
- `relationships`

Relationship tests validate fact-to-dimension integrity for customer, product, territory, and date keys.

A custom singular test validates the sales business key:

```sql
select
    order_number,
    order_line_item,
    count(*) as record_count
from {{ ref('fct_sales') }}
group by
    order_number,
    order_line_item
having count(*) > 1
```

A passing test confirms that no duplicate `(order_number, order_line_item)` combinations exist.

![dbt Tests](docs/screenshots/05-dbt-tests.png)

---

## Reusable dbt Macro

Reusable business logic is implemented through a dbt macro:

```sql
{% macro calculate_revenue(quantity_column, price_column) %}

    cast(
        {{ quantity_column }} * {{ price_column }}
        as decimal(18, 2)
    )

{% endmacro %}
```

The sales fact model uses this macro to calculate revenue consistently.

---

## dbt Lineage

dbt manages model dependencies using `source()` and `ref()` relationships.

For example:

```text
silver_sales
     │
     ▼
stg_sales
     │
     ▼
fct_sales
     │
     ├── generic tests
     └── business-key uniqueness test
```

![dbt Lineage](docs/screenshots/06-dbt-lineage.png)

---

## Gold Warehouse

The Fabric Warehouse provides the serving layer for analytics and Power BI.

The production Gold model contains:

- `dim_customer`
- `dim_product`
- `dim_territory`
- `dim_date`
- `fct_sales`
- `fct_returns`

![Gold Warehouse](docs/screenshots/07-gold-warehouse.png)

---

## Pipeline Orchestration

The final Fabric pipeline orchestrates the workflow:

```text
run_silver_processing
        │
        ▼
run_dbt_gold
        │
        ▼
validate_gold
       / \
      /   \
 SUCCESS  FAILURE
    │       │
    ▼       ▼
log_success log_failure
```

This design ensures that Gold validation must succeed before the pipeline records a successful completion.

![Fabric Pipeline](docs/screenshots/01-fabric-pipeline.png)

### Successful Execution

The final validated execution completed:

- Silver processing
- dbt Gold transformation
- Gold validation
- success audit logging

![Pipeline Success](docs/screenshots/02-pipeline-success.png)

---

## Failure Handling

Failure handling was deliberately tested rather than relying only on successful executions.

A controlled failure demonstrated that the pipeline correctly routes unsuccessful validation to the failure-logging process.

![Pipeline Failure Handling](docs/screenshots/03-pipeline-failure-handling.png)

The project also retains audit evidence of a controlled missing-table failure, demonstrating that operational errors can be captured for troubleshooting.

---

## Audit Logging and Monitoring

Pipeline execution metadata is captured for operational visibility.

Audit information includes:

- run ID
- pipeline name
- activity name
- status
- start time
- end time
- rows processed
- error message

Monitoring notebooks provide a consolidated view of pipeline and data-quality health.

---

## Power BI Semantic Model

Power BI uses the Gold dimensional model.

Relationships include:

```text
dim_customer  1 ─── * fct_sales
dim_product   1 ─── * fct_sales
dim_territory 1 ─── * fct_sales
dim_date      1 ─── * fct_sales

dim_product   1 ─── * fct_returns
dim_territory 1 ─── * fct_returns
dim_date      1 ─── * fct_returns
```

There is intentionally no direct fact-to-fact relationship.

![Power BI Star Schema](docs/screenshots/08-Power-BI-star-schema-relationships.png)

---

## Power BI Measures

Core DAX measures include:

```DAX
Total Revenue =
SUM(fct_sales[revenue])

Total Cost =
SUM(fct_sales[cost])

Total Profit =
SUM(fct_sales[profit])

Profit Margin % =
DIVIDE([Total Profit], [Total Revenue], 0)

Total Sales Quantity =
SUM(fct_sales[order_quantity])

Total Return Quantity =
SUM(fct_returns[return_quantity])

Return Rate % =
DIVIDE([Total Return Quantity], [Total Sales Quantity], 0)
```

---

## Executive Dashboard

The Executive Overview provides KPIs and business trends across products, categories, territories, and time.

Key results from the completed model include approximately:

| KPI | Result |
|---|---:|
| Total Revenue | $24.91M |
| Total Profit | $10.46M |
| Profit Margin | 41.97% |
| Sales Quantity | ~84K |
| Return Rate | 2.17% |

![Power BI Executive Overview](docs/screenshots/09-Power-BI-Executive-Overview.png)

---

## Product & Returns Analysis

A second report page provides deeper analysis of product performance and returns, including:

- top products by revenue
- top products by profit
- returns by product
- sales and returns trends
- category filtering
- year filtering

![Product and Returns Analysis](docs/screenshots/10-Power-Bi-Product-Returns-Analysis.png)

---

## Repository Structure

```text
adventureworks-fabric-data-engineering/
│
├── README.md
│
├── notebooks/
│   ├── nb_01_source_exploration.ipynb
│   ├── nb_02_bronze_ingestion.ipynb
│   ├── nb_03_silver_transformations.ipynb
│   ├── nb_04_incremental_sales_loading.ipynb
│   ├── nb_05_audit_logging_and_control.ipynb
│   ├── nb_06_silver_dimension_transformations.ipynb
│   ├── nb_07_silver_returns_calendar.ipynb
│   ├── nb_08_data_quality_validation.ipynb
│   ├── nb_09_pipeline_processing.ipynb
│   ├── nb_10_monitoring.ipynb
│   ├── nb_13_dbt_incremental_validation.ipynb
│   ├── nb_13_gold_validation.ipynb
│   └── nb_14_pipeline_audit.ipynb
│
├── dbt/
│   ├── dbt_project.yml
│   ├── _app_sources.yml
│   ├── models/
│   │   ├── staging/
│   │   └── marts/
│   ├── macros/
│   └── tests/
│
└── docs/
    └── screenshots/
```

---

## Engineering Features Demonstrated

This project demonstrates practical implementation of:

- Microsoft Fabric Lakehouse architecture
- Bronze–Silver–Gold data engineering
- PySpark transformations
- Delta Lake tables
- incremental ingestion and MERGE logic
- idempotent pipeline processing
- reusable data-quality validation
- source-to-target reconciliation
- audit logging
- pipeline monitoring
- controlled failure handling
- dbt staging and dimensional modelling
- dbt generic and singular tests
- dbt macros and Jinja
- dbt incremental models
- Fabric Warehouse
- star-schema modelling
- Power BI semantic modelling
- DAX measures and dashboard development
- Git/GitHub version control

---

## Key Learning

The project was designed to go beyond a simple ETL demonstration by treating **data quality, idempotency, testing, monitoring, lineage, failure handling, dimensional modelling, and analytics consumption** as parts of the same end-to-end data engineering workflow.

It demonstrates how Microsoft Fabric can be used as an integrated platform while dbt provides modular SQL transformation, testing, and lineage between trusted Lakehouse data and analytics-ready Warehouse models.