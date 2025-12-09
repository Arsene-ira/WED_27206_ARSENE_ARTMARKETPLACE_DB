# Business Intelligence Requirements
## East African Art Marketplace Management System

---

## Executive Summary

This document defines the Business Intelligence (BI) requirements for the East African Art Marketplace Management System. The BI layer provides stakeholders with actionable insights for decision-making through dashboards, KPIs, and analytical reports.

---

## 1. Stakeholders & Their Needs

### 1.1 Executive Management
**Needs:**
- High-level revenue trends
- Artist performance overview
- Customer acquisition metrics
- Market growth indicators

**Frequency:** Weekly summary, monthly deep-dive

### 1.2 Operations Manager
**Needs:**
- Order processing metrics
- Inventory status
- Artist payment tracking
- Operational bottlenecks

**Frequency:** Daily monitoring

### 1.3 Finance Team
**Needs:**
- Revenue breakdown by category
- Commission calculations
- Payment status tracking
- Financial forecasting data

**Frequency:** Daily transactions, monthly reconciliation

### 1.4 Marketing Team
**Needs:**
- Customer segmentation
- Popular artwork categories
- Geographic distribution
- Customer lifetime value

**Frequency:** Weekly trends, monthly campaigns

### 1.5 Artist Relations
**Needs:**
- Artist performance rankings
- Payment pending amounts
- Artwork inventory by artist
- Artist satisfaction metrics

**Frequency:** Real-time for payments, weekly for performance

---

## 2. Key Performance Indicators (KPIs)

### 2.1 Revenue KPIs

#### Total Revenue
- **Definition:** Sum of all completed order values
- **Formula:** `SUM(total_amount) WHERE order_status IN ('Delivered', 'Shipped')`
- **Target:** $50,000/month
- **Critical Threshold:** <$30,000/month

#### Revenue Growth Rate
- **Definition:** Month-over-month revenue change
- **Formula:** `((Current Month - Previous Month) / Previous Month) * 100`
- **Target:** 10% monthly growth
- **Critical Threshold:** <0% (negative growth)

#### Average Order Value (AOV)
- **Definition:** Average value per order
- **Formula:** `SUM(total_amount) / COUNT(order_id)`
- **Target:** $500
- **Critical Threshold:** <$200

---

### 2.2 Artist Performance KPIs

#### Active Artists
- **Definition:** Artists with at least 1 artwork available
- **Formula:** `COUNT(DISTINCT artist_id) WHERE status='Active' AND has_artwork=TRUE`
- **Target:** 100+ active artists
- **Critical Threshold:** <50 artists

#### Top Artist Revenue Share
- **Definition:** Revenue percentage from top 10 artists
- **Formula:** `(Top 10 Revenue / Total Revenue) * 100`
- **Target:** <40% (diversified)
- **Critical Threshold:** >70% (concentration risk)

#### Artist Retention Rate
- **Definition:** Artists still active after 6 months
- **Formula:** `(Active after 6 months / Total registered) * 100`
- **Target:** >60%
- **Critical Threshold:** <30%

---

### 2.3 Inventory KPIs

#### Available Artworks
- **Definition:** Count of artworks ready for sale
- **Formula:** `COUNT(*) WHERE stock_status='Available'`
- **Target:** 200+ artworks
- **Critical Threshold:** <50 artworks

#### Inventory Turnover Rate
- **Definition:** How quickly artwork sells
- **Formula:** `(Artworks Sold / Average Inventory) per period`
- **Target:** 0.3 per month (33% monthly turnover)
- **Critical Threshold:** <0.1 (slow movement)

#### Days to Sale (Average)
- **Definition:** Average time from listing to sale
- **Formula:** `AVG(sale_date - date_added)`
- **Target:** <60 days
- **Critical Threshold:** >180 days

---

### 2.4 Customer KPIs

#### Total Active Customers
- **Definition:** Customers with at least 1 order
- **Formula:** `COUNT(DISTINCT customer_id) WHERE has_orders=TRUE`
- **Target:** 150+ customers
- **Critical Threshold:** <50 customers

