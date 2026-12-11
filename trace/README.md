# SQL Trace and TKPROF Evidence

Phase VI requires two different transactions to be traced, formatted with TKPROF, and compared. Store the original trace files and formatted TKPROF outputs here.

## Suggested procedure (Windows / Oracle 21c)

1. Connect to the project PDB as the test user and identify the session.
2. Enable trace for transaction A:
   ```sql
   ALTER SESSION SET tracefile_identifier = 'TRAFFIC_A';
   EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);
   ```
3. Run one representative read-heavy transaction (for example, the agency summary query and ticket report query).
4. Disable tracing:
   ```sql
   EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;
   ```
5. Repeat with a materially different transaction using identifier `TRAFFIC_B` (for example, a multi-table ticket/penalty lookup).
6. Locate each trace file from Oracle's diagnostic trace directory. A DBA can query:
   ```sql
   SELECT VALUE FROM V$DIAG_INFO WHERE NAME = 'Diag Trace';
   SELECT VALUE FROM V$DIAG_INFO WHERE NAME = 'Default Trace File';
   ```
7. In Windows Command Prompt, run TKPROF for each trace file:
   ```text
   tkprof traffic_a.trc transaction_a_tkprof.txt sort=exeela,fchela,prsela sys=no
   tkprof traffic_b.trc transaction_b_tkprof.txt sort=exeela,fchela,prsela sys=no
   ```
8. Compare parse, execute and fetch counts, CPU time and elapsed time. Explain which transaction is more expensive and what index/query change is justified by the evidence.

## Files to commit

- `transaction_a.trc` and `transaction_b.trc` (if permitted by course submission policy)
- `transaction_a_tkprof.txt` and `transaction_b_tkprof.txt`
- `comparison.md` with measured figures and conclusions

**Status:** Pending execution on the user's Oracle installation. No trace files or performance results are fabricated. Access to V$DIAG_INFO and the trace directory may require DBA assistance.
