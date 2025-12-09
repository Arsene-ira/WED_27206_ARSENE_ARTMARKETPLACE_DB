-- ============================================
-- PHASE 5: TABLE CREATION SCRIPT
-- East African Art Marketplace Management System
-- ============================================

-- Set default tablespace
ALTER SESSION SET DEFAULT_TABLESPACE = art_data;

-- 1. ARTISTS TABLE
CREATE TABLE Artists (
    artist_id NUMBER(10) PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    country VARCHAR2(50) NOT NULL CHECK (country IN ('Rwanda', 'Kenya', 'Uganda', 'Tanzania', 'Burundi', 'South Sudan')),
    bio VARCHAR2(1000),
    phone VARCHAR2(20) UNIQUE,
    registration_date DATE DEFAULT SYSDATE NOT NULL,
    status VARCHAR2(20) DEFAULT 'Active' CHECK (status IN ('Active', 'Inactive', 'Suspended'))
) TABLESPACE art_data;

-- Create index on artist name
CREATE INDEX idx_artist_name ON Artists(name) TABLESPACE art_indexes;

-- 2. ARTWORK TABLE
CREATE TABLE Artwork (
    artwork_id NUMBER(10) PRIMARY KEY,
    artist_id NUMBER(10) NOT NULL,
    title VARCHAR2(200) NOT NULL,
    category VARCHAR2(50) NOT NULL CHECK (category IN ('Painting', 'Sculpture', 'Digital', 'Craft', 'Photography', 'Mixed Media')),
    price NUMBER(10,2) NOT NULL CHECK (price > 0),
    stock_status VARCHAR2(20) DEFAULT 'Available' CHECK (stock_status IN ('Available', 'Sold', 'Reserved', 'Discontinued')),
    date_added DATE DEFAULT SYSDATE NOT NULL,
    description VARCHAR2(2000),
    dimensions VARCHAR2(100),
    CONSTRAINT fk_artwork_artist FOREIGN KEY (artist_id) REFERENCES Artists(artist_id) ON DELETE CASCADE
) TABLESPACE art_data;

-- Create indexes for artwork
CREATE INDEX idx_artwork_artist ON Artwork(artist_id) TABLESPACE art_indexes;
CREATE INDEX idx_artwork_category ON Artwork(category) TABLESPACE art_indexes;
CREATE INDEX idx_artwork_status ON Artwork(stock_status) TABLESPACE art_indexes;

-- Create unique constraint to prevent duplicates
CREATE UNIQUE INDEX idx_artwork_unique ON Artwork(title, artist_id, category) TABLESPACE art_indexes;

-- 3. CUSTOMERS TABLE
CREATE TABLE Customers (
    customer_id NUMBER(10) PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    phone VARCHAR2(20),
    address VARCHAR2(300),
    registration_date DATE DEFAULT SYSDATE NOT NULL,
    customer_type VARCHAR2(20) DEFAULT 'Individual' CHECK (customer_type IN ('Individual', 'Corporate', 'Gallery'))
) TABLESPACE art_data;

-- Create index on customer email
CREATE INDEX idx_customer_email ON Customers(email) TABLESPACE art_indexes;

-- 4. ORDERS TABLE
CREATE TABLE Orders (
    order_id NUMBER(10) PRIMARY KEY,
    customer_id NUMBER(10) NOT NULL,
    order_date DATE DEFAULT SYSDATE NOT NULL,
    total_amount NUMBER(10,2) NOT NULL CHECK (total_amount >= 0),
    order_status VARCHAR2(20) DEFAULT 'Pending' CHECK (order_status IN ('Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled')),
    payment_method VARCHAR2(30),
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
) TABLESPACE art_data;

-- Create index on order date and customer
CREATE INDEX idx_order_customer ON Orders(customer_id) TABLESPACE art_indexes;
CREATE INDEX idx_order_date ON Orders(order_date) TABLESPACE art_indexes;

