# Parking Violations Analytics and Fine Management System

**Student:** TUYISENGE Kevin  
**Student ID:** 20252SEN346  
**Group:** I  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Academic year:** 2026–2027, Semester I  
**Oracle PDB:** `I_20252SEN346_KEVIN_PARK_DB`  
**Schema owner:** `KEVIN_ADMIN`

## 1. Project overview

This academic project organizes and analyzes public parking-violation records using Oracle Database 21c and PL/SQL. It provides a normalized data model, data validation, analytical queries, database-side procedures/functions, policy triggers, audit logging and a Power BI interactive analytics dashboard connected to the project's Oracle PDB for the academic demonstration.

**Scope limitation:** This is an academic analytics and fine-monitoring prototype. It is not an official government ticketing/adjudication service and does not process real payments. The source `TOTAL_PAID` field is a summary value, not a complete payment transaction ledger.

## 2. Problem and objectives

Public parking-violation datasets are wide and difficult to analyze consistently when ticket, agency, violation, disposition, location and penalty details are stored in one flat file.

**Main objective:** design and implement a relational Oracle database that stores and analyzes the source parking-violation records and supports consistent reporting.

**Specific objectives:**
- assess the public dataset and document quality issues;
- normalize the source into a 3NF model;
- configure a dedicated Oracle PDB and tablespaces;
- stage, validate and load the CSV into normalized tables;
- implement PL/SQL operations, calculations and analytical queries;
- enforce the required weekday/holiday DML policy and audit attempts;
- connect an interactive dashboard to live Oracle views and demonstrate the system.

## 3. Data source and attribution

**Dataset:** District of Columbia — Parking Violations Issued in September 2026.

