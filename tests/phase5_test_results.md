# Phase V Test Results — To Be Completed in Oracle

**PDB:** I_20252SEN346_KEVIN_PARK_DB  
**Schema:** KEVIN_ADMIN

Do not enter PASS until the test has been run and the actual output captured.

| Object/test | Expected result | Actual result | Evidence |
|---|---|---|---|
| FN_TICKET_BALANCE valid ticket | Returns fine + penalty stages − source TOTAL_PAID | Pending | screenshots/phase5/ |
| FN_TICKET_BALANCE invalid ticket | Clear application error | Pending | screenshots/phase5/ |
| FN_IS_TICKET_FULLY_PAID | Y or N based on calculated source estimate | Pending | screenshots/phase5/ |
| FN_AGENCY_TICKET_COUNT | Correct count for agency | Pending | screenshots/phase5/ |
| PRC_SET_TICKET_DISPOSITION | Updates one matching ticket; caller rolls back | Pending | screenshots/phase5/ |
| PRC_SET_TICKET_LOCATION | Updates one matching ticket; invalid location rejected | Pending | screenshots/phase5/ |
| PRC_ADD_PENALTY_STAGE | Valid stage inserts; duplicate/invalid stage rejected | Pending | screenshots/phase5/ |
| PRC_VALIDATE_PAYMENT_INPUT | IN OUT amount rounded; negative and over-assessed inputs rejected; no source row changed | Pending | screenshots/phase5/ |
| PRC_LIST_UNPAID_TICKETS_BULK | Cursor fetches in batches of 500 | Pending | screenshots/phase5/ |
| PKG_TICKET_OPERATIONS | Spec/body compile; private helper hidden | Pending | screenshots/phase5/ |
| Transaction rollback | Test DML leaves original rows unchanged | Pending | screenshots/phase5/ |

Record normal, boundary and invalid cases, expected versus actual output, and the SQL Developer screenshot filename for each. 
