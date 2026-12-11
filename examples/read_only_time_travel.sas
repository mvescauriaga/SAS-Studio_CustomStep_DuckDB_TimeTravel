/* Read-only example, not a standalone connection setup.
   Prerequisite: DKTT is an assigned plain DUCKDB libref with an Iceberg
   REST catalog attached as iceberg_catalog in this same Compute session.
   Replace identifiers with your authorised demo table. No credentials here. */

proc sql;
   connect using dktt;

   /* Discover sequence numbers and exact snapshot identifiers. */
   select * from connection to dktt (
      SELECT sequence_number,
             CAST(snapshot_id AS VARCHAR) AS snapshot_id,
             timestamp_ms
      FROM iceberg_snapshots('iceberg_catalog.demo.loan_portfolio')
      ORDER BY sequence_number
   );

   disconnect from dktt;
quit;

/* After listing, replace the illustrative snapshot ID below with the
   actual ID (integer literal, not a SAS numeric variable). Uncomment
   the block only after verifying the ID and table. */

/*
proc sql;
   connect using dktt;
   select * from connection to dktt (
      SELECT *
      FROM iceberg_catalog.demo.loan_portfolio
      AT (VERSION => 1234567890123456789)
      LIMIT 10
   );
   disconnect from dktt;
quit;
*/
