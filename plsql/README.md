# Phase V — PL/SQL Development

**Student:** TUYISENGE Kevin | **ID:** 20252SEN346 | **Group:** I  
**Project:** Parking Violations Analytics and Fine Management System  
**PDB:** I_20252SEN346_KEVIN_PARK_DB | **Schema:** KEVIN_ADMIN

> These scripts target the Phase IV Oracle schema. They have been compiled in the user's project PDB. The current verified status and remaining evidence tasks are recorded below and in [the Phase V test-results log](../tests/phase5_test_results.md).

## Design answers

1. **Business problems and database placement.** Procedures update ticket disposition, optional location and penalty-stage details; validate a proposed cumulative paid amount without changing the source record; and list tickets with a positive derived balance. Functions calculate a source-based estimated balance, determine whether the recorded total covers that estimate, and count tickets by agency. These operations belong in the database because they depend directly on normalized tables and must be reusable by SQL clients and the Power BI reporting layer. This is an academic analytics/management prototype, not an official ticket adjudication or payment processor.
2. **Column changes.** Parameters and local variables use `%TYPE` wherever they correspond to table columns. This ties declarations to the database column type and reduces hard-coded datatype drift.
3. **Changeable values.** Penalty stage limits are constrained by the table's check constraint; cursor batch size is a named constant; no agency codes or ticket IDs are hard-coded. Holiday dates belong in the HOLIDAYS table in Phase VI.
4. **Errors.** Each subprogram handles expected no-row, duplicate-key, FK/check and unexpected errors with understandable application messages. Original Oracle error text is retained where useful for diagnosis.
5. **Transactions.** Procedures do not COMMIT. The calling script/application owns COMMIT or ROLLBACK so related operations can succeed or fail as one unit. The tests use SAVEPOINT and ROLLBACK to prove that demonstration DML does not remain.
6. **Window functions.** The five executed analytics queries use DENSE_RANK to rank agencies by ticket volume, RANK to rank violation descriptions, SUM OVER to calculate running fine totals by agency, AVG OVER to compare ticket fines with each agency's average, and LAG to compare a ticket fine with the previous ticket's fine. Results support volume and fine analysis; they do not prove payment behaviour beyond source TOTAL_PAID.
7. **Compilation proof.** In the user's project PDB, USER_OBJECTS returned VALID for all three functions, five standalone procedures, and the package specification and body (10 rows total). USER_ERRORS returned no rows. Capture screenshots showing the project PDB and these results for submission evidence.
8. **Naming convention.** Procedures use `PRC_`, functions `FN_`, package `PKG_`, parameters `P_`, local variables `V_`, cursors `C_`, and exceptions `E_`. Consistent prefixes improve readability and troubleshooting.

## Object inventory

- Procedures: `PRC_SET_TICKET_DISPOSITION`, `PRC_SET_TICKET_LOCATION`, `PRC_ADD_PENALTY_STAGE`, `PRC_LIST_UNPAID_TICKETS_BULK`, `PRC_VALIDATE_PAYMENT_INPUT`.
- Functions: `FN_TICKET_BALANCE`, `FN_IS_TICKET_FULLY_PAID`, `FN_AGENCY_TICKET_COUNT`.
- Package: `PKG_TICKET_OPERATIONS` (public ticket balance/disposition operations; private existence-check helper).
- Explicit cursor: `PRC_LIST_UNPAID_TICKETS_BULK`, using FETCH BULK COLLECT in batches of 500.
- Parameter modes: IN and OUT are used by the ticket-management procedures; IN OUT is demonstrated by `PRC_VALIDATE_PAYMENT_INPUT`.
- Window analytics: five executed business queries in the repository-root `analytics/phase5_analytics.sql` file.

### Important interpretation of the IN OUT procedure

`PRC_VALIDATE_PAYMENT_INPUT` accepts a proposed cumulative paid amount as IN OUT, rounds the value to two decimal places, checks that it is nonnegative and does not exceed the recorded fine plus penalty-stage total, and returns a validation message through OUT. It does **not** write to PARKING_TICKET and does not create a payment transaction. The source file has no payment ledger, so this example must not be presented as real payment processing.

## Installation order

1. Run functions in numeric order.
2. Run procedures in numeric order (01 through 05).
3. Run `packages/01_pkg_ticket_operations.sql`.
4. Run analytics SQL files individually (read-only).
5. Review `../tests/phase5_test_results.md` before testing. The main test block has been executed and rolled back; the payment-input validation tests and bulk cursor have also been executed separately. The bulk cursor processed 55,596 unpaid/part-paid tickets while displaying no more than 20 detail rows. Capture genuine SQL Developer output for the remaining evidence gaps.
6. Keep `../tests/phase5_test_results.md` synchronized with observed Oracle output and screenshot filenames. Do not mark a test PASS merely because its object compiles.

Do not rerun DDL that already exists without checking the object first. Do not save test output as PASS until it has been observed in Oracle.

## Data interpretation

`FN_TICKET_BALANCE` is a derived analytical estimate: fine amount + penalty-stage amounts − source-reported TOTAL_PAID. It is not an authoritative legal balance. No payment transaction history is supplied by the CSV.

## Verified implementation status (13 December 2026)

The user's Oracle session confirmed the following in `I_20252SEN346_KEVIN_PARK_DB` as `KEVIN_ADMIN`:

- Three functions and five standalone procedures compile as VALID.
- The package specification and package body compile as VALID.
- The compilation-error query against USER_ERRORS returned no rows.
- The main PL/SQL test block completed successfully and its test DML was rolled back to the savepoint.
- Confirmed negative/boundary cases include invalid location, invalid ticket, negative penalty, duplicate penalty stage, invalid penalty stage, nonexistent ticket, negative proposed payment and proposed cumulative payment above the assessed total.
- The main test selected a ticket with all five penalty stages, so its optional new-stage insertion test was skipped. A separate count confirmed all 89,078 tickets have exactly five penalty rows.
- The five window-function analytics queries were executed and committed.

The explicit-cursor/BULK COLLECT procedure compiled VALID and processed 55,596 unpaid/part-paid tickets while displaying no more than 20 detail rows. On 13 December 2026, the GitHub `screenshots/phase5/` folder was checked and the following eight PNG evidence files were present: `phase5_analytics_advanced.png`, `phase5_analytics_rankings.png`, `phase5_bulk_cursor_execution.png`, `phase5_exception_tests.png`, `phase5_function_procedure_tests.png`, `phase5_object_status.png`, and `phase5_payment_validation.png` (seven PNG files; plus `README.md`). File presence was verified in GitHub; the screenshot contents were not independently inspected in this review. See the test-results log for the evidence inventory.
