# 🕰️ Data Lakehouse - Time-Travel with SAS Viya/DuckDB

![Custom step](https://img.shields.io/badge/SAS%20Studio-Custom%20Step-0068a8)
![Version](https://img.shields.io/badge/version-1.4.0-blue)
![Table format](https://img.shields.io/badge/Apache%20Iceberg-Polaris-475569)
![Status](https://img.shields.io/badge/status-demo%20%2F%20prototype-orange)

One of the coolest things I learned about the Data Lakehouse is the ability to do time travel — or versioning of the data. So, I created (OK, I prompt-engineered) a custom step to demonstrate time-travelling within SAS Studio. 😉

## 🕰️ What if your data could travel back in time?

Imagine being able to revisit your data exactly as it existed yesterday, last month, or at the time a financial decision was made — without maintaining complete physical copies of your datasets for every version.

With **SAS Viya + DuckDB + an open Data Lakehouse**, time travel enables organisations to query retained historical data snapshots without a full source-to-target rerun or restoring data from tapes, unlocking powerful capabilities for data management, analytics and AI.

This custom step brings **Apache Iceberg time travel**, managed by **Apache Polaris**, directly into SAS Studio using the **SAS/ACCESS Interface to DuckDB** and the Iceberg REST API.

## Why does time travel matter?

| | Benefit | Business value |
|:--:|---|---|
| 🛡️ | **Data Governance & Compliance** | Retrieve historical data to support regulatory reporting and audits. |
| 🔄 | **Data Recovery** | Retrieve previous data states following accidental updates or deletions. |
| 🔍 | **Root Cause Analysis** | Compare historical snapshots to investigate discrepancies and quality issues. |
| 🤖 | **AI & ML Reproducibility** | Recreate historical training inputs for validation, backtesting and reproducibility. |
| 📊 | **Point-in-Time Analytics** | Reproduce historical business and financial reports using retained data available at the relevant time. |
| 💰 | **Storage & Cost Efficiency** | Reuse unchanged data files across snapshots instead of retaining a complete copy for each version. |
| ⚡ | **Operational Agility** | Query retained historical snapshots with SQL without lengthy backup restoration or source-to-target reruns. |

> Time travel is not a replacement for backups, disaster recovery or long-term archives. Historical access requires retained snapshots and their referenced data files. Full analytical reproducibility also requires the relevant code, models, parameters and other inputs.

## What can this custom step do?

| Action | Function | Effect on source table |
|---|---|---|
| 1. List available versions | Display sequence number, snapshot ID, commit times (UTC and local), current/latest flags and optional row counts. | Read-only |
| 2. Preview a version | Compare historical/current row counts and display a configurable number of historical rows. | Read-only |
| 3. Activate a version | Make a selected historical state active using one of three methods. | **Writes to catalog/table** |
| Optional output | Materialise version history or selected data for downstream SAS Studio Flow nodes. | Writes output table |
| Post-processing | Run user-supplied SAS code after the step reports success, for example to load data into CAS. | Depends on user code |

### Activation methods

| Method | How it works | History / risk |
|---|---|---|
| **Rollback** (preferred for demo) | REST `set-snapshot-ref` moves the `main` reference to the chosen snapshot. | No full data copy and no new data snapshot from the reference change. Existing snapshots can remain accessible until expired. Changes shared active table state. |
| **Overwrite** | Stage historical rows, then DELETE and INSERT using DuckDB inside an attempted transaction. | Writes data and can create new snapshots. Actual commit behaviour depends on the engine/catalog; test before use. |
| **Recreate** | Stage rows, DROP the table and CREATE TABLE AS. | **Destructive:** original table history and potentially table properties/permissions are lost. Avoid outside disposable test tables. |

**Start with List and Preview.** This is a demonstration/prototype, not a production recovery utility. Read [Safety and known limitations](docs/SAFETY.md) before activating any version.

## Architecture

```mermaid
flowchart LR
    A["SAS Studio Flow<br/>Time-Travel custom step"] --> B["SAS Compute<br/>SAS/ACCESS to DuckDB"]
    B --> C["DuckDB Iceberg extension<br/>Explicit SQL pass-through"]
    C --> D["Apache Polaris<br/>Iceberg REST catalog"]
    C --> E["Object storage<br/>Iceberg metadata and Parquet files"]
    D -. "Catalog metadata / access delegation" .-> C
    A -. "PROC HTTP / OAuth / main reference update" .-> D
    B --> F["Optional SAS output table"]
    F --> G["Optional CAS / Visual Analytics"]
```

DuckDB is the query engine; Iceberg supplies the snapshot model; Polaris manages the catalog. The implementation does **not** use DuckLake, Delta Lake or Hudi.

### Multiple versions, not multiple full copies

Example of an append-only table:

```mermaid
flowchart TD
    V1["Snapshot 1 • 1,000 rows"] --> A["File A • 1,000 rows"]
    V2["Snapshot 2 • 1,100 rows"] --> A
    V2 --> B["File B • 100 rows"]
    V3["Snapshot 3 • 1,150 rows"] --> A
    V3 --> B
    V3 --> C["File C • 50 rows"]
```

Only 1,150 physical rows are stored in this simplified example, compared with 3,250 rows in three separate complete copies. This is illustrative, not a storage benchmark. Updates, deletes, compaction and maintenance may create additional files. Retained history consumes storage.

## 🚀 Quick start

### Prerequisites

- SAS Viya with SAS Studio custom step functionality (appropriate SAS Studio Analyst/Engineer entitlement).
- SAS/ACCESS Interface to DuckDB and an available compatible Iceberg extension with the required REST catalog, snapshot and SQL support.
- An existing Apache Polaris catalog, namespace and Iceberg table with retained snapshots.
- SAS Compute network access to the catalog, storage and approved extension installation source (or extension preinstalled); valid catalog/storage permissions.
- For activation, separately authorised table update permissions. CAS is optional for downstream analytics.

No exact minimum Viya, DuckDB extension or Polaris version has been established by this repository.

### Install and run

1. Download [`DataLake - Time-Travel.step`](DataLake%20-%20Time-Travel.step) (use **Download raw file** in GitHub).
2. In SAS Studio, open **Explorer**, navigate to an authorised **SAS Content** folder and upload the `.step` file.
3. Refresh the **Steps** pane if needed. Create/open a flow and add the custom step to the canvas.
4. Choose a connection mode and enter the catalog alias/namespace and table name.
5. Select **List available versions**, then click **Run**. Note the `sequence_number`.
6. Select **Preview a version**, enter that sequence number and run again.
7. Optionally connect an output table to the node for downstream analysis.

For step-by-step configuration, see [Installation and usage](docs/USAGE.md). For a read-only query example, see [`examples/read_only_time_travel.sas`](examples/read_only_time_travel.sas).

## 🔐 Credentials and operational safety

**Do not enter production secrets in the custom step's UI.** SAS Studio may save step inputs in flows and generate `%LET` statements that expose them in logs. The template masks some logging and removes some macro variables; this does not make it a secure credential vault. Use a pre-attached DuckDB library and approved protected credential handling for read-only use. The supplied rollback implementation requires REST credentials, so it should not be used with production secrets without redesign/review.

The built-in post-processing example includes a CAS table drop; it is disabled by default. Review or replace it before enabling.

See [Safety and known limitations](docs/SAFETY.md) and [Demo validation checklist](docs/VALIDATION.md).

## Repository contents

| File | Purpose |
|---|---|
| [`DataLake - Time-Travel.step`](DataLake%20-%20Time-Travel.step) | Importable SAS Studio custom step, v1.4.0 |
| [`docs/USAGE.md`](docs/USAGE.md) | Setup, controls, workflows and output schema |
| [`docs/SAFETY.md`](docs/SAFETY.md) | Credential risks, activation risks and static-review findings |
| [`docs/VALIDATION.md`](docs/VALIDATION.md) | Suggested test cases before sharing or deploying |
| [`examples/read_only_time_travel.sas`](examples/read_only_time_travel.sas) | Read-only pass-through example |
| [`examples/cas_post_processing.sas`](examples/cas_post_processing.sas) | Optional CAS loading example using a selected output |
| [`docs/ANNOUNCEMENT.md`](docs/ANNOUNCEMENT.md) | Suggested GitHub release or social announcement |
| [`CHANGELOG.md`](CHANGELOG.md) | Imported asset version and packaging notes |

## References

- [SAS Studio Custom Steps repository and installation guidance](https://github.com/sassoftware/sas-studio-custom-steps)
- [SAS + DuckDB: Querying Open File and Table Formats](https://communities.sas.com/t5/SAS-Communities-Library/SAS-DuckDB-Series-Querying-Open-File-and-Table-Formats/ta-p/987813)
- [DuckDB Iceberg functions and time travel](https://duckdb.org/docs/current/core_extensions/iceberg/reference)
- [DuckDB Iceberg REST catalogs](https://duckdb.org/docs/1.4/core_extensions/iceberg/iceberg_rest_catalogs)
- [Apache Polaris REST APIs](https://polaris.apache.org/guides/rest-api/)
- [Apache Iceberg snapshot maintenance](https://iceberg.apache.org/docs/latest/maintenance/)

## Status and licensing

Community demonstration / prototype, not an official SAS product or support commitment. The packaged step's SAS template is unchanged from the supplied v1.4.0 export (30 November 2026). Export author metadata and the default endpoint have been generalised for sharing. Static review only: the step has not been executed against a live Viya/Polaris environment as part of this packaging.

No open-source licence has been selected. Confirm ownership, employer publication policies and the intended licence before making this repository public.

**The future of data management is not just about accessing data faster — it is about accessing the right version of data at the right time.**
