-- ============================================
-- PHASE 6: TESTING SCRIPT
-- East African Art Marketplace Management System
-- Test all procedures, functions, cursors, and packages
-- ============================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

-- ============================================
-- TEST 1: Test Procedures
-- ============================================

PROMPT ===== TEST 1: TESTING PROCEDURES =====

-- Test sp_add_artist
DECLARE
    v_artist_id NUMBER;
    v_status VARCHAR2(500);
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_add_artist...');
    
    sp_add_artist(
        p_name => 'Test Artist Name',
        p_country => 'Rwanda',
        p_bio => 'This is a test artist bio for testing purposes',
        p_phone => '+250788999888',
        p_artist_id => v_artist_id,
        p_status => v_status
    );
    
    DBMS_OUTPUT.PUT_LINE('Result: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Artist ID: ' || v_artist_id);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test sp_add_artwork
DECLARE
    v_artwork_id NUMBER;
    v_status VARCHAR2(500);
    v_artist_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_add_artwork...');
    
    -- Get first available artist
    SELECT artist_id INTO v_artist_id FROM Artists WHERE ROWNUM = 1;
    
    sp_add_artwork(
        p_artist_id => v_artist_id,
        p_title => 'Test Artwork ' || TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS'),
        p_category => 'Painting',
        p_price => 500.00,
        p_description => 'Test artwork description',
        p_dimensions => '50cm x 70cm',
        p_artwork_id => v_artwork_id,
        p_status => v_status
    );
    
    DBMS_OUTPUT.PUT_LINE('Result: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Artwork ID: ' || v_artwork_id);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test sp_place_order
DECLARE
    v_order_id NUMBER;
    v_status VARCHAR2(500);
    v_customer_id NUMBER;
    v_artwork_ids SYS.ODCINUMBERLIST;
    v_quantities SYS.ODCINUMBERLIST;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_place_order...');
    
    -- Get first customer and available artwork
    SELECT customer_id INTO v_customer_id FROM Customers WHERE ROWNUM = 1;
    
    SELECT artwork_id BULK COLLECT INTO v_artwork_ids 
    FROM Artwork WHERE stock_status = 'Available' AND ROWNUM <= 2;
    
    v_quantities := SYS.ODCINUMBERLIST(1, 1);
    
    sp_place_order(
        p_customer_id => v_customer_id,
        p_artwork_ids => v_artwork_ids,
        p_quantities => v_quantities,
        p_payment_method => 'Mobile Money',
        p_order_id => v_order_id,
        p_status => v_status
    );
    
    DBMS_OUTPUT.PUT_LINE('Result: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Order ID: ' || v_order_id);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test sp_update_artwork_price
