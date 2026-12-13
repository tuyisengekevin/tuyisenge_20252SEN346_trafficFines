# Phase V Test Results

**Project:** Parking Violations Analytics and Fine Management System  
**PDB:** `I_20252SEN346_KEVIN_PARK_DB`  
**Schema:** `KEVIN_ADMIN`  
**Verification updated:** 13 December 2026

This log records only results actually reported from the user's Oracle session. A PASS means the expected output was observed; VALID means compilation succeeded. Screenshot evidence must still be saved from SQL Developer into `screenshots/phase5/`. Do not invent screenshot filenames or treat this text log as a substitute for screenshots.

## Compilation verification

| Object group | Actual result | Status |
|---|---|---|
| `FN_TICKET_BALANCE`, `FN_IS_TICKET_FULLY_PAID`, `FN_AGENCY_TICKET_COUNT` | All three reported VALID | PASS |
| Five standalone procedures: `PRC_SET_TICKET_DISPOSITION`, `PRC_SET_TICKET_LOCATION`, `PRC_ADD_PENALTY_STAGE`, `PRC_LIST_UNPAID_TICKETS_BULK`, `PRC_VALIDATE_PAYMENT_INPUT` | All five reported VALID | PASS |
| `PKG_TICKET_OPERATIONS` specification and body | Both reported VALID | PASS |
| `USER_ERRORS` query | No rows selected | PASS |

Oracle displayed 10 object rows: three functions, five procedures, and the package specification and body.

## Executed functional tests

| Test | Actual observed result | Status |
|---|---|---|
| `FN_TICKET_BALANCE` | Balance: 30 | PASS |
| `FN_IS_TICKET_FULLY_PAID` | Sample ticket returned N; a separate fully paid ticket returned Y and an unpaid ticket returned N | PASS |
| `FN_AGENCY_TICKET_COUNT` | Agency count: 48; unknown agency count: 0 | PASS |
| `PRC_SET_TICKET_DISPOSITION` | One row updated | PASS |
| `PRC_SET_TICKET_LOCATION` | One row updated | PASS |
| `PRC_SET_TICKET_DISPOSITION` missing-ticket case | Printed `PASS: nonexistent ticket was rejected.`; expected `ORA-20061` | PASS |
| `PRC_SET_TICKET_DISPOSITION` invalid disposition code | Tested existing ticket `271253522` with code `99999`; Oracle printed `PASS: Invalid disposition code rejected.` and `ORA-20074: The supplied disposition code does not exist.` | PASS |
| `PRC_SET_TICKET_LOCATION` missing-ticket case | Printed `PASS: nonexistent ticket was rejected.`; expected `ORA-20064` | PASS |
| Invalid location | Printed `PASS: invalid location was rejected.` | PASS |
| Invalid ticket | Printed `PASS: invalid ticket was rejected.` | PASS |
| Negative penalty amount | Printed `PASS: negative penalty was rejected.` | PASS |
| Duplicate penalty stage | Printed `PASS: duplicate penalty stage was rejected.`; expected `ORA-20068` | PASS |
| Invalid penalty stage (stage 6) | Printed `PASS: invalid penalty stage rejected.` | PASS |
| Nonexistent ticket for penalty | Printed `PASS: nonexistent ticket rejected.` | PASS |
| Package balance | Returned 30 | PASS |
| Package disposition | One row updated | PASS |
| Main test transaction | `ROLLBACK TO PHASE5_TEST_START` completed; SQL Developer reported rollback complete | PASS |

The invalid-disposition test was separately executed successfully on 13 December 2026: code `99999` fits the `NUMBER(5,0)` column but is absent from the lookup table, and the procedure returned the intended `ORA-20074`. This test is now included in the reusable Phase V test script. The expanded main test block completed successfully and reported “No unused penalty stage on selected ticket; insert test skipped.” This was expected after checking the dataset: each of the 89,078 tickets has exactly five penalty rows (one each for stages 1–5). No artificial penalty row was inserted into the production-like project dataset.

