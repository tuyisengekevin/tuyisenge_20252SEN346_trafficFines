-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Static SQL with a bind variable: user input is treated as a value, not SQL code.
VARIABLE B_TICKET_NUMBER NUMBER;
EXEC :B_TICKET_NUMBER := 271253522;
SELECT TICKET_NUMBER, ISSUE_DATE, FINE_AMOUNT, TOTAL_PAID
FROM PARKING_TICKET
WHERE TICKET_NUMBER = :B_TICKET_NUMBER;

-- Injection-shaped text cannot be assigned as a NUMBER bind value:
-- EXEC :B_TICKET_NUMBER := '1 OR 1=1'; -- rejected by client datatype conversion.
-- Do not concatenate user input into dynamic SQL.
