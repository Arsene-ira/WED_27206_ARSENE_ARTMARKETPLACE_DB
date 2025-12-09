

# **East African Art Marketplace Management System**

## **1. Project Overview**

This project focuses on building a PL/SQL-driven system for a business that manages and sells artwork created by East African artists. The goal is to support a small but growing marketplace where artists can upload their work, customers can browse and purchase pieces, and the business can automate most of the back-office operations.

The system solves real problems that art sellers in the region face, such as:

* keeping track of artworks coming from many different artists
* preventing duplicate or fraudulent listings
* handling price changes over time
* maintaining accurate purchase records
* updating stock levels automatically after each sale
* calculating payouts for artists in a consistent and transparent way

All business logic is implemented with PL/SQL through stored procedures, triggers, functions, and packages. The emphasis is on reliability, automation, and data integrity.

---

## **2. Proposed Database Schema**

### **a) Artists**

Stores basic details for every artist.
Ensures every artwork belongs to a real artist.

* artist_id (PK)
* name
* country
* bio
* phone

---

### **b) Artwork**

Contains information about each piece of art, including its price and availability.

* artwork_id (PK)
* artist_id (FK → Artists.artist_id)
* title
* category (painting, sculpture, digital, craft, etc.)
* price
* stock_status
* date_added

---

### **c) Customers**

Holds customer information for orders and communication.

* customer_id (PK)
* full_name
* email
* phone

---

### **d) Orders**

Represents each sale made on the platform.

* order_id (PK)
* customer_id (FK → Customers.customer_id)
* order_date
* total_amount

---

### **e) Order_Items**

Links artworks to orders. Handles order lines for multi-item purchases.

* order_item_id (PK)
* order_id (FK → Orders.order_id)
* artwork_id (FK → Artwork.artwork_id)
* quantity
* item_price

---

### **f) Artist_Payments**

Tracks payout amounts owed to artists based on their sold artwork.

* payment_id (PK)
* artist_id (FK → Artists.artist_id)
* amount
* payment_date

---

### **g) Price_History**

Stores every price change for transparency and analytics.
(Used by triggers to keep a record each time a price is updated.)

* history_id (PK)
* artwork_id (FK → Artwork.artwork_id)
* old_price
* new_price
* change_date

---

### **h) Audit_Log**

Captures key system events like updates, inserts, and deletes.
Useful for debugging, monitoring, and ensuring data accuracy.

* log_id (PK)
* action_type
* table_name
* record_id
* action_date

---

## **3. Key Innovations / Improvements**

### **a) Automatic Fraud Prevention**

A trigger checks for artwork duplicates using a combination of:
**title + artist_id + category**
If an identical entry exists, the system blocks it to prevent fake or repeated listings.

---

### **b) Automatic Artist Revenue Calculation**

When a new order is placed, a PL/SQL procedure automatically:

* calculates artist commission
* inserts a new record into **Artist_Payments**
* updates the artwork’s stock status
* logs the operation in **Audit_Log**

This removes manual calculations and reduces errors.

---

### **c) Price Change Tracking**

A trigger watches for updates to an artwork’s price.
Whenever the price changes, it automatically inserts a record into **Price_History**.
This makes the system transparent and prevents hidden price inflation.

---

### **d) System Event Auditing**

Every major operation—such as inserting an order, updating artwork, or changing stock levels—is recorded in **Audit_Log**.
This helps with debugging, accountability, and student project demonstration.

---

## **4. Why This System Matters**

This design makes the marketplace more trustworthy for both artists and customers. Artists get accurate payouts without manual work. Customers see fair pricing and reliable stock. The business gains automation that reduces workload and errors.

---