## Payment-input validation tests

| Test | Actual observed result | Status |
|---|---|---|
| Negative proposed cumulative amount | Expected `ORA-20081` rejection observed | PASS |
| Proposed cumulative amount above fine plus penalties | Expected `ORA-20082` rejection observed using a value that fits the input numeric type | PASS |
| Valid proposed amount | A valid proposed amount of 10.25 completed in the earlier test session | PASS |
| Rounding demonstration to two decimal places | Input 1.239 was normalized and displayed as 1.24; valid amount message returned | PASS |
| Nonexistent ticket in payment validation | Printed `PASS: nonexistent ticket was rejected.`; expected `ORA-20083` | PASS |

**Important scope note:** `PRC_VALIDATE_PAYMENT_INPUT` validates a proposed cumulative amount and returns a message. It does not update `PARKING_TICKET` or create a payment transaction. The source CSV does not provide a payment ledger.

## Analytics verification

Five analytical queries were executed in Oracle and committed in `analytics/phase5_analytics.sql`:

1. `DENSE_RANK()` — issuing-agency ticket-volume ranking.
2. `RANK()` — violation-description frequency ranking.
3. `SUM() OVER` — running fine total partitioned by agency.
4. `AVG() OVER` — ticket fine compared with agency average.
5. `LAG()` — current ticket fine compared with the previous ticket's fine.

The observed results included 29 agencies, 89,078 tickets in the violation grouping, and the running-total, average and previous-row calculations behaving as expected.

## Evidence status checked on 13 December 2026

The GitHub folder `screenshots/phase5/` was checked after the latest upload. These eight PNG files are present:

- `phase5_object_status.png`
- `phase5_function_procedure_tests.png`
- `phase5_exception_tests.png`
- `phase5_payment_validation.png`
- `phase5_bulk_cursor_execution.png`
- `phase5_complete_test_suite.png`
- `phase5_analytics_rankings.png`
- `phase5_analytics_advanced.png`

The folder also contains `README.md`. The newly saved `phase5_complete_test_suite.png` records the expanded run: both Y/N fully-paid states, exception cases, package guard cases, rollback, bulk cursor count and compilation status. This verifies that the file exists in the repository; it does not independently verify every detail visible inside each image. The analytics evidence is split across the rankings screenshot (agency and violation-code rankings) and advanced screenshot (running total, agency-average comparison and previous-ticket comparison).

## Final Phase V review checklist

| Requirement from assignment | Current evidence/status |
|---|---|
| 3–5 procedures | Five standalone procedures are compiled VALID and documented. |
| 3–5 functions | Three functions are compiled VALID and tested. |
| Package specification and body, including a private helper | Both package objects are VALID; private existence-check helper is documented. |
| Explicit cursor and bulk processing | Explicit cursor with BULK COLLECT, LIMIT 500; runtime processed 55,596 unpaid/part-paid tickets and displayed at most 20 details. |
| 3–5 window-function analyses | Five queries executed: DENSE_RANK, RANK, SUM OVER, AVG OVER and LAG. |
| Exception handling | Expected invalid-input cases were tested and documented; all objects compile with no USER_ERRORS. |
| Transactions | SAVEPOINT and ROLLBACK were used in the main test block; test DML was rolled back. |
| Testing and evidence | Expanded test results are recorded; eight screenshot files are present in the repository folder, including `phase5_complete_test_suite.png`. |
| Design questions and code conventions | Answers are in `plsql/README.md`. |
| Script headers | Confirm all individual scripts include name, student ID, group and project name before final submission. |

**Remaining verification caution:** The rubric expects normal, edge-case and invalid tests for every subprogram. The existing log records the tests observed so far, but this final review has not independently inspected every individual test block or every screenshot image. Do not claim complete rubric compliance until those checks are made. Also confirm that the package's public operations and private helper are described consistently with the submitted package source.
