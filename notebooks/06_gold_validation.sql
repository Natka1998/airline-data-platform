-- Databricks notebook source
-- Compare airline performance metrics in Gold with the Silver source data.

SELECT
    COUNT(*) AS airline_records,

    SUM(total_flights) AS gold_total_flights,
    (SELECT COUNT(*)
     FROM workspace.airline.flights_silver) AS silver_total_flights,

    SUM(completed_flights) AS gold_completed_flights,
    (SELECT SUM(CASE WHEN Cancelled = 0 THEN 1 ELSE 0 END)
     FROM workspace.airline.flights_silver) AS silver_completed_flights,

    SUM(cancelled_flights) AS gold_cancelled_flights,
    (SELECT SUM(CASE WHEN Cancelled = 1 THEN 1 ELSE 0 END)
     FROM workspace.airline.flights_silver) AS silver_cancelled_flights,

    SUM(on_time_flights) AS gold_on_time_flights,
    (SELECT SUM(CASE WHEN ArrDel15 = 0 THEN 1 ELSE 0 END)
     FROM workspace.airline.flights_silver) AS silver_on_time_flights

FROM workspace.airline.airline_performance_gold;

-- COMMAND ----------

-- Compare airport departure and arrival metrics with the Silver source data.

SELECT
    (SELECT SUM(departure_flights)
     FROM workspace.airline.airport_performance_gold) AS gold_departures,

    (SELECT SUM(arrival_flights)
     FROM workspace.airline.airport_performance_gold) AS gold_arrivals,

    (SELECT COUNT(*)
     FROM workspace.airline.flights_silver) AS silver_records,

    (SELECT COUNT(DISTINCT airport)
     FROM workspace.airline.airport_performance_gold) AS gold_airports,

    (SELECT COUNT(DISTINCT Origin)
     FROM workspace.airline.flights_silver) AS silver_origin_airports,

    (SELECT COUNT(DISTINCT Dest)
     FROM workspace.airline.flights_silver) AS silver_destination_airports;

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