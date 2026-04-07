-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 7_xml.sql  |  XML Hybrid Operations
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

PRINT '==============================================';
PRINT ' XML Operations Demonstration';
PRINT '==============================================';
GO

-- ─────────────────────────────────────────────────────
-- XML 1: .value() — Extract single node value
-- Get preferred language and category per rider
-- ─────────────────────────────────────────────────────
PRINT '--- XML .value(): Rider Preferences ---';
SELECT
    RiderID,
    FirstName + ' ' + LastName                                                      AS RiderName,
    RiderPreferences.value('(/Preferences/Language)[1]',          'VARCHAR(10)')    AS Language,
    RiderPreferences.value('(/Preferences/PaymentMethod)[1]',     'VARCHAR(30)')    AS PaymentMethod,
    RiderPreferences.value('(/Preferences/PreferredCategory)[1]', 'VARCHAR(30)')    AS PreferredCategory,
    RiderPreferences.value('(/Preferences/AccessibilityNeeds)[1]','VARCHAR(50)')    AS AccessibilityNeeds
FROM Rider
WHERE IsActive = 1 AND RiderPreferences IS NOT NULL;
GO

-- ─────────────────────────────────────────────────────
-- XML 2: .exist() — Filter rows by XML condition
-- Find riders who enabled SMS notifications
-- ─────────────────────────────────────────────────────
PRINT '--- XML .exist(): Riders with SMS Notifications ON ---';
SELECT
    RiderID,
    FirstName + ' ' + LastName  AS RiderName,
    Email,
    Phone
FROM Rider
WHERE IsActive = 1
  AND RiderPreferences.exist('/Preferences/Notifications/SMS[text()="true"]') = 1;
GO

-- ─────────────────────────────────────────────────────
-- XML 3: .exist() on DriverDocuments
-- Get drivers whose background check = Passed
-- with licence and insurance details
-- ─────────────────────────────────────────────────────
PRINT '--- XML .exist(): Verified Drivers (Background Check Passed) ---';
SELECT
    DriverID,
    FirstName + ' ' + LastName                                                       AS DriverName,
    LicenceNumber,
    DriverDocuments.value('(/Documents/Licence/Expiry)[1]',        'VARCHAR(20)')   AS LicenceExpiry,
    DriverDocuments.value('(/Documents/Insurance/Provider)[1]',    'VARCHAR(50)')   AS InsuranceProvider,
    DriverDocuments.value('(/Documents/Insurance/Expiry)[1]',      'VARCHAR(20)')   AS InsuranceExpiry,
    DriverDocuments.value('(/Documents/BackgroundCheck)[1]',       'VARCHAR(20)')   AS BackgroundCheck,
    DriverDocuments.value('(/Documents/PSVLicence)[1]',            'VARCHAR(30)')   AS PSVLicence
FROM Driver
WHERE DriverDocuments.exist('/Documents/BackgroundCheck[text()="Passed"]') = 1;
GO

-- ─────────────────────────────────────────────────────
-- XML 4: .modify() — Update a single XML node in-place
-- Change Rider 1's payment method from Card to Wallet
-- ─────────────────────────────────────────────────────
PRINT '--- XML .modify(): Update Rider 1 PaymentMethod to Wallet ---';
DECLARE @NewMethod VARCHAR(20) = 'Wallet';
UPDATE Rider
SET RiderPreferences.modify(
    'replace value of (/Preferences/PaymentMethod/text())[1]
     with sql:variable("@NewMethod")'
)
WHERE RiderID = 1;

-- Verify update
SELECT
    RiderID,
    FirstName + ' ' + LastName AS RiderName,
    RiderPreferences.value('(/Preferences/PaymentMethod)[1]', 'VARCHAR(30)') AS UpdatedPaymentMethod
FROM Rider WHERE RiderID = 1;
GO

-- ─────────────────────────────────────────────────────
-- XML 5: Trip TripNotes — Extract surge and requests
-- ─────────────────────────────────────────────────────
PRINT '--- XML .value(): Trip Surge & Special Requests ---';
SELECT
    t.TripID,
    t.TripDate,
    t.Fare,
    t.Status,
    TripNotes.value('(/TripInfo/SurgeMultiplier)[1]', 'DECIMAL(4,1)')   AS SurgeMultiplier,
    TripNotes.value('(/TripInfo/SpecialRequest)[1]',  'VARCHAR(200)')   AS SpecialRequest,
    TripNotes.value('(/TripInfo/Accessibility)[1]',   'VARCHAR(50)')    AS Accessibility,
    TripNotes.value('(/TripInfo/PetFriendly)[1]',     'VARCHAR(5)')     AS PetFriendly
FROM Trip t
WHERE TripNotes IS NOT NULL
ORDER BY t.TripDate;
GO

-- ─────────────────────────────────────────────────────
-- XML 6: .exist() on TripNotes — Find pet-friendly trips
-- ─────────────────────────────────────────────────────
PRINT '--- XML .exist(): Pet-Friendly Trips ---';
SELECT
    t.TripID,
    r.FirstName + ' ' + r.LastName  AS RiderName,
    t.PickupLocation,
    t.DropoffLocation,
    t.TripDate
FROM Trip t
JOIN Rider r ON t.RiderID = r.RiderID
WHERE TripNotes.exist('/TripInfo/PetFriendly[text()="true"]') = 1;
GO

-- ─────────────────────────────────────────────────────
-- XML 7: .exist() — Find trips needing Wheelchair access
-- ─────────────────────────────────────────────────────
PRINT '--- XML .exist(): Wheelchair Accessibility Trips ---';
SELECT
    t.TripID,
    r.FirstName + ' ' + r.LastName  AS RiderName,
    t.PickupLocation,
    t.DropoffLocation,
    t.TripDate,
    TripNotes.value('(/TripInfo/Accessibility)[1]', 'VARCHAR(50)') AS Accessibility
FROM Trip t
JOIN Rider r ON t.RiderID = r.RiderID
WHERE TripNotes.exist('/TripInfo/Accessibility[text()="Wheelchair"]') = 1;
GO

-- ─────────────────────────────────────────────────────
-- XML 8: FOR XML PATH — Export completed trips as XML
-- ─────────────────────────────────────────────────────
PRINT '--- FOR XML PATH: Completed Trips as XML Output ---';
SELECT
    t.TripID            AS [@TripID],
    t.TripDate          AS [TripDate],
    r.FirstName + ' ' + r.LastName AS [RiderName],
    d.FirstName + ' ' + d.LastName AS [DriverName],
    t.Fare              AS [Fare],
    t.Status            AS [Status]
FROM Trip   t
JOIN Rider  r ON t.RiderID  = r.RiderID
JOIN Driver d ON t.DriverID = d.DriverID
WHERE t.Status = 'Completed'
FOR XML PATH('Trip'), ROOT('CompletedTrips');
GO

-- ─────────────────────────────────────────────────────
-- XML 9: FOR XML RAW — Alternative XML output format
-- ─────────────────────────────────────────────────────
PRINT '--- FOR XML RAW: Driver Summary as XML ---';
SELECT
    d.DriverID,
    d.FirstName + ' ' + d.LastName AS DriverName,
    d.LicenceNumber,
    d.Rating
FROM Driver d
FOR XML RAW('Driver'), ROOT('DriverList');
GO

PRINT '==============================================';
PRINT ' All XML Operations Demonstrated Successfully';
PRINT '==============================================';
GO
