-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- Business question: What was the ticket volume on the next recorded issue date?
WITH DAILY AS (
    SELECT TRUNC(CAST(ISSUE_DATE AS DATE)) AS ISSUE_DAY, COUNT(*) AS DAILY_TICKETS
    FROM PARKING_TICKET
    GROUP BY TRUNC(CAST(ISSUE_DATE AS DATE))
)
SELECT ISSUE_DAY, DAILY_TICKETS,
       LEAD(DAILY_TICKETS) OVER (ORDER BY ISSUE_DAY) AS NEXT_RECORDED_DAY_TICKETS
FROM DAILY
ORDER BY ISSUE_DAY;
