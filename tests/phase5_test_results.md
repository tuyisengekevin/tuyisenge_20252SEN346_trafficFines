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
| `FN_IS_TICKET_FULLY_PAID` | Fully paid flag: N | PASS |
| `FN_AGENCY_TICKET_COUNT` | Agency count: 48; unknown agency count: 0 | PASS |
| `PRC_SET_TICKET_DISPOSITION` | One row updated | PASS |
| `PRC_SET_TICKET_LOCATION` | One row updated | PASS |
| `PRC_SET_TICKET_DISPOSITION` missing-ticket case | Printed `PASS: nonexistent ticket was rejected.`; expected `ORA-20061` | PASS |
| `PRC_SET_TICKET_LOCATION` missing-ticket case | Printed `PASS: nonexistent ticket was rejected.`; expected `ORA-20064` | PASS |
| Invalid location | Printed `PASS: invalid location was rejected.` | PASS |
| Invalid ticket | Printed `PASS: invalid ticket was rejected.` | PASS |
| Negative penalty amount | Printed `PASS: negative penalty was rejected.` | PASS |
| Duplicate penalty stage | Previously observed expected `ORA-20068` rejection | PASS |
| Invalid penalty stage (stage 6) | Printed `PASS: invalid penalty stage rejected.` | PASS |
| Nonexistent ticket for penalty | Printed `PASS: nonexistent ticket rejected.` | PASS |
| Package balance | Returned 30 | PASS |
| Package disposition | One row updated | PASS |
| Main test transaction | `ROLLBACK TO PHASE5_TEST_START` completed; SQL Developer reported rollback complete | PASS |

The main test block reported “No unused penalty stage on selected ticket; insert test skipped.” This was expected after checking the dataset: each of the 89,078 tickets has exactly five penalty rows (one each for stages 1–5). No artificial penalty row was inserted into the production-like project dataset.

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

## Remaining Phase V evidence

| Item | Status | Next action |
|---|---|---|
| `PRC_LIST_UNPAID_TICKETS_BULK` runtime | Processed 55,596 unpaid/part-paid tickets; displayed 20 details (maximum 20); completed successfully | PASS |
| Screenshot evidence | Bulk cursor screenshot is present in `screenshots/phase5/`; two new missing-ticket tests have been run, but their screenshots have not been reported | Capture remaining required screenshots, including the new exception tests |
| Successful two-decimal rounding output | `1.239` → `1.24` confirmed in SQL Developer output | PASS |
| Payment validation missing-ticket case | Expected `ORA-20083` rejection confirmed in SQL Developer output | PASS |
| Final submission review | Pending | Check Phase V assignment rubric and ensure each required item has evidence |

## Screenshot checklist

Save authentic screenshots in `screenshots/phase5/`; use filenames that describe the evidence, for example:

- `phase5_object_status.png`
- `phase5_user_errors.png`
- `phase5_function_procedure_tests.png`
- `phase5_exception_tests.png`
- `phase5_payment_validation.png`
- `phase5_analytics_queries.png`
- `phase5_bulk_cursor_output.png`

These are suggested filenames only. Add them to this log only after the corresponding screenshots have actually been captured.
