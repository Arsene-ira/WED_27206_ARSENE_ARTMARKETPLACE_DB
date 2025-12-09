-- ============================================
-- PHASE 6: STORED PROCEDURES
-- East African Art Marketplace Management System
-- ============================================

-- PROCEDURE 1: Add New Artist
-- Purpose: Insert a new artist with validation
CREATE OR REPLACE PROCEDURE sp_add_artist (
    p_name IN VARCHAR2,
    p_country IN VARCHAR2,
    p_bio IN VARCHAR2,
    p_phone IN VARCHAR2,
    p_artist_id OUT NUMBER,
    p_status OUT VARCHAR2
) AS
    v_count NUMBER;
BEGIN
    -- Validate country
    IF p_country NOT IN ('Rwanda', 'Kenya', 'Uganda', 'Tanzania', 'Burundi', 'South Sudan') THEN
        p_status := 'ERROR: Invalid country. Must be an East African country.';
        RETURN;
    END IF;
    
    -- Check for duplicate phone
    SELECT COUNT(*) INTO v_count
    FROM Artists
    WHERE phone = p_phone;
    
    IF v_count > 0 THEN
        p_status := 'ERROR: Phone number already exists.';
        RETURN;
    END IF;
    
    -- Insert new artist
    INSERT INTO Artists (
        artist_id, name, country, bio, phone, registration_date, status
    ) VALUES (
        seq_artist_id.NEXTVAL, p_name, p_country, p_bio, p_phone, SYSDATE, 'Active'
    ) RETURNING artist_id INTO p_artist_id;
    
    -- Log the action
    INSERT INTO Audit_Log (log_id, action_type, table_name, record_id, action_date, user_name, description)
    VALUES (seq_audit_id.NEXTVAL, 'INSERT', 'Artists', p_artist_id, SYSDATE, USER, 'New artist added: ' || p_name);
    
    COMMIT;
    p_status := 'SUCCESS: Artist added with ID ' || p_artist_id;
    
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        p_status := 'ERROR: Duplicate value detected.';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'ERROR: ' || SQLERRM;
END sp_add_artist;
/

-- PROCEDURE 2: Add New Artwork
-- Purpose: Insert artwork with duplicate prevention
CREATE OR REPLACE PROCEDURE sp_add_artwork (
    p_artist_id IN NUMBER,
    p_title IN VARCHAR2,
    p_category IN VARCHAR2,
    p_price IN NUMBER,
    p_description IN VARCHAR2,
    p_dimensions IN VARCHAR2,
    p_artwork_id OUT NUMBER,
    p_status OUT VARCHAR2
) AS
    v_artist_exists NUMBER;
    v_duplicate_count NUMBER;
BEGIN
    -- Validate artist exists
    SELECT COUNT(*) INTO v_artist_exists
    FROM Artists
    WHERE artist_id = p_artist_id AND status = 'Active';
    
    IF v_artist_exists = 0 THEN
        p_status := 'ERROR: Artist not found or inactive.';
        RETURN;
    END IF;
    
    -- Validate price
    IF p_price <= 0 THEN
        p_status := 'ERROR: Price must be greater than zero.';
        RETURN;
    END IF;
    
    -- Check for duplicates (title + artist + category)
    SELECT COUNT(*) INTO v_duplicate_count
    FROM Artwork
    WHERE title = p_title AND artist_id = p_artist_id AND category = p_category;
    
    IF v_duplicate_count > 0 THEN
        p_status := 'ERROR: Duplicate artwork detected. This artwork already exists.';
        RETURN;
    END IF;
    
    -- Insert artwork
    INSERT INTO Artwork (
        artwork_id, artist_id, title, category, price, stock_status, 
        date_added, description, dimensions
    ) VALUES (
        seq_artwork_id.NEXTVAL, p_artist_id, p_title, p_category, p_price, 'Available',
        SYSDATE, p_description, p_dimensions
    ) RETURNING artwork_id INTO p_artwork_id;
    
    -- Log the action
    INSERT INTO Audit_Log (log_id, action_type, table_name, record_id, action_date, user_name, description)
    VALUES (seq_audit_id.NEXTVAL, 'INSERT', 'Artwork', p_artwork_id, SYSDATE, USER, 'New artwork added: ' || p_title);
    
    COMMIT;
    p_status := 'SUCCESS: Artwork added with ID ' || p_artwork_id;
    
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        p_status := 'ERROR: Duplicate artwork detected.';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'ERROR: ' || SQLERRM;
END sp_add_artwork;
/

