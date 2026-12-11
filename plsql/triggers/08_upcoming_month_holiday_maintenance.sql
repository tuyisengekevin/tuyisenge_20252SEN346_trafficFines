-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Run as the authorized holiday-calendar administrator.
-- Add verified public holidays for the NEXT calendar month only.
-- Do not invent dates; consult an official government calendar.
SELECT TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM') AS NEXT_MONTH_START,
       LAST_DAY(ADD_MONTHS(SYSDATE, 1)) AS NEXT_MONTH_END
FROM DUAL;

-- Review currently registered dates for the upcoming month:
SELECT HOLIDAY_DATE, HOLIDAY_NAME
FROM HOLIDAYS
WHERE HOLIDAY_DATE >= TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM')
  AND HOLIDAY_DATE < ADD_MONTHS(TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM'), 1)
ORDER BY HOLIDAY_DATE;

-- Insert only verified official holiday dates, for example:
-- INSERT INTO HOLIDAYS (HOLIDAY_DATE, HOLIDAY_NAME)
-- VALUES (DATE 'YYYY-MM-DD', 'Official holiday name');
-- COMMIT;
