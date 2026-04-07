-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 5_func.sql  |  User Defined Functions
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

-- ─────────────────────────────────────────────────────
-- FUNCTION 1: fn_GetRiderFullName
-- Returns the full name of a rider by RiderID
-- ─────────────────────────────────────────────────────
CREATE OR ALTER FUNCTION fn_GetRiderFullName (@RiderID INT)
RETURNS VARCHAR(105)
AS
BEGIN
    DECLARE @FullName VARCHAR(105);
    SELECT @FullName = FirstName + ' ' + LastName
    FROM Rider
    WHERE RiderID = @RiderID;
    RETURN ISNULL(@FullName, 'Rider Not Found');
END;
GO

-- ─────────────────────────────────────────────────────
-- FUNCTION 2: fn_GetRiderTotalSpend
-- Returns total amount spent by a rider (Completed payments only)
-- ─────────────────────────────────────────────────────
CREATE OR ALTER FUNCTION fn_GetRiderTotalSpend (@RiderID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Total DECIMAL(10,2);
    SELECT @Total = SUM(Amount)
    FROM Payment
    WHERE RiderID = @RiderID AND Status = 'Completed';
    RETURN ISNULL(@Total, 0.00);
END;
GO

-- ─────────────────────────────────────────────────────
-- FUNCTION 3: fn_GetPaymentPreference
-- Reads preferred payment method from XML RiderPreferences
-- Demonstrates XML .value() inside a scalar function
-- ─────────────────────────────────────────────────────
CREATE OR ALTER FUNCTION fn_GetPaymentPreference (@RiderID INT)
RETURNS VARCHAR(30)
AS
BEGIN
    DECLARE @Method VARCHAR(30);
    SELECT @Method = RiderPreferences.value(
        '(/Preferences/PaymentMethod)[1]', 'VARCHAR(30)'
    )
    FROM Rider
    WHERE RiderID = @RiderID;
    RETURN ISNULL(@Method, 'Not Set');
END;
GO

PRINT '==============================================';
PRINT ' All 3 Functions Created Successfully';
PRINT '==============================================';

-- Demo: Use functions in SELECT queries
SELECT
    RiderID,
    dbo.fn_GetRiderFullName(RiderID)    AS FullName,
    dbo.fn_GetRiderTotalSpend(RiderID)  AS TotalSpend,
    dbo.fn_GetPaymentPreference(RiderID) AS PreferredPayment
FROM Rider
WHERE IsActive = 1
ORDER BY TotalSpend DESC;
GO
