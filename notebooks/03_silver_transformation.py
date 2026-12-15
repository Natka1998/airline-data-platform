# Databricks notebook source

# Clean and transform Bronze data to create the Silver layer.

from pyspark.sql.functions import col, when

# Load data from the Bronze layer
bronze_df = spark.table("workspace.airline.flights_bronze")

# Remove columns confirmed to contain only NULL values
columns_to_drop = [
    "Div3WheelsOff",
    "_c109",
    "Div4Airport", "Div4AirportID", "Div4AirportSeqID",
    "Div4WheelsOn", "Div4TotalGTime", "Div4LongestGTime",
    "Div4WheelsOff", "Div4TailNum",
    "Div5Airport", "Div5AirportID", "Div5AirportSeqID",
    "Div5WheelsOn", "Div5TotalGTime", "Div5LongestGTime",
    "Div5WheelsOff", "Div5TailNum"
]

silver_df = bronze_df.drop(*columns_to_drop)

# Convert flight status columns from double to integer
silver_df = (
    silver_df
    .withColumn("Cancelled", col("Cancelled").cast("integer"))
    .withColumn("Diverted", col("Diverted").cast("integer"))
)

# Flag potentially extreme flight delays without removing records
silver_df = silver_df.withColumn(
    "is_extreme_delay",
    when(
        (col("ArrDelay") < -1440) |
        (col("ArrDelay") > 1440) |
        (col("DepDelay") < -1440) |
        (col("DepDelay") > 1440),
        1
    ).otherwise(0)
)

# Save the transformed data as a Delta table
(
    silver_df.write
    .format("delta")
    .mode("overwrite")
    .saveAsTable("workspace.airline.flights_silver")
)

print("Silver table created successfully!")
print("Number of records:", silver_df.count())
