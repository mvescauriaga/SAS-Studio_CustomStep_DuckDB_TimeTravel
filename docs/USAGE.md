# Installation and usage

[← Back to README](../README.md)

## 1. Install

Download the `.step` file and upload it through SAS Studio Explorer into an authorised SAS Content folder. Refresh the Steps pane, create a flow and add the custom step. Use the Time Travel tab to configure the node and run it. The exact menu names may vary by SAS Studio version.

## 2. Choose the connection mode

| Control | Example / description |
|---|---|
| Connection | `Step connects to Polaris` or `Use an existing DuckDB library` |
| Library (DuckDB libref) | `DKTT` (existing-library mode only; a plain DuckDB libref with catalog already attached in the same Compute session) |
| Catalog alias.namespace in DuckDB | `iceberg_catalog.demo` (alias and namespace, not the warehouse name unless they happen to match) |
| Table name | `loan_portfolio` (illustrative existing Iceberg table) |
| Polaris warehouse | `lakehouse` |
| Polaris REST endpoint | `https://polaris.example.com/api/catalog` (placeholder; supply approved endpoint, without trailing slash) |
| Client ID / client secret | Blank in distributed export; see safety guidance before use |
| OAuth scope | `PRINCIPAL_ROLE:ALL` is the supplied default; use an appropriately restricted principal/scope |
| Time zone | `Asia/Singapore` default; blank uses the SAS session time zone |

### A. Existing DuckDB library — recommended for read-only demonstrations

Use a plain DuckDB LIBNAME with the Iceberg extension loaded and the Polaris catalog already attached under the alias specified above. Provision that connection using an approved protected setup program in the same SAS Compute session. Native Iceberg LIBNAME connections do not serve as a substitute for this explicit SQL pass-through connection.

Leave REST fields blank for List and Preview if you do not need the true Current flag. Without REST metadata, the step assumes the highest sequence number is current; this can be wrong after rollback. Establish a trusted current snapshot separately.

### B. Step connects to Polaris

The step assigns `_TTDK`, obtains an OAuth token via the client credentials grant, installs/loads `iceberg`, creates a DuckDB Iceberg secret and attaches the warehouse with vended credentials. The alias comes from the first part of Catalog alias.namespace.

**Warning:** UI-entered secrets can be exposed in generated code/logs and saved flows. Use only authorised disposable demo credentials, on an isolated environment, until credential handling is redesigned. Start a fresh Compute session when changing catalog aliases/warehouses or credentials.

## 3. List available versions

Select **1. List available versions**. The optional row-count checkbox queries every retained snapshot (potentially expensive). Turn it off for large tables or long histories.

The step creates `WORK.TT_VERSIONS` and prints a subset of the history fields.

| Field | Meaning |
|---|---|
| `table_name` | Fully qualified Iceberg table name |
| `sequence_number` | Iceberg sequence number used by the UI |
| `snapshot_id` | Snapshot identifier, kept as character to preserve precision |
| `created_utc` | Commit datetime in UTC |
| `created_local` | Commit datetime converted to selected time zone |
| `is_current` | Main snapshot, if REST lookup succeeds; otherwise highest sequence number |
| `is_latest` | Highest sequence number among available snapshots |
| `manifest_list` | Manifest list reference |
| `row_count` | Optional count of rows for the snapshot |

After a reference change, Current and Latest written can differ. Neither field is a substitute for independent validation of catalog state.

## 4. Preview a version

Choose **2. Preview a version** and enter a `sequence_number` from the List result. The template resolves that sequence to its snapshot ID and runs DuckDB time-travel SQL. It compares historical/current row counts and prints up to the specified number of historical rows (default 10). The preview uses LIMIT without ORDER BY, so the displayed order is not guaranteed.

Illustration only:

| Sequence | Historical row count | Current | Latest |
|---:|---:|---|---|
| 1 | 1,000 | | |
| 2 | 1,100 | | |
| 3 | 1,150 | YES | YES |

Choose sequence 2 to inspect the 1,100-row state, without changing the active table.

## 5. Activate a version (optional; non-production only)

Select **3. Activate a version as the current table**, choose the sequence and method, and tick the confirmation checkbox.

- **Rollback:** uses the REST API to update the main branch reference. Requires REST credentials and sufficient permission. If the current snapshot ID was obtained, the request includes an optimistic concurrency requirement. Retained snapshots may be revisited; verify actual current state from a fresh session.
- **Overwrite:** stages rows and attempts DELETE/INSERT in a DuckDB transaction. Do not rely on the UI claim of exactly two snapshots; verify actual engine/catalog behaviour. Schema differences can cause failures.
- **Recreate:** DROP followed by CREATE TABLE AS. Avoid; it is destructive and the original snapshot ID may no longer be queryable for the output stage.

Read [SAFETY.md](SAFETY.md) first. Do not use activation on a shared or production table without authorisation, tested recovery and a controlled maintenance process.

## 6. Optional output and CAS

Connect the output port or specify an authorised output table. List writes version history; Preview writes the full selected historical state (not just the preview rows); Activate attempts to write the selected snapshot state. In Recreate mode this can fail because the old snapshot no longer belongs to the table.

For an optional CAS workflow, first materialise Preview to `WORK.TT_SELECTED`, then use the [CAS example](../examples/cas_post_processing.sas) as a SAS program downstream or as reviewed post-processing code. Create a separate CAS table rather than dropping or replacing a shared one.

The Post-processing tab executes arbitrary SAS code in the same Compute session when the step's internal success flag permits it. The shipped example references `dktt` / `polaris.demo.cars` and drops `CASUSER.cars`; it is disabled by default. Replace it with code suitable for your table. Do not assume macro references entered in the custom step UI will survive SAS Studio code generation unchanged.

## 7. Troubleshooting

| Symptom | Check |
|---|---|
| LIBNAME engine error | SAS/ACCESS DuckDB entitlement and deployment |
| Extension install/load fails | Approved extension binary, version compatibility, network/proxy policy |
| REST 401/403 | Principal, permissions, token scope, endpoint and storage delegation |
| Cannot attach catalog | Warehouse, alias, endpoint, credential vending, Compute connectivity |
| Snapshot not found | Correct table, sequence number, retention and metadata refresh |
| Current flag is wrong | REST current lookup failed or was omitted; highest sequence fallback |
| REST 409 | Concurrent update; stop and re-list/verify rather than blindly retry |
| Historical read fails | Snapshot or referenced files expired, unavailable or incompatible |

See the [validation checklist](VALIDATION.md) before distribution or use.
