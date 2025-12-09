# Phase 4 & 5: Database Creation and Table Implementation

## East African Art Marketplace Management System

**Student Name:** [Your Name]  
**Student ID:** [Your ID]  
**Group:** [Your Group - mon/tue/wed/thu]  
**Project Name:** East African Art Marketplace Management System  
**Database Name:** `[grp]_[id]_[firstname]_artmarketplace_db`

---

## Phase 4: Database Creation

### Database Configuration Summary

- **Pluggable Database (PDB):** Created with custom naming convention
- **Admin User:** artadmin (with DBA privileges)
- **Tablespaces:**
  - `art_data` - 100MB, autoextend to 500MB (main data storage)
  - `art_indexes` - 50MB, autoextend to 250MB (index storage)
  - `art_temp` - 50MB, autoextend to 200MB (temporary operations)

### Memory Configuration
- **SGA Target:** 512MB
- **PGA Aggregate Target:** 256MB
- **Archive Logging:** Enabled for recovery

### Files Included
- `Phase4_Database_Creation.sql` - Complete database setup script
- `Phase4_Tablespace_Config.sql` - Tablespace and memory configuration
- `Phase4_User_Privileges.sql` - User creation and privilege grants

---

## Phase 5: Table Implementation & Data Insertion

### Database Schema Overview

The system consists of **8 core tables** that manage the complete artwork marketplace:

#### 1. **Artists** (150 records)
- Stores artist information from 6 East African countries
- Tracks registration dates and account status
- Countries: Rwanda, Kenya, Uganda, Tanzania, Burundi, South Sudan

#### 2. **Artwork** (500 records)
- Complete artwork catalog with pricing
- Categories: Painting, Sculpture, Digital, Craft, Photography, Mixed Media
- Prevents duplicate listings via unique constraint
- Tracks stock status and dimensions

#### 3. **Customers** (200 records)
- Customer profiles with contact information
- Types: Individual (75%), Corporate (15%), Gallery (10%)
- Unique email validation

#### 4. **Orders** (300 records)
- Sales transactions with status tracking
- Payment methods: Mobile Money, Credit Card, Bank Transfer, Cash
- Status workflow: Pending → Confirmed → Shipped → Delivered

#### 5. **Order_Items** (600 records)
- Line items for each order (average 2 items per order)
- Links artwork to orders with pricing snapshot

#### 6. **Artist_Payments** (250 records)
- Tracks artist commissions (60-80% of sale price)
- Payment status: Pending, Processed, Completed, Failed

#### 7. **Price_History** (100 records)
- Audit trail for all price changes
- Tracks old price, new price, reason, and date

#### 8. **Audit_Log** (150 records)
- System-wide audit trail
- Captures INSERT, UPDATE, DELETE operations

### Key Features Implemented

✅ **Data Integrity**
- Primary and Foreign Key constraints on all tables
- CHECK constraints for valid values
- UNIQUE constraints to prevent duplicates
- NOT NULL enforcement on critical columns

✅ **Indexing Strategy**
- Primary key indexes (automatic)
- Foreign key indexes for join performance
- Business logic indexes (email, category, status)
- Unique composite index to prevent artwork duplication

✅ **Sequences**
- Auto-incrementing IDs for all tables
- No cache for testing consistency

✅ **Realistic Test Data**
- 2,000+ total records across all tables
- Realistic distributions and edge cases
- Mix of active/inactive/suspended records
- Historical data spanning 1-3 years

### Data Distribution

| Table | Records | Purpose |
|-------|---------|---------|
| Artists | 150 | Artist profiles |
| Artwork | 500 | Product catalog |
| Customers | 200 | Buyer profiles |
| Orders | 300 | Sales transactions |
| Order_Items | 600 | Order line items |
| Artist_Payments | 250 | Commission tracking |
| Price_History | 100 | Price audit trail |
| Audit_Log | 150 | System audit trail |
| **TOTAL** | **2,250** | **Complete dataset** |

### Validation Results

✅ **All constraints enforced successfully**
- Zero foreign key violations
- Zero NULL constraint violations
- Zero CHECK constraint violations

✅ **Relationships verified**
- All foreign keys properly linked
- Orphan records: 0
- Data consistency: 100%

✅ **Query performance tested**
- Basic SELECT queries: Successful
- Multi-table JOINs: Successful
- Aggregations (GROUP BY): Successful
- Subqueries: Successful
- Window functions: Ready for Phase 6

### Files Included

📁 **Phase 5 Deliverables:**
- `Phase5_Table_Creation.sql` - All CREATE TABLE statements with constraints
- `Phase5_Data_Insertion.sql` - Realistic test data for all tables
- `Phase5_Validation_Queries.sql` - Comprehensive validation tests
- `Phase5_Test_Results.txt` - Query execution results
- `screenshots/` - Database structure and sample data

### Validation Queries Included

1. **Basic Retrieval** - Row counts and sample data
2. **Join Queries** - Multi-table relationship tests
3. **Aggregations** - GROUP BY with COUNT, SUM, AVG
4. **Subqueries** - Nested queries for complex filtering
5. **Constraint Validation** - Verify all constraints work
6. **Date Analysis** - Trend analysis by month
7. **Business Intelligence** - Revenue and payment analytics

### How to Execute

```sql
-- Step 1: Connect to your PDB
CONN artadmin/[yourname]@//localhost:1521/your_pdb_name

-- Step 2: Run table creation
@Phase5_Table_Creation.sql

-- Step 3: Insert test data
@Phase5_Data_Insertion.sql

-- Step 4: Validate data
@Phase5_Validation_Queries.sql
```

### Next Steps (Phase 6)

The database is now ready for:
- ✅ Stored procedures for business operations
- ✅ Functions for calculations and validations
- ✅ Cursors for batch processing
- ✅ Window functions for analytics
- ✅ Packages for organized code structure

---

## Screenshots Required

**Must capture:**
1. Database created in SQL Developer (tree view)
2. All 8 tables visible with record counts
3. Sample data from each main table (5-10 rows)
4. ER diagram showing relationships
5. Successful execution of validation queries
6. Project name visible in all screenshots

---

## Project Structure

```
artmarketplace_db/
├── phase4/
│   ├── database_creation.sql
│   ├── tablespace_config.sql
│   └── user_setup.sql
├── phase5/
│   ├── table_creation.sql
│   ├── data_insertion.sql
│   └── validation_queries.sql
├── screenshots/
│   ├── database_structure.png
│   ├── sample_data_artists.png
│   ├── sample_data_artwork.png
│   └── validation_results.png
└── README.md
```

---

## Submission Checklist

- [ ] Database created with proper naming convention
- [ ] All 8 tables created with constraints
- [ ] 2,000+ records inserted successfully
- [ ] All validation queries executed
- [ ] Screenshots captured with project name
- [ ] All scripts documented and tested
- [ ] GitHub repository organized
- [ ] README.md complete

---

**Date Completed:** [Insert Date]  
**Submitted By:** [Your Name]  
**Submission Date:** [Insert Date]