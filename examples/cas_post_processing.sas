/* Optional downstream SAS program or reviewed Post-processing code.
   Prerequisites:
   - Preview action output is WORK.TT_SELECTED in this Compute session.
   - CAS is available, and the user has an authorised CASUSER caslib.
   - Choose a new CAS table name for each run; no REPLACE or DROP here.
   This example is not live-tested. */

cas ttcas;
caslib _all_ assign;

proc casutil;
   load data=work.tt_selected
      outcaslib="CASUSER"
      casout="TT_SELECTED_DEMO";
quit;

/* Optional: promote after review if shared access is explicitly needed.
   Leave commented unless authorised; ensure the target does not exist.
proc casutil;
   promote casdata="TT_SELECTED_DEMO"
      incaslib="CASUSER" outcaslib="CASUSER";
quit;
*/
