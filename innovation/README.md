# Innovation — Live Parking Violations Analytics Dashboard

**Selected innovation:** Microsoft Power BI connected to the user's Oracle Database 21c project PDB. This selection follows the original innovation plan and the Phase VII requirement for a live tool connected to the user's own PDB.

## Purpose and scope

The dashboard will provide interactive views of ticket volume, agency distribution, reported fine and paid totals, daily trends and (after Phase VI is installed) permitted audit activity. It is an analytics interface, not a government ticketing/adjudication service and not a payment processor.

## Oracle connection target

- PDB: `I_20252SEN346_KEVIN_PARK_DB`
- Schema owner: `KEVIN_ADMIN`
- Main reporting views: `V_TICKET_REPORT`, `V_AGENCY_TICKET_SUMMARY`
- Additional daily trend: use the SQL query in [powerbi_dashboard_queries.sql](powerbi_dashboard_queries.sql).
- Optional audit page: only through a restricted reporting view/account after Phase VI is installed and privileges are approved.

### Find the actual PDB service name

Connect in SQL Developer to the project PDB and run:

```sql
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS PDB_NAME,
       SYS_CONTEXT('USERENV','SERVICE_NAME') AS SERVICE_NAME
FROM DUAL;
```

Use the returned service name in Power BI. Do not guess it and do not connect to CDB$ROOT.

## Build steps on the Windows computer

1. Install the current 64-bit Power BI Desktop supported by the course environment.
2. Install the 64-bit Oracle client/ODAC provider compatible with Power BI Desktop. Ensure its architecture matches Power BI (normally 64-bit).
3. Close and reopen Power BI Desktop after installing the provider.
4. Select **Home → Get data → Database → Oracle database**.
5. Enter the actual PDB service name returned by the SQL query above. If using a local listener, use the service form accepted by the Oracle client (for example, `localhost:1521/<service_name>` only after verifying the listener port and service).
6. Choose Import mode for a straightforward academic demonstration, or DirectQuery only if the installed connector and Oracle configuration support the required features.
7. Authenticate with a dedicated read-only reporting account. Do not use SYS, SYSTEM or the schema owner for routine dashboard access.
8. Select `V_TICKET_REPORT` and `V_AGENCY_TICKET_SUMMARY`. Add the daily trend query from the SQL file as a separate Oracle query if the view is not created in the database.
9. Build the report pages described below. Refresh and confirm that the data is being read from the project PDB.
10. Save the Power BI project locally as `innovation/parking_violations_dashboard.pbix` only after it has been built and tested. Do not commit passwords or credential files.

## Suggested report pages and visuals

### Page 1 — Overview
- Card: total tickets.
- Card: total recorded fine amount.
- Card: total source-reported paid amount.
- Card: estimated outstanding amount (clearly labelled as an estimate).
- Column chart: tickets by agency.
- Slicer: issue date.

### Page 2 — Agency analysis
- Bar chart: ticket count by agency.
- Bar chart: fine amount by agency.
- Table: agency name, ticket count, total fine amount and total reported paid.
- Slicer: violation category.

### Page 3 — Daily trends
- Line chart: tickets by issue date.
- Column chart: daily fine amount.
- Slicers: agency and violation category.

### Page 4 — Audit monitoring (optional)
- Allowed/denied attempts by date, table and database user.
- Only expose the minimum fields needed through a reporting view and a read-only role. Do not grant dashboard users direct write access to DML_AUDIT_LOG or HOLIDAYS.

## Suggested Power BI measures

Create measures only after confirming the imported table names and data types in the Power BI model. Example DAX (replace table names if Power BI applies a different name):

```DAX
Ticket Count = COUNTROWS(V_TICKET_REPORT)

Recorded Fine Total = SUM(V_TICKET_REPORT[FINE_AMOUNT])

Source Reported Paid Total = SUM(V_TICKET_REPORT[TOTAL_PAID])

Estimated Outstanding =
    [Recorded Fine Total] - [Source Reported Paid Total]
```

The estimated outstanding measure above does not include penalty-stage rows. If penalty totals are added, label the result as a derived estimate, not a verified payable balance.

## Security

- Create a dedicated Oracle reporting account with CREATE SESSION and SELECT on approved views only.
- Do not grant INSERT, UPDATE or DELETE on protected tables to the reporting user.
- Do not store passwords, wallets, connection strings containing secrets or credential screenshots in GitHub.
- Phase VI triggers remain the enforcement layer. Connecting Power BI must not bypass the database policy.
- Keep ticket identifiers out of public dashboard screenshots unless the lecturer explicitly needs them for a controlled demonstration.

## Evidence and live demonstration checklist

- [ ] Screenshot of the actual Power BI Oracle connection dialog with secrets hidden.
- [ ] Screenshot of a successful refresh from the project PDB.
- [ ] Screenshot of each completed dashboard page with meaningful filters.
- [ ] Show a refresh after data is present in Oracle.
- [ ] Filter by agency and issue date.
- [ ] Explain that TOTAL_PAID is a source summary, not a payment transaction ledger.
- [ ] Demonstrate that the database trigger enforces policy independently of Power BI.
- [ ] Save the real `.pbix` file locally and upload it to the repository only if it contains no credentials or sensitive data.

## Status

**Power BI is the confirmed innovation choice, but the live dashboard has not yet been built or demonstrated.** This guide is the implementation plan; it is not evidence of a working connection. The user must complete the Windows Power BI and Oracle-client steps and capture authentic screenshots.
