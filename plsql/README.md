# Phase V — PL/SQL Development

**Student:** TUYISENGE Kevin | **ID:** 20252SEN346 | **Group:** I  
**Project:** Parking Violations Analytics and Fine Management System  
**PDB:** I_20252SEN346_KEVIN_PARK_DB | **Schema:** KEVIN_ADMIN

> These scripts are written against the seven Phase IV tables. They have not been executed in the user's Oracle PDB. Compile and test them there before claiming successful results.

## Design answers

1. **Business problems and database placement.** Procedures update ticket disposition, optional location and penalty-stage details; validate a proposed cumulative paid amount without changing the source record; and list tickets with a positive derived balance. Functions calculate a source-based estimated balance, determine whether the recorded total covers that estimate, and count tickets by agency. These operations belong in the database because they depend directly on normalized tables and must be reusable by SQL clients and the Power BI reporting layer. This is an academic analytics/management prototype, not an official ticket adjudication or payment processor.
2. **Column changes.** Parameters and local variables use `%TYPE` wherever they correspond to table columns. This ties declarations to the database column type and reduces hard-coded datatype drift.
3. **Changeable values.** Penalty stage limits are constrained by the table's check constraint; cursor batch size is a named constant; no agency codes or ticket IDs are hard-coded. Holiday dates belong in the HOLIDAYS table in Phase VI.
4. **Errors.** Each subprogram handles expected no-row, duplicate-key, FK/check and unexpected errors with understandable application messages. Original Oracle error text is retained where useful for diagnosis.
5. **Transactions.** Procedures do not COMMIT. The calling script/application owns COMMIT or ROLLBACK so related operations can succeed or fail as one unit. The tests use SAVEPOINT and ROLLBACK to prove that demonstration DML does not remain.
6. **Window functions.** The analytics queries rank agencies by ticket volume, calculate running daily totals, compare daily totals with the previous day using LAG, and compare with the next day using LEAD. Results help identify high-volume agencies and daily changes; they do not prove payment behaviour beyond source TOTAL_PAID.
7. **Compilation proof.** Run the scripts in order, then query USER_ERRORS and USER_OBJECTS. Capture screenshots showing the project PDB and valid object status.
8. **Naming convention.** Procedures use `PRC_`, functions `FN_`, package `PKG_`, parameters `P_`, local variables `V_`, cursors `C_`, and exceptions `E_`. Consistent prefixes improve readability and troubleshooting.

## Object inventory

- Procedures: `PRC_SET_TICKET_DISPOSITION`, `PRC_SET_TICKET_LOCATION`, `PRC_ADD_PENALTY_STAGE`, `PRC_LIST_UNPAID_TICKETS_BULK`, `PRC_VALIDATE_PAYMENT_INPUT`.
- Functions: `FN_TICKET_BALANCE`, `FN_IS_TICKET_FULLY_PAID`, `FN_AGENCY_TICKET_COUNT`.
- Package: `PKG_TICKET_OPERATIONS` (public ticket balance/disposition operations; private existence-check helper).
- Explicit cursor: `PRC_LIST_UNPAID_TICKETS_BULK`, using FETCH BULK COLLECT in batches of 500.
- Parameter modes: IN and OUT are used by the ticket-management procedures; IN OUT is demonstrated by `PRC_VALIDATE_PAYMENT_INPUT`.
- Window analytics: four business queries in `analytics/`.

### Important interpretation of the IN OUT procedure

`PRC_VALIDATE_PAYMENT_INPUT` accepts a proposed cumulative paid amount as IN OUT, rounds the value to two decimal places, checks that it is nonnegative and does not exceed the recorded fine plus penalty-stage total, and returns a validation message through OUT. It does **not** write to PARKING_TICKET and does not create a payment transaction. The source file has no payment ledger, so this example must not be presented as real payment processing.

## Installation order

1. Run functions in numeric order.
2. Run procedures in numeric order (01 through 05).
3. Run `packages/01_pkg_ticket_operations.sql`.
4. Run analytics SQL files individually (read-only).
5. Run `../tests/phase5_plsql_tests.sql` and `../tests/phase5_payment_input_tests.sql`.
6. Record actual outcomes in `../tests/phase5_test_results.md`.

Do not rerun DDL that already exists without checking the object first. Do not save test output as PASS until it has been observed in Oracle.

## Data interpretation

`FN_TICKET_BALANCE` is a derived analytical estimate: fine amount + penalty-stage amounts − source-reported TOTAL_PAID. It is not an authoritative legal balance. No payment transaction history is supplied by the CSV.
