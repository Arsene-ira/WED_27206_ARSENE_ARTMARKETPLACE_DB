
-- ============================================
-- CREATE AUDIT TRIGGER LOG TABLE
-- ============================================

PROMPT Step 3: Creating Audit_Trigger_Log table...;

CREATE TABLE Audit_Trigger_Log (
    audit_id NUMBER(10) PRIMARY KEY,
    operation_type VARCHAR2(20) NOT NULL,
    table_name VARCHAR2(50) NOT NULL,
    record_id NUMBER(10),
    attempted_by VARCHAR2(50) DEFAULT USER NOT NULL,
    attempt_date DATE DEFAULT SYSDATE NOT NULL,
    attempt_day VARCHAR2(20),
    is_weekend VARCHAR2(1),
    is_holiday VARCHAR2(1),
    holiday_name VARCHAR2(100),
    status VARCHAR2(20) NOT NULL CHECK (status IN ('ALLOWED', 'DENIED')),
    reason VARCHAR2(500),
    ip_address VARCHAR2(50),
    session_id NUMBER
);

CREATE SEQUENCE seq_audit_trigger_id START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE INDEX idx_audit_trigger_date ON Audit_Trigger_Log(attempt_date);
CREATE INDEX idx_audit_trigger_status ON Audit_Trigger_Log(status);
CREATE INDEX idx_audit_trigger_user ON Audit_Trigger_Log(attempted_by);

PROMPT ✓ Audit_Trigger_Log table created;
PROMPT;

-- ============================================
-- STEP 4: CREATE RESTRICTION FUNCTIONS
-- ============================================

PROMPT Step 4: Creating restriction functions...;

-- FUNCTION 1: Log Audit Entry
CREATE OR REPLACE FUNCTION fn_log_audit_attempt (
    p_operation_type IN VARCHAR2,
    p_table_name IN VARCHAR2,
    p_record_id IN NUMBER,
    p_status IN VARCHAR2,
    p_reason IN VARCHAR2
) RETURN NUMBER
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_audit_id NUMBER;
    v_day_name VARCHAR2(20);
    v_is_weekend VARCHAR2(1);
    v_is_holiday VARCHAR2(1);
    v_holiday_name VARCHAR2(100);
    v_session_id NUMBER;
BEGIN
    -- Get session ID
    SELECT SYS_CONTEXT('USERENV', 'SESSIONID') INTO v_session_id FROM DUAL;
    
    -- Get day name
    v_day_name := TO_CHAR(SYSDATE, 'DAY');
    
    -- Check if weekend
    v_is_weekend := CASE 
        WHEN TO_CHAR(SYSDATE, 'DY') IN ('SAT', 'SUN') THEN 'Y' 
        ELSE 'N' 
    END;
    
    -- Check if holiday
    BEGIN
        SELECT 'Y', holiday_name 
        INTO v_is_holiday, v_holiday_name
        FROM Public_Holidays
        WHERE TRUNC(holiday_date) = TRUNC(SYSDATE)
        AND is_active = 'Y';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_is_holiday := 'N';
            v_holiday_name := NULL;
    END;
    
    -- Insert audit record
    INSERT INTO Audit_Trigger_Log (
        audit_id, operation_type, table_name, record_id, attempted_by,
        attempt_date, attempt_day, is_weekend, is_holiday, holiday_name,
        status, reason, session_id
    ) VALUES (
        seq_audit_trigger_id.NEXTVAL, p_operation_type, p_table_name, p_record_id, USER,
        SYSDATE, v_day_name, v_is_weekend, v_is_holiday, v_holiday_name,
        p_status, p_reason, v_session_id
    ) RETURNING audit_id INTO v_audit_id;
    
    COMMIT;
    RETURN v_audit_id;
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RETURN -1;
END fn_log_audit_attempt;
/

-- FUNCTION 2: Check if Operation is Allowed
CREATE OR REPLACE FUNCTION fn_is_operation_allowed
RETURN VARCHAR2
IS
    v_day_number NUMBER;
    v_is_holiday NUMBER;
    v_holiday_name VARCHAR2(100);
BEGIN
    -- Get current day number (1=Sunday, 2=Monday, ..., 7=Saturday)
    v_day_number := TO_CHAR(SYSDATE, 'D');
    
    -- Check if today is a weekday (Monday-Friday = 2-6)
    IF v_day_number BETWEEN 2 AND 6 THEN
        RETURN 'DENIED: Operations not allowed on weekdays (Monday-Friday)';
    END IF;
    
    -- Check if today is a public holiday
    BEGIN
        SELECT COUNT(*), MAX(holiday_name)
        INTO v_is_holiday, v_holiday_name
        FROM Public_Holidays
        WHERE TRUNC(holiday_date) = TRUNC(SYSDATE)
        AND is_active = 'Y';
        
        IF v_is_holiday > 0 THEN
            RETURN 'DENIED: Operations not allowed on public holiday (' || v_holiday_name || ')';
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            NULL;
    END;
    
    RETURN 'ALLOWED';
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'ERROR: ' || SQLERRM;
END fn_is_operation_allowed;
/

