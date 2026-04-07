-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 1_ddl.sql  |  DDL - Database & Table Creation
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'UberGoDB')
    DROP DATABASE UberGoDB;
GO

CREATE DATABASE UberGoDB;
GO

USE UberGoDB;
GO

PRINT '==============================================';
PRINT ' UberGoDB Created Successfully';
PRINT '==============================================';
GO

-- ─────────────────────────────────────────────────────
-- TABLE 1: Rider
-- XML Column: RiderPreferences
-- Stores flexible rider settings (language, notifications,
-- payment method, accessibility, preferred category)
-- ─────────────────────────────────────────────────────
CREATE TABLE Rider (
    RiderID           INT           IDENTITY(1,1) PRIMARY KEY,
    FirstName         VARCHAR(50)   NOT NULL,
    LastName          VARCHAR(50)   NOT NULL,
    Email             VARCHAR(100)  NOT NULL UNIQUE,
    Phone             VARCHAR(15)   NOT NULL UNIQUE,
    DateOfBirth       DATE          NOT NULL,
    RegistrationDate  DATE          NOT NULL DEFAULT GETDATE(),
    IsActive          BIT           NOT NULL DEFAULT 1,
    RiderPreferences  XML           NULL      -- HYBRID: XML column
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 2: Driver
-- XML Column: DriverDocuments
-- Stores compliance documents (licence, insurance, PSV)
-- ─────────────────────────────────────────────────────
CREATE TABLE Driver (
    DriverID          INT           IDENTITY(1,1) PRIMARY KEY,
    FirstName         VARCHAR(50)   NOT NULL,
    LastName          VARCHAR(50)   NOT NULL,
    Email             VARCHAR(100)  NOT NULL UNIQUE,
    Phone             VARCHAR(15)   NOT NULL UNIQUE,
    LicenceNumber     VARCHAR(20)   NOT NULL UNIQUE,  -- Business Rule 1
    Rating            DECIMAL(3,2)  NOT NULL DEFAULT 5.00
                                    CHECK (Rating BETWEEN 1.00 AND 5.00), -- Business Rule 2
    IsAvailable       BIT           NOT NULL DEFAULT 1,
    DriverDocuments   XML           NULL               -- HYBRID: XML column
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 3: Vehicle
-- ─────────────────────────────────────────────────────
CREATE TABLE Vehicle (
    VehicleID         INT           IDENTITY(1,1) PRIMARY KEY,
    DriverID          INT           NOT NULL,
    Make              VARCHAR(50)   NOT NULL,
    Model             VARCHAR(50)   NOT NULL,
    Year              INT           NOT NULL CHECK (Year > 2000),
    LicencePlate      VARCHAR(15)   NOT NULL UNIQUE,
    Category          VARCHAR(30)   NOT NULL
                                    CHECK (Category IN ('UberX','UberXL','UberBlack','UberComfort','UberGreen')),
    Colour            VARCHAR(20)   NULL,
    CONSTRAINT FK_Vehicle_Driver FOREIGN KEY (DriverID) REFERENCES Driver(DriverID)
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 4: Promotion
-- ─────────────────────────────────────────────────────
CREATE TABLE Promotion (
    PromoID           INT           IDENTITY(1,1) PRIMARY KEY,
    PromoCode         VARCHAR(20)   NOT NULL UNIQUE,
    DiscountPercent   DECIMAL(5,2)  NOT NULL CHECK (DiscountPercent BETWEEN 0 AND 100),
    ValidFrom         DATE          NOT NULL,
    ValidTo           DATE          NOT NULL,
    IsActive          BIT           NOT NULL DEFAULT 1,
    CONSTRAINT CHK_Promo_Dates CHECK (ValidTo >= ValidFrom)
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 5: Trip
-- XML Column: TripNotes
-- Stores variable trip metadata (surge, accessibility, etc.)
-- ─────────────────────────────────────────────────────
CREATE TABLE Trip (
    TripID            INT           IDENTITY(1,1) PRIMARY KEY,
    RiderID           INT           NOT NULL,
    DriverID          INT           NOT NULL,
    VehicleID         INT           NOT NULL,
    PickupLocation    VARCHAR(255)  NOT NULL,
    DropoffLocation   VARCHAR(255)  NOT NULL,
    TripDate          DATETIME      NOT NULL DEFAULT GETDATE(),
    Distance          DECIMAL(8,2)  NOT NULL CHECK (Distance > 0),
    Fare              DECIMAL(8,2)  NOT NULL CHECK (Fare > 0),   -- Business Rule 10
    Status            VARCHAR(20)   NOT NULL DEFAULT 'Scheduled'
                                    CHECK (Status IN ('Scheduled','In-Progress','Completed','Cancelled')), -- Business Rule 5
    TripNotes         XML           NULL,                         -- HYBRID: XML column
    CONSTRAINT FK_Trip_Rider   FOREIGN KEY (RiderID)   REFERENCES Rider(RiderID),
    CONSTRAINT FK_Trip_Driver  FOREIGN KEY (DriverID)  REFERENCES Driver(DriverID),
    CONSTRAINT FK_Trip_Vehicle FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID)
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 6: Payment
-- Business Rule 6: PaymentID cannot exist without TripID
-- ─────────────────────────────────────────────────────
CREATE TABLE Payment (
    PaymentID         INT           IDENTITY(1,1) PRIMARY KEY,
    TripID            INT           NOT NULL,
    RiderID           INT           NOT NULL,
    Amount            DECIMAL(8,2)  NOT NULL CHECK (Amount > 0),
    PaymentMethod     VARCHAR(30)   NOT NULL
                                    CHECK (PaymentMethod IN ('Card','Wallet','Cash','Voucher')),
    PaymentDate       DATETIME      NOT NULL DEFAULT GETDATE(),
    Status            VARCHAR(20)   NOT NULL DEFAULT 'Pending'
                                    CHECK (Status IN ('Pending','Completed','Refunded')),
    CONSTRAINT FK_Payment_Trip  FOREIGN KEY (TripID)  REFERENCES Trip(TripID),
    CONSTRAINT FK_Payment_Rider FOREIGN KEY (RiderID) REFERENCES Rider(RiderID)
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 7: Rating
-- One rating per trip (UNIQUE on TripID)
-- ─────────────────────────────────────────────────────
CREATE TABLE Rating (
    RatingID          INT           IDENTITY(1,1) PRIMARY KEY,
    TripID            INT           NOT NULL UNIQUE,
    RiderID           INT           NOT NULL,
    DriverID          INT           NOT NULL,
    RiderRating       INT           NOT NULL CHECK (RiderRating BETWEEN 1 AND 5),
    DriverRating      INT           NOT NULL CHECK (DriverRating BETWEEN 1 AND 5),
    RiderComment      TEXT          NULL,
    DriverComment     TEXT          NULL,
    RatingDate        DATE          NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Rating_Trip   FOREIGN KEY (TripID)   REFERENCES Trip(TripID),
    CONSTRAINT FK_Rating_Rider  FOREIGN KEY (RiderID)  REFERENCES Rider(RiderID),
    CONSTRAINT FK_Rating_Driver FOREIGN KEY (DriverID) REFERENCES Driver(DriverID)
);
GO

-- ─────────────────────────────────────────────────────
-- TABLE 8: RiderPromotion (Junction Table)
-- Business Rule 8: UNIQUE(RiderID, PromoID) prevents
-- same rider using same promo twice
-- ─────────────────────────────────────────────────────
CREATE TABLE RiderPromotion (
    RiderPromoID      INT           IDENTITY(1,1) PRIMARY KEY,
    RiderID           INT           NOT NULL,
    PromoID           INT           NOT NULL,
    UsedDate          DATE          NULL,
    IsUsed            BIT           NOT NULL DEFAULT 0,
    CONSTRAINT UQ_RiderPromo UNIQUE (RiderID, PromoID), -- Business Rule 8
    CONSTRAINT FK_RP_Rider   FOREIGN KEY (RiderID) REFERENCES Rider(RiderID),
    CONSTRAINT FK_RP_Promo   FOREIGN KEY (PromoID) REFERENCES Promotion(PromoID)
);
GO

PRINT '==============================================';
PRINT ' All 8 Tables Created Successfully';
PRINT '==============================================';
GO
