-- Databricks notebook source
-- Compare Bronze and Silver record counts to verify data preservation.

SELECT
    (SELECT COUNT(*) FROM workspace.airline.flights_bronze) AS bronze_records,
    (SELECT COUNT(*) FROM workspace.airline.flights_silver) AS silver_records;

-- COMMAND ----------

-- Check missing values in the main business columns.

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN FlightDate IS NULL THEN 1 ELSE 0 END) AS missing_flight_date,
    SUM(CASE WHEN Reporting_Airline IS NULL THEN 1 ELSE 0 END) AS missing_airline,
    SUM(CASE WHEN Origin IS NULL THEN 1 ELSE 0 END) AS missing_origin,
    SUM(CASE WHEN Dest IS NULL THEN 1 ELSE 0 END) AS missing_destination,
    SUM(CASE WHEN ArrDelay IS NULL THEN 1 ELSE 0 END) AS missing_arr_delay,
    SUM(CASE WHEN DepDelay IS NULL THEN 1 ELSE 0 END) AS missing_dep_delay
FROM workspace.airline.flights_silver;

-- COMMAND ----------

-- Validate the distribution of potentially extreme flight delays.

SELECT
    is_extreme_delay,
    COUNT(*) AS number_of_flights
FROM workspace.airline.flights_silver
GROUP BY is_extreme_delay
ORDER BY is_extreme_delay;

-- COMMAND ----------

-- Verify flight status values and inspect the Silver table schema.

SELECT
    Cancelled,
    Diverted,
    COUNT(*) AS number_of_flights
FROM workspace.airline.flights_silver
GROUP BY Cancelled, Diverted
ORDER BY number_of_flights DESC;

-- COMMAND ----------

-- Inspect the Silver table structure and data types.

DESCRIBE TABLE workspace.airline.flights_silver;