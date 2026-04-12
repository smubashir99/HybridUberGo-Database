-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 4_proc.sql  |  Stored Procedures (8 Total, 4 use XML)
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

-- SP 1: sp_GetRiderTrips
-- SELECT + JOIN + ORDER BY ASC
CREATE OR ALTER PROCEDURE sp_GetRiderTrips
    @RiderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.TripID,
        t.TripDate,
        t.PickupLocation,
        t.DropoffLocation,
        t.Distance,
        t.Fare,
        t.Status,
        d.FirstName + ' ' + d.LastName  AS DriverName,
        v.Make + ' ' + v.Model          AS Vehicle,
        v.Category
    FROM Trip    t
    JOIN Driver  d ON t.DriverID  = d.DriverID
    JOIN Vehicle v ON t.VehicleID = v.VehicleID
    WHERE t.RiderID = @RiderID
    ORDER BY t.TripDate ASC;
END;
GO

-- SP 2: sp_GetTripDetails
-- SELECT + JOIN + LEFT JOIN (multiple tables)
CREATE OR ALTER PROCEDURE sp_GetTripDetails
    @TripID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.TripID,
        r.FirstName + ' ' + r.LastName  AS RiderName,
        d.FirstName + ' ' + d.LastName  AS DriverName,
        v.Make + ' ' + v.Model          AS Vehicle,
        v.LicencePlate,
        v.Category,
        t.PickupLocation,
        t.DropoffLocation,
        t.TripDate,
        t.Distance,
        t.Fare,
        t.Status,
        p.Amount                         AS AmountPaid,
        p.PaymentMethod,
        p.Status                         AS PaymentStatus,
        rt.RiderRating,
        rt.DriverRating,
        rt.RiderComment,
        rt.DriverComment
    FROM Trip    t
    JOIN Rider   r  ON t.RiderID   = r.RiderID
    JOIN Driver  d  ON t.DriverID  = d.DriverID
    JOIN Vehicle v  ON t.VehicleID = v.VehicleID
    LEFT JOIN Payment p  ON t.TripID = p.TripID
    LEFT JOIN Rating  rt ON t.TripID = rt.TripID
    WHERE t.TripID = @TripID;
END;
GO

-- SP 3: sp_GetHighValueRiders
-- SELECT + JOIN + GROUP BY + HAVING + COUNT + ORDER BY ASC
-- Uses User Defined Functions
CREATE OR ALTER PROCEDURE sp_GetHighValueRiders
    @MinSpend DECIMAL(10,2) = 50.00
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        r.RiderID,
        r.FirstName + ' ' + r.LastName          AS RiderName,
        r.Email,
        COUNT(t.TripID)                          AS TotalTrips,
        dbo.fn_GetRiderTotalSpend(r.RiderID)    AS TotalSpend,
        dbo.fn_GetPaymentPreference(r.RiderID)  AS PreferredPayment
    FROM Rider r
    LEFT JOIN Trip t ON r.RiderID = t.RiderID
                     AND t.Status = 'Completed'
    WHERE r.IsActive = 1
    GROUP BY r.RiderID, r.FirstName, r.LastName, r.Email
    HAVING dbo.fn_GetRiderTotalSpend(r.RiderID) >= @MinSpend
    ORDER BY TotalSpend ASC;
END;
GO

-- SP 4: sp_GetEmailMarketingRiders   *** XML SP 1 ***
-- SEARCHING XML (.exist) + RETRIEVING from XML (.value)
-- SELECT + WHERE + AND + ORDER BY ASC
CREATE OR ALTER PROCEDURE sp_GetEmailMarketingRiders
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        RiderID,
        FirstName + ' ' + LastName                                               AS RiderName,
        Email,
        RiderPreferences.value('(/Preferences/Language)[1]',           'VARCHAR(10)')  AS Language,
        RiderPreferences.value('(/Preferences/PaymentMethod)[1]',      'VARCHAR(30)')  AS PaymentMethod,
        RiderPreferences.value('(/Preferences/PreferredCategory)[1]',  'VARCHAR(30)')  AS PreferredCategory,
        RiderPreferences.value('(/Preferences/AccessibilityNeeds)[1]', 'VARCHAR(50)')  AS AccessibilityNeeds
    FROM Rider
    WHERE IsActive = 1
      AND RiderPreferences.exist(
              '/Preferences/Notifications/Email[text()="true"]') = 1
    ORDER BY RiderName ASC;