#### Customer Lifetime Value (CLV)
- **Definition:** Total value per customer
- **Formula:** `SUM(total_amount) / COUNT(DISTINCT customer_id)`
- **Target:** $1,500
- **Critical Threshold:** <$500

#### Repeat Customer Rate
- **Definition:** Customers with multiple orders
- **Formula:** `(Customers with >1 order / Total customers) * 100`
- **Target:** >25%
- **Critical Threshold:** <10%

---

### 2.5 Operational KPIs

#### Order Fulfillment Rate
- **Definition:** Orders successfully delivered
- **Formula:** `(Delivered Orders / Total Orders) * 100`
- **Target:** >95%
- **Critical Threshold:** <80%

#### Order Cancellation Rate
- **Definition:** Percentage of cancelled orders
- **Formula:** `(Cancelled Orders / Total Orders) * 100`
- **Target:** <5%
- **Critical Threshold:** >15%

#### Average Processing Time
- **Definition:** Time from order to delivery
- **Formula:** `AVG(delivery_date - order_date)`
- **Target:** <7 days
- **Critical Threshold:** >21 days

#### Pending Artist Payments
- **Definition:** Total unpaid commission amount
- **Formula:** `SUM(amount) WHERE payment_status='Pending'`
- **Target:** <$10,000
- **Critical Threshold:** >$50,000

---

## 3. Dashboard Requirements

### 3.1 Executive Dashboard

**Purpose:** High-level business overview for leadership

**Refresh Rate:** Daily at 6:00 AM

**Components:**
1. **Revenue Card**
   - Current month revenue
   - vs. last month (% change)
   - Trend sparkline (last 6 months)

2. **Orders Card**
   - Total orders this month
   - vs. last month
   - Fulfillment rate

3. **Active Artists Card**
   - Total active artists
   - New this month
   - Top performer

4. **Active Customers Card**
   - Total customers
   - New this month
   - Repeat rate

5. **Revenue Trend Chart**
   - Line chart (last 12 months)
   - Target line overlay
   - Forecast for next month

6. **Category Performance**
   - Horizontal bar chart
   - Revenue by artwork category
   - Sorted descending

7. **Geographic Distribution**
   - Pie chart or map
   - Revenue by country
   - Artist concentration

8. **Top Performers Table**
   - Top 5 artists
   - Top 5 customers
   - Top 5 artworks

---

### 3.2 Operational Dashboard

**Purpose:** Day-to-day operations monitoring

**Refresh Rate:** Real-time (every 5 minutes)

**Components:**
1. **Order Pipeline**
   - Funnel chart
   - Pending → Confirmed → Shipped → Delivered
   - Stuck orders highlighted

2. **Inventory Status**
   - Gauge charts
   - Available artworks
   - Low stock alerts
   - Discontinued items

3. **Recent Activity Feed**
   - Last 20 transactions
   - Timestamp, customer, amount
   - Status indicators

4. **Payment Queue**
   - Table view
   - Pending artist payments
   - Sorted by age
   - Action buttons

5. **Processing Time Metrics**
   - Average days to ship
   - Average days to deliver
   - Outlier alerts

6. **System Health**
   - Database activity logs
   - Trigger denials (weekday/holiday)
   - Error rate

---

### 3.3 Finance Dashboard

**Purpose:** Financial tracking and reconciliation

**Refresh Rate:** Hourly during business hours

**Components:**
1. **Revenue Breakdown**
   - Stacked bar chart
   - Total revenue
   - Artist commission (70%)
   - Platform revenue (30%)

2. **Payment Status Summary**
   - Donut chart
   - Completed payments
   - Pending payments
   - Failed payments

3. **Revenue by Payment Method**
   - Bar chart
   - Mobile Money, Credit Card, Bank Transfer, Cash
   - Transaction counts and amounts

4. **Commission Analysis**
   - Line chart over time
   - Total commissions owed
   - Commissions paid
   - Outstanding balance

