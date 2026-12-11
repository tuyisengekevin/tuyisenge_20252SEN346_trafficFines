-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Return a reason when DML is forbidden for the supplied date.
CREATE OR REPLACE FUNCTION FN_DML_RESTRICTION_REASON (
    P_CHECK_DATE IN DATE
) RETURN VARCHAR2
AUTHID DEFINER
IS
    V_DATE DATE := TRUNC(P_CHECK_DATE);
    V_HOLIDAY_NAME HOLIDAYS.HOLIDAY_NAME%TYPE;
    V_DAY_CODE VARCHAR2(3);
BEGIN
    IF V_DATE IS NULL THEN
        RAISE_APPLICATION_ERROR(-20101, 'A date is required for the policy check.');
    END IF;

    V_DAY_CODE := UPPER(TO_CHAR(V_DATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH'));
    IF V_DAY_CODE IN ('MON','TUE','WED','THU','FRI') THEN
        RETURN 'DML is blocked on weekdays (Monday through Friday).';
    END IF;

    BEGIN
        SELECT HOLIDAY_NAME INTO V_HOLIDAY_NAME
          FROM HOLIDAYS
         WHERE HOLIDAY_DATE = V_DATE;
        RETURN 'DML is blocked on public holiday: ' || V_HOLIDAY_NAME;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
        RAISE_APPLICATION_ERROR(-20102, 'Holiday policy check failed: ' || SQLERRM);
END;
/