END;
GO

-- SP 5: sp_UpdateRiderPaymentMethod   *** XML SP 2 ***
-- MODIFYING XML data type (.modify) + UPDATE
-- Shows BEFORE and AFTER values
CREATE OR ALTER PROCEDURE sp_UpdateRiderPaymentMethod
    @RiderID   INT,
    @NewMethod VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    -- Show BEFORE
    SELECT RiderID,
           FirstName + ' ' + LastName AS RiderName,
           RiderPreferences.value('(/Preferences/PaymentMethod)[1]','VARCHAR(30)') AS PaymentMethod_BEFORE
    FROM Rider WHERE RiderID = @RiderID;

    -- MODIFY XML data type
    UPDATE Rider
    SET RiderPreferences.modify(
        'replace value of (/Preferences/PaymentMethod/text())[1]
         with sql:variable("@NewMethod")'
    )
    WHERE RiderID = @RiderID;

    -- Show AFTER
    SELECT RiderID,
           FirstName + ' ' + LastName AS RiderName,
           RiderPreferences.value('(/Preferences/PaymentMethod)[1]','VARCHAR(30)') AS PaymentMethod_AFTER
    FROM Rider WHERE RiderID = @RiderID;

    PRINT 'XML PaymentMethod updated for RiderID: ' + CAST(@RiderID AS VARCHAR);
END;
GO

-- SP 6: sp_GetTripSummaryXML   *** XML SP 3 ***
-- DEVELOPING XML using FOR XML PATH from relational fields
-- SELECT + JOIN + ORDER BY ASC + FOR XML PATH
CREATE OR ALTER PROCEDURE sp_GetTripSummaryXML
    @RiderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        t.TripID            AS [@TripID],
        t.TripDate          AS [TripDate],
        t.PickupLocation    AS [Pickup],
        t.DropoffLocation   AS [Dropoff],
        t.Fare              AS [Fare],
        t.Status            AS [Status],
        d.FirstName + ' ' + d.LastName AS [DriverName],
        v.Make + ' ' + v.Model         AS [Vehicle]
    FROM Trip    t
    JOIN Driver  d ON t.DriverID  = d.DriverID
    JOIN Vehicle v ON t.VehicleID = v.VehicleID
    WHERE t.RiderID = @RiderID
    ORDER BY t.TripDate ASC
    FOR XML PATH('Trip'), ROOT('RiderTripHistory');
END;
GO

-- SP 7: sp_DeleteCancelledTrips
-- DELETE + WHERE + AND + COUNT
-- Deletes Payment first (FK), then Trip
CREATE OR ALTER PROCEDURE sp_DeleteCancelledTrips
    @OlderThanDays INT = 30
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CountBefore INT;
    SELECT @CountBefore = COUNT(*)
    FROM Trip
    WHERE Status   = 'Cancelled'
      AND TripDate < DATEADD(DAY, -@OlderThanDays, GETDATE());

    PRINT 'Cancelled trips found: ' + CAST(@CountBefore AS VARCHAR);

    -- Delete Payments first (FK constraint)
    DELETE FROM Payment
    WHERE TripID IN (
        SELECT TripID FROM Trip
        WHERE Status   = 'Cancelled'
          AND TripDate < DATEADD(DAY, -@OlderThanDays, GETDATE())
    );

    -- Then delete Trips
    DELETE FROM Trip
    WHERE Status   = 'Cancelled'
      AND TripDate < DATEADD(DAY, -@OlderThanDays, GETDATE());

    DECLARE @CountAfter INT;
    SELECT @CountAfter = COUNT(*) FROM Trip WHERE Status = 'Cancelled';

    PRINT 'Deleted: '   + CAST(@CountBefore AS VARCHAR) + ' cancelled trips.';
    PRINT 'Remaining: ' + CAST(@CountAfter  AS VARCHAR) + ' cancelled trips.';
END;
GO

