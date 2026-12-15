# Innovation — Live Parking Violations Analytics Dashboard

**Selected innovation:** Microsoft Power BI Desktop connected to the project's Oracle Database 21c PDB.

## Purpose and scope

The dashboard provides interactive analysis of parking-ticket volume, agency distribution, recorded fine amounts, source-reported paid amounts, daily trends and Oracle DML audit activity. It is an analytics interface, not a government ticketing/adjudication service and not a payment processor.

## Implemented dashboard

The working Power BI report is committed in this folder:

- [Parking_Violations_Analytics_Dashboard.pbix](Parking_Violations_Analytics_Dashboard.pbix)

The report contains four pages:

1. **Overview** — total ticket count, recorded fine total, source-reported paid total, ticket ranking by agency and daily ticket trend.
2. **Agency Analysis** — fine amounts and ticket counts by issuing agency.
3. **Daily Trends** — daily fine amounts and ticket counts.
4. **Audit Monitoring** — ALLOWED/DENIED operation counts, audit event details and a denied-operation KPI.

The report was built in Power BI Desktop using Import mode. The user confirmed that a manual **Home → Refresh** completed without an error after loading the Oracle data. The imported report should be refreshed when the Oracle source data changes.

## Oracle connection

- PDB: `I_20252SEN346_KEVIN_PARK_DB`
- Service name verified in SQL Developer: `i_20252sen346_kevin_park_db`
- Schema used for the academic demonstration: `KEVIN_ADMIN`
- Local Power BI server entry used: `localhost:1521/i_20252sen346_kevin_park_db`
- Reporting views: `V_TICKET_REPORT`, `V_AGENCY_TICKET_SUMMARY`
- Audit source: `DML_AUDIT_LOG`

The two reporting views were created in the project schema and checked in SQL Developer:
- `V_TICKET_REPORT`: 89,078 rows.
- `V_AGENCY_TICKET_SUMMARY`: 29 rows.

To verify the PDB and service name in SQL Developer, run:

```sql
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS PDB_NAME,
       SYS_CONTEXT('USERENV','SERVICE_NAME') AS SERVICE_NAME
FROM DUAL;
```

Use the service name returned by Oracle; do not connect to CDB$ROOT.

## Reproducing the connection

1. Install Power BI Desktop and a compatible 64-bit Oracle provider/client if required by the local installation.
2. Open Power BI Desktop and choose **Home → Get data → Database → Oracle database**.
3. Enter the Oracle service address. For the local demonstration used here: `localhost:1521/i_20252sen346_kevin_park_db`.
4. Select **Import** mode.
5. Authenticate with the Oracle database credentials for the project schema. Credentials must be entered in Power BI's credential prompt and must never be committed to GitHub.
6. In Navigator, select `V_TICKET_REPORT`, `V_AGENCY_TICKET_SUMMARY` and `DML_AUDIT_LOG`.
7. Load the selected objects, build or inspect the four report pages, and use **Home → Refresh** to retrieve the latest source data.
8. Open the committed `.pbix` file above to inspect the completed report. If the report is opened on another computer, configure that computer's Oracle provider, network/listener access and credentials before refreshing.

**Security note:** The current student demonstration connected using `KEVIN_ADMIN`. This is the schema owner and is convenient for the local coursework demonstration, but it is not the recommended production arrangement. A production deployment should use a dedicated read-only reporting account with SELECT access only to approved reporting views and the minimum required audit data. Do not use SYS or SYSTEM for dashboard access.

## Reporting view definitions

The views are defined in the Oracle schema as follows:

```sql
CREATE OR REPLACE VIEW V_TICKET_REPORT AS
SELECT
    PT.ISSUE_DATE,
    PT.ISSUE_TIME,
    IA.AGENCY_CODE,
    IA.AGENCY_NAME,
    IA.AGENCY_SHORT,
    PT.VIOLATION_TYPE_DESC,
    PT.VIOLATION_CODE,
    V.VIOLATION_PROC_DESC,
    L.LOCATION_TEXT,
    PT.FINE_AMOUNT,
    PT.TOTAL_PAID,
    D.DISPOSITION_TYPE,
    PT.DISPOSITION_DATE
FROM PARKING_TICKET PT
JOIN ISSUING_AGENCY IA ON PT.AGENCY_CODE = IA.AGENCY_CODE
JOIN VIOLATION V ON PT.VIOLATION_CODE = V.VIOLATION_CODE
LEFT JOIN LOCATION L ON PT.LOCATION_ID = L.LOCATION_ID
JOIN DISPOSITION D ON PT.DISPOSITION_CODE = D.DISPOSITION_CODE;

CREATE OR REPLACE VIEW V_AGENCY_TICKET_SUMMARY AS
SELECT
    IA.AGENCY_CODE,
    IA.AGENCY_NAME,
    COUNT(PT.TICKET_NUMBER) AS TICKET_COUNT,
    SUM(PT.FINE_AMOUNT) AS TOTAL_FINE_AMOUNT,
    SUM(PT.TOTAL_PAID) AS TOTAL_REPORTED_PAID
FROM ISSUING_AGENCY IA
LEFT JOIN PARKING_TICKET PT ON IA.AGENCY_CODE = PT.AGENCY_CODE
GROUP BY IA.AGENCY_CODE, IA.AGENCY_NAME;
```

The separate daily trend query is available in [powerbi_dashboard_queries.sql](powerbi_dashboard_queries.sql).

## Interpretation and data limitations

- `FINE_AMOUNT` is the recorded fine amount in the source ticket data.
- `TOTAL_PAID` is a source-reported paid amount; it is not a normalized payment transaction ledger.
- A difference between recorded fines and source-reported paid amounts is a derived estimate, not an official payable balance. Penalty-stage records and other business rules may affect the actual balance.
- The audit page displays records from `DML_AUDIT_LOG`; its counts reflect the audit rows present at the time of the last refresh.
- The dashboard is an analytics layer. Business rules and DML restrictions remain enforced in Oracle PL/SQL and database triggers, not in Power BI visuals.

## Security

- Never commit passwords, credential files, wallet files or screenshots exposing secrets.
- Do not grant dashboard users INSERT, UPDATE or DELETE on protected business tables or audit tables.
- Prefer a dedicated read-only Oracle reporting account for deployment beyond the controlled student demonstration.
- Phase VI database triggers remain the enforcement layer. Power BI must not be used to bypass database policy.
- Avoid exposing ticket identifiers or other unnecessary sensitive data in public visuals.

## Evidence still to capture

The report file is committed, and a successful manual refresh was confirmed by the user. Capture authentic screenshots from the running Power BI Desktop application and add them to the repository, for example under `screenshots/phase7/`:

- [ ] Overview page showing the three KPI cards and charts.
- [ ] Agency Analysis page.
- [ ] Daily Trends page.
- [ ] Audit Monitoring page showing ALLOWED and DENIED results and audit details.
- [ ] Successful refresh from the project PDB, with credentials hidden.
- [ ] Optional live demonstration showing the PDB name in SQL Developer and the corresponding Power BI report.

Do not create mock screenshots or claim a screenshot exists until it has been captured from the actual application.

## Current status

**Implemented:** Power BI Desktop report with four pages; Oracle reporting views created and verified at 89,078 ticket rows and 29 agency rows; audit table loaded; manual refresh completed without an error; `.pbix` committed to this repository.

**Remaining evidence/documentation work:** capture and commit authentic Phase VII screenshots; complete the data-pipeline PNG and final presentation; finish the repository-wide README/status review and final live security demonstrations.
