-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Run separately after PRC_VALIDATE_PAYMENT_INPUT compiles. The over-assessment value is intentionally large but fits the input column precision observed in testing.
SET SERVEROUTPUT ON;
DECLARE
    V_TICKET PARKING_TICKET.TICKET_NUMBER%TYPE;
    V_AMOUNT PARKING_TICKET.TOTAL_PAID%TYPE := 1.239;
    V_MESSAGE VARCHAR2(4000);
BEGIN
    SELECT TICKET_NUMBER INTO V_TICKET
      FROM PARKING_TICKET
     WHERE ROWNUM = 1;

    PRC_VALIDATE_PAYMENT_INPUT(V_TICKET, V_AMOUNT, V_MESSAGE);
    DBMS_OUTPUT.PUT_LINE('Normalized amount (expected 1.24): ' || TO_CHAR(V_AMOUNT, 'FM999999990D00'));
    DBMS_OUTPUT.PUT_LINE(V_MESSAGE);

    BEGIN
        V_AMOUNT := -1;
        PRC_VALIDATE_PAYMENT_INPUT(V_TICKET, V_AMOUNT, V_MESSAGE);
        RAISE_APPLICATION_ERROR(-20911, 'FAIL: negative amount was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20081 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: negative amount rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        V_AMOUNT := 999999.99;
        PRC_VALIDATE_PAYMENT_INPUT(V_TICKET, V_AMOUNT, V_MESSAGE);
        RAISE_APPLICATION_ERROR(-20912, 'FAIL: overpayment was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20082 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: amount above assessed total rejected.');
            ELSE
                RAISE;
            END IF;
    END;
END;
/
