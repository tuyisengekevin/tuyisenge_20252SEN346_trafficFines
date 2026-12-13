-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB | Phase V function
CREATE OR REPLACE FUNCTION FN_IS_TICKET_FULLY_PAID (
    P_TICKET_NUMBER IN PARKING_TICKET.TICKET_NUMBER%TYPE
) RETURN VARCHAR2
AUTHID DEFINER
IS
    V_BALANCE NUMBER(12,2);
BEGIN
    V_BALANCE := FN_TICKET_BALANCE(P_TICKET_NUMBER);
    RETURN CASE WHEN V_BALANCE <= 0 THEN 'Y' ELSE 'N' END;
EXCEPTION
    WHEN OTHERS THEN
        -- Preserve application errors raised by FN_TICKET_BALANCE.
        -- Wrap only unexpected, non-application errors with this function's error.
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20053,
                'Unable to determine payment status: ' || SQLERRM
            );
        END IF;
END;
/
