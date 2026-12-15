
# Airline Data Platform

End-to-end data engineering project built with Databricks, PySpark, Spark SQL and Delta Lake.

## Project Overview

The project processes 570K+ airline flight records from the public U.S. Bureau of Transportation Statistics (BTS) dataset for September 2026.

It implements an ETL pipeline using Medallion Architecture to ingest, validate, transform and aggregate raw flight data into analytical datasets and interactive dashboards.

## Architecture

**Bronze → Silver → Gold**

- **Bronze:** Raw CSV ingestion, source metadata and initial data quality profiling.
- **Silver:** Data cleansing, schema standardization, type casting, anomaly flagging and validation.
- **Gold:** Business-level aggregations and KPIs for airline and airport performance.

## Technology Stack

- Databricks Free Edition
- PySpark
- Spark SQL
- Delta Lake
- Unity Catalog
- Databricks Jobs
- Databricks AI/BI Dashboards
- GitHub

## ETL Workflow

The pipeline consists of six notebooks executed sequentially using Databricks Jobs:

1. Bronze ingestion
2. Bronze data quality
3. Silver transformation
4. Silver validation
5. Gold analytics
6. Gold validation

## Data Quality

The pipeline includes checks for:
- Missing values in key business columns
- Potential duplicate flight records
- Invalid distance values
- Date range consistency
- Extreme flight delays
- Record count consistency across layers

Potentially extreme delays are flagged, not automatically removed.

## Gold Analytical Tables

| Table | Purpose |
|---|---|
| airline_performance_gold | Airline-level operational KPIs |
| airport_performance_gold | Airport traffic and delay metrics |
| daily_flight_performance_gold | Daily flight performance trends |

## Dashboard

An interactive Databricks AI/BI Dashboard presents:

- Total flight volume
- On-time arrival rate
- Cancellation rate
- Average arrival delay
- Airline punctuality comparison
- Daily arrival delay trends
- Top 10 airports by departures
- Top 10 airports by average arrival delay

## Project Results

- 570,266 flight records processed
- 12 airlines analyzed
- 353 airports analyzed
- 30 daily performance records created
- Six notebook tasks successfully executed through Databricks Jobs
- Three analytical Gold tables created and validated

## Repository Structure

```text
airline-data-platform/
├── notebooks/
│   ├── 01_bronze_ingestion.py
│   ├── 02_bronze_data_quality.sql
│   ├── 03_silver_transformation.py
│   ├── 04_silver_validation.sql
│   ├── 05_gold_analytics.sql
│   ├── 06_gold_validation.sql
│   └── README.md
├── docs/
├── README.md
├── LICENSE
└── .gitignore
```