-- SP 8: sp_GetDriverPerformance   *** XML SP 4 ***
-- SEARCHING XML (.exist) + RETRIEVING from XML (.value)
-- SELECT + JOIN + GROUP BY + HAVING + COUNT + ORDER BY ASC
CREATE OR ALTER PROCEDURE sp_GetDriverPerformance
    @MinTrips INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        sub.DriverID,
        sub.DriverName,
        sub.LicenceNumber,
        sub.InsuranceProvider,
        sub.BackgroundCheck,
        COUNT(t.TripID)                                              AS TotalTrips,
        ROUND(AVG(CAST(rt.RiderRating AS DECIMAL(3,2))), 2)        AS AvgRating,
        SUM(CASE WHEN t.Status='Completed' THEN t.Fare ELSE 0 END) AS TotalRevenue
    FROM (
        SELECT
            d.DriverID,
            d.FirstName + ' ' + d.LastName                                              AS DriverName,
            d.LicenceNumber,
            d.DriverDocuments.value('(/Documents/Insurance/Provider)[1]','VARCHAR(50)') AS InsuranceProvider,
            d.DriverDocuments.value('(/Documents/BackgroundCheck)[1]',   'VARCHAR(20)') AS BackgroundCheck
        FROM Driver d
        WHERE d.DriverDocuments.exist(
                  '/Documents/BackgroundCheck[text()="Passed"]') = 1
    ) AS sub
    JOIN Trip    t  ON sub.DriverID = t.DriverID
    LEFT JOIN Rating rt ON t.TripID = rt.TripID
    GROUP BY
        sub.DriverID, sub.DriverName,
        sub.LicenceNumber, sub.InsuranceProvider, sub.BackgroundCheck
    HAVING COUNT(t.TripID) >= @MinTrips
    ORDER BY TotalRevenue ASC;
END;
GO

PRINT '==============================================';
PRINT ' All 8 Stored Procedures Created Successfully';
PRINT ' SP1: GetRiderTrips         - SELECT+JOIN+ASC';
PRINT ' SP2: GetTripDetails        - SELECT+JOIN+LEFT JOIN';
PRINT ' SP3: GetHighValueRiders    - GROUP BY+HAVING+COUNT+ASC';
PRINT ' SP4: GetEmailMarketing     - XML .exist + .value';
PRINT ' SP5: UpdatePaymentMethod   - XML .modify + UPDATE';
PRINT ' SP6: GetTripSummaryXML     - FOR XML PATH';
PRINT ' SP7: DeleteCancelledTrips  - DELETE+COUNT+WHERE+AND';
PRINT ' SP8: GetDriverPerformance  - XML .exist+.value+GROUP BY';
PRINT '==============================================';
GO

-- Demo Executions
EXEC sp_GetRiderTrips            @RiderID = 1;
EXEC sp_GetTripDetails           @TripID  = 1;
EXEC sp_GetHighValueRiders       @MinSpend = 20.00;
EXEC sp_GetEmailMarketingRiders;
EXEC sp_UpdateRiderPaymentMethod @RiderID = 2, @NewMethod = 'Wallet';
EXEC sp_GetTripSummaryXML        @RiderID = 1;
EXEC sp_DeleteCancelledTrips     @OlderThanDays = 30;
EXEC sp_GetDriverPerformance     @MinTrips = 1;
GO

-- ─────────────────────────────────────────────────────
-- SP 9: sp_GDPR_AnonymiseRider (INNOVATION)
-- GDPR Right-to-Erasure — anonymises personal data
-- Preserves trip and payment records for business
-- UPDATE + TRY/CATCH + Transaction
-- ─────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE sp_GDPR_AnonymiseRider
    @RiderID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        UPDATE Rider
        SET
            FirstName        = 'Anonymised',
            LastName         = 'User',
            Email            = 'anonymised' + CAST(@RiderID AS VARCHAR) + '@gdpr.ie',
            Phone            = '0000000' + RIGHT('000' + CAST(@RiderID AS VARCHAR), 3),
            DateOfBirth      = '1900-01-01',
            IsActive         = 0,
            RiderPreferences = NULL   -- XML column cleared (GDPR)
        WHERE RiderID = @RiderID;
        COMMIT TRANSACTION;
        PRINT 'GDPR Anonymisation complete for RiderID: ' + CAST(@RiderID AS VARCHAR);
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Error: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

PRINT '==============================================';
PRINT ' SP9: sp_GDPR_AnonymiseRider - INNOVATION SP';
PRINT ' GDPR Right-to-Erasure implemented';
PRINT '==============================================';
GO

-- Demo
EXEC sp_GDPR_AnonymiseRider @RiderID = 8;
GO
