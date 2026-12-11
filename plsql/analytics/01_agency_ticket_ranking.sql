-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- Business question: Which issuing agencies recorded the most tickets?
SELECT AGENCY_NAME, TICKET_COUNT,
       DENSE_RANK() OVER (ORDER BY TICKET_COUNT DESC) AS AGENCY_RANK
FROM V_AGENCY_TICKET_SUMMARY
ORDER BY AGENCY_RANK, AGENCY_NAME;
