-- Databricks notebook source
-- Check missing values in the main business columns.

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN FlightDate IS NULL THEN 1 ELSE 0 END) AS missing_flight_date,
    SUM(CASE WHEN Reporting_Airline IS NULL THEN 1 ELSE 0 END) AS missing_airline,
    SUM(CASE WHEN Origin IS NULL THEN 1 ELSE 0 END) AS missing_origin,
    SUM(CASE WHEN Dest IS NULL THEN 1 ELSE 0 END) AS missing_destination,
    SUM(CASE WHEN ArrDelay IS NULL THEN 1 ELSE 0 END) AS missing_arr_delay,
    SUM(CASE WHEN DepDelay IS NULL THEN 1 ELSE 0 END) AS missing_dep_delay
FROM workspace.airline.flights_bronze;

-- COMMAND ----------

-- Analyze flight cancellation and diversion statuses.

SELECT
    Cancelled,
    Diverted,
    COUNT(*) AS number_of_flights
FROM workspace.airline.flights_bronze
GROUP BY Cancelled, Diverted
ORDER BY number_of_flights DESC;

-- COMMAND ----------

-- Analyze flight distance statistics.

SELECT
    MIN(Distance) AS min_distance,
    MAX(Distance) AS max_distance,
    AVG(Distance) AS avg_distance,
    COUNT(*) AS total_records
FROM workspace.airline.flights_bronze;

-- COMMAND ----------

-- Identify records with negative flight distance.

SELECT *
FROM workspace.airline.flights_bronze
WHERE Distance < 0;

-- COMMAND ----------

-- Identify potential duplicate flights based on business key columns.

SELECT
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    Origin,
    Dest,
    COUNT(*) AS number_of_occurrences
FROM workspace.airline.flights_bronze
GROUP BY
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    Origin,
    Dest
HAVING COUNT(*) > 1
ORDER BY number_of_occurrences DESC;

-- COMMAND ----------

-- Verify that all flight records belong to September 2026.

SELECT
    MIN(FlightDate) AS earliest_flight_date,
    MAX(FlightDate) AS latest_flight_date,
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN FlightDate < '2026-09-01'
              OR FlightDate >= '2026-10-01'
            THEN 1
            ELSE 0
        END
    ) AS records_outside_september
FROM workspace.airline.flights_bronze;

-- COMMAND ----------

-- Identify potentially extreme departure and arrival delays.

SELECT
    COUNT(*) AS total_records,
    SUM(CASE
        WHEN ArrDelay < -1440 OR ArrDelay > 1440
        THEN 1 ELSE 0
    END) AS suspicious_arr_delay,
    SUM(CASE
        WHEN DepDelay < -1440 OR DepDelay > 1440
        THEN 1 ELSE 0
    END) AS suspicious_dep_delay
FROM workspace.airline.flights_bronze;

-- COMMAND ----------

-- Check whether all Div4 and Div5 columns contain only NULL values.

SELECT
    COUNT(Div4Airport) AS div4_airport,
    COUNT(Div4AirportID) AS div4_airport_id,
    COUNT(Div4AirportSeqID) AS div4_airport_seq_id,
    COUNT(Div4WheelsOn) AS div4_wheels_on,
    COUNT(Div4TotalGTime) AS div4_total_gtime,
    COUNT(Div4LongestGTime) AS div4_longest_gtime,
    COUNT(Div4WheelsOff) AS div4_wheels_off,
    COUNT(Div4TailNum) AS div4_tail_num,
    COUNT(Div5Airport) AS div5_airport,
    COUNT(Div5AirportID) AS div5_airport_id,
    COUNT(Div5AirportSeqID) AS div5_airport_seq_id,
    COUNT(Div5WheelsOn) AS div5_wheels_on,
    COUNT(Div5TotalGTime) AS div5_total_gtime,
    COUNT(Div5LongestGTime) AS div5_longest_gtime,
    COUNT(Div5WheelsOff) AS div5_wheels_off,
    COUNT(Div5TailNum) AS div5_tail_num
FROM workspace.airline.flights_bronze;