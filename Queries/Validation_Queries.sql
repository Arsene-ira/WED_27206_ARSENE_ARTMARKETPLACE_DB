-- ============================================
-- PHASE 5: DATA VALIDATION QUERIES
-- East African Art Marketplace Management System
-- ============================================

-- 1. BASIC RETRIEVAL - Verify all tables have data
PROMPT ===== TABLE ROW COUNTS =====
SELECT 'Artists' AS Table_Name, COUNT(*) AS Row_Count FROM Artists
UNION ALL
SELECT 'Artwork', COUNT(*) FROM Artwork
UNION ALL
SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Order_Items', COUNT(*) FROM Order_Items
UNION ALL
SELECT 'Artist_Payments', COUNT(*) FROM Artist_Payments
UNION ALL
SELECT 'Price_History', COUNT(*) FROM Price_History
UNION ALL
SELECT 'Audit_Log', COUNT(*) FROM Audit_Log
ORDER BY Table_Name;

-- 2. SAMPLE DATA - View first 10 rows from each main table
PROMPT ===== SAMPLE ARTISTS =====
SELECT * FROM Artists WHERE ROWNUM <= 10 ORDER BY artist_id;

PROMPT ===== SAMPLE ARTWORK =====
SELECT * FROM Artwork WHERE ROWNUM <= 10 ORDER BY artwork_id;

PROMPT ===== SAMPLE CUSTOMERS =====
SELECT * FROM Customers WHERE ROWNUM <= 10 ORDER BY customer_id;

PROMPT ===== SAMPLE ORDERS =====
SELECT * FROM Orders WHERE ROWNUM <= 10 ORDER BY order_id;

PROMPT ===== SAMPLE ORDER ITEMS =====
SELECT * FROM Order_Items WHERE ROWNUM <= 10 ORDER BY order_item_id;

-- 3. JOIN QUERIES - Test relationships between tables
PROMPT ===== ARTWORK WITH ARTIST DETAILS =====
SELECT 
    a.artwork_id,
    a.title,
    a.category,
    a.price,
    art.name AS artist_name,
    art.country
FROM Artwork a
JOIN Artists art ON a.artist_id = art.artist_id
WHERE ROWNUM <= 20
ORDER BY a.artwork_id;

PROMPT ===== ORDERS WITH CUSTOMER DETAILS =====
SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status,
    c.full_name AS customer_name,
    c.email,
    c.customer_type
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
WHERE ROWNUM <= 20
ORDER BY o.order_date DESC;

PROMPT ===== ORDER ITEMS WITH ARTWORK AND ARTIST =====
SELECT 
    oi.order_item_id,
    oi.order_id,
    oi.quantity,
    oi.item_price,
    aw.title AS artwork_title,
    ar.name AS artist_name,
    ar.country
FROM Order_Items oi
JOIN Artwork aw ON oi.artwork_id = aw.artwork_id
JOIN Artists ar ON aw.artist_id = ar.artist_id
WHERE ROWNUM <= 20
ORDER BY oi.order_item_id;

-- 4. AGGREGATION QUERIES - Test GROUP BY functionality
PROMPT ===== ARTWORK COUNT BY CATEGORY =====
SELECT 
    category,
    COUNT(*) AS total_artworks,
    ROUND(AVG(price), 2) AS avg_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM Artwork
GROUP BY category
ORDER BY total_artworks DESC;

PROMPT ===== ARTWORK COUNT BY COUNTRY =====
SELECT 
    ar.country,
    COUNT(aw.artwork_id) AS total_artworks,
    ROUND(AVG(aw.price), 2) AS avg_price
FROM Artists ar
LEFT JOIN Artwork aw ON ar.artist_id = aw.artist_id
GROUP BY ar.country
ORDER BY total_artworks DESC;

PROMPT ===== ORDERS BY STATUS =====
SELECT 
    order_status,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS total_revenue
FROM Orders
GROUP BY order_status
ORDER BY total_orders DESC;

PROMPT ===== TOP 10 ARTISTS BY ARTWORK COUNT =====
SELECT 
    ar.artist_id,
    ar.name,
    ar.country,
    COUNT(aw.artwork_id) AS artwork_count
FROM Artists ar
LEFT JOIN Artwork aw ON ar.artist_id = aw.artist_id
GROUP BY ar.artist_id, ar.name, ar.country
ORDER BY artwork_count DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT ===== TOP 10 CUSTOMERS BY ORDER COUNT =====
SELECT 
    c.customer_id,
    c.full_name,
    c.customer_type,
    COUNT(o.order_id) AS order_count,
    ROUND(SUM(o.total_amount), 2) AS total_spent
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.customer_type
ORDER BY order_count DESC
FETCH FIRST 10 ROWS ONLY;

