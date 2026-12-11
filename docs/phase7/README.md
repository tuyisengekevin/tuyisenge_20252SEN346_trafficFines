# Phase VII — Documentation, Innovation and Final Presentation

Phase VII requires the complete repository, a live innovation connected to the user's PDB, a data pipeline PNG, a maximum 10-slide final presentation and a live defence.

## Repository status

- [x] Project identity and source dataset documented in the root README and dataset card.
- [x] Phase 0 research/proposal material present.
- [x] Phase I BPMN diagram and explanation present.
- [x] Phase II normalization, ERD and dictionaries present.
- [x] Phase III setup scripts and screenshots present (with the documented EM Express port exception).
- [ ] Phase IV data load, tests and query-plan evidence executed and captured.
- [x] Phase V scripts and design answers added; compile/test still pending.
- [x] Phase VI trigger, audit, role and test scripts added; execution/TKPROF evidence still pending.
- [x] Power BI selected as the Phase 0 innovation; build guide and read-only Oracle dashboard queries added.
- [ ] Power BI live Oracle dashboard built, connected and screenshotted.
- [x] Editable data pipeline Mermaid source added.
- [ ] Export final pipeline as docs/pipeline/data_pipeline.png (the editable Mermaid and SVG sources are present).
- [ ] Create final presentation PPTX using docs/presentation/final_presentation_outline.md (the existing PPTX is the proposal presentation).
- [ ] Complete screenshots and live demo rehearsal.

## Challenges and future work

Document only challenges actually encountered. Existing known project issues include: the CSV import count must be reconciled against the dataset card's 89,078 rows; Oracle XDB rejected requested EM Express port 5546 with ORA-44718, so 5547 was retained and disclosed; and the source's TOTAL_PAID field is not a transaction ledger. Future work may include a verified holiday calendar, a dedicated read-only dashboard account, data refresh automation and a genuine payment-history source if one becomes available.

## Mandatory live rule

All presented features must run on the user's own PDB with the user's own imported data. Repository scripts and screenshots are not proof of successful execution by themselves.
