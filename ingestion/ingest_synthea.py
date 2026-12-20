from pyspark.sql import SparkSession
from pyspark.sql import functions as F

# Initialize SparkSession (Connects to Databricks Serverless compute automatically)
spark = SparkSession.builder.appName("SyntheaBronzeIngestion").getOrCreate()

# Configuration
catalog = "healthcare_analytics_dev"
schema = "bronze"
volume_path = f"/Volumes/{catalog}/{schema}/raw_files"

tables = [
    "patients",
    "encounters",
    "conditions",
    "medications",
    "providers",
    "organizations"
    ]

def ingest_table(table_name: str) -> None:
    file_path = f"{volume_path}/{table_name}.csv"
    target_table = f"{catalog}.{schema}.raw_{table_name}"
    
    print(f"Reading {file_path} into {target_table} ...")                                  

    # Read all columns as strings
    df = (
        spark.read.format("csv")
        .option("header", "true")
        .option("inferSchema", "false")
        .option("escape", '"')
        .option("multiline", "true")
        .load(file_path)
    )

    # Append ingestion audit metadata
    df_bronze = (
        df.withColumn("_ingested_at", F.current_timestamp())
        .withColumn("_source_file", F.lit(f"{table_name}.csv"))
    )

    # Write as managed Delta tables (overwrite mode to allow re-runs without error or duplication)
    (
        df_bronze.write.format("delta")
        .mode("overwrite")
        .option("overwriteSchema", "true")
        .saveAsTable(target_table)
    )

    row_count = spark.table(target_table).count()
    print(f"Successfully loaded {row_count:,} into {target_table}\n")

# Execute ingestion
if __name__ == "__main__":
    print("Starting Synthea Bronze Ingestion ...\n")
    for table_name in tables:
        ingest_table(table_name)
    print("Synthea Bronze Ingestion completed successfully.")

