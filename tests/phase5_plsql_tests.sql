-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Run after all Phase V objects compile. This test uses existing records
-- and rolls its DML back. Capture actual output; do not assume PASS.
SET SERVEROUTPUT ON;
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;
SAVEPOINT PHASE5_TEST_START;

DECLARE
    V_TICKET PARKING_TICKET.TICKET_NUMBER%TYPE;
    V_DISPOSITION PARKING_TICKET.DISPOSITION_CODE%TYPE;
    V_AGENCY_CODE PARKING_TICKET.AGENCY_CODE%TYPE;
    V_LOCATION PARKING_TICKET.LOCATION_ID%TYPE;
    V_STAGE TICKET_PENALTY.PENALTY_STAGE%TYPE;
    V_ROWS PLS_INTEGER;
    V_AMOUNT TICKET_PENALTY.PENALTY_AMOUNT%TYPE;
BEGIN
    SELECT TICKET_NUMBER, DISPOSITION_CODE, LOCATION_ID, AGENCY_CODE
      INTO V_TICKET, V_DISPOSITION, V_LOCATION, V_AGENCY_CODE
      FROM PARKING_TICKET
     WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Balance: ' || FN_TICKET_BALANCE(V_TICKET));
    DBMS_OUTPUT.PUT_LINE('Fully paid flag: ' || FN_IS_TICKET_FULLY_PAID(V_TICKET));
    DBMS_OUTPUT.PUT_LINE('Agency count: ' || FN_AGENCY_TICKET_COUNT(V_AGENCY_CODE));
    DBMS_OUTPUT.PUT_LINE('Unknown agency count (expected 0): ' || FN_AGENCY_TICKET_COUNT(-99999));

    PRC_SET_TICKET_DISPOSITION(V_TICKET, V_DISPOSITION, V_ROWS);
    DBMS_OUTPUT.PUT_LINE('Disposition rows updated: ' || V_ROWS);

    PRC_SET_TICKET_LOCATION(V_TICKET, V_LOCATION, V_ROWS);
    DBMS_OUTPUT.PUT_LINE('Location rows updated: ' || V_ROWS);

    -- A nonexistent ticket must be rejected by the disposition procedure.
    BEGIN
        PRC_SET_TICKET_DISPOSITION(-999999999, 1, V_ROWS);
        RAISE_APPLICATION_ERROR(-20905, 'FAIL: nonexistent disposition ticket was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20061 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: nonexistent disposition ticket was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- A nonexistent ticket must be rejected by the location procedure.
    BEGIN
        PRC_SET_TICKET_LOCATION(-999999999, 1, V_ROWS);
        RAISE_APPLICATION_ERROR(-20906, 'FAIL: nonexistent location ticket was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20064 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: nonexistent location ticket was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Invalid location foreign key must be rejected with a clear message.
    BEGIN
        PRC_SET_TICKET_LOCATION(V_TICKET, -999999, V_ROWS);
        RAISE_APPLICATION_ERROR(-20903, 'FAIL: invalid location was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20065 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: invalid location was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    SELECT MIN(S.PENALTY_STAGE)
      INTO V_STAGE
      FROM (SELECT LEVEL AS PENALTY_STAGE FROM DUAL CONNECT BY LEVEL <= 5) S
     WHERE NOT EXISTS (
         SELECT 1 FROM TICKET_PENALTY P
          WHERE P.TICKET_NUMBER = V_TICKET
            AND P.PENALTY_STAGE = S.PENALTY_STAGE
     );

    IF V_STAGE IS NOT NULL THEN
        PRC_ADD_PENALTY_STAGE(V_TICKET, V_STAGE, 0, V_ROWS);
        DBMS_OUTPUT.PUT_LINE('Penalty stage inserted: ' || V_ROWS);

        -- Duplicate ticket/stage combination must be rejected.
        BEGIN
            PRC_ADD_PENALTY_STAGE(V_TICKET, V_STAGE, 0, V_ROWS);
            RAISE_APPLICATION_ERROR(-20904, 'FAIL: duplicate penalty stage was accepted.');
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -20068 THEN
                    DBMS_OUTPUT.PUT_LINE('PASS: duplicate penalty stage was rejected.');
                ELSE
                    RAISE;
                END IF;
        END;
    ELSE
        DBMS_OUTPUT.PUT_LINE('No unused penalty stage on selected ticket; insert test skipped.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Package balance: ' || PKG_TICKET_OPERATIONS.GET_BALANCE(V_TICKET));
    PKG_TICKET_OPERATIONS.SET_DISPOSITION(V_TICKET, V_DISPOSITION, V_ROWS);
    DBMS_OUTPUT.PUT_LINE('Package disposition rows updated: ' || V_ROWS);

    -- Invalid ticket lookup must raise the documented application error.
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Invalid ticket test: ' || FN_TICKET_BALANCE(-999999999));
        RAISE_APPLICATION_ERROR(-20901, 'FAIL: invalid ticket was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20051 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: invalid ticket was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Negative penalty amount must be rejected before INSERT.
    BEGIN
        PRC_ADD_PENALTY_STAGE(V_TICKET, 5, -1, V_ROWS);
        RAISE_APPLICATION_ERROR(-20902, 'FAIL: negative penalty was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20067 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: negative penalty was rejected.');
            ELSE
                RAISE;
            END IF;
    END;
END;
/
ROLLBACK TO PHASE5_TEST_START;

PROMPT Run bulk cursor separately:
EXEC PRC_LIST_UNPAID_TICKETS_BULK;

PROMPT Compile status:
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN ('FN_TICKET_BALANCE','FN_IS_TICKET_FULLY_PAID',
 'FN_AGENCY_TICKET_COUNT','PRC_SET_TICKET_DISPOSITION',
 'PRC_SET_TICKET_LOCATION','PRC_ADD_PENALTY_STAGE',
 'PRC_LIST_UNPAID_TICKETS_BULK','PRC_VALIDATE_PAYMENT_INPUT','PKG_TICKET_OPERATIONS')
ORDER BY OBJECT_TYPE, OBJECT_NAME;

SELECT NAME, TYPE, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE NAME IN ('FN_TICKET_BALANCE','FN_IS_TICKET_FULLY_PAID',
 'FN_AGENCY_TICKET_COUNT','PRC_SET_TICKET_DISPOSITION',
 'PRC_SET_TICKET_LOCATION','PRC_ADD_PENALTY_STAGE',
 'PRC_LIST_UNPAID_TICKETS_BULK','PRC_VALIDATE_PAYMENT_INPUT','PKG_TICKET_OPERATIONS')
ORDER BY NAME, SEQUENCE;