-- FUNCTION 3: Get Holiday Name
CREATE OR REPLACE FUNCTION fn_get_today_holiday_name
RETURN VARCHAR2
IS
    v_holiday_name VARCHAR2(100);
BEGIN
    SELECT holiday_name
    INTO v_holiday_name
    FROM Public_Holidays
    WHERE TRUNC(holiday_date) = TRUNC(SYSDATE)
    AND is_active = 'Y';
    
    RETURN v_holiday_name;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
    WHEN OTHERS THEN
        RETURN NULL;
END fn_get_today_holiday_name;
/

PROMPT ✓ 3 restriction functions created;
PROMPT;

-- ============================================
-- STEP 5: CREATE SIMPLE TRIGGERS
-- ============================================

PROMPT Step 5: Creating simple triggers (8 total)...;

-- Artists triggers
CREATE OR REPLACE TRIGGER trg_restrict_artist_insert
BEFORE INSERT ON Artists FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('INSERT', 'Artists', :NEW.artist_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20001, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('INSERT', 'Artists', :NEW.artist_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_artist_update
BEFORE UPDATE ON Artists FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('UPDATE', 'Artists', :OLD.artist_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20002, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('UPDATE', 'Artists', :OLD.artist_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_artist_delete
BEFORE DELETE ON Artists FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('DELETE', 'Artists', :OLD.artist_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20003, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('DELETE', 'Artists', :OLD.artist_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

-- Artwork triggers
CREATE OR REPLACE TRIGGER trg_restrict_artwork_insert
BEFORE INSERT ON Artwork FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('INSERT', 'Artwork', :NEW.artwork_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20004, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('INSERT', 'Artwork', :NEW.artwork_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_artwork_update
BEFORE UPDATE ON Artwork FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('UPDATE', 'Artwork', :OLD.artwork_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20005, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('UPDATE', 'Artwork', :OLD.artwork_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_artwork_delete
BEFORE DELETE ON Artwork FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('DELETE', 'Artwork', :OLD.artwork_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20006, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('DELETE', 'Artwork', :OLD.artwork_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

-- Orders triggers
CREATE OR REPLACE TRIGGER trg_restrict_orders_insert
BEFORE INSERT ON Orders FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('INSERT', 'Orders', :NEW.order_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20007, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('INSERT', 'Orders', :NEW.order_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_orders_update
BEFORE UPDATE ON Orders FOR EACH ROW
DECLARE
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
BEGIN
    v_check_result := fn_is_operation_allowed();
    IF v_check_result != 'ALLOWED' THEN
        v_audit_id := fn_log_audit_attempt('UPDATE', 'Orders', :OLD.order_id, 'DENIED', v_check_result);
        RAISE_APPLICATION_ERROR(-20008, v_check_result);
    ELSE
        v_audit_id := fn_log_audit_attempt('UPDATE', 'Orders', :OLD.order_id, 'ALLOWED', 'Operation allowed on weekend/non-holiday');
    END IF;
END;
/

PROMPT ✓ 8 simple triggers created;
PROMPT;

-- ============================================
-- STEP 6: CREATE COMPOUND TRIGGER
-- ============================================

PROMPT Step 6: Creating compound trigger...;

CREATE OR REPLACE TRIGGER trg_customers_compound_audit
FOR INSERT OR UPDATE OR DELETE ON Customers
COMPOUND TRIGGER
    
    TYPE t_operation_log IS TABLE OF VARCHAR2(4000) INDEX BY PLS_INTEGER;
    v_operations t_operation_log;
    v_operation_count PLS_INTEGER := 0;
    v_check_result VARCHAR2(500);
    v_audit_id NUMBER;
    v_statement_type VARCHAR2(20);
    
    BEFORE STATEMENT IS
    BEGIN
        CASE
            WHEN INSERTING THEN v_statement_type := 'INSERT';
            WHEN UPDATING THEN v_statement_type := 'UPDATE';
            WHEN DELETING THEN v_statement_type := 'DELETE';
        END CASE;
        
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('BEFORE STATEMENT: ' || v_statement_type || ' on Customers table');
        DBMS_OUTPUT.PUT_LINE('Checking restrictions...');
        
        v_check_result := fn_is_operation_allowed();
        
        IF v_check_result != 'ALLOWED' THEN
            v_audit_id := fn_log_audit_attempt(v_statement_type, 'Customers', NULL, 'DENIED', v_check_result);
            DBMS_OUTPUT.PUT_LINE('Operation DENIED: ' || v_check_result);
            DBMS_OUTPUT.PUT_LINE('========================================');
            RAISE_APPLICATION_ERROR(-20100, v_check_result);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Operation ALLOWED: Weekend/Non-holiday detected');
        END IF;
        
        v_operation_count := 0;
    END BEFORE STATEMENT;
    
    BEFORE EACH ROW IS
    BEGIN
        v_operation_count := v_operation_count + 1;
        
        IF INSERTING THEN
            v_operations(v_operation_count) := 'INSERT Customer ID: ' || :NEW.customer_id || ', Name: ' || :NEW.full_name;
            DBMS_OUTPUT.PUT_LINE('Row ' || v_operation_count || ': Preparing to INSERT customer ' || :NEW.full_name);
        ELSIF UPDATING THEN
            v_operations(v_operation_count) := 'UPDATE Customer ID: ' || :OLD.customer_id || ', Old Name: ' || :OLD.full_name || ', New Name: ' || :NEW.full_name;
            DBMS_OUTPUT.PUT_LINE('Row ' || v_operation_count || ': Preparing to UPDATE customer ' || :OLD.full_name);
        ELSIF DELETING THEN
            v_operations(v_operation_count) := 'DELETE Customer ID: ' || :OLD.customer_id || ', Name: ' || :OLD.full_name;
            DBMS_OUTPUT.PUT_LINE('Row ' || v_operation_count || ': Preparing to DELETE customer ' || :OLD.full_name);
        END IF;
    END BEFORE EACH ROW;
    
    AFTER EACH ROW IS
        v_row_audit_id NUMBER;
    BEGIN
        IF INSERTING THEN
            v_row_audit_id := fn_log_audit_attempt('INSERT', 'Customers', :NEW.customer_id, 'ALLOWED', 'Row inserted successfully: ' || :NEW.full_name);
            DBMS_OUTPUT.PUT_LINE('Row ' || v_operation_count || ': INSERT completed for ' || :NEW.full_name);
        ELSIF UPDATING THEN
            v_row_audit_id := fn_log_audit_attempt('UPDATE', 'Customers', :NEW.customer_id, 'ALLOWED', 'Row updated successfully: ' || :OLD.full_name || ' -> ' || :NEW.full_name);
            DBMS_OUTPUT.PUT_LINE('Row ' || v_operation_count || ': UPDATE completed for ' || :NEW.full_name);
        ELSIF DELETING THEN
            v_row_audit_id := fn_log_audit_attempt('DELETE', 'Customers', :OLD.customer_id, 'ALLOWED', 'Row deleted successfully: ' || :OLD.full_name);
            DBMS_OUTPUT.PUT_LINE('Row ' || v_operation_count || ': DELETE completed for ' || :OLD.full_name);
        END IF;
    END AFTER EACH ROW;
    
    AFTER STATEMENT IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('AFTER STATEMENT: ' || v_statement_type || ' completed');
        DBMS_OUTPUT.PUT_LINE('Total rows affected: ' || v_operation_count);
        
        IF v_operation_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Operations summary:');
            FOR i IN 1..v_operation_count LOOP
                DBMS_OUTPUT.PUT_LINE('  ' || i || '. ' || v_operations(i));
            END LOOP;
        END IF;
        
        DBMS_OUTPUT.PUT_LINE('========================================');
        v_operations.DELETE;
    END AFTER STATEMENT;
    
END trg_customers_compound_audit;
/

PROMPT ✓ Compound trigger created;
PROMPT;

-- ============================================
-- VERIFICATION
-- ============================================

PROMPT ========================================;
PROMPT PHASE 7 SETUP COMPLETE;
PROMPT ========================================;
PROMPT;

PROMPT Verifying objects created:;
SELECT 'Tables' AS object_type, COUNT(*) AS count FROM user_tables WHERE table_name IN ('PUBLIC_HOLIDAYS', 'AUDIT_TRIGGER_LOG')
UNION ALL
SELECT 'Functions', COUNT(*) FROM user_objects WHERE object_type = 'FUNCTION' AND object_name LIKE 'FN_%ALLOWED%'
UNION ALL
SELECT 'Triggers', COUNT(*) FROM user_triggers WHERE table_name IN ('ARTISTS', 'ARTWORK', 'ORDERS', 'CUSTOMERS');

PROMPT;
PROMPT ===== All Phase 7 Objects Created Successfully =====;
PROMPT;
PROMPT Next: Run Phase7_Testing_Complete.sql to test everything;
PROMPT;