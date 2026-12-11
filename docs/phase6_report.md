# Phase VI Report — Advanced Programming and Auditing

**Student:** TUYISENGE Kevin | **ID:** 20252SEN346 | **Group:** I  
**Project:** Parking Violations Analytics and Fine Management System  
**PDB:** I_20252SEN346_KEVIN_PARK_DB

> Draft report. Complete the actual-result, screenshot, SQL Trace/TKPROF and feedback sections after executing the scripts in Oracle. This Markdown file is not a substitute for the required submitted PDF.

## 1. Policy and holiday calendar

The mandatory policy blocks INSERT, UPDATE and DELETE on Monday–Friday and on public holidays recorded in HOLIDAYS. Weekend dates that are not holidays are allowed. HOLIDAYS must be maintained with verified public holiday dates for the upcoming calendar month. The function checks the date supplied to it; triggers pass TRUNC(SYSDATE). The administrator must load the upcoming month's official holiday dates before that month begins. At a month/year boundary, the next-month calendar is calculated using Oracle date functions and the dates remain normal DATE values.

## 2. Simple and compound triggers

Simple statement-level triggers protect reference and penalty tables and record even statements that match zero rows. A compound trigger protects PARKING_TICKET: its BEFORE STATEMENT section checks policy and records the attempt, its row section counts affected rows, and its AFTER STATEMENT section records the count in DBMS_APPLICATION_INFO. The compound form keeps statement-level enforcement/auditing and row-level tracking in one trigger. The row-level section counts affected tickets, and the after-statement section publishes that count. A simple statement trigger cannot access a per-statement row counter shared with a row timing section without an additional package/global-state mechanism; the compound trigger keeps that state local to the triggering statement.

## 3. Audit logging of denied actions

PRC_WRITE_AUDIT_LOG uses PRAGMA AUTONOMOUS_TRANSACTION. It commits the audit row independently of the transaction that attempted the protected DML. Therefore, when the trigger raises an application error and the caller's DML rolls back, the DENIED audit row remains. Allowed attempts are also logged.

## 4. Performance tracing

**Pending evidence:** trace two different transactions using SQL Trace, format both trace files with TKPROF, and compare parse, execute and fetch counts and elapsed/CPU times. Add the actual TKPROF output under trace/ and paste a concise comparison here. Do not invent performance measurements.

## 5. Access control

TRAFFIC_ANALYST_ROLE is intended for read-only reporting and approved package/function execution. It receives SELECT on reporting views and EXECUTE on approved routines, but no direct DML on protected tables, HOLIDAYS or DML_AUDIT_LOG. Grant it only to an approved least-privilege user. The project schema owner remains the administrator and must not be used as an ordinary application login.

## 6. SQL injection

The demonstration uses static SQL with a bind variable for TICKET_NUMBER. Input is passed as a value and cannot change the SQL statement structure. Do not concatenate user-supplied text into dynamic SQL. Record the actual injection-shaped input test and result.

## 7. Testing

The function accepts a date parameter so weekday, weekend and holiday logic can be tested on a normal weekday without changing the server clock. The trigger itself evaluates the actual server date. A live weekend trigger demonstration must be run on a weekend or in an isolated test PDB with a controlled clock. Complete tests/phase6_test_results.md and attach screenshots showing the PDB.

## 8. Feedback

**What worked well:** [Complete after running tests.]  
**What was difficult:** [Describe actual trigger/audit/trace issues encountered.]  
**What I would improve:** [Describe realistic future improvement.]

## 9. Evidence checklist

- [ ] HOLIDAYS table and upcoming-month records
- [ ] DML_AUDIT_LOG table and audit queries
- [ ] weekday INSERT/UPDATE/DELETE denied
- [ ] weekend INSERT allowed
- [ ] holiday INSERT denied
- [ ] denied audit survives rollback
- [ ] least-privilege user denied direct DML
- [ ] SQL injection test fails safely
- [ ] two SQL Trace files and TKPROF outputs compared
- [ ] screenshots show PDB name
