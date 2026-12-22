# End-to-End Healthcare Analytics Pipeline (Synthea)

An end-to-end modern data engineering and analytics pipeline processing synthetic Electronic Health Record (EHR) data using **Databricks (Unity Catalog & Delta Lake)**, **PySpark**, **dbt Cloud**, and **Power BI**.

---

## Architecture Overview

This project implements a **4-Tier Medallion Architecture** inside Databricks Unity Catalog (`health_analytics`):

1. **Bronze (`health_analytics.bronze`):** Raw Synthea CSVs uploaded to a Unity Catalog Volume and ingested via PySpark into Delta tables (`raw_*`).
2. **Silver (`health_analytics.silver`):** dbt staging views (`stg_*`) handling explicit key naming, timestamp parsing, and decimal type casting.
3. **Intermediate (`health_analytics.intermediate`):** dbt business logic models (`int_*`) computing patient age at encounter, length of stay, out-of-pocket costs, and clinical encounter summaries.
4. **Gold (`health_analytics.gold`):** Dimensional Star Schema (`fct_*` and `dim_*`) powering executive BI dashboards.

![4-Tier Medallion Architecture](assets/4-tier_medallion_architecture_diagram.png)

---

## Tech Stack
* **Data Platform:** Databricks Free Edition (Serverless Compute, Unity Catalog, Delta Lake)
* **Ingestion:** Python / PySpark
* **Transformation & Testing:** dbt Cloud
* **BI & Visualization:** Power BI Desktop (Import Mode)
* **Project Management:** GitHub Projects (Kanban)

---

## Repository Structure
```text
synthea-health-analytics/
├── assets/          # Architecture diagrams and dashboard screenshots
├── ingestion/       # PySpark scripts for Unity Catalog Volume -> Bronze Delta ingestion
├── dbt/             # dbt Cloud project (models/staging, intermediate, marts)
├── powerbi/         # Power BI (.pbix) executive dashboard
├── .gitignore       # Excludes raw data, dbt build artifacts, and local caches
└── README.md        # Living project documentation
```

---

## Project Roadmap & Progress
- [x] **Milestone 0:** Repository initialization & Kanban roadmap (`Issue #0`)
- [x] **Milestone 1:** Unity Catalog setup, PySpark Bronze ingestion & dbt Cloud connection (`Issues #1–#4`)
- [ ] **Milestone 2:** Silver, Intermediate & Gold Star Schema dbt models + data quality tests (`Issues #7–#10`)
- [ ] **Milestone 3:** Power BI executive dashboard & final documentation (`Issues #11–#13`)
