# Airline Operations Dashboard

Interactive dashboard developed using Databricks AI/BI Dashboards.

Reporting period: September 2026.

## 1. Airline Performance

This page provides an overview of airline operational performance.

### Key Performance Indicators

| KPI | Description |
|---|---|
| Total Flights | Total number of flight records |
| On-time Arrival Rate | Percentage of flights arriving on time |
| Cancellation Rate | Percentage of cancelled flights |
| Average Arrival Delay | Average arrival delay in minutes |

### Visualizations

- On-time Arrival Rate by Airline
- Daily Average Arrival Delay

## 2. Airport Performance

This page compares airport traffic and arrival delays.

### Visualizations

- Top 10 Airports by Departures
- Top 10 Airports by Average Arrival Delay

The arrival delay ranking includes airports with at least 1,000 arrivals to ensure a more meaningful comparison.

## 3. Data Sources

The dashboard uses three Gold Delta tables:

- `airline_performance_gold`
- `airport_performance_gold`
- `daily_flight_performance_gold`

It also uses two dashboard-level SQL datasets derived from `airport_performance_gold`:

- `top10_airport_departures`
- `top10_airport_delay`


## 4. Business Insights

The dashboard enables analysis of:

- Airline punctuality and operational performance
- Flight cancellation rates
- Daily arrival delay patterns
- Airport traffic volumes
- Airports experiencing the highest average arrival delays

## 5. Dashboard Screenshots

### Airline Performance

![Airline Performance](airline-performance.png)

### Airport Performance

![Airport Performance](airport-performance.png)
