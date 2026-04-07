-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 3_views.sql  |  Views (3 Total)
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

-- ─────────────────────────────────────────────────────
-- VIEW 1: RiderTripSummaryView
-- JOIN (4 tables) + ORDER BY ASC in usage
-- PURPOSE: Rider-facing dashboard — shows all trips
-- CLIENT:  Riders viewing their trip history via app
-- ─────────────────────────────────────────────────────
CREATE OR ALTER VIEW RiderTripSummaryView AS
SELECT
    r.RiderID,
    r.FirstName + ' ' + r.LastName          AS RiderName,
    r.Email                                  AS RiderEmail,
    t.TripID,
    t.TripDate,
    t.PickupLocation,
    t.DropoffLocation,
    t.Distance,
    t.Fare,
    t.Status                                 AS TripStatus,
    d.FirstName + ' ' + d.LastName          AS DriverName,
    d.Rating                                 AS DriverRating,
    v.Make + ' ' + v.Model                  AS Vehicle,
    v.LicencePlate,
    v.Category                               AS VehicleCategory
FROM Rider   r
JOIN Trip    t ON r.RiderID   = t.RiderID
JOIN Driver  d ON t.DriverID  = d.DriverID
JOIN Vehicle v ON t.VehicleID = v.VehicleID;
GO

-- ─────────────────────────────────────────────────────
-- VIEW 2: DriverPerformanceView
-- JOIN + GROUP BY + ORDER BY
-- PURPOSE: Management dashboard for driver KPIs
-- CLIENT:  Operations managers, HR team
-- ─────────────────────────────────────────────────────
CREATE OR ALTER VIEW DriverPerformanceView AS
SELECT
    d.DriverID,
    d.FirstName + ' ' + d.LastName          AS DriverName,
    d.LicenceNumber,
    d.Rating                                 AS AggregateRating,
    d.IsAvailable,
    COUNT(t.TripID)                          AS TotalTrips,
    SUM(CASE WHEN t.Status='Completed' THEN 1 ELSE 0 END)             AS CompletedTrips,
    SUM(CASE WHEN t.Status='Cancelled' THEN 1 ELSE 0 END)             AS CancelledTrips,
    ROUND(AVG(CAST(rt.RiderRating AS DECIMAL(3,2))), 2)               AS AvgRiderRating,
    ROUND(SUM(CASE WHEN t.Status='Completed' THEN t.Fare ELSE 0 END),2) AS TotalRevenue
FROM Driver  d
LEFT JOIN Trip   t  ON d.DriverID = t.DriverID
LEFT JOIN Rating rt ON t.TripID   = rt.TripID
GROUP BY d.DriverID, d.FirstName, d.LastName,
         d.LicenceNumber, d.Rating, d.IsAvailable;
GO

-- ─────────────────────────────────────────────────────
-- VIEW 3: PaymentSummaryView
-- JOIN (3 tables) + ORDER BY
-- PURPOSE: Finance team payment tracking
-- CLIENT:  Finance department, billing team
-- ─────────────────────────────────────────────────────
CREATE OR ALTER VIEW PaymentSummaryView AS
SELECT
    p.PaymentID,
    r.FirstName + ' ' + r.LastName          AS RiderName,
    r.Email,
    t.TripID,
    t.PickupLocation,
    t.DropoffLocation,
    t.TripDate,
    p.Amount,
    p.PaymentMethod,
    p.PaymentDate,
    p.Status                                 AS PaymentStatus
FROM Payment p
JOIN Rider r ON p.RiderID = r.RiderID
JOIN Trip  t ON p.TripID  = t.TripID;
GO

PRINT '==============================================';
PRINT ' All 3 Views Created Successfully';
PRINT ' View 1: RiderTripSummaryView  - 4-table JOIN';
PRINT '         CLIENT: Riders viewing trip history';
PRINT ' View 2: DriverPerformanceView - JOIN+GROUP BY';
PRINT '         CLIENT: Operations/HR management';
PRINT ' View 3: PaymentSummaryView    - 3-table JOIN';
PRINT '         CLIENT: Finance/billing team';
PRINT '==============================================';
GO

-- ── DEMO: Query views with ORDER BY ──────────────────
-- View 1: JOIN + ORDER BY ASC
SELECT * FROM RiderTripSummaryView
ORDER BY RiderName ASC, TripDate ASC;
GO

-- View 2: GROUP BY already in view + ORDER BY ASC
SELECT * FROM DriverPerformanceView
ORDER BY TotalRevenue ASC;
GO

-- View 3: JOIN + ORDER BY ASC
SELECT * FROM PaymentSummaryView
ORDER BY PaymentDate ASC;
GO
