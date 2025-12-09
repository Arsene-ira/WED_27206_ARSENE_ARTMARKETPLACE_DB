-- ============================================
-- PHASE 6: PACKAGE - Art Marketplace Management
-- East African Art Marketplace Management System
-- ============================================

-- PACKAGE SPECIFICATION
-- Defines public interface for marketplace operations
CREATE OR REPLACE PACKAGE pkg_art_marketplace AS
    
    -- Public procedures
    PROCEDURE add_artist (
        p_name IN VARCHAR2,
        p_country IN VARCHAR2,
        p_bio IN VARCHAR2,
        p_phone IN VARCHAR2,
        p_artist_id OUT NUMBER,
        p_status OUT VARCHAR2
    );
    
    PROCEDURE add_artwork (
        p_artist_id IN NUMBER,
        p_title IN VARCHAR2,
        p_category IN VARCHAR2,
        p_price IN NUMBER,
        p_description IN VARCHAR2,
        p_artwork_id OUT NUMBER,
        p_status OUT VARCHAR2
    );
    
    PROCEDURE place_order (
        p_customer_id IN NUMBER,
        p_artwork_id IN NUMBER,
        p_quantity IN NUMBER,
        p_payment_method IN VARCHAR2,
        p_order_id OUT NUMBER,
        p_status OUT VARCHAR2
    );
    
    PROCEDURE process_payment (
        p_payment_id IN NUMBER,
        p_status OUT VARCHAR2
    );
    
    PROCEDURE generate_sales_report (
        p_start_date IN DATE,
        p_end_date IN DATE
    );
    
    -- Public functions
    FUNCTION get_artist_revenue (
        p_artist_id IN NUMBER
    ) RETURN NUMBER;
    
    FUNCTION get_customer_total_spent (
        p_customer_id IN NUMBER
    ) RETURN NUMBER;
    
    FUNCTION validate_artwork_availability (
        p_artwork_id IN NUMBER
    ) RETURN BOOLEAN;
    
    FUNCTION calculate_total_commission (
        p_artist_id IN NUMBER,
        p_rate IN NUMBER DEFAULT 70
    ) RETURN NUMBER;
    
END pkg_art_marketplace;
/

