-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Phase V: Analytical SQL Queries
-- Purpose: Answer business questions about agency workload, violation
-- frequency, cumulative fines, agency fine averages, and changes between
-- consecutive tickets. These queries are read-only.
-- Dataset: September 2026 parking violations
-- ============================================================

-- 1. Business question: Which issuing agencies handle the largest ticket volumes?
-- DENSE_RANK() ranks agencies by volume. This helps identify workload concentration.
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


-- 2. Business question: Which violation descriptions occur most frequently?
-- RANK() ranks violation groups by frequency. This helps identify common violations.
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


-- 3. Business question: How does the cumulative recorded fine amount grow for each agency?
-- SUM() OVER() creates a running total, useful for tracking fine volume over ticket order.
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


-- 4. Business question: Is an individual ticket's fine above or below its agency's average?
-- AVG() OVER() provides an agency benchmark for comparing ticket fine amounts.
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


-- 5. Business question: How does each ticket's fine compare with the previous ticket for that agency?
-- LAG() retrieves the previous fine and exposes the difference between consecutive tickets.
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
