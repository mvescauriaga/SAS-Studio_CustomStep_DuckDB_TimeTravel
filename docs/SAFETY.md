# Safety and known limitations

This is a static review of the supplied v1.4.0 custom step, not a certification or a live execution test.

## Credentials and public sharing

- The export contains blank client ID and client secret defaults. The packaged copy generalises author metadata, blanks the environment-specific REST endpoint default and generalises endpoint/client-ID UI examples. The SAS template remains identical to the supplied asset.
- SAS Studio can save inputs in a flow and echo generated `%LET` values before the custom template suppresses macro tracing. Do not treat masking inside the template as secret protection.
- The template removes selected credential macro variables, but its DuckDB secret and attached catalog can persist in the Compute session. It does not explicitly drop the secret or detach the catalog. A prior alias may be reused because the code uses `ATTACH IF NOT EXISTS`. Use isolated sessions and appropriate secret lifecycle controls.
- The template attempts to suppress tracing during the attach; it does not guarantee sanitisation of every SAS, HTTP, DuckDB, server or platform log. Inspect only redacted logs. Prefer TLS and restricted credentials.
- Existing-library read-only mode can avoid entering UI credentials. The supplied activation Rollback mode still requires UI REST credentials; production deployment needs an approved secure mechanism and code review.

## Activation and output

- Rollback changes shared table state by moving `main`; it is not a read-only action. Concurrent writers and dependent jobs can be affected. If current-snapshot lookup succeeds, the step adds an optimistic concurrency condition; if lookup fails, it can submit the update without that condition.
- When REST cannot identify the current snapshot, the code substitutes the highest sequence number. After rollback this can mislabel current state and incorrectly skip an activation to that sequence. Verify the main reference independently.
- Rollback preserves existing data snapshots only while retained by Iceberg. Catalog-specific rules and permissions can restrict which reference changes are allowed.
- Overwrite stages a complete historical state and attempts a transaction. Validate atomicity, snapshot count, schema compatibility, commit support and resource cost on the actual platform; the UI's two-snapshot wording is not a verified guarantee. The source does not check every operation's return code individually.
- Recreate drops the original table and creates a new table; the selected snapshot ID is then generally invalid for the new table. The optional output query still uses that old ID, and may fail after the destructive operation has succeeded. The original schema metadata/properties and permissions may not be preserved. Avoid this mode.
- Preview is read-only with respect to the source, but optional output materialises all rows. The output is an additional physical copy and can contain sensitive historical records.
- Row counts for all snapshots can be expensive. Test resource consumption, particularly on large tables.
- The code uses simple unquoted identifiers (letters/underscore followed by word characters), integer sequence numbers and a restricted endpoint format. It does not provide a timestamp selector in the UI.
- Post-processing accepts executable SAS code. Its default includes dropping a CAS table; review/replace it. The internal success flag does not check every query result, so validate outputs before subsequent writes.
- Snapshot retention, storage lifecycle rules and catalog/file access must be aligned. Time travel is not a backup or disaster recovery substitute.

## Deployment boundary

Only the supplied export and its source were reviewed. No live SAS Studio import, SAS Compute execution, DuckDB extension load, REST authentication, catalog modification, CAS load or performance test was performed here. Do not interpret this repository as production-ready or as an official SAS support statement.
