-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- SQL injection demonstration using a VARCHAR2 bind variable.
-- The payload is treated as a literal value, not executable SQL.
VARIABLE B_VIOLATION_CODE VARCHAR2(100);
EXEC :B_VIOLATION_CODE := CHR(39) || ' OR 1=1 --';

-- Safe: the SQL statement structure is fixed; payload is only a search value.
-- Expected: zero matching rows (unless this exact text exists as a violation code).
SELECT VIOLATION_CODE, VIOLATION_PROC_DESC
FROM VIOLATION
WHERE VIOLATION_CODE = :B_VIOLATION_CODE;

-- Unsafe pattern (DO NOT USE): concatenating user text into dynamic SQL
-- could allow the supplied text to alter the WHERE clause.
