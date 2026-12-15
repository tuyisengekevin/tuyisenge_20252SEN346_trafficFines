# Phase VII — Documentation, Innovation and Final Presentation

Phase VII requires a complete and understandable repository, an innovation connected to the project PDB, a documented data pipeline, a final presentation of no more than 10 slides and a live defence.

## Repository and implementation status

- [x] Project identity, source dataset, dataset card, licence and data-quality limitations documented.
- [x] Phase 0 research log and proposal PDF.
- [x] Phase I business-process diagram and explanation.
- [x] Phase II normalization, ERD and data dictionaries.
- [x] Phase III PDB setup scripts and screenshots; EM Express port exception documented (5547 retained after ORA-44718 on requested port 5546).
- [x] Phase IV staging import and normalized load verified: 89,078 tickets; 445,390 penalty-stage rows; 11,923 locations; 29 agencies; 122 violations; 4 violation types; 29 dispositions.
- [x] Phase V functions, procedures, package, analytical queries and test evidence recorded. Review `tests/phase5_test_results.md` for the exact verified tests and remaining evidence.
- [x] Phase VI trigger compilation, weekday DML rejection, audit records, role grants, input-validation test and TKPROF reports documented. Remaining tests are explicitly listed in `tests/phase6_test_results.md`: live weekend DML, direct-DML denial using a separate non-DBA user, and independent trace files if required.
- [x] Power BI innovation built and committed: `innovation/Parking_Violations_Analytics_Dashboard.pbix`.
- [x] Power BI report connected to the project Oracle PDB; user confirmed a successful manual refresh.
- [x] Four authentic Power BI report screenshots committed under `screenshots/phase7/`.
- [x] Data pipeline diagram committed in PNG, SVG and editable Mermaid formats under `docs/pipeline/`.
- [x] Root README and innovation documentation updated to reflect the implemented work.
- [ ] Create and upload the final presentation PPTX (maximum 10 slides) to this folder.
- [ ] Email the final PPTX and GitHub repository link to the lecturer as instructed.
- [ ] Rehearse the live defence using the actual project PDB and Power BI report.

## Data pipeline

The diagram describes the implemented flow:

1. Original DC parking-violation CSV source.
2. Staging import and validation/cleaning.
3. Normalized seven-table Oracle schema in the project PDB.
4. PL/SQL calculations, procedures, triggers, security policy and autonomous audit logging.
5. Oracle reporting views and audit table.
6. Power BI report pages and analytical outputs.

See [pipeline PNG](../pipeline/data_pipeline.png), [SVG](../pipeline/data_pipeline.svg), and [editable Mermaid source](../pipeline/data_pipeline.mmd).

## Innovation

The Power BI report contains Overview, Agency Analysis, Daily Trends and Audit Monitoring pages. It uses Oracle reporting views and the DML audit table. The report is an analytics layer; the database remains responsible for business rules and DML restrictions. See [innovation guide](../../innovation/README.md) and [screenshots](../../screenshots/phase7/).

## Challenges and future work

- Oracle rejected requested EM Express HTTPS port 5546 with ORA-44718; existing port 5547 was retained and the deviation documented.
- The source dataset contains missing values, including an entirely empty VEHICLE_TYPE field. Missing source values were not fabricated.
- TOTAL_PAID is a source-reported summary, not a payment transaction ledger; the prototype does not process real payments.
- The current academic Power BI connection used schema owner KEVIN_ADMIN. A dedicated read-only reporting account is recommended for deployment.
- The Phase VI weekend DML and separate non-DBA access-denial demonstrations remain outstanding; see the test matrix rather than claiming they passed.
- Future improvements include a verified maintained holiday calendar, scheduled data refresh, a least-privilege reporting account, additional geospatial analysis and a genuine payment-history source if one becomes available.

## Mandatory live rule

Repository scripts and screenshots support the explanation but do not replace a live demonstration. Show the user's own project PDB, demonstrate a PL/SQL function or procedure, show a denied DML attempt and its audit record, explain the restricted-user test status honestly, and open the Power BI report connected to the same PDB.