DECLARE
    v_status VARCHAR2(500);
    v_artwork_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_update_artwork_price...');
    
    -- Get first available artwork
    SELECT artwork_id INTO v_artwork_id FROM Artwork WHERE ROWNUM = 1;
    
    sp_update_artwork_price(
        p_artwork_id => v_artwork_id,
        p_new_price => 750.00,
        p_reason => 'Market adjustment test',
        p_status => v_status
    );
    
    DBMS_OUTPUT.PUT_LINE('Result: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- ============================================
-- TEST 2: Test Functions
-- ============================================

PROMPT ===== TEST 2: TESTING FUNCTIONS =====

-- Test fn_calculate_total_revenue
DECLARE
    v_revenue NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing fn_calculate_total_revenue...');
    
    v_revenue := fn_calculate_total_revenue(
        p_start_date => SYSDATE - 30,
        p_end_date => SYSDATE
    );
    
    DBMS_OUTPUT.PUT_LINE('Total Revenue (Last 30 days): $' || ROUND(v_revenue, 2));
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test fn_get_artist_total_sales
DECLARE
    v_sales NUMBER;
    v_artist_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing fn_get_artist_total_sales...');
    
    SELECT artist_id INTO v_artist_id FROM Artists WHERE ROWNUM = 1;
    
    v_sales := fn_get_artist_total_sales(v_artist_id);
    
    DBMS_OUTPUT.PUT_LINE('Artist ID: ' || v_artist_id);
    DBMS_OUTPUT.PUT_LINE('Total Sales: $' || ROUND(v_sales, 2));
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test fn_validate_email
DECLARE
    v_result VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing fn_validate_email...');
    
    v_result := fn_validate_email('test@example.com');
    DBMS_OUTPUT.PUT_LINE('Email: test@example.com - Result: ' || v_result);
    
    v_result := fn_validate_email('invalid-email');
    DBMS_OUTPUT.PUT_LINE('Email: invalid-email - Result: ' || v_result);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test fn_check_artwork_availability
DECLARE
    v_result VARCHAR2(20);
    v_artwork_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing fn_check_artwork_availability...');
    
    SELECT artwork_id INTO v_artwork_id FROM Artwork WHERE stock_status = 'Available' AND ROWNUM = 1;
    
    v_result := fn_check_artwork_availability(v_artwork_id);
    DBMS_OUTPUT.PUT_LINE('Artwork ID: ' || v_artwork_id || ' - Status: ' || v_result);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- ============================================
-- TEST 3: Test Cursors
-- ============================================

PROMPT ===== TEST 3: TESTING CURSOR PROCEDURES =====

-- Test sp_process_pending_payments
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_process_pending_payments...');
    sp_process_pending_payments;
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test sp_generate_artist_sales_report
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_generate_artist_sales_report...');
    sp_generate_artist_sales_report;
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test sp_send_low_stock_alerts
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing sp_send_low_stock_alerts...');
    sp_send_low_stock_alerts;
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- ============================================
-- TEST 4: Test Window Function Views
-- ============================================

PROMPT ===== TEST 4: TESTING WINDOW FUNCTION VIEWS =====

PROMPT Top 10 Artists by Revenue Ranking:
SELECT * FROM vw_artist_sales_ranking WHERE ROWNUM <= 10;

PROMPT Top 20 Artworks by Category:
SELECT * FROM vw_artwork_category_ranking WHERE ROWNUM <= 20;

PROMPT Customer Purchase Trends (Last 15):
SELECT * FROM vw_customer_purchase_trends WHERE ROWNUM <= 15;

-- ============================================
-- TEST 5: Test Package
-- ============================================

PROMPT ===== TEST 5: TESTING PACKAGE =====

-- Test package procedure: add_artist
DECLARE
    v_artist_id NUMBER;
    v_status VARCHAR2(500);
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing pkg_art_marketplace.add_artist...');
    
    pkg_art_marketplace.add_artist(
        p_name => 'Package Test Artist',
        p_country => 'Kenya',
        p_bio => 'Artist added via package',
        p_phone => '+254700123456',
        p_artist_id => v_artist_id,
        p_status => v_status
    );
    
    DBMS_OUTPUT.PUT_LINE('Result: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test package function: get_artist_revenue
DECLARE
    v_revenue NUMBER;
    v_artist_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing pkg_art_marketplace.get_artist_revenue...');
    
    SELECT artist_id INTO v_artist_id FROM Artists WHERE ROWNUM = 1;
    
    v_revenue := pkg_art_marketplace.get_artist_revenue(v_artist_id);
    
    DBMS_OUTPUT.PUT_LINE('Artist ID: ' || v_artist_id);
    DBMS_OUTPUT.PUT_LINE('Revenue: $' || ROUND(v_revenue, 2));
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test package function: validate_artwork_availability
DECLARE
    v_available BOOLEAN;
    v_artwork_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing pkg_art_marketplace.validate_artwork_availability...');
    
    SELECT artwork_id INTO v_artwork_id FROM Artwork WHERE stock_status = 'Available' AND ROWNUM = 1;
    
    v_available := pkg_art_marketplace.validate_artwork_availability(v_artwork_id);
    
    DBMS_OUTPUT.PUT_LINE('Artwork ID: ' || v_artwork_id);
    DBMS_OUTPUT.PUT_LINE('Available: ' || CASE WHEN v_available THEN 'YES' ELSE 'NO' END);
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- Test package procedure: generate_sales_report
BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing pkg_art_marketplace.generate_sales_report...');
    
    pkg_art_marketplace.generate_sales_report(
        p_start_date => SYSDATE - 30,
        p_end_date => SYSDATE
    );
    DBMS_OUTPUT.PUT_LINE('---');
END;
/

-- ============================================
-- SUMMARY: Verify All Objects Created
-- ============================================

PROMPT ===== SUMMARY: ALL DATABASE OBJECTS =====

SELECT object_type, COUNT(*) AS object_count
FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY', 'VIEW')
GROUP BY object_type
ORDER BY object_type;

PROMPT ===== ALL PROCEDURES =====
SELECT object_name, status FROM user_objects WHERE object_type = 'PROCEDURE' ORDER BY object_name;

PROMPT ===== ALL FUNCTIONS =====
SELECT object_name, status FROM user_objects WHERE object_type = 'FUNCTION' ORDER BY object_name;

PROMPT ===== ALL PACKAGES =====
SELECT object_name, status FROM user_objects WHERE object_type IN ('PACKAGE', 'PACKAGE BODY') ORDER BY object_name;

PROMPT ===== ALL VIEWS =====
SELECT object_name, status FROM user_objects WHERE object_type = 'VIEW' ORDER BY object_name;

PROMPT ===== PHASE 6 TESTING COMPLETE =====