# Complete Data Dictionary
## East African Art Marketplace Management System

**Document Version:** 1.0  
**Last Updated:** December 6, 2024  
**Database Schema:** ARTADMIN

---

## Table of Contents

1. [Artists Table](#1-artists-table)
2. [Artwork Table](#2-artwork-table)
3. [Customers Table](#3-customers-table)
4. [Orders Table](#4-orders-table)
5. [Order_Items Table](#5-order_items-table)
6. [Artist_Payments Table](#6-artist_payments-table)
7. [Price_History Table](#7-price_history-table)
8. [Audit_Log Table](#8-audit_log-table)
9. [Public_Holidays Table](#9-public_holidays-table)
10. [Audit_Trigger_Log Table](#10-audit_trigger_log-table)
11. [Sequences](#11-sequences)
12. [Indexes](#12-indexes)
13. [Constraints Summary](#13-constraints-summary)

---

## 1. Artists Table

**Purpose:** Stores information about artists registered on the marketplace platform.

**Table Name:** `Artists`  
**Primary Key:** `artist_id`  
**Row Count:** 150

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `artist_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each artist |
| `name` | VARCHAR2(100) | NO | - | NOT NULL | Full name of the artist |
| `country` | VARCHAR2(50) | NO | - | NOT NULL, CHECK | Country of origin (Rwanda, Kenya, Uganda, Tanzania, Burundi, South Sudan) |
| `bio` | VARCHAR2(1000) | YES | - | - | Artist biography and background |
| `phone` | VARCHAR2(20) | YES | - | UNIQUE | Contact phone number (format: +XXX...) |
| `registration_date` | DATE | NO | SYSDATE | NOT NULL | Date artist registered on platform |
| `status` | VARCHAR2(20) | NO | 'Active' | CHECK | Artist account status (Active, Inactive, Suspended) |

### Check Constraints

```sql
country IN ('Rwanda', 'Kenya', 'Uganda', 'Tanzania', 'Burundi', 'South Sudan')
status IN ('Active', 'Inactive', 'Suspended')
```

### Indexes

- `PK_ARTISTS` (Primary Key) on `artist_id`
- `UK_ARTISTS_PHONE` (Unique) on `phone`
- `IDX_ARTIST_NAME` on `name`

### Business Rules

- Each artist must have a unique phone number
- Only East African countries are allowed
- Default status is 'Active' upon registration
- Phone number format should include country code

### Sample Data

```sql
INSERT INTO Artists VALUES (1, 'Artist_RW_001', 'Rwanda', 'Talented Rwandan artist...', '+250780000001', '2024-01-15', 'Active');
```

---

## 2. Artwork Table

**Purpose:** Catalog of all artworks listed on the platform with pricing and availability.

**Table Name:** `Artwork`  
**Primary Key:** `artwork_id`  
**Foreign Keys:** `artist_id` → Artists(artist_id)  
**Row Count:** 500

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `artwork_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each artwork |
| `artist_id` | NUMBER(10) | NO | - | FOREIGN KEY, NOT NULL | Reference to Artists table |
| `title` | VARCHAR2(200) | NO | - | NOT NULL | Title of the artwork |
| `category` | VARCHAR2(50) | NO | - | NOT NULL, CHECK | Artwork category/type |
| `price` | NUMBER(10,2) | NO | - | NOT NULL, CHECK | Price in USD (must be > 0) |
| `stock_status` | VARCHAR2(20) | NO | 'Available' | CHECK | Current availability status |
| `date_added` | DATE | NO | SYSDATE | NOT NULL | Date artwork was added to catalog |
| `description` | VARCHAR2(2000) | YES | - | - | Detailed description of the artwork |
| `dimensions` | VARCHAR2(100) | YES | - | - | Physical dimensions (e.g., "50cm x 70cm") |

### Check Constraints

```sql
category IN ('Painting', 'Sculpture', 'Digital', 'Craft', 'Photography', 'Mixed Media')
stock_status IN ('Available', 'Sold', 'Reserved', 'Discontinued')
price > 0
```

### Indexes

- `PK_ARTWORK` (Primary Key) on `artwork_id`
- `FK_ARTWORK_ARTIST` (Foreign Key) on `artist_id`
- `IDX_ARTWORK_ARTIST` on `artist_id`
- `IDX_ARTWORK_CATEGORY` on `category`
- `IDX_ARTWORK_STATUS` on `stock_status`
- `IDX_ARTWORK_UNIQUE` (Unique) on `(title, artist_id, category)`

### Business Rules

- Each artwork belongs to exactly one artist
- Combination of (title, artist_id, category) must be unique (prevents duplicates)
- Price must be positive
- Stock status automatically updates when sold
- Artist cannot be deleted if they have artwork (CASCADE delete)

### Sample Data

```sql
INSERT INTO Artwork VALUES (1, 1, 'Sunset Over Kigali', 'Painting', 750.00, 'Available', SYSDATE, 'Beautiful landscape...', '60cm x 80cm');
```

---

## 3. Customers Table

**Purpose:** Stores customer/buyer information for order processing.

**Table Name:** `Customers`  
**Primary Key:** `customer_id`  
**Row Count:** 200

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `customer_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each customer |
| `full_name` | VARCHAR2(100) | NO | - | NOT NULL | Customer's full name |
| `email` | VARCHAR2(100) | NO | - | UNIQUE, NOT NULL | Email address (unique) |
| `phone` | VARCHAR2(20) | YES | - | - | Contact phone number |
| `address` | VARCHAR2(300) | YES | - | - | Physical/shipping address |
| `registration_date` | DATE | NO | SYSDATE | NOT NULL | Date customer registered |
| `customer_type` | VARCHAR2(20) | NO | 'Individual' | CHECK | Type of customer |

### Check Constraints

```sql
customer_type IN ('Individual', 'Corporate', 'Gallery')
```

### Indexes

- `PK_CUSTOMERS` (Primary Key) on `customer_id`
- `UK_CUSTOMERS_EMAIL` (Unique) on `email`

### Business Rules

- Email must be unique across all customers
- Default customer type is 'Individual'
- Email format should be validated by application layer

### Sample Data

```sql
INSERT INTO Customers VALUES (1, 'John Doe', 'john@example.com', '+250780000100', 'Kigali, Rwanda', SYSDATE, 'Individual');
```

---

## 4. Orders Table

**Purpose:** Records all customer orders placed on the platform.

**Table Name:** `Orders`  
**Primary Key:** `order_id`  
**Foreign Keys:** `customer_id` → Customers(customer_id)  
**Row Count:** 300

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `order_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each order |
| `customer_id` | NUMBER(10) | NO | - | FOREIGN KEY, NOT NULL | Reference to Customers table |
| `order_date` | DATE | NO | SYSDATE | NOT NULL | Date and time order was placed |
| `total_amount` | NUMBER(10,2) | NO | - | NOT NULL, CHECK | Total order value in USD |
| `order_status` | VARCHAR2(20) | NO | 'Pending' | CHECK | Current order status |
| `payment_method` | VARCHAR2(30) | YES | - | - | Payment method used |

### Check Constraints

```sql
order_status IN ('Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled')
total_amount >= 0
```

### Indexes

- `PK_ORDERS` (Primary Key) on `order_id`
- `FK_ORDER_CUSTOMER` (Foreign Key) on `customer_id`
- `IDX_ORDER_CUSTOMER` on `customer_id`
- `IDX_ORDER_DATE` on `order_date`

### Business Rules

- Each order belongs to one customer
- Total amount is sum of all order items
- Order status follows workflow: Pending → Confirmed → Shipped → Delivered
- Cancelled orders cannot be modified
- Payment methods: Mobile Money, Credit Card, Bank Transfer, Cash

### Sample Data

```sql
INSERT INTO Orders VALUES (1, 1, SYSDATE, 1500.00, 'Pending', 'Mobile Money');
```

---

## 5. Order_Items Table

**Purpose:** Line items for each order, linking orders to specific artworks.

**Table Name:** `Order_Items`  
**Primary Key:** `order_item_id`  
**Foreign Keys:**
- `order_id` → Orders(order_id)
- `artwork_id` → Artwork(artwork_id)  
**Row Count:** 600

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `order_item_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each line item |
| `order_id` | NUMBER(10) | NO | - | FOREIGN KEY, NOT NULL | Reference to Orders table |
| `artwork_id` | NUMBER(10) | NO | - | FOREIGN KEY, NOT NULL | Reference to Artwork table |
| `quantity` | NUMBER(3) | NO | 1 | CHECK | Number of items (typically 1 for art) |
| `item_price` | NUMBER(10,2) | NO | - | NOT NULL, CHECK | Price snapshot at time of order |

### Check Constraints

```sql
quantity > 0
item_price > 0
```

### Indexes

- `PK_ORDER_ITEMS` (Primary Key) on `order_item_id`
- `FK_ORDERITEM_ORDER` (Foreign Key) on `order_id`
- `FK_ORDERITEM_ARTWORK` (Foreign Key) on `artwork_id`
- `IDX_ORDERITEM_ORDER` on `order_id`
- `IDX_ORDERITEM_ARTWORK` on `artwork_id`

### Business Rules

- Each order can have multiple items
- Price is captured at time of order (price snapshot)
- Quantity typically 1 for unique artworks
- Deleting an order cascades to delete its items

### Sample Data

```sql
INSERT INTO Order_Items VALUES (1, 1, 1, 1, 750.00);
```

---

## 6. Artist_Payments Table

**Purpose:** Tracks commission payments owed to artists for sold artwork.

**Table Name:** `Artist_Payments`  
**Primary Key:** `payment_id`  
**Foreign Keys:**
- `artist_id` → Artists(artist_id)
- `order_id` → Orders(order_id)  
**Row Count:** 250

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `payment_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each payment |
| `artist_id` | NUMBER(10) | NO | - | FOREIGN KEY, NOT NULL | Reference to Artists table |
| `amount` | NUMBER(10,2) | NO | - | NOT NULL, CHECK | Payment amount in USD |
| `payment_date` | DATE | NO | SYSDATE | NOT NULL | Date payment was created/processed |
| `payment_status` | VARCHAR2(20) | NO | 'Pending' | CHECK | Current payment status |
| `order_id` | NUMBER(10) | YES | - | FOREIGN KEY | Reference to originating order |
| `commission_rate` | NUMBER(5,2) | NO | 70.00 | CHECK | Commission percentage (default 70%) |

### Check Constraints

```sql
payment_status IN ('Pending', 'Processed', 'Completed', 'Failed')
amount >= 0
commission_rate BETWEEN 0 AND 100
```

### Indexes

- `PK_ARTIST_PAYMENTS` (Primary Key) on `payment_id`
- `FK_PAYMENT_ARTIST` (Foreign Key) on `artist_id`
- `FK_PAYMENT_ORDER` (Foreign Key) on `order_id`
- `IDX_PAYMENT_ARTIST` on `artist_id`
- `IDX_PAYMENT_DATE` on `payment_date`

### Business Rules

- Default commission rate is 70% (artist gets 70%, platform keeps 30%)
- Payment amount = (order_item_price * quantity) * (commission_rate / 100)
- Status workflow: Pending → Processed → Completed
- Failed payments may need manual intervention

### Sample Data

```sql
INSERT INTO Artist_Payments VALUES (1, 1, 525.00, SYSDATE, 'Pending', 1, 70.00);
```

---

## 7. Price_History Table

**Purpose:** Audit trail of all price changes for artworks.

**Table Name:** `Price_History`  
**Primary Key:** `history_id`  
**Foreign Keys:** `artwork_id` → Artwork(artwork_id)  
**Row Count:** 100

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `history_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each price change |
| `artwork_id` | NUMBER(10) | NO | - | FOREIGN KEY, NOT NULL | Reference to Artwork table |
| `old_price` | NUMBER(10,2) | NO | - | NOT NULL | Price before change |
| `new_price` | NUMBER(10,2) | NO | - | NOT NULL | Price after change |
| `change_date` | DATE | NO | SYSDATE | NOT NULL | Date and time of price change |
| `changed_by` | VARCHAR2(50) | YES | - | - | User who made the change |
| `reason` | VARCHAR2(500) | YES | - | - | Reason for price change |

### Indexes

- `PK_PRICE_HISTORY` (Primary Key) on `history_id`
- `FK_PRICEHISTORY_ARTWORK` (Foreign Key) on `artwork_id`
- `IDX_PRICEHISTORY_ARTWORK` on `artwork_id`
- `IDX_PRICEHISTORY_DATE` on `change_date`

### Business Rules

- Automatically populated by trigger on Artwork price updates
- Provides complete price audit trail
- Cannot be deleted or modified (audit integrity)
- Useful for price trend analysis

### Sample Data

```sql
INSERT INTO Price_History VALUES (1, 1, 700.00, 750.00, SYSDATE, 'ARTADMIN', 'Market adjustment');
```

---

## 8. Audit_Log Table

**Purpose:** General system audit log for tracking all database operations.

**Table Name:** `Audit_Log`  
**Primary Key:** `log_id`  
**Row Count:** 150+

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `log_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each log entry |
| `action_type` | VARCHAR2(50) | NO | - | NOT NULL | Type of operation (INSERT, UPDATE, DELETE, SELECT) |
| `table_name` | VARCHAR2(50) | NO | - | NOT NULL | Table affected by operation |
| `record_id` | NUMBER(10) | YES | - | - | ID of affected record |
| `action_date` | DATE | NO | SYSDATE | NOT NULL | Date and time of operation |
| `user_name` | VARCHAR2(50) | NO | USER | - | Database user who performed operation |
| `description` | VARCHAR2(500) | YES | - | - | Additional details about operation |

### Indexes

- `PK_AUDIT_LOG` (Primary Key) on `log_id`
- `IDX_AUDIT_DATE` on `action_date`
- `IDX_AUDIT_TABLE` on `table_name`

### Business Rules

- Automatically populated by procedures and triggers
- Provides accountability and forensic capability
- Cannot be modified by regular users
- Retention policy: Keep for 7 years

### Sample Data

```sql
INSERT INTO Audit_Log VALUES (1, 'INSERT', 'Artists', 1, SYSDATE, 'ARTADMIN', 'New artist registered');
```

---

## 9. Public_Holidays Table

**Purpose:** Stores public holidays for restriction rule enforcement.

**Table Name:** `Public_Holidays`  
**Primary Key:** `holiday_id`  
**Row Count:** 7

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `holiday_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each holiday |
| `holiday_date` | DATE | NO | - | NOT NULL, UNIQUE | Date of the holiday |
| `holiday_name` | VARCHAR2(100) | NO | - | NOT NULL | Name of the holiday |
| `country` | VARCHAR2(50) | NO | 'Rwanda' | - | Country where holiday is observed |
| `is_active` | VARCHAR2(1) | NO | 'Y' | CHECK | Whether holiday is currently active |

### Check Constraints

```sql
is_active IN ('Y', 'N')
```

### Indexes

- `PK_PUBLIC_HOLIDAYS` (Primary Key) on `holiday_id`
- `UK_HOLIDAY_DATE` (Unique) on `holiday_date`

### Business Rules

- Used by restriction rule to deny operations on holidays
- Unique constraint ensures no duplicate holiday dates
- Can be maintained by administrators
- Should be updated annually

### Sample Data

```sql
INSERT INTO Public_Holidays VALUES (1, DATE '2025-01-01', 'New Year Day', 'Rwanda', 'Y');
```

---

## 10. Audit_Trigger_Log Table

**Purpose:** Specialized audit log for tracking restriction rule enforcement.

**Table Name:** `Audit_Trigger_Log`  
**Primary Key:** `audit_id`  
**Row Count:** Dynamic (grows with operations)

### Columns

| Column Name | Data Type | Nullable | Default | Constraints | Description |
|------------|-----------|----------|---------|-------------|-------------|
| `audit_id` | NUMBER(10) | NO | - | PRIMARY KEY | Unique identifier for each audit entry |
| `operation_type` | VARCHAR2(20) | NO | - | NOT NULL | Type of operation attempted |
| `table_name` | VARCHAR2(50) | NO | - | NOT NULL | Table operation was attempted on |
| `record_id` | NUMBER(10) | YES | - | - | ID of record involved |
| `attempted_by` | VARCHAR2(50) | NO | USER | NOT NULL | User who attempted operation |
| `attempt_date` | DATE | NO | SYSDATE | NOT NULL | Date and time of attempt |
| `attempt_day` | VARCHAR2(20) | YES | - | - | Day of week (MONDAY, TUESDAY, etc.) |
| `is_weekend` | VARCHAR2(1) | YES | - | - | Whether attempt was on weekend (Y/N) |
| `is_holiday` | VARCHAR2(1) | YES | - | - | Whether attempt was on holiday (Y/N) |
| `holiday_name` | VARCHAR2(100) | YES | - | - | Name of holiday if applicable |
| `status` | VARCHAR2(20) | NO | - | CHECK | Whether operation was allowed or denied |
| `reason` | VARCHAR2(500) | YES | - | - | Detailed reason for status |
| `ip_address` | VARCHAR2(50) | YES | - | - | IP address of client (if available) |
| `session_id` | NUMBER | YES | - | - | Database session ID |

### Check Constraints

```sql
status IN ('ALLOWED', 'DENIED')
```

### Indexes

- `PK_AUDIT_TRIGGER_LOG` (Primary Key) on `audit_id`
- `IDX_AUDIT_TRIGGER_DATE` on `attempt_date`
- `IDX_AUDIT_TRIGGER_STATUS` on `status`
- `IDX_AUDIT_TRIGGER_USER` on `attempted_by`

### Business Rules

- Populated automatically by triggers
- Cannot be modified by users (PRAGMA AUTONOMOUS_TRANSACTION)
- Critical for compliance and security monitoring
- Used to generate compliance reports

### Sample Data

```sql
INSERT INTO Audit_Trigger_Log VALUES (1, 'INSERT', 'Artists', 1, 'ARTADMIN', SYSDATE, 'MONDAY', 'N', 'N', NULL, 'DENIED', 'Operations not allowed on weekdays', NULL, 12345);
```

---

## 11. Sequences

### Purpose
Auto-increment primary key values for all tables.

| Sequence Name | Start Value | Increment | Used By Table |
|--------------|-------------|-----------|---------------|
| `seq_artist_id` | 1 | 1 | Artists |
| `seq_artwork_id` | 1 | 1 | Artwork |
| `seq_customer_id` | 1 | 1 | Customers |
| `seq_order_id` | 1 | 1 | Orders |
| `seq_orderitem_id` | 1 | 1 | Order_Items |
| `seq_payment_id` | 1 | 1 | Artist_Payments |
| `seq_pricehistory_id` | 1 | 1 | Price_History |
| `seq_audit_id` | 1 | 1 | Audit_Log |
| `seq_holiday_id` | 1 | 1 | Public_Holidays |
| `seq_audit_trigger_id` | 1 | 1 | Audit_Trigger_Log |

### Usage Example

```sql
INSERT INTO Artists VALUES (seq_artist_id.NEXTVAL, ...);
```

---

## 12. Indexes

### Performance Indexes

| Index Name | Table | Columns | Type | Purpose |
|-----------|-------|---------|------|---------|
| `idx_artist_name` | Artists | name | B-Tree | Artist search by name |
| `idx_artwork_artist` | Artwork | artist_id | B-Tree | Find artwork by artist |
| `idx_artwork_category` | Artwork | category | B-Tree | Category filtering |
| `idx_artwork_status` | Artwork | stock_status | B-Tree | Availability queries |
| `idx_order_customer` | Orders | customer_id | B-Tree | Customer order history |
| `idx_order_date` | Orders | order_date | B-Tree | Date range queries |
| `idx_orderitem_order` | Order_Items | order_id | B-Tree | Order line items |
| `idx_orderitem_artwork` | Order_Items | artwork_id | B-Tree | Artwork sales history |
| `idx_payment_artist` | Artist_Payments | artist_id | B-Tree | Artist payment queries |
| `idx_payment_date` | Artist_Payments | payment_date | B-Tree | Payment date filtering |
| `idx_pricehistory_artwork` | Price_History | artwork_id | B-Tree | Price change history |
| `idx_pricehistory_date` | Price_History | change_date | B-Tree | Date-based price queries |
| `idx_audit_date` | Audit_Log | action_date | B-Tree | Audit log date filtering |
| `idx_audit_table` | Audit_Log | table_name | B-Tree | Audit by table |

### Unique Indexes

| Index Name | Table | Columns | Purpose |
|-----------|-------|---------|---------|
| `idx_artwork_unique` | Artwork | (title, artist_id, category) | Prevent duplicate artworks |

---

## 13. Constraints Summary

### Primary Keys: 10
All tables have a single-column numeric primary key using sequences.

### Foreign Keys: 6
- Artwork → Artists
- Orders → Customers
- Order_Items → Orders
- Order_Items → Artwork
- Artist_Payments → Artists
- Artist_Payments → Orders
- Price_History → Artwork

### Unique Constraints: 4
- Artists.phone
- Artwork.(title, artist_id, category)
- Customers.email
- Public_Holidays.holiday_date

### Check Constraints: 15
- Artists: country, status
- Artwork: category, stock_status, price > 0
- Customers: customer_type
- Orders: order_status, total_amount >= 0
- Order_Items: quantity > 0, item_price > 0
- Artist_Payments: payment_status, amount >= 0, commission_rate BETWEEN 0 AND 100
- Public_Holidays: is_active
- Audit_Trigger_Log: status

### Not Null Constraints: 30+
All primary keys, foreign keys, and critical business fields.

---

## Data Relationships Diagram

```
Artists (1) ──────< (M) Artwork (M) >────── (1) Order_Items (M) >────── (1) Orders (M) >────── (1) Customers
   │                      │                                                   │
   │                      │                                                   │
   └──< (M) Artist_Payments (1)                                              │
                          │                                                   │
                          └───────────────────────────────────────────────────┘
   
   Artwork (1) ──────< (M) Price_History
```

---

**Document Owner:** Database Administrator  
**Review Cycle:** Quarterly  
**Next Review:** March 2026