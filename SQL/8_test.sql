-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 8_test.sql  |  Trigger Tests & Analytical Queries
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

PRINT '==============================================';
PRINT ' PART A: Trigger Tests (Business Rule Validation)';
PRINT '==============================================';
GO

-- ─────────────────────────────────────────────────────
-- TRIGGER TEST 1: Concurrent Active Trips (Rule 3)
-- Set Trip 10 to In-Progress, then try to book
-- another In-Progress trip for same Rider 3 → FAIL
-- ─────────────────────────────────────────────────────
PRINT '--- Trigger Test 1: Prevent Concurrent Trips ---';
UPDATE Trip SET Status = 'In-Progress' WHERE TripID = 10;
GO

BEGIN TRY
    INSERT INTO Trip (RiderID, DriverID, VehicleID, PickupLocation, DropoffLocation,
                      TripDate, Distance, Fare, Status)
    VALUES (3, 1, 1, 'Tallaght', 'City Centre', GETDATE(), 5.0, 10.00, 'In-Progress');
    PRINT 'ERROR: Trigger did NOT fire — this should not happen!';
END TRY
BEGIN CATCH
    PRINT 'PASS: Trigger fired correctly.';
    PRINT 'Message: ' + ERROR_MESSAGE();
END CATCH
GO

-- Reset Trip 10 back to Scheduled
UPDATE Trip SET Status = 'Scheduled' WHERE TripID = 10;
GO

-- ─────────────────────────────────────────────────────
-- TRIGGER TEST 2: Driver Availability Check (Rule 4)
-- Driver 4 has IsAvailable = 0 → assigning trip should FAIL
-- ─────────────────────────────────────────────────────
PRINT '--- Trigger Test 2: Driver Availability Check ---';
BEGIN TRY
    INSERT INTO Trip (RiderID, DriverID, VehicleID, PickupLocation, DropoffLocation,
                      TripDate, Distance, Fare, Status)
    VALUES (7, 4, 4, 'Swords', 'Dublin Airport', GETDATE(), 2.0, 6.00, 'Scheduled');
    PRINT 'ERROR: Trigger did NOT fire — this should not happen!';
END TRY
BEGIN CATCH
    PRINT 'PASS: Trigger fired correctly.';
    PRINT 'Message: ' + ERROR_MESSAGE();
END CATCH
GO

-- ─────────────────────────────────────────────────────
-- TRIGGER TEST 3: Rating on Cancelled Trip (Rule 7)
-- Trip 9 is Cancelled → rating INSERT should FAIL
-- ─────────────────────────────────────────────────────
PRINT '--- Trigger Test 3: Rating on Non-Completed Trip ---';
BEGIN TRY
    INSERT INTO Rating (TripID, RiderID, DriverID, RiderRating, DriverRating, RiderComment, DriverComment)
    VALUES (9, 2, 1, 4, 4, 'Cancelled trip', 'Should fail');
    PRINT 'ERROR: Trigger did NOT fire — this should not happen!';
END TRY
BEGIN CATCH
    PRINT 'PASS: Trigger fired correctly.';
    PRINT 'Message: ' + ERROR_MESSAGE();
END CATCH
GO

-- ─────────────────────────────────────────────────────
-- CONSTRAINT TEST 4: Duplicate Promo Code (Rule 8)
-- Rider 1 already used PromoID 1 → second use should FAIL
-- ─────────────────────────────────────────────────────
PRINT '--- Constraint Test 4: Duplicate Promo Use ---';
BEGIN TRY
    INSERT INTO RiderPromotion (RiderID, PromoID, UsedDate, IsUsed)
    VALUES (1, 1, GETDATE(), 1);
    PRINT 'ERROR: Constraint did NOT fire — this should not happen!';
END TRY
BEGIN CATCH
    PRINT 'PASS: Unique constraint fired correctly.';
    PRINT 'Message: ' + ERROR_MESSAGE();
END CATCH
GO

-- ─────────────────────────────────────────────────────
-- CONSTRAINT TEST 5: Negative Fare (Rule 10)
-- Fare must be > 0 → negative fare should FAIL
-- ─────────────────────────────────────────────────────
PRINT '--- Constraint Test 5: Negative Fare Rejected ---';
BEGIN TRY
    INSERT INTO Trip (RiderID, DriverID, VehicleID, PickupLocation, DropoffLocation,
                      TripDate, Distance, Fare, Status)
    VALUES (1, 1, 1, 'Dublin', 'Cork', GETDATE(), 10.0, -5.00, 'Scheduled');
    PRINT 'ERROR: CHECK constraint did NOT fire — this should not happen!';
END TRY
BEGIN CATCH
    PRINT 'PASS: CHECK constraint fired correctly.';
    PRINT 'Message: ' + ERROR_MESSAGE();
END CATCH
GO

-- ─────────────────────────────────────────────────────
-- GDPR TEST: Anonymise Rider 8
-- ─────────────────────────────────────────────────────
PRINT '--- GDPR Test: Anonymise Rider 8 ---';
EXEC sp_GDPR_AnonymiseRider @RiderID = 8;
SELECT RiderID, FirstName, LastName, Email, Phone, IsActive, RiderPreferences
FROM Rider WHERE RiderID = 8;
GO


PRINT '==============================================';
PRINT ' PART B: Analytical SELECT Queries';
PRINT '==============================================';
GO