5. **Financial Summary Table**
   - Month-to-date metrics
   - Revenue, costs, net income
   - Year-over-year comparison

---

### 3.4 Audit & Compliance Dashboard

**Purpose:** Security and restriction rule monitoring

**Refresh Rate:** Real-time

**Components:**
1. **Restriction Activity**
   - Area chart
   - Allowed vs. Denied operations
   - By day of week

2. **Operation Attempts**
   - Heatmap calendar
   - Green: No activity (weekday)
   - Blue: Allowed (weekend)
   - Red: Denied attempts

3. **Audit Log Summary**
   - Table with filters
   - Operation type, table, user
   - Status, reason, timestamp

4. **Holiday Compliance**
   - Upcoming holidays list
   - System status indicator
   - Recent holiday activity

5. **User Activity Tracking**
   - Bar chart
   - Operations by user
   - Denied attempts per user

---

## 4. Analytical Reports

### 4.1 Monthly Business Review
**Content:**
- Revenue trends and analysis
- Top performing categories
- Artist performance rankings
- Customer acquisition/retention
- Operational efficiency metrics

**Distribution:** Executive team, department heads  
**Schedule:** 1st of each month

### 4.2 Artist Performance Report
**Content:**
- Individual artist sales
- Artwork inventory status
- Commission calculations
- Payment history
- Recommendations

**Distribution:** Artist relations team  
**Schedule:** Weekly

### 4.3 Inventory Health Report
**Content:**
- Slow-moving artworks
- High-demand categories
- Stock replenishment needs
- Pricing recommendations
- Artist recruitment priorities

**Distribution:** Operations, procurement  
**Schedule:** Bi-weekly

### 4.4 Customer Insights Report
**Content:**
- Customer segmentation
- Purchase patterns
- Lifetime value analysis
- Churn risk customers
- Marketing campaign effectiveness

**Distribution:** Marketing team  
**Schedule:** Monthly

### 4.5 Audit Compliance Report
**Content:**
- Restriction rule effectiveness
- Denied operation analysis
- Holiday coverage
- System security status
- Recommendations

**Distribution:** IT, compliance, management  
**Schedule:** Quarterly

---

## 5. Data Sources

### 5.1 Primary Tables
- **Orders** - Transaction data
- **Order_Items** - Line item details
- **Artwork** - Product catalog
- **Artists** - Artist profiles
- **Customers** - Customer data
- **Artist_Payments** - Commission tracking
- **Price_History** - Price changes
- **Audit_Log** - General audit
- **Audit_Trigger_Log** - Restriction auditing

### 5.2 Analytical Views
- **vw_artist_sales_ranking** - Performance metrics
- **vw_artwork_category_ranking** - Category analysis
- **vw_customer_purchase_trends** - Behavior patterns
- **vw_revenue_running_total** - Cumulative trends
- **vw_artwork_price_percentiles** - Price distribution

---

## 6. Technical Requirements

### 6.1 Tools
- **Recommended:** Oracle Analytics Cloud, Tableau, Power BI
- **Alternative:** Google Data Studio, Metabase
- **For mockups:** Figma, draw.io, PowerPoint

### 6.2 Database Views for BI
All analytical queries should be materialized as views for performance:
- Refresh schedule: Daily at midnight
- Indexing: On date fields and IDs
- Partitioning: By month for large tables

### 6.3 Data Refresh Strategy
- **Real-time:** Operational metrics
- **Hourly:** Financial data
- **Daily:** Executive summaries
- **Weekly:** Trend analysis
- **Monthly:** Strategic reports

---

## 7. Success Metrics

The BI implementation will be considered successful when:
- ✅ All stakeholders can access relevant dashboards
- ✅ KPIs are visible and updated automatically
- ✅ Decision-making time reduced by 50%
- ✅ Data accuracy >99%
- ✅ Dashboard load time <3 seconds
- ✅ Monthly report generation automated
- ✅ Adoption rate >80% among target users

---

**Document Version:** 1.0  
**Last Updated:** December 2025 
**Owner:** Data Analytics Team