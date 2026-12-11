# 🕰️ Data Lakehouse - Time-Travel with SAS Viya/DuckDB

One of the coolest things I learned about the Data Lakehouse is the ability to do time travel or versioning of the data. So, I created (OK, I prompt-engineered) a custom step to demonstrate time-travelling within SAS Studio. 😉

Imagine revisiting your data exactly as it existed at the time of a financial decision — without keeping a complete physical copy for every version, rerunning your entire source-to-target pipeline or restoring from tapes.

Using SAS Viya, DuckDB, Apache Iceberg and Apache Polaris, this demonstration custom step lets you:

- 🕰️ List available snapshots and their commit times.
- 🔍 Preview a historical version with read-only SQL.
- ⏪ Activate a retained snapshot on a disposable test table (with explicit confirmation).
- 📊 Pass selected data to SAS Studio flows and optionally load it into CAS for analytics.

Why does it matter? 🛡️ Governance and compliance, 🔄 recovery, 🔍 root cause analysis, 🤖 model reproducibility, 📊 point-in-time analytics, 💰 storage efficiency and ⚡ operational agility.

Multiple data versions, without multiple full data copies — enabled by metadata-driven snapshots and file reuse.

Download the custom step and explore the usage guide in this repository. Start with List and Preview. This is a demonstration prototype; historical access depends on snapshot retention, and activation changes the active table. Review the credential-handling and safety notes before use.

#SASViya #SASStudio #DuckDB #ApacheIceberg #ApachePolaris #DataLakehouse #TimeTravel #DataGovernance #OpenData #AI