-- ─────────────────────────────────────────────────────
-- QUERY 1: Rider Statistics (uses all 3 functions)
-- ─────────────────────────────────────────────────────
PRINT '--- Query 1: Rider Statistics with Functions ---';
SELECT
    r.RiderID,
    dbo.fn_GetRiderFullName(r.RiderID)     AS RiderName,
    r.Email,
    COUNT(t.TripID)                         AS TotalTrips,
    SUM(CASE WHEN t.Status='Completed' THEN 1 ELSE 0 END) AS CompletedTrips,
    dbo.fn_GetRiderTotalSpend(r.RiderID)   AS TotalSpend,
    dbo.fn_GetPaymentPreference(r.RiderID) AS PreferredPayment
FROM Rider r
LEFT JOIN Trip t ON r.RiderID = t.RiderID
WHERE r.IsActive = 1
GROUP BY r.RiderID, r.Email
ORDER BY TotalSpend DESC;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 2: Monthly Revenue Report (GROUP BY + HAVING)
-- ─────────────────────────────────────────────────────
PRINT '--- Query 2: Monthly Revenue Report ---';
SELECT
    FORMAT(TripDate, 'yyyy-MM')   AS TripMonth,
    COUNT(*)                       AS TotalTrips,
    SUM(Fare)                      AS TotalRevenue,
    AVG(Fare)                      AS AverageFare,
    MAX(Fare)                      AS HighestFare,
    MIN(Fare)                      AS LowestFare
FROM Trip
WHERE Status = 'Completed'
GROUP BY FORMAT(TripDate, 'yyyy-MM')
ORDER BY TripMonth;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 3: Surge Pricing Trips (XML .value() in WHERE)
-- ─────────────────────────────────────────────────────
PRINT '--- Query 3: Surge Pricing Trips (Surge > 1.0) ---';
SELECT
    t.TripID,
    r.FirstName + ' ' + r.LastName  AS RiderName,
    t.PickupLocation,
    t.DropoffLocation,
    t.Fare,
    TripNotes.value('(/TripInfo/SurgeMultiplier)[1]','DECIMAL(4,1)') AS SurgeMultiplier
FROM Trip t
JOIN Rider r ON t.RiderID = r.RiderID
WHERE TripNotes.value('(/TripInfo/SurgeMultiplier)[1]','DECIMAL(4,1)') > 1.0
  AND t.Status = 'Completed'
ORDER BY SurgeMultiplier DESC;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 4: Top Rated Drivers (HAVING AVG >= 4.5)
-- ─────────────────────────────────────────────────────
PRINT '--- Query 4: Top Rated Drivers ---';
SELECT
    d.DriverID,
    d.FirstName + ' ' + d.LastName   AS DriverName,
    d.Rating                          AS AggregateRating,
    COUNT(rt.RatingID)                AS NumberOfRatings,
    AVG(CAST(rt.RiderRating AS DECIMAL(3,2))) AS AvgRiderScore
FROM Driver  d
JOIN Trip    t  ON d.DriverID = t.DriverID
JOIN Rating  rt ON t.TripID   = rt.TripID
GROUP BY d.DriverID, d.FirstName, d.LastName, d.Rating
HAVING AVG(CAST(rt.RiderRating AS DECIMAL(3,2))) >= 4.5
ORDER BY AvgRiderScore DESC;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 5: Payment Method Breakdown
-- ─────────────────────────────────────────────────────
PRINT '--- Query 5: Payment Method Breakdown ---';
SELECT
    PaymentMethod,
    COUNT(*)      AS TotalPayments,
    SUM(Amount)   AS TotalRevenue,
    AVG(Amount)   AS AvgPayment
FROM Payment
WHERE Status = 'Completed'
GROUP BY PaymentMethod
ORDER BY TotalRevenue DESC;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 6: Promotion Usage Report
-- ─────────────────────────────────────────────────────
PRINT '--- Query 6: Promotion Usage Report ---';
SELECT
    p.PromoCode,
    p.DiscountPercent,
    p.ValidFrom,
    p.ValidTo,
    p.IsActive,
    COUNT(rp.RiderPromoID)              AS TotalAssigned,
    SUM(CAST(rp.IsUsed AS INT))         AS TotalUsed
FROM Promotion       p
LEFT JOIN RiderPromotion rp ON p.PromoID = rp.PromoID
GROUP BY p.PromoID, p.PromoCode, p.DiscountPercent, p.ValidFrom, p.ValidTo, p.IsActive
ORDER BY TotalUsed DESC;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 7: Driver Performance View
-- ─────────────────────────────────────────────────────
PRINT '--- Query 7: Driver Performance Summary ---';
SELECT * FROM DriverPerformanceView ORDER BY TotalRevenue DESC;
GO

-- ─────────────────────────────────────────────────────
-- QUERY 8: Record Count per Table (Final Verification)
-- ─────────────────────────────────────────────────────
PRINT '--- Query 8: Final Record Counts ---';
SELECT 'Rider'           AS TableName, COUNT(*) AS Records FROM Rider
UNION ALL SELECT 'Driver',          COUNT(*) FROM Driver
UNION ALL SELECT 'Vehicle',         COUNT(*) FROM Vehicle
UNION ALL SELECT 'Trip',            COUNT(*) FROM Trip
UNION ALL SELECT 'Payment',         COUNT(*) FROM Payment
UNION ALL SELECT 'Rating',          COUNT(*) FROM Rating
UNION ALL SELECT 'Promotion',       COUNT(*) FROM Promotion
UNION ALL SELECT 'RiderPromotion',  COUNT(*) FROM RiderPromotion;
GO

PRINT '==============================================';
PRINT ' All Tests and Queries Completed Successfully';
PRINT '==============================================';
GO
