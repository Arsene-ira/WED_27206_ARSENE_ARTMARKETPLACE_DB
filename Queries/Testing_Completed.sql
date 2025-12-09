-- ============================================
-- PHASE 7: COMPREHENSIVE TESTING SCRIPT (CORRECTED)
-- East African Art Marketplace Management System
-- Test all triggers, restrictions, and audit logging
-- ============================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

-- ============================================
-- TEST 1: Check Current Day and Holiday Status
-- ============================================

PROMPT ========================================;
PROMPT TEST 1: CURRENT DAY AND HOLIDAY STATUS;
PROMPT ========================================;
PROMPT;

DECLARE
    v_current_date DATE := SYSDATE;
    v_day_name VARCHAR2(20);
    v_day_number NUMBER;
    v_is_weekend VARCHAR2(10);
    v_is_holiday NUMBER;
    v_holiday_name VARCHAR2(100);
    v_check_result VARCHAR2(500);
BEGIN
    -- Get current day info
    v_day_name := TO_CHAR(v_current_date, 'DAY');
    v_day_number := TO_CHAR(v_current_date, 'D');
    
    -- Check if weekend
    IF v_day_number IN (1, 7) THEN
        v_is_weekend := 'YES';
    ELSE
        v_is_weekend := 'NO';
    END IF;
    
    -- Check if holiday
    BEGIN
        SELECT COUNT(*), MAX(holiday_name)
        INTO v_is_holiday, v_holiday_name
        FROM Public_Holidays
        WHERE TRUNC(holiday_date) = TRUNC(v_current_date)
        AND is_active = 'Y';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_is_holiday := 0;
            v_holiday_name := 'None';
    END;
    
    -- Get restriction check result
    v_check_result := fn_is_operation_allowed();
    
    -- Display results
    DBMS_OUTPUT.PUT_LINE('Current Date: ' || TO_CHAR(v_current_date, 'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('Day of Week: ' || TRIM(v_day_name) || ' (Day Number: ' || v_day_number || ')');
    DBMS_OUTPUT.PUT_LINE('Is Weekend: ' || v_is_weekend);
    DBMS_OUTPUT.PUT_LINE('Is Holiday: ' || CASE WHEN v_is_holiday > 0 THEN 'YES (' || v_holiday_name || ')' ELSE 'NO' END);
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Restriction Check Result: ' || v_check_result);
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Expected Behavior:');
    IF v_check_result = 'ALLOWED' THEN
        DBMS_OUTPUT.PUT_LINE('  ✓ Operations SHOULD BE ALLOWED (Weekend and not a holiday)');
        DBMS_OUTPUT.PUT_LINE('  ✓ All INSERT/UPDATE/DELETE will succeed');
    ELSE
        DBMS_OUTPUT.PUT_LINE('  ✗ Operations SHOULD BE DENIED (Weekday or holiday)');
        DBMS_OUTPUT.PUT_LINE('  ✗ All INSERT/UPDATE/DELETE will be blocked');
    END IF;
    DBMS_OUTPUT.PUT_LINE('');
END;
/

-- ============================================
-- TEST 2: View All Public Holidays
-- ============================================

PROMPT ========================================;
PROMPT TEST 2: PUBLIC HOLIDAYS IN DATABASE;
PROMPT ========================================;
PROMPT;

SELECT 
    holiday_id,
    TO_CHAR(holiday_date, 'YYYY-MM-DD') AS holiday_date,
    TO_CHAR(holiday_date, 'DAY') AS day_of_week,
    holiday_name,
    country,
    is_active
FROM Public_Holidays
ORDER BY holiday_date;

PROMPT;

-- ============================================
-- TEST 3: Test Simple Triggers - INSERT
-- ============================================

PROMPT ========================================;
PROMPT TEST 3: TESTING INSERT RESTRICTIONS;
PROMPT ========================================;
PROMPT;

-- Test INSERT on Artists
DECLARE
    v_artist_id NUMBER := seq_artist_id.NEXTVAL;
    v_test_phone VARCHAR2(20) := '+25079' || TO_CHAR(SYSDATE, 'SSSSS');
BEGIN
    DBMS_OUTPUT.PUT_LINE('Attempting INSERT on Artists table...');
    DBMS_OUTPUT.PUT_LINE('Test Phone: ' || v_test_phone);
    
    INSERT INTO Artists (artist_id, name, country, bio, phone, registration_date, status)
    VALUES (v_artist_id, 'Trigger Test Artist', 'Rwanda', 'Testing trigger restrictions', 
            v_test_phone, SYSDATE, 'Active');
    
    DBMS_OUTPUT.PUT_LINE('✓ SUCCESS: Insert was ALLOWED. Artist ID: ' || v_artist_id);
    DBMS_OUTPUT.PUT_LINE('This means today is a WEEKEND and NOT a holiday.');
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('✗ DENIED: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('This means today is a WEEKDAY or HOLIDAY.');
        ROLLBACK;
END;
/

PROMPT;

-- Test INSERT on Artwork
DECLARE
    v_artwork_id NUMBER := seq_artwork_id.NEXTVAL;
    v_artist_id NUMBER;
    v_test_title VARCHAR2(200) := 'Trigger Test Artwork ' || TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
BEGIN
    SELECT artist_id INTO v_artist_id FROM Artists WHERE ROWNUM = 1;
    
    DBMS_OUTPUT.PUT_LINE('Attempting INSERT on Artwork table...');
    DBMS_OUTPUT.PUT_LINE('Test Title: ' || v_test_title);
    
    INSERT INTO Artwork (artwork_id, artist_id, title, category, price, stock_status, date_added)
    VALUES (v_artwork_id, v_artist_id, v_test_title, 'Painting', 500, 'Available', SYSDATE);
    
    DBMS_OUTPUT.PUT_LINE('✓ SUCCESS: Insert was ALLOWED. Artwork ID: ' || v_artwork_id);
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('✗ DENIED: ' || SQLERRM);
        ROLLBACK;
END;
/

PROMPT;

-- ============================================
-- TEST 4: Test Simple Triggers - UPDATE
-- ============================================

PROMPT ========================================;
PROMPT TEST 4: TESTING UPDATE RESTRICTIONS;
PROMPT ========================================;
PROMPT;

-- Test UPDATE on Artists
DECLARE
    v_artist_id NUMBER;
    v_artist_name VARCHAR2(100);
BEGIN
    SELECT artist_id, name INTO v_artist_id, v_artist_name 
    FROM Artists WHERE ROWNUM = 1;
    
    DBMS_OUTPUT.PUT_LINE('Attempting UPDATE on Artists table...');
    DBMS_OUTPUT.PUT_LINE('Artist ID: ' || v_artist_id || ' (' || v_artist_name || ')');
    
    UPDATE Artists
    SET bio = 'Updated bio for trigger test - ' || TO_CHAR(SYSDATE, 'HH24:MI:SS')
    WHERE artist_id = v_artist_id;
    
    DBMS_OUTPUT.PUT_LINE('✓ SUCCESS: Update was ALLOWED.');
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('✗ DENIED: ' || SQLERRM);
        ROLLBACK;
END;
/

PROMPT;

-- Test UPDATE on Artwork
DECLARE
    v_artwork_id NUMBER;
    v_artwork_title VARCHAR2(200);
BEGIN
    SELECT artwork_id, title INTO v_artwork_id, v_artwork_title 
    FROM Artwork WHERE ROWNUM = 1;
    
    DBMS_OUTPUT.PUT_LINE('Attempting UPDATE on Artwork table...');
    DBMS_OUTPUT.PUT_LINE('Artwork ID: ' || v_artwork_id);
    
    UPDATE Artwork
    SET description = 'Updated description for trigger test - ' || TO_CHAR(SYSDATE, 'HH24:MI:SS')
    WHERE artwork_id = v_artwork_id;
    
    DBMS_OUTPUT.PUT_LINE('✓ SUCCESS: Update was ALLOWED.');
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('✗ DENIED: ' || SQLERRM);
        ROLLBACK;
END;
/

PROMPT;

-- ============================================
-- TEST 5: Test Simple Triggers - DELETE
-- ============================================

PROMPT ========================================;
PROMPT TEST 5: TESTING DELETE RESTRICTIONS;
PROMPT ========================================;
PROMPT;

-- Test DELETE on Artists (find a test artist to delete)
DECLARE
    v_artist_id NUMBER;
    v_artist_name VARCHAR2(100);
BEGIN
    -- Find a test artist
    BEGIN
        SELECT artist_id, name INTO v_artist_id, v_artist_name 
        FROM Artists 
        WHERE name LIKE '%Test%' 
        AND ROWNUM = 1;
        
        DBMS_OUTPUT.PUT_LINE('Attempting DELETE on Artists table...');
        DBMS_OUTPUT.PUT_LINE('Artist ID: ' || v_artist_id || ' (' || v_artist_name || ')');
        
        DELETE FROM Artists WHERE artist_id = v_artist_id;
        
        DBMS_OUTPUT.PUT_LINE('✓ SUCCESS: Delete was ALLOWED.');
        COMMIT;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('INFO: No test artist found to delete. Skipping delete test.');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('✗ DENIED: ' || SQLERRM);
            ROLLBACK;
    END;
END;
/

PROMPT;

-- ============================================
-- TEST 6: Test Compound Trigger on Customers
-- ============================================

PROMPT ========================================;
PROMPT TEST 6: TESTING COMPOUND TRIGGER;
PROMPT ========================================;
PROMPT;

-- Test INSERT with compound trigger
DECLARE
    v_customer_id NUMBER := seq_customer_id.NEXTVAL;
    v_test_email VARCHAR2(100) := 'compound' || v_customer_id || '@test.com';
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing Compound Trigger - INSERT...');
    DBMS_OUTPUT.PUT_LINE('Customer ID will be: ' || v_customer_id);
    DBMS_OUTPUT.PUT_LINE('');
    
    INSERT INTO Customers (customer_id, full_name, email, phone, customer_type)
    VALUES (v_customer_id, 'Compound Test Customer', 
            v_test_email, 
            '+25078' || LPAD(v_customer_id, 7, '0'), 'Individual');
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('✓ SUCCESS: Customer inserted with compound trigger.');
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('');
        DBMS_OUTPUT.PUT_LINE('✗ DENIED: ' || SQLERRM);
        ROLLBACK;
END;
/

PROMPT;

-- ============================================
-- TEST 7: View Audit Log Results
-- ============================================

PROMPT ========================================;
PROMPT TEST 7: AUDIT LOG ENTRIES (Last 20);
PROMPT ========================================;
PROMPT;

SELECT 
    audit_id,
    operation_type,
    table_name,
    attempted_by,
    TO_CHAR(attempt_date, 'YYYY-MM-DD HH24:MI:SS') AS attempt_time,
    TRIM(attempt_day) AS day_of_week,
    is_weekend,
    is_holiday,
    holiday_name,
    status,
    SUBSTR(reason, 1, 60) AS reason
FROM Audit_Trigger_Log
ORDER BY attempt_date DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT;

-- ============================================
-- TEST 8: Audit Statistics
-- ============================================

PROMPT ========================================;
PROMPT TEST 8: AUDIT STATISTICS;
PROMPT ========================================;
PROMPT;

PROMPT Count by Operation Type and Status:;
SELECT 
    operation_type,
    status,
    COUNT(*) AS operation_count
FROM Audit_Trigger_Log
GROUP BY operation_type, status
ORDER BY operation_type, status;

PROMPT;
PROMPT Count by Table:;
SELECT 
    table_name,
    status,
    COUNT(*) AS operation_count
FROM Audit_Trigger_Log
GROUP BY table_name, status
ORDER BY table_name, status;

PROMPT;
PROMPT Count by Day Type:;
SELECT 
    CASE 
        WHEN is_weekend = 'Y' THEN 'Weekend'
        WHEN is_holiday = 'Y' THEN 'Holiday'
        ELSE 'Weekday'
    END AS day_type,
    status,
    COUNT(*) AS operation_count
FROM Audit_Trigger_Log
GROUP BY 
    CASE 
        WHEN is_weekend = 'Y' THEN 'Weekend'
        WHEN is_holiday = 'Y' THEN 'Holiday'
        ELSE 'Weekday'
    END,
    status
ORDER BY day_type, status;

PROMPT;

-- ============================================
-- TEST 9: Verify All Triggers Are Active
-- ============================================

PROMPT ========================================;
PROMPT TEST 9: ALL TRIGGERS STATUS;
PROMPT ========================================;
PROMPT;

SELECT 
    trigger_name,
    table_name,
    trigger_type,
    triggering_event,
    status
FROM user_triggers
WHERE table_name IN ('ARTISTS', 'ARTWORK', 'ORDERS', 'CUSTOMERS')
ORDER BY table_name, trigger_name;

PROMPT;

-- ============================================
-- SUMMARY
-- ============================================

PROMPT ========================================;
PROMPT PHASE 7 TESTING SUMMARY;
PROMPT ========================================;
PROMPT;
PROMPT Test Results Completed:;
PROMPT 1. Day/Holiday Check: ✓ Completed;
PROMPT 2. Holiday Table: ✓ Verified;
PROMPT 3. INSERT Restrictions: ✓ Tested;
PROMPT 4. UPDATE Restrictions: ✓ Tested;
PROMPT 5. DELETE Restrictions: ✓ Tested;
PROMPT 6. Compound Trigger: ✓ Tested;
PROMPT 7. Audit Logs: ✓ Verified;
PROMPT 8. Statistics: ✓ Generated;
PROMPT 9. Trigger Status: ✓ Confirmed;
PROMPT;
PROMPT KEY POINTS TO REMEMBER:;
PROMPT;
PROMPT If today is a WEEKDAY or HOLIDAY:;
PROMPT   - All operations should be DENIED;
PROMPT   - Audit log should show status = DENIED;
PROMPT   - Error messages: ORA-20001 to ORA-20008;
PROMPT;
PROMPT If today is a WEEKEND (and NOT a holiday):;
PROMPT   - All operations should be ALLOWED;
PROMPT   - Audit log should show status = ALLOWED;
PROMPT   - No error messages;
PROMPT;
PROMPT ========================================;
PROMPT TESTING COMPLETE;
PROMPT ========================================;