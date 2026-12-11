# Demo validation checklist

Run against an isolated disposable Iceberg table with at least three known snapshots. Record actual SAS Viya release/cadence, SAS Studio version, DuckDB engine/extension version, Polaris version, storage type and test date. All checks below are **not run** as part of repository packaging.

| Test | Expected observation |
|---|---|
| Import `.step` | Custom step loads; Time Travel, Post-processing, About tabs appear |
| Existing DuckDB connection | Catalog attaches through approved setup; List succeeds without UI secrets |
| Own connection | Approved disposable credentials authenticate; catalog and storage access work |
| List without row counts | Correct sequence/snapshot IDs and commit times; IDs are not rounded |
| List with row counts | Counts match independently recorded test data |
| Preview | Historical rows/count match expected snapshot; source remains unchanged |
| Output | List exports history; Preview exports all selected rows to an authorised table |
| Invalid sequence | Error reported; no source mutation |
| Activate without confirmation | Operation rejected; no source mutation |
| Rollback on disposable table | Main reference changes; selected data visible from a fresh connection |
| Current vs Latest | Correct distinction after rollback with REST metadata |
| REST failure / concurrency | No unintended mutation; investigate fallback and conflict handling |
| Overwrite on disposable table | Verify exact results, schema, atomicity and actual new snapshots |
| Recreate | If intentionally tested, verify loss of history/properties and old-ID output failure |
| CAS example | Loads into a distinct authorised CAS target without overwriting shared data |
| Secret/log review | Verify UI-generated code, saved flow, SAS logs and session secrets; do not publish them |
| Retention | Expired snapshots are not presented as recoverable; backups remain available |

Do not run destructive tests on any production or shared table. Record findings and remediate issues before broader deployment.
