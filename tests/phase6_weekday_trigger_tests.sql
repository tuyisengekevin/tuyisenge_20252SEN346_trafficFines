-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Run after Phase VI triggers are compiled and Phase IV data is loaded.
-- On a weekday all three protected DML attempts should be denied and audited.
-- On a non-holiday weekend they should be allowed; this script rolls them back.
SET SERVEROUTPUT ON;
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;
SAVEPOINT PHASE6_TRIGGER_TEST_START;

DECLARE
    V_TICKET PARKING_TICKET.TICKET_NUMBER%TYPE;
    V_PENALTY_TICKET TICKET_PENALTY.TICKET_NUMBER%TYPE;
    V_STAGE TICKET_PENALTY.PENALTY_STAGE%TYPE;
    V_REASON VARCHAR2(1000);
    V_DENIED PLS_INTEGER := 0;
    V_EXPECT_DENIAL BOOLEAN;
BEGIN
    SELECT TICKET_NUMBER INTO V_TICKET
      FROM PARKING_TICKET WHERE ROWNUM = 1;

    SELECT TICKET_NUMBER, PENALTY_STAGE
      INTO V_PENALTY_TICKET, V_STAGE
      FROM TICKET_PENALTY WHERE ROWNUM = 1;

    V_REASON := FN_DML_RESTRICTION_REASON(TRUNC(SYSDATE));
    V_EXPECT_DENIAL := V_REASON IS NOT NULL;

    -- UPDATE test against an existing ticket
    BEGIN
        UPDATE PARKING_TICKET
           SET TOTAL_PAID = TOTAL_PAID
         WHERE TICKET_NUMBER = V_TICKET;
        IF V_EXPECT_DENIAL THEN
            RAISE_APPLICATION_ERROR(-20911, 'FAIL: weekday UPDATE was not blocked.');
        END IF;
        DBMS_OUTPUT.PUT_LINE('UPDATE allowed by policy.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20104 AND V_EXPECT_DENIAL THEN
                V_DENIED := V_DENIED + 1;
                DBMS_OUTPUT.PUT_LINE('PASS: UPDATE denied by weekday/holiday policy.');
            ELSE
                RAISE;
            END IF;
    END;

    -- INSERT test uses a reserved synthetic violation code.
    BEGIN
        INSERT INTO VIOLATION (VIOLATION_CODE, VIOLATION_PROC_DESC)
        VALUES ('ZZ_PHASE6_TEST', 'Temporary Phase VI trigger test row');
        IF V_EXPECT_DENIAL THEN
            RAISE_APPLICATION_ERROR(-20912, 'FAIL: weekday INSERT was not blocked.');
        END IF;
        DBMS_OUTPUT.PUT_LINE('INSERT allowed by policy.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20104 AND V_EXPECT_DENIAL THEN
                V_DENIED := V_DENIED + 1;
                DBMS_OUTPUT.PUT_LINE('PASS: INSERT denied by weekday/holiday policy.');
            ELSE
                RAISE;
            END IF;
    END;

    -- DELETE test uses an existing penalty-stage row.
    BEGIN
        DELETE FROM TICKET_PENALTY
         WHERE TICKET_NUMBER = V_PENALTY_TICKET
           AND PENALTY_STAGE = V_STAGE;
        IF V_EXPECT_DENIAL THEN
            RAISE_APPLICATION_ERROR(-20913, 'FAIL: weekday DELETE was not blocked.');
        END IF;
        DBMS_OUTPUT.PUT_LINE('DELETE allowed by policy.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20104 AND V_EXPECT_DENIAL THEN
                V_DENIED := V_DENIED + 1;
                DBMS_OUTPUT.PUT_LINE('PASS: DELETE denied by weekday/holiday policy.');
            ELSE
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('Denied operations captured in this run: ' || V_DENIED);
    DBMS_OUTPUT.PUT_LINE('Expected policy denial: ' || CASE WHEN V_EXPECT_DENIAL THEN 'YES' ELSE 'NO' END);
END;
/
ROLLBACK TO PHASE6_TRIGGER_TEST_START;

-- Autonomous audit rows remain after the caller's test DML rollback.
SELECT AUDIT_ID, DB_USER, EVENT_TIMESTAMP, TABLE_NAME, OPERATION, RESULT, MESSAGE
FROM DML_AUDIT_LOG
WHERE EVENT_TIMESTAMP > SYSTIMESTAMP - INTERVAL '10' MINUTE
ORDER BY AUDIT_ID DESC;
