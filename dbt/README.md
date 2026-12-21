# dbt Transformations — Synthea Healthcare Analytics

This directory contains the **dbt Cloud** project responsible for transforming raw Synthea Electronic Health Record (EHR) tables from Databricks Bronze Delta tables into an analytics-ready Star Schema.

## Architecture & Schema Routing

Models are routed automatically to their target Unity Catalog schemas via `dbt_project.yml` and `macros/generate_schema_name.sql`:

| Layer | Folder | Unity Catalog Schema | Materialization | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Silver** | `models/staging/` | `silver` | `view` | Explicit key renaming (`snake_case`), timestamp parsing, decimal casting, and PII/PHI tagging |
| **Intermediate** | `models/intermediate/` | `intermediate` | `view` | Healthcare business logic (patient age at visit, length of stay, out-of-pocket costs, clinical encounter summaries) |
| **Gold** | `models/marts/` | `gold` | `table` | Dimensional Star Schema (`fct_*` and `dim_*`) with referential integrity and data quality tests |

## Environments

* **Development (`dev`):** Builds into `healthcare_analytics_dev` (`dbt_dev`, `silver`, `intermediate`, `gold`).
* **Production (`prod`):** Deploys from `main` into `healthcare_analytics_prod` (`silver`, `intermediate`, `gold`).
* **Sources:** Both environments read raw Bronze tables from `healthcare_analytics_dev.bronze`.

## Governance & Data Quality

* **PII / PHI Tagging:** Sensitive patient attributes (SSN, legal names, date of birth, addresses) are tagged via `databricks_tags` in `schema.yml` and synced directly to Unity Catalog.
* **Testing:** Automated `unique`, `not_null`, and `relationships` tests enforce grain and referential integrity across staging and mart models.
