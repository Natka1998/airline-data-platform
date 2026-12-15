# Databricks notebook source

# Load raw airline flight data from the CSV file and save it as a Delta table in the Bronze layer.

from pyspark.sql.functions import col, current_timestamp

# Define the source file path
file_path = "/Volumes/workspace/airline/raw_files/flights_september_2026.csv"

# Read the CSV file into a Spark DataFrame
flights_df = (
    spark.read
    .option("header", "true")
    .option("inferSchema", "true")
    .csv(file_path)
)

# Add source file and ingestion timestamp metadata
bronze_df = (
    flights_df
    .withColumn("_source_file", col("_metadata.file_path"))
    .withColumn("_ingested_at", current_timestamp())
)

# Save the data as a Delta table in the Bronze layer
(
    bronze_df.write
    .format("delta")
    .mode("overwrite")
    .saveAsTable("workspace.airline.flights_bronze")
)

# Display ingestion results
print("Bronze table created successfully!")
print("Number of records:", bronze_df.count())
