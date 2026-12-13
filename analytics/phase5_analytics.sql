-- ============================================================
-- Phase V: Analytical SQL Queries
-- Project: Public Traffic Fines Management System
-- Purpose: Demonstrate SQL analytical/window functions for
--          agency, violation, and fine analysis.
-- Dataset: September 2026 parking violations
-- ============================================================

-- 1. Agency ticket ranking - DENSE_RANK()
-- Counts tickets for each issuing agency and ranks agencies
-- from the highest ticket volume to the lowest. Tied counts
-- receive the same rank, with no gaps in subsequent ranks.
SELECT
    A.AGENCY_NAME,
    COUNT(T.TICKET_NUMBER) AS TOTAL_TICKETS,
    DENSE_RANK() OVER (
        ORDER BY COUNT(T.TICKET_NUMBER) DESC
    ) AS AGENCY_RANK
FROM ISSUING_AGENCY A
JOIN PARKING_TICKET T
    ON A.AGENCY_CODE = T.AGENCY_CODE
GROUP BY
    A.AGENCY_NAME
ORDER BY
    AGENCY_RANK;


-- 2. Violation-code ranking - RANK()
-- Counts tickets by violation type/code and ranks the groups
-- from most frequent to least frequent. Ties cause RANK()
-- to leave a gap in the following rank numbers.
SELECT
    VIOLATION_TYPE_DESC,
    TOTAL_TICKETS,
    RANK() OVER (
        ORDER BY TOTAL_TICKETS DESC
    ) AS VIOLATION_RANK
FROM (
    SELECT
        VIOLATION_TYPE_DESC,
        COUNT(*) AS TOTAL_TICKETS
    FROM PARKING_TICKET
    GROUP BY VIOLATION_TYPE_DESC
)
ORDER BY VIOLATION_RANK
FETCH FIRST 20 ROWS ONLY;


-- 3. Running fine totals - SUM() OVER()
-- Calculates a cumulative fine total for each agency in
-- issue-date and ticket-number order. The total restarts
-- for each agency.
SELECT
    A.AGENCY_NAME,
    T.TICKET_NUMBER,
    T.ISSUE_DATE,
    T.FINE_AMOUNT,
    SUM(T.FINE_AMOUNT) OVER (
        PARTITION BY T.AGENCY_CODE
        ORDER BY T.ISSUE_DATE, T.TICKET_NUMBER
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RUNNING_FINE_TOTAL
FROM PARKING_TICKET T
JOIN ISSUING_AGENCY A
    ON T.AGENCY_CODE = A.AGENCY_CODE
ORDER BY
    A.AGENCY_NAME,
    T.ISSUE_DATE,
    T.TICKET_NUMBER
FETCH FIRST 20 ROWS ONLY;


-- 4. Agency average fines - AVG() OVER()
-- Calculates each agency's average ticket fine and shows
-- how far each individual ticket's fine is above or below
-- that agency average.
SELECT
    A.AGENCY_NAME,
    T.TICKET_NUMBER,
    T.FINE_AMOUNT,
    ROUND(
        AVG(T.FINE_AMOUNT) OVER (
            PARTITION BY T.AGENCY_CODE
        ), 2
    ) AS AGENCY_AVERAGE_FINE,
    ROUND(
        T.FINE_AMOUNT -
        AVG(T.FINE_AMOUNT) OVER (
            PARTITION BY T.AGENCY_CODE
        ), 2
    ) AS DIFFERENCE_FROM_AVERAGE
FROM PARKING_TICKET T
JOIN ISSUING_AGENCY A
    ON T.AGENCY_CODE = A.AGENCY_CODE
ORDER BY A.AGENCY_NAME, T.TICKET_NUMBER
FETCH FIRST 20 ROWS ONLY;


-- 5. Previous ticket fine comparison - LAG()
-- Retrieves the previous ticket's fine for the same agency
-- and calculates the difference between the current and
-- previous ticket fines. The first ticket per agency has
-- NULL for the previous fine because no earlier row exists.
SELECT
    A.AGENCY_NAME,
    T.TICKET_NUMBER,
    T.ISSUE_DATE,
    T.FINE_AMOUNT,
    LAG(T.FINE_AMOUNT) OVER (
        PARTITION BY T.AGENCY_CODE
        ORDER BY T.ISSUE_DATE, T.TICKET_NUMBER
    ) AS PREVIOUS_TICKET_FINE,
    T.FINE_AMOUNT - LAG(T.FINE_AMOUNT) OVER (
        PARTITION BY T.AGENCY_CODE
        ORDER BY T.ISSUE_DATE, T.TICKET_NUMBER
    ) AS FINE_DIFFERENCE
FROM PARKING_TICKET T
JOIN ISSUING_AGENCY A
    ON T.AGENCY_CODE = A.AGENCY_CODE
ORDER BY
    A.AGENCY_NAME,
    T.ISSUE_DATE,
    T.TICKET_NUMBER
FETCH FIRST 20 ROWS ONLY;
