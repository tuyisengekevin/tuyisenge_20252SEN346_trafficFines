-- Name: TUYISENGE Kevin | Student ID: 20252SEN346 | Group: I
-- Project: Parking Violations Analytics and Fine Management System
-- PDB: I_20252SEN346_KEVIN_PARK_DB
-- Compound trigger: enforce/audit once before the statement (even if zero rows
-- match), then use shared row/statement timing to count affected rows.
CREATE OR REPLACE TRIGGER TRG_PARKING_TICKET_POLICY
FOR INSERT OR UPDATE OR DELETE ON PARKING_TICKET
COMPOUND TRIGGER
    V_ROW_COUNT PLS_INTEGER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            PRC_ENFORCE_AND_AUDIT('PARKING_TICKET','INSERT');
        ELSIF UPDATING THEN
            PRC_ENFORCE_AND_AUDIT('PARKING_TICKET','UPDATE');
        ELSE
            PRC_ENFORCE_AND_AUDIT('PARKING_TICKET','DELETE');
        END IF;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
    BEGIN
        V_ROW_COUNT := V_ROW_COUNT + 1;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        DBMS_APPLICATION_INFO.SET_ACTION(
            'Ticket DML rows checked: ' || TO_CHAR(V_ROW_COUNT)
        );
    END AFTER STATEMENT;
END TRG_PARKING_TICKET_POLICY;
/