-- 5. SUBQUERIES - Test nested queries
PROMPT ===== ARTWORKS ABOVE AVERAGE PRICE =====
SELECT 
    artwork_id,
    title,
    category,
    price
FROM Artwork
WHERE price > (SELECT AVG(price) FROM Artwork)
ORDER BY price DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT ===== ARTISTS WITH NO ARTWORKS =====
SELECT 
    artist_id,
    name,
    country,
    status
FROM Artists
WHERE artist_id NOT IN (SELECT DISTINCT artist_id FROM Artwork)
ORDER BY artist_id;

PROMPT ===== CUSTOMERS WITH NO ORDERS =====
SELECT 
    customer_id,
    full_name,
    email,
    customer_type
FROM Customers
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders)
ORDER BY customer_id
FETCH FIRST 20 ROWS ONLY;

-- 6. CONSTRAINT VALIDATION
PROMPT ===== CHECK FOREIGN KEY INTEGRITY =====
-- Artworks without valid artists (should be 0)
SELECT COUNT(*) AS orphan_artworks
FROM Artwork aw
WHERE NOT EXISTS (SELECT 1 FROM Artists ar WHERE ar.artist_id = aw.artist_id);

-- Orders without valid customers (should be 0)
SELECT COUNT(*) AS orphan_orders
FROM Orders o
WHERE NOT EXISTS (SELECT 1 FROM Customers c WHERE c.customer_id = o.customer_id);

-- Order items without valid orders (should be 0)
SELECT COUNT(*) AS orphan_order_items
FROM Order_Items oi
WHERE NOT EXISTS (SELECT 1 FROM Orders o WHERE o.order_id = oi.order_id);

PROMPT ===== CHECK NULL CONSTRAINTS =====
-- Check for null values in NOT NULL columns
SELECT 'Artists with NULL name' AS check_type, COUNT(*) AS violation_count
FROM Artists WHERE name IS NULL
UNION ALL
SELECT 'Artwork with NULL title', COUNT(*) FROM Artwork WHERE title IS NULL
UNION ALL
SELECT 'Customers with NULL email', COUNT(*) FROM Customers WHERE email IS NULL
UNION ALL
SELECT 'Orders with NULL total_amount', COUNT(*) FROM Orders WHERE total_amount IS NULL;

PROMPT ===== CHECK VALUE CONSTRAINTS =====
-- Verify CHECK constraints
SELECT 'Artwork with negative price' AS check_type, COUNT(*) AS violation_count
FROM Artwork WHERE price <= 0
UNION ALL
SELECT 'Orders with negative total', COUNT(*) FROM Orders WHERE total_amount < 0
UNION ALL
SELECT 'Order_Items with zero quantity', COUNT(*) FROM Order_Items WHERE quantity <= 0;

-- 7. DATE RANGE ANALYSIS
PROMPT ===== ARTIST REGISTRATION TRENDS =====
SELECT 
    TO_CHAR(registration_date, 'YYYY-MM') AS registration_month,
    COUNT(*) AS new_artists
FROM Artists
GROUP BY TO_CHAR(registration_date, 'YYYY-MM')
ORDER BY registration_month DESC
FETCH FIRST 12 ROWS ONLY;

PROMPT ===== ORDER TRENDS BY MONTH =====
SELECT 
    TO_CHAR(order_date, 'YYYY-MM') AS order_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS total_revenue
FROM Orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month DESC
FETCH FIRST 12 ROWS ONLY;

-- 8. BUSINESS INTELLIGENCE QUERIES
PROMPT ===== REVENUE BY PAYMENT METHOD =====
SELECT 
    payment_method,
    COUNT(*) AS order_count,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS avg_order_value
FROM Orders
WHERE payment_method IS NOT NULL
GROUP BY payment_method
ORDER BY total_revenue DESC;

PROMPT ===== ARTIST PAYMENT STATUS SUMMARY =====
SELECT 
    payment_status,
    COUNT(*) AS payment_count,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS avg_amount
FROM Artist_Payments
GROUP BY payment_status
ORDER BY total_amount DESC;

PROMPT ===== PRICE CHANGE ANALYSIS =====
SELECT 
    artwork_id,
    COUNT(*) AS price_changes,
    MIN(old_price) AS lowest_price,
    MAX(new_price) AS highest_price,
    ROUND(MAX(new_price) - MIN(old_price), 2) AS price_range
FROM Price_History
GROUP BY artwork_id
HAVING COUNT(*) > 1
ORDER BY price_changes DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT ===== VALIDATION COMPLETE =====