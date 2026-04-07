-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 6_triggers.sql  |  T-SQL Triggers (Business Rules)
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

-- ─────────────────────────────────────────────────────
-- TRIGGER 1: trg_PreventConcurrentTrips
-- Business Rule 3: A rider cannot have more than one
-- active (In-Progress) trip at the same time.
-- Fires: AFTER INSERT on Trip
-- ─────────────────────────────────────────────────────
CREATE OR ALTER TRIGGER trg_PreventConcurrentTrips
ON Trip
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM Trip    t
        JOIN inserted i ON t.RiderID = i.RiderID
        WHERE t.Status  = 'In-Progress'
          AND t.TripID <> i.TripID
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR (
            'Business Rule 3: Rider already has an active In-Progress trip. Cannot start a new one.',
            16, 1
        );
    END
END;
GO

-- ─────────────────────────────────────────────────────
-- TRIGGER 2: trg_CheckDriverAvailability
-- Business Rule 4: A trip can only be assigned to a
-- driver whose IsAvailable flag is 1 (TRUE).
-- Fires: AFTER INSERT on Trip
-- ─────────────────────────────────────────────────────
CREATE OR ALTER TRIGGER trg_CheckDriverAvailability
ON Trip
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM Driver  d
        JOIN inserted i ON d.DriverID = i.DriverID
        WHERE d.IsAvailable = 0
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR (
            'Business Rule 4: Driver is not currently available. Set IsAvailable = 1 before assigning a trip.',
            16, 1
        );
    END
END;
GO

-- ─────────────────────────────────────────────────────
-- TRIGGER 3: trg_RatingCompletedTripsOnly
-- Business Rule 7: A rating can only be submitted for
-- a trip whose Status = ''Completed''.
-- Fires: AFTER INSERT on Rating
-- ─────────────────────────────────────────────────────
CREATE OR ALTER TRIGGER trg_RatingCompletedTripsOnly
ON Rating
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM Trip    t
        JOIN inserted i ON t.TripID = i.TripID
        WHERE t.Status <> 'Completed'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR (
            'Business Rule 7: Ratings can only be submitted for Completed trips. Update trip status first.',
            16, 1
        );
    END
END;
GO

PRINT '==============================================';
PRINT ' All 3 Triggers Created Successfully';
PRINT ' trg_PreventConcurrentTrips   (Rule 3)';
PRINT ' trg_CheckDriverAvailability  (Rule 4)';
PRINT ' trg_RatingCompletedTripsOnly (Rule 7)';
PRINT '==============================================';
GO
