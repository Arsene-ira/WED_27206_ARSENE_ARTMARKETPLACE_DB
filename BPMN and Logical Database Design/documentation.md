# Phase III: Logical Model Design
## East African Art Marketplace Management System

**Student:** [Your Name]  
**Student ID:** [Your ID]  
**Group:** [Your Group]  
**Project:** East African Art Marketplace Management System  
**Date:** December 2025

---

## 1. ENTITY-RELATIONSHIP MODEL

### 1.1 Entities Overview

The database consists of **8 entities** organized to achieve Third Normal Form (3NF):

1. **ARTISTS** - Artist information and registration
2. **ARTWORK** - Art pieces available for sale
3. **CUSTOMERS** - Customer accounts and profiles
4. **ORDERS** - Sales transactions
5. **ORDER_ITEMS** - Individual items within orders (junction table)
6. **ARTIST_PAYMENTS** - Payment records to artists
7. **PRICE_HISTORY** - Historical price tracking (BI enhancement)
8. **AUDIT_LOG** - System audit trail (BI enhancement)

### 1.2 Cardinality Relationships

| Relationship | Cardinality | Description |
|-------------|-------------|-------------|
| ARTISTS → ARTWORK | 1:M | One artist can create many artworks |
| CUSTOMERS → ORDERS | 1:M | One customer can place many orders |
| ORDERS → ORDER_ITEMS | 1:M | One order contains many items |
| ARTWORK → ORDER_ITEMS | 1:M | One artwork can appear in many orders |
| ARTISTS → ARTIST_PAYMENTS | 1:M | One artist receives many payments |
| ORDERS → ARTIST_PAYMENTS | 1:M | One order generates many artist payments |
| ARTWORK → PRICE_HISTORY | 1:M | One artwork has many price changes |

---

## 2. DATA DICTIONARY

### 2.1 ARTISTS Table

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| artist_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each artist |
| name | VARCHAR2(100) | NOT NULL | Full name of the artist |
| country | VARCHAR2(50) | NOT NULL | Artist's country of origin |
| bio | VARCHAR2(1000) | NULL | Artist biography and background |
| phone | VARCHAR2(20) | UNIQUE | Contact phone number |
| email | VARCHAR2(100) | UNIQUE, NOT NULL | Email address for communication |
| registration_date | DATE | NOT NULL, DEFAULT SYSDATE | Date artist joined platform |
| status | VARCHAR2(20) | NOT NULL, DEFAULT 'ACTIVE', CHECK IN ('ACTIVE', 'INACTIVE', 'SUSPENDED') | Account status |

**Business Rules:**
- Email and phone must be unique to prevent duplicate registrations
- Status defaults to 'ACTIVE' upon registration
- Bio is optional but recommended for marketing

---

### 2.2 ARTWORK Table

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| artwork_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each artwork |
| artist_id | NUMBER(10) | FK (ARTISTS), NOT NULL | Reference to creating artist |
| title | VARCHAR2(200) | NOT NULL | Artwork title |
| category | VARCHAR2(50) | NOT NULL, CHECK IN ('PAINTING', 'SCULPTURE', 'DIGITAL', 'CRAFT', 'PHOTOGRAPHY', 'TEXTILE', 'MIXED_MEDIA') | Art category |
| price | NUMBER(10,2) | NOT NULL, CHECK > 0 | Current selling price in USD |
| stock_quantity | NUMBER(5) | NOT NULL, DEFAULT 1, CHECK >= 0 | Available quantity |
| stock_status | VARCHAR2(20) | NOT NULL, DEFAULT 'AVAILABLE', CHECK IN ('AVAILABLE', 'LOW_STOCK', 'OUT_OF_STOCK', 'RESERVED') | Inventory status |
| date_added | DATE | NOT NULL, DEFAULT SYSDATE | Date listed on platform |
| description | VARCHAR2(2000) | NULL | Detailed artwork description |

**Business Rules:**
- Price must be positive
- Stock quantity cannot be negative
- Stock status updates automatically based on quantity
- Duplicate artworks prevented via trigger

---

### 2.3 CUSTOMERS Table

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| customer_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each customer |
| full_name | VARCHAR2(100) | NOT NULL | Customer's full name |
| email | VARCHAR2(100) | UNIQUE, NOT NULL | Email for login and communication |
| phone | VARCHAR2(20) | NULL | Contact phone number |
| country | VARCHAR2(50) | NULL | Customer's country |
| registration_date | DATE | NOT NULL, DEFAULT SYSDATE | Account creation date |
| customer_type | VARCHAR2(20) | NOT NULL, DEFAULT 'INDIVIDUAL', CHECK IN ('INDIVIDUAL', 'BUSINESS', 'GALLERY', 'COLLECTOR') | Customer classification |