-- 5. ORDER_ITEMS TABLE
CREATE TABLE Order_Items (
    order_item_id NUMBER(10) PRIMARY KEY,
    order_id NUMBER(10) NOT NULL,
    artwork_id NUMBER(10) NOT NULL,
    quantity NUMBER(3) DEFAULT 1 CHECK (quantity > 0),
    item_price NUMBER(10,2) NOT NULL CHECK (item_price > 0),
    CONSTRAINT fk_orderitem_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_orderitem_artwork FOREIGN KEY (artwork_id) REFERENCES Artwork(artwork_id) ON DELETE CASCADE
) TABLESPACE art_data;

-- Create indexes for order items
CREATE INDEX idx_orderitem_order ON Order_Items(order_id) TABLESPACE art_indexes;
CREATE INDEX idx_orderitem_artwork ON Order_Items(artwork_id) TABLESPACE art_indexes;

-- 6. ARTIST_PAYMENTS TABLE
CREATE TABLE Artist_Payments (
    payment_id NUMBER(10) PRIMARY KEY,
    artist_id NUMBER(10) NOT NULL,
    amount NUMBER(10,2) NOT NULL CHECK (amount >= 0),
    payment_date DATE DEFAULT SYSDATE NOT NULL,
    payment_status VARCHAR2(20) DEFAULT 'Pending' CHECK (payment_status IN ('Pending', 'Processed', 'Completed', 'Failed')),
    order_id NUMBER(10),
    commission_rate NUMBER(5,2) DEFAULT 70.00 CHECK (commission_rate BETWEEN 0 AND 100),
    CONSTRAINT fk_payment_artist FOREIGN KEY (artist_id) REFERENCES Artists(artist_id) ON DELETE CASCADE,
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE SET NULL
) TABLESPACE art_data;

-- Create index on artist payments
CREATE INDEX idx_payment_artist ON Artist_Payments(artist_id) TABLESPACE art_indexes;
CREATE INDEX idx_payment_date ON Artist_Payments(payment_date) TABLESPACE art_indexes;

-- 7. PRICE_HISTORY TABLE
CREATE TABLE Price_History (
    history_id NUMBER(10) PRIMARY KEY,
    artwork_id NUMBER(10) NOT NULL,
    old_price NUMBER(10,2) NOT NULL,
    new_price NUMBER(10,2) NOT NULL,
    change_date DATE DEFAULT SYSDATE NOT NULL,
    changed_by VARCHAR2(50),
    reason VARCHAR2(500),
    CONSTRAINT fk_pricehistory_artwork FOREIGN KEY (artwork_id) REFERENCES Artwork(artwork_id) ON DELETE CASCADE
) TABLESPACE art_data;

-- Create index on price history
CREATE INDEX idx_pricehistory_artwork ON Price_History(artwork_id) TABLESPACE art_indexes;
CREATE INDEX idx_pricehistory_date ON Price_History(change_date) TABLESPACE art_indexes;

-- 8. AUDIT_LOG TABLE
CREATE TABLE Audit_Log (
    log_id NUMBER(10) PRIMARY KEY,
    action_type VARCHAR2(50) NOT NULL,
    table_name VARCHAR2(50) NOT NULL,
    record_id NUMBER(10),
    action_date DATE DEFAULT SYSDATE NOT NULL,
    user_name VARCHAR2(50) DEFAULT USER,
    description VARCHAR2(500)
) TABLESPACE art_data;

-- Create index on audit log
CREATE INDEX idx_audit_date ON Audit_Log(action_date) TABLESPACE art_indexes;
CREATE INDEX idx_audit_table ON Audit_Log(table_name) TABLESPACE art_indexes;

-- 9. CREATE SEQUENCES FOR PRIMARY KEYS
CREATE SEQUENCE seq_artist_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_artwork_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_customer_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_order_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_orderitem_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_payment_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_pricehistory_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit_id START WITH 1 INCREMENT BY 1 NOCACHE;

-- Verify table creation
SELECT table_name FROM user_tables ORDER BY table_name;

COMMIT;