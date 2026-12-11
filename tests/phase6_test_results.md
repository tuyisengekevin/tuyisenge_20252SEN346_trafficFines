# Phase VI Test Results — To Be Completed in Oracle

**PDB:** I_20252SEN346_KEVIN_PARK_DB | **Schema:** KEVIN_ADMIN

| Required test | Expected result | Actual result | Evidence |
|---|---|---|---|
| INSERT/UPDATE/DELETE weekday trigger script | Run tests/phase6_weekday_trigger_tests.sql; all three should be denied on a weekday | Pending | screenshots/phase6/ |
| INSERT on weekday | Denied with clear message | Pending | screenshots/phase6/ |
| UPDATE on weekday | Denied with clear message | Pending | screenshots/phase6/ |
| DELETE on weekday | Denied with clear message | Pending | screenshots/phase6/ |
| INSERT on weekend, not holiday | Allowed | Pending | screenshots/phase6/ |
| INSERT on a date in HOLIDAYS | Denied | Pending | screenshots/phase6/ |
| Allowed and denied attempts | Both appear in DML_AUDIT_LOG with user/date/table/operation/result | Pending | screenshots/phase6/ |
| Denied attempt survives rollback | DENIED audit row remains | Pending | screenshots/phase6/ |
| User without privilege | ORA insufficient privilege | Pending | screenshots/phase6/ |
| SQL injection-shaped input | Treated as bind value / rejected, not executed | Pending | screenshots/phase6/ |
| SQL Trace transaction A and B | Two trace files formatted with TKPROF and compared | Pending | trace/ |

## Notes

The trigger uses the database server's current date. Function-level date tests can simulate weekday/weekend/holiday dates on a normal weekday. The actual trigger's weekend allowance must be demonstrated on a weekend or in an isolated test PDB with a controlled clock. Never alter the production clock just to manufacture evidence.