**Business Rules:**
- Email must be unique and valid format
- Customer type helps with targeted marketing
- Registration date tracks customer lifetime value

---

### 2.4 ORDERS Table

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| order_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each order |
| customer_id | NUMBER(10) | FK (CUSTOMERS), NOT NULL | Reference to purchasing customer |
| order_date | DATE | NOT NULL, DEFAULT SYSDATE | Date order was placed |
| total_amount | NUMBER(12,2) | NOT NULL, CHECK >= 0 | Total order value in USD |
| order_status | VARCHAR2(20) | NOT NULL, DEFAULT 'PENDING', CHECK IN ('PENDING', 'CONFIRMED', 'SHIPPED', 'DELIVERED', 'CANCELLED') | Order processing status |
| payment_method | VARCHAR2(50) | NULL | Payment method used |
| shipping_address | VARCHAR2(500) | NULL | Delivery address |

**Business Rules:**
- Order total calculated from ORDER_ITEMS
- Status workflow: PENDING → CONFIRMED → SHIPPED → DELIVERED
- Cancelled orders don't affect inventory until confirmed

---

### 2.5 ORDER_ITEMS Table

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| order_item_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each line item |
| order_id | NUMBER(10) | FK (ORDERS), NOT NULL, ON DELETE CASCADE | Reference to parent order |
| artwork_id | NUMBER(10) | FK (ARTWORK), NOT NULL | Reference to purchased artwork |
| quantity | NUMBER(5) | NOT NULL, CHECK > 0 | Number of items purchased |
| item_price | NUMBER(10,2) | NOT NULL, CHECK > 0 | Price at time of purchase |
| commission_rate | NUMBER(5,2) | DEFAULT 70.00, CHECK BETWEEN 0 AND 100 | Artist commission percentage |

**Business Rules:**
- Composite unique constraint: (order_id, artwork_id)
- Item price frozen at purchase time (price history)
- Commission rate defaults to 70% for artist
- Quantity must be positive and available in stock

---

### 2.6 ARTIST_PAYMENTS Table

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| payment_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each payment |
| artist_id | NUMBER(10) | FK (ARTISTS), NOT NULL | Reference to artist receiving payment |
| order_id | NUMBER(10) | FK (ORDERS), NOT NULL | Reference to order generating payment |
| amount | NUMBER(10,2) | NOT NULL, CHECK > 0 | Payment amount in USD |
| payment_date | DATE | NOT NULL, DEFAULT SYSDATE | Date payment was processed |
| payment_status | VARCHAR2(20) | NOT NULL, DEFAULT 'PENDING', CHECK IN ('PENDING', 'PROCESSED', 'COMPLETED', 'FAILED') | Payment processing status |

**Business Rules:**
- Amount automatically calculated from ORDER_ITEMS commission
- One payment record per artist per order
- Payment triggered when order status = 'CONFIRMED'

---

### 2.7 PRICE_HISTORY Table (BI Enhancement)

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| price_history_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each price change |
| artwork_id | NUMBER(10) | FK (ARTWORK), NOT NULL | Reference to artwork |
| old_price | NUMBER(10,2) | NOT NULL | Previous price |
| new_price | NUMBER(10,2) | NOT NULL | Updated price |
| change_date | DATE | NOT NULL, DEFAULT SYSDATE | Date of price change |
| changed_by | VARCHAR2(50) | NULL | User who made the change |

**Business Rules:**
- Automatically populated by trigger on ARTWORK update
- Maintains complete price history for analytics
- Supports price trend analysis and forecasting

---

### 2.8 AUDIT_LOG Table (BI Enhancement)

| Column Name | Data Type | Constraints | Purpose |
|------------|-----------|-------------|---------|
| audit_id | NUMBER(10) | PK, NOT NULL | Unique identifier for each audit entry |
| table_name | VARCHAR2(50) | NOT NULL | Table where operation occurred |
| operation | VARCHAR2(20) | NOT NULL, CHECK IN ('INSERT', 'UPDATE', 'DELETE') | Type of operation |
| operation_date | DATE | NOT NULL, DEFAULT SYSDATE | Timestamp of operation |
| username | VARCHAR2(50) | NOT NULL | User who performed operation |
| status | VARCHAR2(20) | NOT NULL, CHECK IN ('ALLOWED', 'DENIED') | Whether operation succeeded |
| error_message | VARCHAR2(500) | NULL | Error details if denied |

