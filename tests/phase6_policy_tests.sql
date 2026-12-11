-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Function tests can simulate dates without changing the system clock.
SET SERVEROUTPUT ON;

DECLARE
    V_NEXT_MONDAY DATE := TRUNC(SYSDATE,'IW') + 7;
    V_NEXT_SATURDAY DATE := TRUNC(SYSDATE,'IW') + 5 +
        CASE WHEN TRUNC(SYSDATE) >= TRUNC(SYSDATE,'IW') + 5 THEN 7 ELSE 0 END;
    V_HOLIDAY DATE := TRUNC(SYSDATE,'IW') + 5 +
        CASE WHEN TRUNC(SYSDATE) >= TRUNC(SYSDATE,'IW') + 5 THEN 7 ELSE 0 END;
    V_REASON VARCHAR2(1000);
BEGIN
    V_REASON := FN_DML_RESTRICTION_REASON(V_NEXT_MONDAY);
    DBMS_OUTPUT.PUT_LINE('Weekday test (expected blocked): ' || NVL(V_REASON,'NOT BLOCKED'));

    V_REASON := FN_DML_RESTRICTION_REASON(V_NEXT_SATURDAY);
    DBMS_OUTPUT.PUT_LINE('Weekend test (expected allowed/null unless holiday): ' || NVL(V_REASON,'ALLOWED'));

    INSERT INTO HOLIDAYS (HOLIDAY_DATE, HOLIDAY_NAME)
    VALUES (V_HOLIDAY, 'PHASE VI TEST HOLIDAY');

    V_REASON := FN_DML_RESTRICTION_REASON(V_HOLIDAY);
    DBMS_OUTPUT.PUT_LINE('Holiday test (expected blocked): ' || NVL(V_REASON,'NOT BLOCKED'));

    DELETE FROM HOLIDAYS WHERE HOLIDAY_DATE = V_HOLIDAY;
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20110, 'Chosen test holiday date already exists; choose another date.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Trigger test on a real weekday: this update must be denied and its DENIED
-- audit row must survive the failed statement. Select a real ticket first.
-- UPDATE PARKING_TICKET SET TOTAL_PAID = TOTAL_PAID WHERE TICKET_NUMBER = <real_ticket>;
-- Then inspect DML_AUDIT_LOG for the DENIED record.
--
-- A real weekend trigger test must be run on a weekend (or in an isolated
-- test PDB with a controlled test clock). The function tests above verify
-- weekend policy logic on any day without changing the production clock.

-- Check object compilation:
SELECT NAME, TYPE, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE NAME LIKE 'FN_DML_%' OR NAME LIKE 'PRC_%AUDIT%'
   OR NAME LIKE 'PRC_ENFORCE%' OR NAME LIKE 'TRG_%POLICY'
ORDER BY NAME, SEQUENCE;
