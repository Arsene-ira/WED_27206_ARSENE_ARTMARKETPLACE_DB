# Business Process Model Explanation  
## East African Art Marketplace Management System

---

## 1. Process Scope

This business process model describes the **Order Processing Flow** for the East African Art Marketplace. It covers how customers browse and purchase artwork, how the system automates payment handling and commission calculation, and how artists receive notifications once a sale is completed.

**MIS Relevance:**  
The process supports key Management Information Systems functions, including:
- Sales Management  
- Financial Transaction Processing  
- Inventory Control  

---

## 2. Key Entities and Roles

| Entity    | Role               | Responsibilities |
|-----------|--------------------|------------------|
| Customer  | End user           | Browse artwork, select items, complete checkout, make payment |
| System    | Automated backend  | Validate stock, process payments, calculate artist commissions (70%), update database, send notifications |
| Admin     | Platform manager   | Monitor transactions, handle exceptions, resolve disputes, maintain data quality |
| Artist    | Content provider   | Receive sale notifications, track earnings, manage artwork availability |

---

## 3. Process Flow Overview

### **Start Point:**  
Customer begins browsing the artwork catalog.

### **Main Steps:**
1. Customer browses available artworks and selects an item.
2. System checks real-time stock availability.
3. If available, customer proceeds to checkout.
4. System calculates total amount (including taxes/fees).
5. Customer enters payment information.
6. System validates the payment and processes the transaction.
7. On successful payment, the system automatically:
   - Updates order status to **"Completed"**  
   - Sets artwork status to **"Sold"**  
   - Calculates artist commission (70% of sale price)  
   - Inserts a payout record in the **ARTIST_PAYMENTS** table  
8. System sends confirmation emails to the customer and the artist.
9. Admin receives a notification for monitoring.

### **End Point:**  
Order completed, database updated, artist payment recorded, all parties notified.

---

## 4. Decision Points

### **Gateway 1: Artwork Available?**
- **Condition:** `stock_status = 'available'`
- **Yes:** Customer proceeds to checkout.  
- **No:** Customer returns to browsing.

### **Gateway 2: Payment Successful?**
- **Condition:** Payment method validated by payment gateway.
- **Yes:** Order is processed and stored.  
- **No:** Customer receives an error and may retry.

### **Gateway 3: Admin Review – Any Issues?**
- **Condition:** Admin checks for anomalies (duplicate orders, odd pricing patterns).
- **Yes:** Admin contacts customer/artist for clarification.  
- **No:** Order is archived in completed transactions.

---

## 5. Data Flows

### **Customer → System**
- Selected `artwork_id`  
- Quantity (usually 1, since each piece is unique)  
- Payment information (card details, billing info)

### **System → Database**
- `INSERT` into **ORDERS** (order_id, customer_id, total_amount, order_date)  
- `INSERT` into **ORDER_ITEMS** (order_item_id, order_id, artwork_id, item_price)  
- `INSERT` into **ARTIST_PAYMENTS** (payment_id, artist_id, amount, payment_date)  
- `UPDATE ARTWORK` → set `stock_status = 'sold'`

### **System → Artist**
- Sale confirmation email  
- Payment amount and expected payout date  
- Order reference number  

---

