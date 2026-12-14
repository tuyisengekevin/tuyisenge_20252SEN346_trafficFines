# Phase VI Test Results

**PDB:** `I_20252SEN346_KEVIN_PARK_DB`  
**Schema:** `KEVIN_ADMIN`  
**Project:** Parking Violations Analytics and Fine Management System

## Results recorded from the Oracle work

| Test / requirement | Actual result | Evidence / qualification |
|---|---|---|
| Phase VI trigger compilation | Six simple triggers and the compound trigger on `PARKING_TICKET` were compiled and verified ENABLED. | `screenshots/phase6/phase6_trigger_inventory.png` |
| Holiday/date function | Weekday, weekend and holiday date logic was exercised using the function's date parameter. | `screenshots/phase6/holiday_policy_tests.png` |
| Upcoming-month holiday maintenance | Procedure identified January 2027 and displayed two registered holidays: January 1 and January 18. | Holiday test evidence |
| Weekday DML enforcement | A real UPDATE attempt on Monday, December 14, 2026 was rejected with ORA-20104. | `weekday_update_denied.png` |
| Audit of allowed and denied attempts | Audit log query showed both ALLOWED and DENIED records. | `audit_log_allowed_denied.png` |
| Audit after denied DML | The blocked weekday UPDATE had a corresponding audit entry. The audit writer uses an autonomous transaction so its record is independent of the caller's rollback. | `weekday_update_audit.png` |
| Least-privilege role setup | `TRAFFIC_ANALYST_ROLE` was created and its granted privileges were inspected. | `analyst_role_privileges.png`; a separate restricted-user denial test remains outstanding. |
| SQL injection-shaped input | Input `271253522 OR 1=1` was rejected during numeric conversion; the test printed PASS. This demonstrates input validation, not a complete application-wide injection assessment. | `sql_injection_input_validation.png` |
| SQL Trace and TKPROF | Two different transactions were analyzed and TKPROF reports were generated. Both transactions were captured in the same original trace file, rather than isolated trace files. | `trace/oracle_ora_3908.trc`, both TKPROF reports, and screenshots |

## Performance observations

- **Transaction 1:** ticket lookup by ticket number; one row returned, with a primary-key unique index lookup followed by table access by rowid. TKPROF showed 3 consistent gets and no physical disk reads.
- **Transaction 2:** agency-level aggregate; 29 agency rows returned. TKPROF showed approximately 0.02 seconds CPU, 0.07 seconds elapsed, 1,006 consistent gets, and a full scan of the 89,078-row `PARKING_TICKET` table as part of the aggregation plan.
- The reports were produced from a shared trace session. Their figures should be interpreted as the SQL statement statistics, not as two independent trace-file captures.

## Remaining tests / limitations

1. Demonstrate a successful weekend INSERT through the live trigger. Function-level weekend testing is not a substitute for this live DML test.
2. Create or use a separate non-DBA analyst account, grant `TRAFFIC_ANALYST_ROLE`, and demonstrate that direct DML on protected tables is denied.
3. If the assignment requires two separate trace files, repeat tracing with separate session trace identifiers and produce one trace file per transaction.
4. If required by the lecturer's test checklist, explicitly test weekday INSERT and DELETE, holiday DML denial, and a denied attempt followed by a caller rollback.

Do not change the production database clock to manufacture weekend evidence. Use an isolated test PDB or run the live weekend test on an actual weekend.

## Evidence locations

- Screenshots: `screenshots/phase6/`
- Original trace and TKPROF reports: `trace/`
- Final PDF report: `docs/phase6_report.pdf`