**Business Rules:**
- Tracks all DML operations (Phase VII requirement)
- Records weekend/holiday restriction violations
- Supports security auditing and compliance

---

## 3. NORMALIZATION DOCUMENTATION

### 3.1 First Normal Form (1NF)

**Requirement:** Eliminate repeating groups; ensure atomic values.

**Implementation:**
- ✅ All tables have primary keys
- ✅ No multi-valued attributes (e.g., multiple phone numbers split into separate rows if needed)
- ✅ All columns contain atomic values
- ✅ Each cell contains single value only

**Example:** Instead of storing multiple artworks in one order record, we created ORDER_ITEMS as a junction table.

---

### 3.2 Second Normal Form (2NF)

**Requirement:** Must be in 1NF + eliminate partial dependencies (all non-key attributes fully dependent on entire primary key).

**Implementation:**
- ✅ All tables with single-column PKs automatically satisfy 2NF
- ✅ ORDER_ITEMS (composite key candidate) analyzed:
  - `quantity` depends on both order_id and artwork_id ✓
  - `item_price` depends on both order_id and artwork_id ✓
  - No partial dependencies found

**Example:** `item_price` in ORDER_ITEMS depends on the specific artwork in the specific order, not just the order or just the artwork alone.

---

### 3.3 Third Normal Form (3NF)

**Requirement:** Must be in 2NF + eliminate transitive dependencies (non-key attributes depend only on PK, not on other non-key attributes).

**Implementation:**

**Original Issue:** Early design had `artist_name` in ARTWORK table
- `artwork_id` → `artist_id` → `artist_name` (transitive dependency)

**Solution:** Removed `artist_name` from ARTWORK; kept only `artist_id` FK
- Now: `artwork_id` → `artist_id` (direct dependency only)
- Artist details retrieved via JOIN with ARTISTS table

**Verification:**
- ✅ ARTISTS: All attributes depend only on artist_id
- ✅ ARTWORK: All attributes depend only on artwork_id
- ✅ CUSTOMERS: All attributes depend only on customer_id
- ✅ ORDERS: All attributes depend only on order_id
- ✅ ORDER_ITEMS: All attributes depend on (order_id, artwork_id)
- ✅ ARTIST_PAYMENTS: All attributes depend only on payment_id
- ✅ PRICE_HISTORY: All attributes depend only on price_history_id
- ✅ AUDIT_LOG: All attributes depend only on audit_id

---

## 4. BI CONSIDERATIONS

### 4.1 Fact vs. Dimension Tables

#### Dimension Tables (Descriptive Data):
- **ARTISTS** - Artist demographics and profiles
- **ARTWORK** - Product catalog with categories
- **CUSTOMERS** - Customer demographics and segments

#### Fact Tables (Transactional Data):
- **ORDERS** - Sales transactions (measures: total_amount, order_date)
- **ORDER_ITEMS** - Line-level sales (measures: quantity, item_price, commission)
- **ARTIST_PAYMENTS** - Payment transactions (measures: amount, payment_date)

#### Slowly Changing Dimensions:
- **PRICE_HISTORY** - Type 2 SCD for price tracking
- **AUDIT_LOG** - Complete change history

---

### 4.2 Analytics Capabilities

**Key Performance Indicators (KPIs):**

1. **Revenue Metrics:**
   - Total sales revenue
   - Revenue by artist/category/country
   - Average order value
   - Revenue growth rate

2. **Artist Performance:**
   - Top-selling artists
   - Artist payout totals
   - Average artwork price by artist
   - Artworks sold per artist

3. **Inventory Metrics:**
   - Stock levels by category
   - Slow-moving inventory
   - Stock turnover rate
   - Out-of-stock frequency

4. **Customer Analytics:**
   - Customer lifetime value
   - Purchase frequency
   - Customer segmentation
   - Geographic distribution

5. **Operational Metrics:**
   - Order fulfillment time
   - Payment processing time
   - System security violations (from AUDIT_LOG)

---

### 4.3 Analytical Query Examples

**Top 5 Best-Selling Artworks (Window Function):**
```sql
SELECT artwork_id, title, artist_name, total_sold, sales_rank
FROM (
    SELECT a.artwork_id, a.title, ar.name AS artist_name,
           SUM(oi.quantity) AS total_sold,
           RANK() OVER (ORDER BY SUM(oi.quantity) DESC) AS sales_rank
    FROM artwork a
    JOIN artists ar ON a.artist_id = ar.artist_id
    JOIN order_items oi ON a.artwork_id = oi.artwork_id
    GROUP BY a.artwork_id, a.title, ar.name
)
WHERE sales_rank <= 5;
```