-- PACKAGE BODY
-- Implementation of package procedures and functions
CREATE OR REPLACE PACKAGE BODY pkg_art_marketplace AS
    
    -- Private variable for commission rate
    g_default_commission_rate CONSTANT NUMBER := 70;
    
    -- Private procedure for logging
    PROCEDURE log_action (
        p_action_type IN VARCHAR2,
        p_table_name IN VARCHAR2,
        p_record_id IN NUMBER,
        p_description IN VARCHAR2
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO Audit_Log (log_id, action_type, table_name, record_id, action_date, user_name, description)
        VALUES (seq_audit_id.NEXTVAL, p_action_type, p_table_name, p_record_id, SYSDATE, USER, p_description);
        COMMIT;
    END log_action;
    
    -- Implementation: Add Artist
    PROCEDURE add_artist (
        p_name IN VARCHAR2,
        p_country IN VARCHAR2,
        p_bio IN VARCHAR2,
        p_phone IN VARCHAR2,
        p_artist_id OUT NUMBER,
        p_status OUT VARCHAR2
    ) IS
        v_count NUMBER;
    BEGIN
        -- Validate country
        IF p_country NOT IN ('Rwanda', 'Kenya', 'Uganda', 'Tanzania', 'Burundi', 'South Sudan') THEN
            p_status := 'ERROR: Invalid East African country';
            RETURN;
        END IF;
        
        -- Check duplicate phone
        SELECT COUNT(*) INTO v_count FROM Artists WHERE phone = p_phone;
        IF v_count > 0 THEN
            p_status := 'ERROR: Phone number already exists';
            RETURN;
        END IF;
        
        -- Insert artist
        INSERT INTO Artists (artist_id, name, country, bio, phone, registration_date, status)
        VALUES (seq_artist_id.NEXTVAL, p_name, p_country, p_bio, p_phone, SYSDATE, 'Active')
        RETURNING artist_id INTO p_artist_id;
        
        log_action('INSERT', 'Artists', p_artist_id, 'Artist added: ' || p_name);
        COMMIT;
        p_status := 'SUCCESS: Artist added with ID ' || p_artist_id;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            p_status := 'ERROR: ' || SQLERRM;
    END add_artist;
    
    -- Implementation: Add Artwork
    PROCEDURE add_artwork (
        p_artist_id IN NUMBER,
        p_title IN VARCHAR2,
        p_category IN VARCHAR2,
        p_price IN NUMBER,
        p_description IN VARCHAR2,
        p_artwork_id OUT NUMBER,
        p_status OUT VARCHAR2
    ) IS
        v_artist_exists NUMBER;
    BEGIN
        -- Validate artist
        SELECT COUNT(*) INTO v_artist_exists 
        FROM Artists WHERE artist_id = p_artist_id AND status = 'Active';
        
        IF v_artist_exists = 0 THEN
            p_status := 'ERROR: Artist not found or inactive';
            RETURN;
        END IF;
        
        -- Validate price
        IF p_price <= 0 THEN
            p_status := 'ERROR: Price must be positive';
            RETURN;
        END IF;
        
        -- Insert artwork
        INSERT INTO Artwork (artwork_id, artist_id, title, category, price, stock_status, date_added, description)
        VALUES (seq_artwork_id.NEXTVAL, p_artist_id, p_title, p_category, p_price, 'Available', SYSDATE, p_description)
        RETURNING artwork_id INTO p_artwork_id;
        
        log_action('INSERT', 'Artwork', p_artwork_id, 'Artwork added: ' || p_title);
        COMMIT;
        p_status := 'SUCCESS: Artwork added with ID ' || p_artwork_id;
        
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK;
            p_status := 'ERROR: Duplicate artwork detected';
        WHEN OTHERS THEN
            ROLLBACK;
            p_status := 'ERROR: ' || SQLERRM;
    END add_artwork;
    
    -- Implementation: Place Order
    PROCEDURE place_order (
        p_customer_id IN NUMBER,
        p_artwork_id IN NUMBER,
        p_quantity IN NUMBER,
        p_payment_method IN VARCHAR2,
        p_order_id OUT NUMBER,
        p_status OUT VARCHAR2
    ) IS
        v_customer_exists NUMBER;
        v_artwork_price NUMBER;
        v_artwork_status VARCHAR2(20);
        v_artist_id NUMBER;
        v_total_amount NUMBER;
        v_commission NUMBER;
    BEGIN
        -- Validate customer
        SELECT COUNT(*) INTO v_customer_exists FROM Customers WHERE customer_id = p_customer_id;
        IF v_customer_exists = 0 THEN
            p_status := 'ERROR: Customer not found';
            RETURN;
        END IF;
        
        -- Get artwork details
        SELECT price, stock_status, artist_id
        INTO v_artwork_price, v_artwork_status, v_artist_id
        FROM Artwork WHERE artwork_id = p_artwork_id;
        
        -- Check availability
        IF v_artwork_status != 'Available' THEN
            p_status := 'ERROR: Artwork not available';
            RETURN;
        END IF;
        
        -- Calculate total
        v_total_amount := v_artwork_price * p_quantity;
        v_commission := v_total_amount * (g_default_commission_rate / 100);
        
        -- Create order
        INSERT INTO Orders (order_id, customer_id, order_date, total_amount, order_status, payment_method)
        VALUES (seq_order_id.NEXTVAL, p_customer_id, SYSDATE, v_total_amount, 'Pending', p_payment_method)
        RETURNING order_id INTO p_order_id;
        
        -- Create order item
        INSERT INTO Order_Items (order_item_id, order_id, artwork_id, quantity, item_price)
        VALUES (seq_orderitem_id.NEXTVAL, p_order_id, p_artwork_id, p_quantity, v_artwork_price);
        
        -- Update artwork status
        UPDATE Artwork SET stock_status = 'Sold' WHERE artwork_id = p_artwork_id;
        
        -- Create payment record
        INSERT INTO Artist_Payments (payment_id, artist_id, amount, payment_date, payment_status, order_id, commission_rate)
        VALUES (seq_payment_id.NEXTVAL, v_artist_id, v_commission, SYSDATE, 'Pending', p_order_id, g_default_commission_rate);
        
        log_action('INSERT', 'Orders', p_order_id, 'Order placed for $' || v_total_amount);
        COMMIT;
        p_status := 'SUCCESS: Order placed with ID ' || p_order_id;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK;
            p_status := 'ERROR: Artwork not found';
        WHEN OTHERS THEN
            ROLLBACK;
            p_status := 'ERROR: ' || SQLERRM;
    END place_order;
    
    -- Implementation: Process Payment
    PROCEDURE process_payment (
        p_payment_id IN NUMBER,
        p_status OUT VARCHAR2
    ) IS
        v_current_status VARCHAR2(20);
    BEGIN
        -- Get current status
        SELECT payment_status INTO v_current_status
        FROM Artist_Payments WHERE payment_id = p_payment_id;
        
        IF v_current_status != 'Pending' THEN
            p_status := 'ERROR: Payment already processed or failed';
            RETURN;
        END IF;
        
        -- Update status
        UPDATE Artist_Payments
        SET payment_status = 'Completed', payment_date = SYSDATE
        WHERE payment_id = p_payment_id;
        
        log_action('UPDATE', 'Artist_Payments', p_payment_id, 'Payment completed');
        COMMIT;
        p_status := 'SUCCESS: Payment processed';
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_status := 'ERROR: Payment not found';
        WHEN OTHERS THEN
            ROLLBACK;
            p_status := 'ERROR: ' || SQLERRM;
    END process_payment;
    
    -- Implementation: Generate Sales Report
    PROCEDURE generate_sales_report (
        p_start_date IN DATE,
        p_end_date IN DATE
    ) IS
        CURSOR c_sales IS
            SELECT 
                TO_CHAR(o.order_date, 'YYYY-MM-DD') AS order_date,
                COUNT(DISTINCT o.order_id) AS total_orders,
                SUM(o.total_amount) AS daily_revenue
            FROM Orders o
            WHERE o.order_date BETWEEN p_start_date AND p_end_date
            AND o.order_status NOT IN ('Cancelled')
            GROUP BY TO_CHAR(o.order_date, 'YYYY-MM-DD')
            ORDER BY order_date;
        
        v_total_revenue NUMBER := 0;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('SALES REPORT');
        DBMS_OUTPUT.PUT_LINE('Period: ' || TO_CHAR(p_start_date, 'YYYY-MM-DD') || ' to ' || TO_CHAR(p_end_date, 'YYYY-MM-DD'));
        DBMS_OUTPUT.PUT_LINE('========================================');
        
        FOR rec IN c_sales LOOP
            DBMS_OUTPUT.PUT_LINE('Date: ' || rec.order_date || 
                                ' | Orders: ' || rec.total_orders || 
                                ' | Revenue: $' || ROUND(rec.daily_revenue, 2));
            v_total_revenue := v_total_revenue + rec.daily_revenue;
        END LOOP;
        
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('Total Revenue: $' || ROUND(v_total_revenue, 2));
        DBMS_OUTPUT.PUT_LINE('========================================');
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
    END generate_sales_report;
    
    -- Implementation: Get Artist Revenue
    FUNCTION get_artist_revenue (
        p_artist_id IN NUMBER
    ) RETURN NUMBER IS
        v_revenue NUMBER := 0;
    BEGIN
        SELECT NVL(SUM(oi.quantity * oi.item_price), 0)
        INTO v_revenue
        FROM Order_Items oi
        JOIN Artwork aw ON oi.artwork_id = aw.artwork_id
        JOIN Orders o ON oi.order_id = o.order_id
        WHERE aw.artist_id = p_artist_id
        AND o.order_status NOT IN ('Cancelled');
        
        RETURN v_revenue;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END get_artist_revenue;
    
    -- Implementation: Get Customer Total Spent
    FUNCTION get_customer_total_spent (
        p_customer_id IN NUMBER
    ) RETURN NUMBER IS
        v_total NUMBER := 0;
    BEGIN
        SELECT NVL(SUM(total_amount), 0)
        INTO v_total
        FROM Orders
        WHERE customer_id = p_customer_id
        AND order_status NOT IN ('Cancelled');
        
        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END get_customer_total_spent;
    
    -- Implementation: Validate Artwork Availability
    FUNCTION validate_artwork_availability (
        p_artwork_id IN NUMBER
    ) RETURN BOOLEAN IS
        v_status VARCHAR2(20);
    BEGIN
        SELECT stock_status INTO v_status
        FROM Artwork WHERE artwork_id = p_artwork_id;
        
        RETURN (v_status = 'Available');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN FALSE;
        WHEN OTHERS THEN
            RETURN FALSE;
    END validate_artwork_availability;
    
    -- Implementation: Calculate Total Commission
    FUNCTION calculate_total_commission (
        p_artist_id IN NUMBER,
        p_rate IN NUMBER DEFAULT 70
    ) RETURN NUMBER IS
        v_total_sales NUMBER;
        v_commission NUMBER;
    BEGIN
        v_total_sales := get_artist_revenue(p_artist_id);
        v_commission := v_total_sales * (p_rate / 100);
        
        RETURN ROUND(v_commission, 2);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END calculate_total_commission;
    
END pkg_art_marketplace;
/

-- Verify package creation
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'PKG_ART_MARKETPLACE'
ORDER BY object_type;