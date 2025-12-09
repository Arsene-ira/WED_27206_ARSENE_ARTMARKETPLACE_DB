-- ============================================
-- PHASE 7: HOLIDAY MANAGEMENT TABLE (FINAL FIX)
-- East African Art Marketplace Management System
-- Step 1: Create holiday management table and data
-- ============================================

SET SERVEROUTPUT ON;

-- Drop existing if exists
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Public_Holidays CASCADE CONSTRAINTS';
    EXECUTE IMMEDIATE 'DROP SEQUENCE seq_holiday_id';
    DBMS_OUTPUT.PUT_LINE('Dropped existing holiday objects.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('No existing holiday objects to drop.');
END;
/

-- Create Holiday table to store public holidays
-- Note: UNIQUE constraint on holiday_date automatically creates an index
CREATE TABLE Public_Holidays (
    holiday_id NUMBER(10) PRIMARY KEY,
    holiday_date DATE NOT NULL UNIQUE,
    holiday_name VARCHAR2(100) NOT NULL,
    country VARCHAR2(50) DEFAULT 'Rwanda',
    is_active VARCHAR2(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N'))
);

PROMPT Table Public_Holidays created.

-- Create sequence for holiday IDs
CREATE SEQUENCE seq_holiday_id START WITH 1 INCREMENT BY 1 NOCACHE;

PROMPT Sequence seq_holiday_id created.

-- Insert upcoming public holidays for Rwanda
-- Adjust dates as needed for your testing
BEGIN
    -- Past and current month holidays
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2024-12-25', 'Christmas Day', 'Rwanda', 'Y');
    
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2024-12-26', 'Boxing Day', 'Rwanda', 'Y');
    
    -- Upcoming holidays
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2025-01-01', 'New Year Day', 'Rwanda', 'Y');
    
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2025-02-01', 'National Heroes Day', 'Rwanda', 'Y');
    
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2025-04-07', 'Genocide Memorial Day', 'Rwanda', 'Y');
    
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2025-07-04', 'Liberation Day', 'Rwanda', 'Y');
    
    INSERT INTO Public_Holidays (holiday_id, holiday_date, holiday_name, country, is_active)
    VALUES (seq_holiday_id.NEXTVAL, DATE '2025-12-25', 'Christmas Day 2025', 'Rwanda', 'Y');
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Inserted 7 public holidays.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error inserting holidays: ' || SQLERRM);
END;
/

-- Note: No need to create idx_holiday_date because UNIQUE constraint already creates an index

-- Verify indexes on the table
PROMPT;
PROMPT ===== Indexes on Public_Holidays =====;
SELECT index_name, column_name, uniqueness
FROM user_ind_columns
WHERE table_name = 'PUBLIC_HOLIDAYS'
ORDER BY index_name, column_position;

-- Verify holidays
PROMPT;
PROMPT ===== Public Holidays in Database =====;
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
PROMPT ===== Holiday Management Table Created Successfully =====;
PROMPT Note: UNIQUE constraint on holiday_date automatically created an index.;
PROMPT No additional index needed.;