-- PROCEDURE 3: Place Order
-- Purpose: Create order with multiple items and update inventory
CREATE OR REPLACE PROCEDURE sp_place_order (
    p_customer_id IN NUMBER,
    p_artwork_ids IN SYS.ODCINUMBERLIST,
    p_quantities IN SYS.ODCINUMBERLIST,
    p_payment_method IN VARCHAR2,
    p_order_id OUT NUMBER,
    p_status OUT VARCHAR2
) AS
    v_customer_exists NUMBER;
    v_total_amount NUMBER := 0;
    v_artwork_price NUMBER;
    v_artwork_status VARCHAR2(20);
    v_artist_id NUMBER;
    v_commission_amount NUMBER;
BEGIN
    -- Validate customer exists
    SELECT COUNT(*) INTO v_customer_exists
    FROM Customers
    WHERE customer_id = p_customer_id;
    
    IF v_customer_exists = 0 THEN
        p_status := 'ERROR: Customer not found.';
        RETURN;
    END IF;
    
    -- Validate arrays have same length
    IF p_artwork_ids.COUNT != p_quantities.COUNT THEN
        p_status := 'ERROR: Artwork IDs and quantities must match.';
        RETURN;
    END IF;
    
    -- Create order
    INSERT INTO Orders (order_id, customer_id, order_date, total_amount, order_status, payment_method)
    VALUES (seq_order_id.NEXTVAL, p_customer_id, SYSDATE, 0, 'Pending', p_payment_method)
    RETURNING order_id INTO p_order_id;
    
    -- Process each artwork
    FOR i IN 1..p_artwork_ids.COUNT LOOP
        -- Get artwork details
        SELECT price, stock_status, artist_id 
        INTO v_artwork_price, v_artwork_status, v_artist_id
        FROM Artwork
        WHERE artwork_id = p_artwork_ids(i);
        
        -- Check availability
        IF v_artwork_status != 'Available' THEN
            ROLLBACK;
            p_status := 'ERROR: Artwork ID ' || p_artwork_ids(i) || ' is not available.';
            RETURN;
        END IF;
        
        -- Insert order item
        INSERT INTO Order_Items (order_item_id, order_id, artwork_id, quantity, item_price)
        VALUES (seq_orderitem_id.NEXTVAL, p_order_id, p_artwork_ids(i), p_quantities(i), v_artwork_price);
        
        -- Update total
        v_total_amount := v_total_amount + (v_artwork_price * p_quantities(i));
        
        -- Update artwork status
        UPDATE Artwork
        SET stock_status = 'Sold'
        WHERE artwork_id = p_artwork_ids(i);
        
        -- Calculate artist commission (70% default)
        v_commission_amount := (v_artwork_price * p_quantities(i)) * 0.70;
        
        -- Create artist payment record
        INSERT INTO Artist_Payments (payment_id, artist_id, amount, payment_date, payment_status, order_id, commission_rate)
        VALUES (seq_payment_id.NEXTVAL, v_artist_id, v_commission_amount, SYSDATE, 'Pending', p_order_id, 70.00);
    END LOOP;
    
    -- Update order total
    UPDATE Orders
    SET total_amount = v_total_amount
    WHERE order_id = p_order_id;
    
    -- Log the action
    INSERT INTO Audit_Log (log_id, action_type, table_name, record_id, action_date, user_name, description)
    VALUES (seq_audit_id.NEXTVAL, 'INSERT', 'Orders', p_order_id, SYSDATE, USER, 
            'Order placed for customer ' || p_customer_id || ', Total: ' || v_total_amount);
    
    COMMIT;
    p_status := 'SUCCESS: Order placed with ID ' || p_order_id || ', Total: $' || v_total_amount;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        p_status := 'ERROR: Artwork not found.';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'ERROR: ' || SQLERRM;
