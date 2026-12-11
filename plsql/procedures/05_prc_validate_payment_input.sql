-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Phase V: demonstrate IN, OUT and IN OUT parameter modes.
-- This procedure validates a proposed cumulative paid amount only.
-- It DOES NOT update PARKING_TICKET or create a payment transaction.
CREATE OR REPLACE PROCEDURE PRC_VALIDATE_PAYMENT_INPUT (
    P_TICKET_NUMBER IN PARKING_TICKET.TICKET_NUMBER%TYPE,
    P_PROPOSED_TOTAL_PAID IN OUT PARKING_TICKET.TOTAL_PAID%TYPE,
    P_VALIDATION_MESSAGE OUT VARCHAR2
)
AUTHID DEFINER
IS
    V_ASSESSED_TOTAL NUMBER(12,2);
BEGIN
    IF P_PROPOSED_TOTAL_PAID IS NULL OR P_PROPOSED_TOTAL_PAID < 0 THEN
        RAISE_APPLICATION_ERROR(-20081, 'Proposed paid amount must be zero or greater.');
    END IF;

    SELECT FINE_AMOUNT + NVL((
               SELECT SUM(PENALTY_AMOUNT)
                 FROM TICKET_PENALTY
                WHERE TICKET_NUMBER = P_TICKET_NUMBER
           ), 0)
      INTO V_ASSESSED_TOTAL
      FROM PARKING_TICKET
     WHERE TICKET_NUMBER = P_TICKET_NUMBER;

    -- Normalize the caller's IN OUT value to the currency scale.
    P_PROPOSED_TOTAL_PAID := ROUND(P_PROPOSED_TOTAL_PAID, 2);

    IF P_PROPOSED_TOTAL_PAID > V_ASSESSED_TOTAL THEN
        RAISE_APPLICATION_ERROR(
            -20082,
            'Proposed cumulative paid amount exceeds the recorded fine and penalty total.'
        );
    END IF;

    P_VALIDATION_MESSAGE := 'VALID: amount is within the recorded fine and penalty total.';
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20083, 'Ticket number was not found.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
        RAISE_APPLICATION_ERROR(-20084, 'Payment input validation failed: ' || SQLERRM);
END;
/
