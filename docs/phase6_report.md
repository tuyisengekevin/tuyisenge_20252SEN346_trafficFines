# Phase VI Report — Advanced Programming and Auditing

**Student:** TUYISENGE Kevin | **ID:** 20252SEN346 | **Group:** I  
**Project:** Parking Violations Analytics and Fine Management System  
**PDB:** `I_20252SEN346_KEVIN_PARK_DB`  
**Schema:** `KEVIN_ADMIN`

**Final evidence report:** [phase6_report.pdf](phase6_report.pdf)  
**Test matrix and limitations:** [Phase VI test results](../tests/phase6_test_results.md)

## 1. Policy and holiday calendar

The Phase VI policy is implemented through a date-checking function and DML triggers. The `HOLIDAYS` table stores registered holiday dates. The function accepts a date parameter, allowing weekday, weekend and holiday logic to be tested without changing the database server clock. A maintenance procedure calculates the upcoming month and lists its registered holidays. The January 2027 check returned two entries: January 1 and January 18.

The triggers evaluate the database server date. A live weekday UPDATE attempt on Monday, December 14, 2026 was rejected with ORA-20104. The function-level date tests passed. A successful live weekend INSERT has not yet been demonstrated, so weekend trigger behavior remains an outstanding test.

## 2. Simple and compound triggers

Six simple statement-level triggers protect reference and penalty tables. A compound trigger protects `PARKING_TICKET`, combining statement-level enforcement/auditing with row-level affected-ticket counting. All seven Phase VI triggers were compiled and verified as ENABLED in the project PDB.

## 3. Audit logging of denied actions

The `DML_AUDIT_LOG` table stores audit information including the database user, date, target table, operation and result. `PRC_WRITE_AUDIT_LOG` uses `PRAGMA AUTONOMOUS_TRANSACTION` so an audit record can commit independently of the DML statement that is rejected. The evidence includes both ALLOWED and DENIED audit records and the audit entry corresponding to the rejected weekday UPDATE.

## 4. Performance tracing and TKPROF

Two different transactions were analyzed using SQL Trace and TKPROF. Both transactions were captured in the same original trace file, `trace/oracle_ora_3908.trc`, and formatted reports were saved separately as `transaction1_report.txt` and `transaction2_report.txt`. These are two report files, not two independently captured trace files.

- **Transaction 1 — ticket lookup:** one row returned; the plan used a primary-key unique index lookup followed by table access by rowid. TKPROF showed 3 consistent gets and no physical disk reads. CPU and elapsed times rounded to 0.00 seconds.
- **Transaction 2 — agency aggregate:** 29 agency rows returned. TKPROF showed approximately 0.02 seconds CPU, 0.07 seconds elapsed, 1,006 consistent gets, and a full scan of the 89,078-row `PARKING_TICKET` table as part of the aggregation plan.

The aggregate query required more work than the single-ticket lookup because it processed the ticket data to calculate agency totals. For a strict requirement of two independent trace captures, tracing should be repeated with separate session trace identifiers and separate trace files.

## 5. Access control

The `TRAFFIC_ANALYST_ROLE` role was created and its grants were inspected. The current evidence confirms role creation and privilege configuration. A separate non-DBA analyst account has not yet been used to demonstrate that direct DML against protected tables is denied. The `KEVIN_ADMIN` schema owner is an administrator and is not an appropriate account for that least-privilege test.

## 6. SQL injection and input validation

The injection-shaped input `271253522 OR 1=1` was supplied to a numeric conversion test. Oracle rejected it as invalid numeric input, and the test printed: `PASS: Malicious text rejected as invalid numeric input.` This demonstrates input validation for that test case. It should not be presented as a complete application-wide SQL injection assessment; parameterized SQL and avoiding concatenation of untrusted input remain essential practices.

## 7. Testing and evidence

The repository contains the original trace file, both TKPROF reports, screenshots of trigger status, date-function tests, audit records, weekday rejection, role grants and input validation. The detailed test matrix identifies what was demonstrated and what remains outstanding.

## 8. Feedback and improvements

**What worked well:** The trigger inventory, audit logging, date-function checks and performance reports provide concrete evidence of the Phase VI implementation. The autonomous audit writer allows a rejected DML attempt to be recorded independently.

**What was difficult:** The trace captures for the two transactions were not isolated into separate trace files. The live trigger's weekend allowance and the restricted-user access denial also need dedicated demonstrations.

**What I would improve:** Capture each performance transaction in its own trace session, add a dedicated least-privilege test account, and complete the live weekend and holiday DML tests in a safe test environment.

## 9. Evidence locations

- Final PDF report: `docs/phase6_report.pdf`
- Screenshots: `screenshots/phase6/`
- Original trace and TKPROF reports: `trace/`
- Test matrix: `tests/phase6_test_results.md`
