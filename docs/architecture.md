
# Data Platform Architecture

## 1. Architecture Overview

The project follows the Medallion Architecture pattern, organizing data into three layers: Bronze, Silver and Gold.

```mermaid
flowchart TD
    A["BTS CSV Dataset<br/>September 2026"] --> B["01 Bronze Ingestion<br/>Databricks + PySpark"]
    B --> C[("Bronze Delta Table<br/>flights_bronze")]
    C --> D["02 Bronze Data Quality<br/>SQL profiling"]
    D --> E["03 Silver Transformation<br/>PySpark"]
    E --> F[("Silver Delta Table<br/>flights_silver")]
    F --> G["04 Silver Validation<br/>SQL checks"]
    G --> H["05 Gold Analytics<br/>Spark SQL"]
    H --> I[("airline_performance_gold")]
    H --> J[("airport_performance_gold")]
    H --> K[("daily_flight_performance_gold")]
    I --> L["06 Gold Validation"]
    J --> L
    K --> L
    L --> M["Databricks AI/BI Dashboard"]
```

## 2. Data Source and Ingestion

Source: Public U.S. Bureau of Transportation Statistics (BTS) flight dataset.

- Input format: CSV
- Reporting period: September 2026
- Records ingested: 570,266
- Storage: Databricks Unity Catalog Volume
- Initial storage format: Delta Lake

The ingestion process adds metadata columns:
- `_source_file`
- `_ingested_at`

## 3. Bronze Layer – Raw Data

Table: `workspace.airline.flights_bronze`

The Bronze layer stores source data with ingestion metadata.

Data profiling and quality checks include:
- Missing values in key business columns
- Negative flight distances
- Potential duplicate flight records
- Date range validation
- Extreme delay identification

## 4. Silver Layer – Data Transformation

Table: `workspace.airline.flights_silver`

Transformations include:
- Removal of confirmed empty columns
- Removal of unnecessary empty CSV columns
- Standardization of selected data types
- Conversion of cancellation and diversion indicators to integers
- Identification of extreme delays using a flag

Extreme delays are flagged, not automatically removed.

## 5. Gold Layer – Business Analytics

Three analytical Delta tables are created using Spark SQL.

| Table | Description |
|---|---|
| `airline_performance_gold` | Airline-level operational KPIs |
| `airport_performance_gold` | Airport traffic and delay metrics |
| `daily_flight_performance_gold` | Daily flight performance |

The Gold layer supports reporting and dashboard visualization.

## 6. Pipeline Orchestration

The six notebook tasks are orchestrated sequentially using Databricks Jobs.

1. `bronze_ingestion`
2. `bronze_data_quality`
3. `silver_transformation`
4. `silver_validation`
5. `gold_analytics`
6. `gold_validation`

Each task is configured to run after the successful completion of its preceding task.

The complete workflow was successfully executed in Databricks.

## 7. Data Validation

Validation is performed at each Medallion layer.

Key results:
- Bronze records: 570,266
- Silver records: 570,266
- Gold daily records: 30
- Distinct airports: 353
- Airlines analyzed: 12

Data quality checks are implemented as SQL queries. They provide validation results; they do not currently implement automated rule-based pipeline failure conditions.

## 8. Reporting Layer

An interactive Databricks AI/BI Dashboard presents two analytical views:

### Airline Performance
- Total flight volume
- On-time arrival rate
- Cancellation rate
- Average arrival delay
- Airline punctuality comparison
- Daily arrival delay trends

### Airport Performance
- Top 10 airports by departures
- Top 10 airports by average arrival delay

The dashboard uses analytical datasets from the Gold layer.
