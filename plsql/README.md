# Phase V — PL/SQL Development

**Student:** TUYISENGE Kevin | **ID:** 20252SEN346 | **Group:** I  
**Project:** Parking Violations Analytics and Fine Management System  
**PDB:** I_20252SEN346_KEVIN_PARK_DB | **Schema:** KEVIN_ADMIN

> These scripts are written against the seven Phase IV tables. They have not been executed in the user's Oracle PDB. Compile and test them there before claiming successful results.

## Design answers

1. **Business problems and database placement.** The procedures update ticket disposition, optional location and penalty-stage details; they keep data changes close to the constraints and run under the schema's privileges. Functions calculate a source-based outstanding balance, determine whether the recorded total covers that balance, and count tickets by agency. The bulk cursor lists tickets whose recorded balance is positive. These are database operations because they depend directly on the normalized tables and should be reusable by SQL clients and the innovation interface. This project is an analytics/management prototype, not an official ticket adjudication or payment processor.
2. **Column changes.** Parameters and local variables use `%TYPE` wherever they correspond to table columns. This ties declarations to the database column type and reduces hard-coded datatype drift.
3. **Changeable values.** Penalty stage limits are constrained by the table's check constraint; batch size is a named constant; no agency codes or ticket IDs are hard-coded. Holiday dates and policy dates belong in the HOLIDAYS table in Phase VI.
4. **Errors.** Each subprogram catches expected no-row, duplicate-key, FK/check and unexpected errors where appropriate, then raises a clear application error. Original SQL error text is retained in the message for diagnosis.
5. **Transactions.** Procedures do not COMMIT. The calling script/application owns COMMIT or ROLLBACK so multiple related changes can succeed or fail as one unit.
6. **Window functions.** The analytics queries rank agencies by ticket volume, calculate running daily totals, compare daily totals with the previous day using LAG, and compare with the next day using LEAD. Results can help identify high-volume agencies and daily changes; they do not prove payment behaviour beyond the source's TOTAL_PAID field.
7. **Compilation proof.** Run the install script in order, then query USER_ERRORS and USER_OBJECTS. Capture screenshots showing the project PDB and successful object status.
8. **Naming convention.** Procedures `PRC_`, functions `FN_`, package `PKG_`, parameters `P_`, local variables `V_`, cursors `C_`, and exceptions `E_`. Consistent prefixes make code easier to read and troubleshoot.

## Object inventory

- Procedures: `PRC_SET_TICKET_DISPOSITION`, `PRC_SET_TICKET_LOCATION`, `PRC_ADD_PENALTY_STAGE`, `PRC_LIST_UNPAID_TICKETS_BULK`.
- Functions: `FN_TICKET_BALANCE`, `FN_IS_TICKET_FULLY_PAID`, `FN_AGENCY_TICKET_COUNT`.
- Package: `PKG_TICKET_OPERATIONS` (public ticket balance/disposition operations; private existence check).
- Explicit cursor: `PRC_LIST_UNPAID_TICKETS_BULK`, using FETCH BULK COLLECT.
- Window analytics: four business queries in `analytics/`.

## Installation order

1. Run `functions/01_fn_ticket_balance.sql`, `02_fn_is_ticket_fully_paid.sql`, `03_fn_agency_ticket_count.sql`.
2. Run procedures in numeric order.
3. Run `packages/01_pkg_ticket_operations.sql`.
4. Run `analytics/` queries individually (read-only).
5. Run `../tests/phase5_plsql_tests.sql` and record actual outcomes in `../tests/phase5_test_results.md`.

Do not rerun DDL that already exists without checking the object first. Do not save test output as PASS until it has been observed in Oracle.

## Data interpretation

`FN_TICKET_BALANCE` is a derived analytical estimate: fine amount + the five stored penalty-stage amounts − source-reported TOTAL_PAID. The CSV does not contain a payment transaction ledger, so this result must not be described as an authoritative account balance.