- [DC Open Data dataset page](https://opendata.dc.gov/datasets/DCGIS::parking-violations-issued-in-september-2026)
- [Data.gov catalogue](https://catalog.data.gov/dataset/parking-violations-issued-in-september-2026)
- [Raw CSV](data/raw/parking_violations.csv)
- [Dataset card, licence and data-quality analysis](data/dataset_card.md)
- **Observed dataset size:** 89,078 records and 31 columns.
- **Period:** 1–30 September 2026.
- **Licence:** Creative Commons Attribution 4.0 International (CC BY 4.0).

The raw CSV must remain unchanged. The source has no duplicate rows, ticket numbers or OBJECTID values. VEHICLE_TYPE is entirely empty; PLATE_STATE and disposition descriptions/dates have high missingness. Preserve these limitations in analysis and do not invent missing values.

## 4. Phase-by-phase work and current status

### Phase 0 — Research and proposal
- [Research log](docs/research/research_log.md)
- [Project proposal PDF](docs/proposal/project_proposal.pdf)
- [Initial project presentation](docs/presentation/project_presentation.pptx)

### Phase I — Business Process Modeling
- [Business-process diagram (PDF)](docs/business%20process/business_process_diagram.pdf)
- [Business-process explanation (PDF)](docs/business%20process/business_process_explanation.pdf)

The process covers parking-violation data processing, fine monitoring and analytics. The BPMN includes enforcement, system validation and management/analytics responsibilities.

### Phase II — Data sourcing, normalization and design
- [Dataset card](data/dataset_card.md)
- [Normalization UNF → 1NF → 2NF → 3NF](docs/design/normalization.md)
- [ERD image](docs/design/erd.png), [SVG](docs/design/erd_phase4.svg) and [editable Graphviz source](docs/design/erd.dot)
- [Logical data dictionary and 31-field mapping](docs/design/data_dictionary.md)
- [Oracle implementation data dictionary](docs/design/data_dictionary_phase4.md)

The logical model contains seven tables: ISSUING_AGENCY, VIOLATION_TYPE, VIOLATION, DISPOSITION, LOCATION, PARKING_TICKET and TICKET_PENALTY.

### Phase III — Oracle database configuration
The PDB, administrator, tablespaces, quotas and CDB ARCHIVELOG mode were configured and documented.
- [Phase III guide and observed settings](docs/phase3/README.md)
- [Phase III SQL scripts](database/setup/)
- [Phase III screenshots](screenshots/phase3/)

**Documented exception:** the assignment-required EM Express HTTPS port 5546 caused ORA-44718 (XDB port conflict). Existing port 5547 was retained to avoid changing another container's configuration. The repository does not claim that 5546 was configured.

### Phase IV — Tables, data loading and validation
- [Phase IV checklist](docs/phase4/README.md)
- [Staging/import guide](docs/phase4/staging_import_and_load_plan.md)
- [Seven-table creation script](database/setup/07_create_tables.sql)
- [Text-only staging table](database/dml/01_create_staging_table.sql)
- [Normalized load script](database/dml/02_clean_and_load_normalized_tables.sql)
- [Constraints and delete rules](database/ddl/01_constraints_and_delete_rules.sql)
- [Indexes](database/ddl/02_phase4_indexes.sql)
- [Reporting views](database/ddl/03_phase4_views.sql)
- [Referential-action tests](database/tests/02_test_referential_actions.sql)
- [Data validation queries](database/tests/03_phase4_data_validation.sql)

**Status: implemented and verified in the user's project PDB.** The staging table contained 89,078 records; the normalized load populated `PARKING_TICKET` (89,078), `TICKET_PENALTY` (445,390), `LOCATION` (11,923), `ISSUING_AGENCY` (29), `VIOLATION` (122), `VIOLATION_TYPE` (4) and `DISPOSITION` (29). The two Power BI reporting views were also created and verified. Do not rerun the table-creation script against the existing schema.

### Phase V — PL/SQL Development
- [Design answers, object inventory and installation order](plsql/README.md)
- [Procedures](plsql/procedures/)
- [Functions](plsql/functions/)
- [Package](plsql/packages/)
- [Five window-function analytics queries](analytics/phase5_analytics.sql)
- [Phase V test script](tests/phase5_plsql_tests.sql)
- [IN OUT parameter validation tests](tests/phase5_payment_input_tests.sql)
- [Recorded test results and outstanding evidence](tests/phase5_test_results.md)

**Implementation status: implemented and compiled in the user's Oracle PDB.** The user confirmed five standalone procedures, three functions, and the package specification/body are VALID; the USER_ERRORS query returned no rows. The main test block completed and was rolled back. Confirmed tests include balance and fully-paid calculations, agency count, disposition/location updates, invalid location/ticket rejection, negative penalty rejection, duplicate-stage rejection, invalid penalty-stage rejection, nonexistent-ticket rejection and package operations. The payment-input procedure's negative and over-assessed cumulative amount checks were also exercised. All 89,078 loaded tickets have five penalty-stage records, so a valid new-stage insertion test was skipped to protect the dataset.

Five analytics queries using DENSE_RANK, RANK, SUM OVER, AVG OVER and LAG were executed and committed in `analytics/phase5_analytics.sql`. The bulk cursor procedure compiled VALID; its full execution output and screenshot evidence still need to be captured. The repository test-results file distinguishes verified tests from tests still requiring evidence. Do not describe the validation procedure as payment processing: it validates a proposed cumulative amount and does not create payment transactions or update PARKING_TICKET.
### Phase VI — Advanced Programming and Auditing
- [HOLIDAYS and audit-log table script](plsql/triggers/01_holidays_and_audit_tables.sql)
- [Date-policy function](plsql/triggers/02_fn_dml_restriction_reason.sql)
- [Autonomous audit writer and policy procedure](plsql/triggers/03_prc_write_audit_log.sql)
- [Simple triggers](plsql/triggers/05_simple_table_triggers.sql)
- [Compound ticket trigger](plsql/triggers/06_compound_ticket_trigger.sql)
- [Least-privilege role script](plsql/triggers/07_security_roles_and_grants.sql)
- [Audit queries](queries/01_audit_log_queries.sql)
- [Bind-variable security example](queries/02_bind_variable_security_demo.sql)
- [Phase VI tests](tests/phase6_policy_tests.sql)
- [Phase VI report draft](docs/phase6_report.md)
- [Trace/TKPROF evidence folder](trace/)

The implementation denies protected-table DML on weekdays and on dates stored in HOLIDAYS, while preserving allowed/denied audit records in an autonomous transaction. The seven triggers were compiled and verified ENABLED; a weekday UPDATE was rejected with ORA-20104 and audited; both ALLOWED and DENIED records were observed. SQL injection-shaped numeric input was rejected. Two transactions were analyzed with TKPROF, but both came from one trace file. Outstanding demonstrations: a successful live weekend DML, a separate non-DBA user's direct-DML denial, and independent trace files if explicitly required. See the [Phase VI report](docs/phase6_report.pdf) and [test matrix](tests/phase6_test_results.md).

### Phase VII — Documentation, Innovation and Presentation
- [Phase VII checklist](docs/phase7/README.md)
- [Power BI live dashboard build guide](innovation/README.md)
- [Power BI Oracle reporting queries](innovation/powerbi_dashboard_queries.sql)
- [Data-pipeline diagram (SVG)](docs/pipeline/data_pipeline.svg) and [editable Mermaid source](docs/pipeline/data_pipeline.mmd)
- [Pipeline export instructions](docs/pipeline/README.md)
- [Final presentation outline (10 slides maximum)](docs/presentation/final_presentation_outline.md)

**Status: Power BI innovation and core documentation implemented.** The four-page Power BI report is saved at [Parking_Violations_Analytics_Dashboard.pbix](innovation/Parking_Violations_Analytics_Dashboard.pbix); the user confirmed a successful manual refresh. Four authentic report-page screenshots are stored in `screenshots/phase7/`. The pipeline diagram is available as [PNG](docs/pipeline/data_pipeline.png), [SVG](docs/pipeline/data_pipeline.svg) and [editable Mermaid](docs/pipeline/data_pipeline.mmd). The remaining major deliverable is the final maximum-10-slide presentation, followed by email submission and live-demo rehearsal. The existing `project_presentation.pptx` is the earlier project presentation, not the final Phase VII deck.

## 5. How to run the project

**Important:** these scripts are not all safe to run blindly. Check the current PDB, object existence and the phase checklist before running any DDL. The seven-table creation script has already been run in the existing schema and must not be rerun there.

1. As SYSDBA in CDB$ROOT, create/open the project PDB using the Phase III guide if setting up a fresh local installation.
2. In the project PDB, configure the administrator and tablespaces using the Phase III scripts only when needed.
3. Connect as KEVIN_ADMIN to `I_20252SEN346_KEVIN_PARK_DB`.
4. If the seven tables do not already exist, run `database/setup/07_create_tables.sql` once.
5. Create the staging table with `database/dml/01_create_staging_table.sql` once, then import the unchanged CSV using SQL Developer Import Data. Expected staging count is 89,078; reconcile any different count before loading.
6. Review and run `database/dml/02_clean_and_load_normalized_tables.sql` only after confirming the source timestamp format and all staging validations.
7. Run Phase IV constraints, referential-action tests, indexes, views and validation scripts in the order documented in `docs/phase4/README.md`.
8. Phase V objects have been compiled and several tests executed in the user's existing PDB. Review `plsql/README.md` and `tests/phase5_test_results.md` before rerunning tests; run the bulk cursor separately and capture its output.
9. Run Phase VI scripts in dependency order: tables → function → audit writer → enforcement procedure → simple triggers → compound trigger → approved role/grants. Insert only verified holiday dates.
10. Run all test scripts, record expected versus actual results, and save screenshots showing the PDB name.
11. Open `innovation/Parking_Violations_Analytics_Dashboard.pbix`. The completed academic demonstration used `KEVIN_ADMIN`; for production or a separate demonstration account, prefer a dedicated read-only reporting user. Refresh and verify the Oracle source before presenting. Complete the final presentation and live demonstration.

Never commit database passwords, wallet files, connection secrets or personal credentials. Use local credential storage and placeholders in documentation.

## 6. Repository layout

- `data/raw/` — original source CSV
- `database/setup/` — PDB, user, tablespace and core table scripts
- `database/ddl/` — constraints, indexes and views
- `database/dml/` — staging and normalized loading
- `database/tests/` — Phase IV database tests
- `docs/research/`, `docs/proposal/`, `docs/business process/`, `docs/design/` — Phases 0–II
- `docs/phase3/`, `docs/phase4/`, `docs/phase6_report.md`, `docs/phase7/` — phase guides/reports
- `plsql/procedures/`, `plsql/functions/`, `plsql/packages/`, `plsql/analytics/`, `plsql/triggers/` — Phases V–VI
- `queries/`, `tests/`, `trace/` — audit, test and performance evidence
- `innovation/` — dashboard connection and run instructions
- `docs/pipeline/`, `docs/presentation/` — Phase VII diagram and presentation
- `screenshots/phase7/` — four authentic Power BI report-page screenshots
- `screenshots/` — authentic evidence with the project PDB visible

## 7. Challenges and future work

Known challenges documented during implementation:
- CSV staging import counts must be reconciled to the dataset card's 89,078 rows before normalized loading.
- Oracle rejected requested EM Express port 5546 with ORA-44718, so 5547 was retained and the deviation documented.
- Source missingness is high for vehicle type, plate state and disposition details; the project preserves missing values rather than inventing them.
- TOTAL_PAID is a source summary, not a payment transaction ledger.

Future work may include automated dataset refresh, a verified maintained holiday calendar, a dedicated dashboard reporting user, additional geospatial analysis and a true payment-history data source if one becomes available.

## 8. References

1. District Department of Transportation. (2026). *Parking Violations Issued in September 2026* [Dataset]. Data.gov. https://catalog.data.gov/dataset/parking-violations-issued-in-september-2026
2. DC Open Data. (2026). *Parking Violations — September 2026* [CSV]. https://opendata.dc.gov/datasets/DCGIS::parking-violations-issued-in-september-2026
3. Oracle. (2026). *Oracle Database 21c documentation*. https://docs.oracle.com/en/database/oracle/oracle-database/21/
4. Creative Commons. (2013). *Attribution 4.0 International (CC BY 4.0)*. https://creativecommons.org/licenses/by/4.0/
