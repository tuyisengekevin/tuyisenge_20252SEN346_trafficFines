# Innovation — Live Parking Violations Analytics Dashboard

**Selected innovation:** Microsoft Power BI dashboard connected to the user's Oracle 21c project PDB.

## Purpose

Provide interactive views of ticket volume, agency distribution, reported fine and paid totals, daily trends and (after Phase VI is implemented) audit activity. The dashboard is an analytics interface, not a government ticketing system and not a payment processor.

## Connection target

- PDB: `I_20252SEN346_KEVIN_PARK_DB`
- Schema: `KEVIN_ADMIN`
- Oracle views: `V_TICKET_REPORT`, `V_AGENCY_TICKET_SUMMARY`
- Optional security page: `DML_AUDIT_LOG` through a restricted reporting view or approved read-only account.

## Setup plan

1. Install the matching 64-bit Oracle client/ODAC provider required by the installed Power BI Desktop version.
2. Confirm the Oracle listener service and PDB service name on the local machine.
3. In Power BI Desktop choose **Get Data → Oracle database** and enter the PDB service connection (not the CDB root).
4. Authenticate with a dedicated least-privilege reporting account. Do not use SYS, SYSTEM or the schema owner for an ordinary dashboard login.
5. Select the reporting views, build visuals and filters, and refresh from Oracle.
6. Keep passwords out of this repository. Use local credentials/credential manager and replace example connection details with the actual local service name.

## Suggested dashboard pages

- **Overview:** total ticket count, total fine amount, source-reported paid amount and estimated outstanding amount.
- **Agency analysis:** tickets by agency, rank, fine/paid summaries.
- **Daily trends:** tickets by issue date, running total and daily changes.
- **Audit monitoring:** allowed/denied DML attempts by date, table and database user (only after Phase VI audit table exists and privileges are approved).

## Live demonstration checklist

- [ ] Connect Power BI to the actual project PDB.
- [ ] Show a refresh from live Oracle views.
- [ ] Filter by agency and issue date.
- [ ] Explain that TOTAL_PAID is a source summary, not a payment transaction ledger.
- [ ] Demonstrate that the database trigger still enforces policy independently of the dashboard.
- [ ] Capture screenshots of the connected dashboard and its data source; do not submit static mock-ups as proof.

## Status

**Not yet demonstrated.** This README documents the planned connection and dashboard design. The actual Power BI file, live Oracle connection, visuals and screenshots must be created and tested on the user's computer.