END sp_place_order;
/

-- PROCEDURE 4: Update Artwork Price
-- Purpose: Change price and log to history
CREATE OR REPLACE PROCEDURE sp_update_artwork_price (
    p_artwork_id IN NUMBER,
    p_new_price IN NUMBER,
    p_reason IN VARCHAR2,
    p_status OUT VARCHAR2
) AS
    v_old_price NUMBER;
    v_artwork_exists NUMBER;
BEGIN
    -- Validate new price
    IF p_new_price <= 0 THEN
        p_status := 'ERROR: Price must be greater than zero.';
        RETURN;
    END IF;
    
    -- Get old price
    SELECT price INTO v_old_price
    FROM Artwork
    WHERE artwork_id = p_artwork_id;
    
    -- Update price
    UPDATE Artwork
    SET price = p_new_price
    WHERE artwork_id = p_artwork_id;
    
    -- Log to price history
    INSERT INTO Price_History (history_id, artwork_id, old_price, new_price, change_date, changed_by, reason)
    VALUES (seq_pricehistory_id.NEXTVAL, p_artwork_id, v_old_price, p_new_price, SYSDATE, USER, p_reason);
    
    -- Log the action
    INSERT INTO Audit_Log (log_id, action_type, table_name, record_id, action_date, user_name, description)
    VALUES (seq_audit_id.NEXTVAL, 'UPDATE', 'Artwork', p_artwork_id, SYSDATE, USER, 
            'Price updated from ' || v_old_price || ' to ' || p_new_price);
    
    COMMIT;
    p_status := 'SUCCESS: Price updated from $' || v_old_price || ' to $' || p_new_price;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status := 'ERROR: Artwork not found.';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'ERROR: ' || SQLERRM;
END sp_update_artwork_price;
/

-- PROCEDURE 5: Update Order Status
-- Purpose: Change order status with validation
CREATE OR REPLACE PROCEDURE sp_update_order_status (
    p_order_id IN NUMBER,
    p_new_status IN VARCHAR2,
    p_status OUT VARCHAR2
) AS
    v_current_status VARCHAR2(20);
    v_order_exists NUMBER;
BEGIN
    -- Validate new status
    IF p_new_status NOT IN ('Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled') THEN
        p_status := 'ERROR: Invalid status.';
        RETURN;
    END IF;
    
    -- Get current status
    SELECT order_status INTO v_current_status
    FROM Orders
    WHERE order_id = p_order_id;
    
    -- Prevent invalid status transitions
    IF v_current_status = 'Delivered' AND p_new_status != 'Delivered' THEN
        p_status := 'ERROR: Cannot change status of delivered order.';
        RETURN;
    END IF;
    
    IF v_current_status = 'Cancelled' THEN
        p_status := 'ERROR: Cannot change status of cancelled order.';
        RETURN;
    END IF;
    
    -- Update status
    UPDATE Orders
    SET order_status = p_new_status
    WHERE order_id = p_order_id;
    
    -- If cancelling, return artwork to available
    IF p_new_status = 'Cancelled' THEN
        UPDATE Artwork a
        SET stock_status = 'Available'
        WHERE artwork_id IN (
            SELECT artwork_id FROM Order_Items WHERE order_id = p_order_id
        );
        
        -- Cancel artist payments
        UPDATE Artist_Payments
        SET payment_status = 'Failed'
        WHERE order_id = p_order_id;
    END IF;
    
    -- Log the action
    INSERT INTO Audit_Log (log_id, action_type, table_name, record_id, action_date, user_name, description)
    VALUES (seq_audit_id.NEXTVAL, 'UPDATE', 'Orders', p_order_id, SYSDATE, USER, 
            'Status changed from ' || v_current_status || ' to ' || p_new_status);
    
    COMMIT;
    p_status := 'SUCCESS: Order status updated to ' || p_new_status;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status := 'ERROR: Order not found.';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'ERROR: ' || SQLERRM;
END sp_update_order_status;
/

-- Display all procedures created
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type = 'PROCEDURE'
ORDER BY object_name;