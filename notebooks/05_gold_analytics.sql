-- Databricks notebook source
-- Check the values and missing records in the arrival delay indicator.

SELECT
    ArrDel15,
    COUNT(*) AS number_of_flights
FROM workspace.airline.flights_silver
GROUP BY ArrDel15
ORDER BY ArrDel15;

-- COMMAND ----------


-- Calculate airline performance metrics and create the first Gold analytical table.

CREATE OR REPLACE TABLE workspace.airline.airline_performance_gold
USING DELTA
AS

SELECT
    Reporting_Airline AS airline,

    COUNT(*) AS total_flights,

    SUM(CASE
        WHEN Cancelled = 0 THEN 1 ELSE 0
    END) AS completed_flights,

    SUM(CASE
        WHEN Cancelled = 1 THEN 1 ELSE 0
    END) AS cancelled_flights,

    SUM(CASE
        WHEN Diverted = 1 THEN 1 ELSE 0
    END) AS diverted_flights,

    ROUND(AVG(ArrDelay), 2) AS avg_arrival_delay,

    ROUND(AVG(DepDelay), 2) AS avg_departure_delay,

    SUM(CASE
        WHEN ArrDel15 = 0 THEN 1 ELSE 0
    END) AS on_time_flights,

    ROUND(
        100.0 * SUM(CASE WHEN ArrDel15 = 0 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN ArrDel15 IS NOT NULL THEN 1 ELSE 0 END), 0),
        2
    ) AS on_time_rate

FROM workspace.airline.flights_silver

GROUP BY Reporting_Airline;


-- COMMAND ----------


-- Inspect the airline performance metrics stored in the Gold table.

SELECT *
FROM workspace.airline.airline_performance_gold
ORDER BY on_time_rate DESC;


-- COMMAND ----------


-- Validate airline performance metrics and check whether flight counts are consistent.

SELECT
    SUM(total_flights) AS total_flights,
    SUM(completed_flights) AS completed_flights,
    SUM(cancelled_flights) AS cancelled_flights,
    SUM(diverted_flights) AS diverted_flights,
    SUM(on_time_flights) AS on_time_flights
FROM workspace.airline.airline_performance_gold;


-- COMMAND ----------


-- Create airport performance metrics by combining departure and arrival statistics.

CREATE OR REPLACE TABLE workspace.airline.airport_performance_gold
USING DELTA
AS

WITH departures AS (
    SELECT
        Origin AS airport,
        OriginCityName AS city,
        COUNT(*) AS departure_flights,
        ROUND(AVG(DepDelay), 2) AS avg_departure_delay,
        SUM(CASE WHEN Cancelled = 1 THEN 1 ELSE 0 END) AS cancelled_departures,
        SUM(CASE WHEN Diverted = 1 THEN 1 ELSE 0 END) AS diverted_departures
    FROM workspace.airline.flights_silver
    GROUP BY Origin, OriginCityName
),

arrivals AS (
    SELECT
        Dest AS airport,
        DestCityName AS city,
        COUNT(*) AS arrival_flights,
        ROUND(AVG(ArrDelay), 2) AS avg_arrival_delay
    FROM workspace.airline.flights_silver
    GROUP BY Dest, DestCityName
)

SELECT
    d.airport,
    d.city,
    d.departure_flights,
    a.arrival_flights,
    d.avg_departure_delay,
    a.avg_arrival_delay,
    d.cancelled_departures,
    d.diverted_departures
FROM departures d
JOIN arrivals a
    ON d.airport = a.airport
    AND d.city = a.city;


-- COMMAND ----------

-- Display airports with the highest number of departures.

SELECT *
FROM workspace.airline.airport_performance_gold
ORDER BY departure_flights DESC
LIMIT 20;

-- COMMAND ----------

-- Compare departure and arrival counts in the Gold table with the Silver source.

SELECT
    (SELECT SUM(departure_flights)
     FROM workspace.airline.airport_performance_gold) AS gold_departures,

    (SELECT SUM(arrival_flights)
     FROM workspace.airline.airport_performance_gold) AS gold_arrivals,

    (SELECT COUNT(*)
     FROM workspace.airline.flights_silver) AS silver_records,

    (SELECT COUNT(DISTINCT Origin)
     FROM workspace.airline.flights_silver) AS distinct_origin_airports,

    (SELECT COUNT(DISTINCT Dest)
     FROM workspace.airline.flights_silver) AS distinct_destination_airports;

-- COMMAND ----------

-- Count the number of airports represented in the Gold table.

SELECT
    COUNT(*) AS airport_records,
    COUNT(DISTINCT airport) AS distinct_airports
FROM workspace.airline.airport_performance_gold;

-- COMMAND ----------


-- Create daily flight performance metrics for trend analysis and Power BI reporting.

CREATE OR REPLACE TABLE workspace.airline.daily_flight_performance_gold
USING DELTA
AS

SELECT
    FlightDate AS flight_date,

    COUNT(*) AS total_flights,

    SUM(CASE
        WHEN Cancelled = 1 THEN 1 ELSE 0
    END) AS cancelled_flights,

    SUM(CASE
        WHEN Diverted = 1 THEN 1 ELSE 0
    END) AS diverted_flights,

    ROUND(AVG(DepDelay), 2) AS avg_departure_delay,

    ROUND(AVG(ArrDelay), 2) AS avg_arrival_delay,

    SUM(CASE
        WHEN DepDel15 = 0 THEN 1 ELSE 0
    END) AS on_time_departures,

    SUM(CASE
        WHEN ArrDel15 = 0 THEN 1 ELSE 0
    END) AS on_time_arrivals,

    ROUND(
        100.0 * SUM(CASE WHEN ArrDel15 = 0 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN ArrDel15 IS NOT NULL THEN 1 ELSE 0 END), 0),
        2
    ) AS on_time_arrival_rate,

    ROUND(
        100.0 * SUM(CASE WHEN Cancelled = 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS cancellation_rate

FROM workspace.airline.flights_silver

GROUP BY FlightDate;


-- COMMAND ----------


-- Display daily flight performance metrics in chronological order.

SELECT *
FROM workspace.airline.daily_flight_performance_gold
ORDER BY flight_date;


-- COMMAND ----------

-- Validate daily flight metrics against the Silver layer.

SELECT
    COUNT(*) AS number_of_days,
    MIN(flight_date) AS first_flight_date,
    MAX(flight_date) AS last_flight_date,
    SUM(total_flights) AS total_flights,
    SUM(cancelled_flights) AS cancelled_flights,
    SUM(diverted_flights) AS diverted_flights
FROM workspace.airline.daily_flight_performance_gold;

-- SQL analytics and Gold layer aggregations.
