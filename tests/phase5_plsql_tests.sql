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
    V_EXISTING_STAGE TICKET_PENALTY.PENALTY_STAGE%TYPE;
    V_PAID_TICKET PARKING_TICKET.TICKET_NUMBER%TYPE;
    V_UNPAID_TICKET PARKING_TICKET.TICKET_NUMBER%TYPE;
    V_ROWS PLS_INTEGER;
    V_AMOUNT TICKET_PENALTY.PENALTY_AMOUNT%TYPE;
BEGIN
    SELECT TICKET_NUMBER, DISPOSITION_CODE, LOCATION_ID, AGENCY_CODE
      INTO V_TICKET, V_DISPOSITION, V_LOCATION, V_AGENCY_CODE
      FROM PARKING_TICKET
     WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Balance: ' || FN_TICKET_BALANCE(V_TICKET));
    DBMS_OUTPUT.PUT_LINE('Sample ticket fully paid flag: ' || FN_IS_TICKET_FULLY_PAID(V_TICKET));

    -- Find real examples of both payment states without changing any records.
    SELECT MAX(CASE WHEN BALANCE_AMOUNT <= 0 THEN TICKET_NUMBER END),
           MAX(CASE WHEN BALANCE_AMOUNT > 0 THEN TICKET_NUMBER END)
      INTO V_PAID_TICKET, V_UNPAID_TICKET
      FROM (
          SELECT T.TICKET_NUMBER,
                 T.FINE_AMOUNT + NVL(SUM(P.PENALTY_AMOUNT), 0)
                     - NVL(T.TOTAL_PAID, 0) AS BALANCE_AMOUNT
            FROM PARKING_TICKET T
            LEFT JOIN TICKET_PENALTY P
              ON P.TICKET_NUMBER = T.TICKET_NUMBER
           GROUP BY T.TICKET_NUMBER, T.FINE_AMOUNT, T.TOTAL_PAID
      );

    IF V_PAID_TICKET IS NOT NULL THEN
        IF FN_IS_TICKET_FULLY_PAID(V_PAID_TICKET) = 'Y' THEN
            DBMS_OUTPUT.PUT_LINE('PASS: fully paid ticket returned Y.');
        ELSE
            RAISE_APPLICATION_ERROR(-20907, 'FAIL: fully paid ticket did not return Y.');
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('SKIP: no fully paid ticket was found for the Y test.');
    END IF;

    IF V_UNPAID_TICKET IS NOT NULL THEN
        IF FN_IS_TICKET_FULLY_PAID(V_UNPAID_TICKET) = 'N' THEN
            DBMS_OUTPUT.PUT_LINE('PASS: unpaid ticket returned N.');
        ELSE
            RAISE_APPLICATION_ERROR(-20908, 'FAIL: unpaid ticket did not return N.');
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('SKIP: no unpaid ticket was found for the N test.');
    END IF;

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

    -- A disposition code that fits NUMBER(5,0) but is absent from DISPOSITION
    -- must be translated from the foreign-key error to ORA-20074.
    BEGIN
        PRC_SET_TICKET_DISPOSITION(V_TICKET, 99999, V_ROWS);
        RAISE_APPLICATION_ERROR(-20914, 'FAIL: nonexistent disposition code was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20074 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: invalid disposition code was rejected (ORA-20074).');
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

    -- A duplicate stage is rejected using an existing ticket/stage pair.
    SELECT TICKET_NUMBER, PENALTY_STAGE
      INTO V_PAID_TICKET, V_EXISTING_STAGE
      FROM TICKET_PENALTY
     WHERE ROWNUM = 1;

    BEGIN
        PRC_ADD_PENALTY_STAGE(V_PAID_TICKET, V_EXISTING_STAGE, 0, V_ROWS);
        RAISE_APPLICATION_ERROR(-20909, 'FAIL: duplicate penalty stage was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20068 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: duplicate penalty stage was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Stage 6 is outside the allowed range of 1 through 5.
    BEGIN
        PRC_ADD_PENALTY_STAGE(V_TICKET, 6, 0, V_ROWS);
        RAISE_APPLICATION_ERROR(-20910, 'FAIL: invalid penalty stage was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20070 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: invalid penalty stage was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- A nonexistent ticket must be rejected by the penalty procedure.
    BEGIN
        PRC_ADD_PENALTY_STAGE(-999999999, 1, 0, V_ROWS);
        RAISE_APPLICATION_ERROR(-20911, 'FAIL: nonexistent penalty ticket was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20069 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: nonexistent penalty ticket was rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Package public methods must reject a nonexistent ticket through the private guard.
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Package invalid balance: ' ||
                             PKG_TICKET_OPERATIONS.GET_BALANCE(-999999999));
        RAISE_APPLICATION_ERROR(-20912, 'FAIL: package accepted a nonexistent ticket.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20073 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: package GET_BALANCE rejected nonexistent ticket.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        PKG_TICKET_OPERATIONS.SET_DISPOSITION(-999999999, 1, V_ROWS);
        RAISE_APPLICATION_ERROR(-20913, 'FAIL: package SET_DISPOSITION accepted nonexistent ticket.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20073 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: package SET_DISPOSITION rejected nonexistent ticket.');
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
