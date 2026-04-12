# UberGo – Hybrid Relational-XML Database System

**Group Members**

| Name         | Student ID |
| ------------ | ---------- |
| Syed Mubashir| 20089221   |
| Sheikh Hamza | 20094037   |

**Name:** Syed Mubashir Ahmed Hashmi

**Student ID:** 20089221

**Programme:** Masters of Information Systems and Computing

**Module:** Advanced Databases – B9IS125

**Lecturer:** Dr. Jagadeeswaran Thangaraj

**Assessment:** CA2 – Implementation and Demonstration (70%)

**Institution:** Dublin Business School

---

## Project Overview

This project implements a **Hybrid Relational-XML Database System** for **UberGo**, a fictional ride-hailing platform modelled on real-world operations similar to Uber Technologies Inc. The system manages riders, drivers, vehicles, trips, payments, ratings, and promotions.

The database is built in **Microsoft SQL Server** and combines:
- A fully normalised **relational schema (3NF)** for structured data
- SQL Server's native **XML data type** for semi-structured, flexible data

---

## Technologies Used

| Tool | Purpose |
|------|---------|
| Microsoft SQL Server | Database engine |
| SQL Server Management Studio (SSMS) 22 | Development and execution |
| XML (SQL Server XML datatype) | Hybrid semi-structured storage |
| T-SQL | Triggers, stored procedures, functions |

---

## Folder Structure

```
UberGo-CA2-Final/
├── SQL/
│   ├── 1_ddl.sql        → CREATE DATABASE + all 8 tables with constraints
│   ├── 2_dml.sql        → INSERT sample data (riders, drivers, trips, etc.)
│   ├── 3_views.sql      → 3 Views (RiderTripSummary, DriverPerformance, PaymentSummary)
│   ├── 4_proc.sql       → 8 Stored Procedures (4 use XML operations)
│   ├── 5_func.sql       → 3 User Defined Scalar Functions
│   ├── 6_triggers.sql   → 3 T-SQL Triggers (Business Rules 3, 4, 7)
│   ├── 7_xml.sql        → XML Operations (.value, .exist, .modify, FOR XML PATH)
│   └── 8_test.sql       → Trigger tests, constraint tests, analytical queries
├── XML/
│   ├── 1_ddl.xml        → Schema documentation in XML format
│   ├── 2_dml.xml        → Sample XML column data structures
│   ├── 3_views.xml      → Views documentation
│   ├── 4_proc.xml       → Stored procedures documentation
│   └── 5_func.xml       → Functions documentation
└── CA2_Report.docx      → Word report (Innovation, TOC, Conclusion, Bibliography)
```

---

## How to Run

Execute the SQL files **in order** in SSMS. Open each file: `File → Open → File` then press **F5**.

```
1. SQL/1_ddl.sql       ← Creates UberGoDB database and all 8 tables
2. SQL/2_dml.sql       ← Inserts all sample data
3. SQL/3_views.sql     ← Creates 3 views
4. SQL/4_proc.sql      ← Creates 9 stored procedures
5. SQL/5_func.sql      ← Creates 3 user defined functions
6. SQL/6_triggers.sql  ← Creates 3 triggers
7. SQL/7_xml.sql       ← Demonstrates all XML operations
8. SQL/8_test.sql      ← Runs all tests and analytical queries
```

---

## Database Design

### 8 Tables (Normalised to 3NF)

| Table | Primary Key | XML Column | Description |
|-------|------------|------------|-------------|
| Rider | RiderID | RiderPreferences | Platform riders with preferences |
| Driver | DriverID | DriverDocuments | Drivers with compliance docs |
| Vehicle | VehicleID | — | Vehicles linked to drivers |
| Trip | TripID | TripNotes | Trip lifecycle management |
| Payment | PaymentID | — | Payment records per trip |
| Rating | RatingID | — | Post-trip ratings (rider + driver) |
| Promotion | PromoID | — | Discount promo codes |
| RiderPromotion | RiderPromoID | — | Junction: rider to promotion |

### Hybrid XML Columns

| Table | Column | Stores |
|-------|--------|--------|
| Rider | RiderPreferences | Language, notifications, payment method, accessibility needs |
| Driver | DriverDocuments | Licence, insurance, background check, PSV licence |
| Trip | TripNotes | Surge multiplier, special requests, accessibility, pet-friendly |

---

## Stored Procedures (8 Total, 4 use XML)

| SP Name | SQL Features | XML |
|---------|-------------|-----|
| sp_GetRiderTrips | SELECT, JOIN, ORDER BY ASC | — |
| sp_GetTripDetails | SELECT, JOIN, LEFT JOIN | — |
| sp_GetHighValueRiders | GROUP BY, HAVING, COUNT, ASC, UDFs | — |
| sp_GetEmailMarketingRiders | SELECT, WHERE, ASC | .exist() + .value() |
| sp_UpdateRiderPaymentMethod | UPDATE, SELECT | .modify() |
| sp_GetTripSummaryXML | SELECT, JOIN, FOR XML PATH | FOR XML PATH |
| sp_DeleteCancelledTrips | DELETE, COUNT, WHERE, AND | — |
| sp_GetDriverPerformance | GROUP BY, HAVING, COUNT, ASC | .exist() + .value() |

---

## Triggers (3 Total)

| Trigger | Table | Business Rule |
|---------|-------|---------------|
| trg_PreventConcurrentTrips | Trip | Rule 3: Rider cannot have 2 active trips |
| trg_CheckDriverAvailability | Trip | Rule 4: Driver must be available |
| trg_RatingCompletedTripsOnly | Rating | Rule 7: Rating only for completed trips |

---

## Views (3 Total)

| View | Features | Client |
|------|----------|--------|
| RiderTripSummaryView | JOIN (4 tables), ORDER BY ASC | Riders via app |
| DriverPerformanceView | JOIN, GROUP BY, COUNT, SUM | Operations managers |
| PaymentSummaryView | JOIN (3 tables), ORDER BY ASC | Finance team |

---

## Business Rules Implemented

| Rule | Description | Implementation |
|------|------------|----------------|
| Rule 1 | Unique driver licence | UNIQUE constraint |
| Rule 2 | Driver rating 1.0–5.0 | CHECK constraint |
| Rule 3 | No concurrent active trips | TRIGGER |
| Rule 4 | Driver must be available | TRIGGER |
| Rule 5 | Valid trip status values | CHECK constraint |
| Rule 6 | Payment requires trip | FK NOT NULL |
| Rule 7 | Rating only for completed trips | TRIGGER |
| Rule 8 | No duplicate promo use | UNIQUE(RiderID, PromoID) |
| Rule 9 | Vehicle must have driver | FK NOT NULL |
| Rule 10 | Fare must be positive | CHECK(Fare > 0) |

---

## Sample Data

| Table | Records |
|-------|---------|
| Rider | 8 |
| Driver | 5 |
| Vehicle | 7 |
| Trip | 10 |
| Payment | 9 |
| Rating | 8 |
| Promotion | 5 |
| RiderPromotion | 8 |

---

## Innovation Features

- **Hybrid XML Architecture** — 3 XML columns for flexible semi-structured data
- **GDPR Compliance** — sp_GDPR_AnonymiseRider stored procedure
- **Structured multi-file project** — 8 numbered SQL files in logical execution order
- **Comprehensive test suite** — 8_test.sql with PASS/FAIL trigger validation
- **XML documentation folder** — 5 companion XML files documenting the schema

---

*Dublin Business School – Advanced Databases B9IS125 – CA2*