**Revenue Trend by Month:**
```sql
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month,
       SUM(total_amount) AS monthly_revenue,
       COUNT(order_id) AS order_count,
       AVG(total_amount) AS avg_order_value
FROM orders
WHERE order_status = 'DELIVERED'
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month DESC;
```

**Artist Earnings Dashboard:**
```sql
SELECT ar.name, ar.country,
       COUNT(DISTINCT a.artwork_id) AS artworks_listed,
       SUM(ap.amount) AS total_earnings,
       AVG(a.price) AS avg_artwork_price
FROM artists ar
LEFT JOIN artwork a ON ar.artist_id = a.artist_id
LEFT JOIN artist_payments ap ON ar.artist_id = ap.artist_id
GROUP BY ar.name, ar.country
ORDER BY total_earnings DESC;
```

---

### 4.4 Aggregation Levels

**Time-based Aggregation:**
- Daily sales summaries
- Weekly order trends
- Monthly revenue reports
- Quarterly artist payouts

**Geographic Aggregation:**
- Sales by artist country
- Customer distribution by country
- Regional art preferences

**Product Aggregation:**
- Sales by category
- Price range analysis
- Stock levels by category

---

### 4.5 Audit Trail Design

**Purpose:** Track all critical operations for:
- Security compliance
- Weekend/holiday restriction enforcement (Phase VII)
- Fraud detection
- System debugging

**Logged Operations:**
- All INSERT/UPDATE/DELETE on main tables
- Denied operations during restricted times
- User actions and timestamps
- Error messages for troubleshooting

---

## 5. CONSTRAINTS SUMMARY

### 5.1 Primary Keys
- All tables have auto-incrementing NUMBER(10) PKs
- Sequences will be created for each table

### 5.2 Foreign Keys
- All FKs enforce referential integrity
- CASCADE DELETE on ORDER_ITEMS when order deleted
- RESTRICT DELETE on ARTISTS/ARTWORK to prevent orphaned records

### 5.3 Check Constraints
- Prices and amounts must be positive
- Stock quantities cannot be negative
- Status fields limited to predefined values
- Commission rates between 0 and 100

### 5.4 Unique Constraints
- Artist email and phone
- Customer email
- No composite uniques except ORDER_ITEMS (order_id, artwork_id)

### 5.5 Default Values
- Dates default to SYSDATE
- Status fields default to initial state
- Commission rate defaults to 70%

---

## 6. ASSUMPTIONS

1. **Currency:** All prices in USD for simplicity
2. **Commission Structure:** Fixed 70% to artist, 30% to platform
3. **Stock Management:** Each artwork treated as sellable units (quantity-based)
4. **Payment Processing:** Automated when order status = 'CONFIRMED'
5. **Time Zone:** All dates in server time zone
6. **Email Uniqueness:** One account per email address
7. **Price Changes:** Old orders retain original item_price (no retroactive changes)
8. **Artwork Categories:** Predefined list; expandable via ALTER TABLE
9. **Audit Retention:** Audit logs never deleted (append-only)
10. **Geographic Scope:** East African focus but supports international customers

---

## 7. INDEXES STRATEGY

**Recommended Indexes (Phase V):**

```sql
-- Foreign key indexes for join performance
CREATE INDEX idx_artwork_artist ON artwork(artist_id);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_artwork ON order_items(artwork_id);
CREATE INDEX idx_payments_artist ON artist_payments(artist_id);
CREATE INDEX idx_payments_order ON artist_payments(order_id);
CREATE INDEX idx_price_hist_artwork ON price_history(artwork_id);

-- Query optimization indexes
CREATE INDEX idx_artwork_category ON artwork(category);
CREATE INDEX idx_artwork_status ON artwork(stock_status);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_audit_table ON audit_log(table_name, operation_date);

-- Composite indexes for common queries
CREATE INDEX idx_artwork_artist_cat ON artwork(artist_id, category);
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
```

---

## 8. NEXT STEPS (PHASE IV)

1. Create Oracle pluggable database with naming convention
2. Set up tablespaces (DATA, INDEX, TEMP)
3. Create sequences for all primary keys
4. Implement all CREATE TABLE statements
5. Create indexes according to strategy above
6. Test referential integrity constraints
7. Document in GitHub with README

---

**End of Phase III Documentation**

This design achieves 3NF normalization, supports comprehensive business intelligence, and provides a solid foundation for PL/SQL development in subsequent phases.