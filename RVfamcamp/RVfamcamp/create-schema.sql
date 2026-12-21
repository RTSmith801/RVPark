
-- Local database schema for the RV Park application.
-- Run this against RVParkLocalDB only.
-- This script creates tables; it does not insert original project data.

-- 1. User accounts
CREATE TABLE dbo.UserAccount (
    userAccountID INT IDENTITY(1,1) PRIMARY KEY,
    firstName NVARCHAR(100) NOT NULL,
    lastName NVARCHAR(100) NOT NULL,
    emailAddress NVARCHAR(256) NOT NULL UNIQUE,
    password NVARCHAR(500) NOT NULL,
    role NVARCHAR(50) NOT NULL
        CONSTRAINT DF_UserAccount_Role DEFAULT ('Client')
);

-- 2. Types of RV lots
-- The SQL queries use "lotType" as the key column name.
CREATE TABLE dbo.LotType (
    lotType INT IDENTITY(1,1) PRIMARY KEY,
    typeName NVARCHAR(100) NOT NULL,
    basePrice DECIMAL(10,2) NOT NULL,
    lotSize INT NOT NULL
);

-- 3. Individual lots
CREATE TABLE dbo.Lot (
    lotID INT IDENTITY(1,1) PRIMARY KEY,
    lotType INT NOT NULL,
    isOccupied BIT NOT NULL
        CONSTRAINT DF_Lot_IsOccupied DEFAULT (0),
    lotNumber INT NOT NULL UNIQUE,

    CONSTRAINT FK_Lot_LotType
        FOREIGN KEY (lotType)
        REFERENCES dbo.LotType(lotType)
);

-- 4. Reservations
CREATE TABLE dbo.Reservation (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    StartDate DATETIME2 NOT NULL,
    EndDate DATETIME2 NOT NULL,
    ConfirmationNumber INT NOT NULL UNIQUE,
    userAccountID INT NOT NULL,

    CONSTRAINT FK_Reservation_UserAccount
        FOREIGN KEY (userAccountID)
        REFERENCES dbo.UserAccount(userAccountID),

    CONSTRAINT CK_Reservation_DateRange
        CHECK (EndDate > StartDate)
);

-- 5. Client billing and affiliation details
CREATE TABLE dbo.Client (
    userAccountID INT PRIMARY KEY,
    militaryAffiliation NVARCHAR(100) NOT NULL DEFAULT (''),
    billingStreet NVARCHAR(200) NOT NULL DEFAULT (''),
    billingCity NVARCHAR(100) NOT NULL DEFAULT (''),
    billingState NVARCHAR(50) NOT NULL DEFAULT (''),
    billingZip NVARCHAR(20) NOT NULL DEFAULT (''),

    CONSTRAINT FK_Client_UserAccount
        FOREIGN KEY (userAccountID)
        REFERENCES dbo.UserAccount(userAccountID)
);

-- 6. Vehicles belonging to user accounts
CREATE TABLE dbo.Vehicle (
    vehicleID INT IDENTITY(1,1) PRIMARY KEY,
    licenseNumber NVARCHAR(30) NOT NULL,
    [year] INT NOT NULL,
    make NVARCHAR(100) NOT NULL,
    model NVARCHAR(100) NOT NULL,
    userAccountID INT NOT NULL,

    CONSTRAINT FK_Vehicle_UserAccount
        FOREIGN KEY (userAccountID)
        REFERENCES dbo.UserAccount(userAccountID)
);

-- 7. Vehicles associated with reservations
CREATE TABLE dbo.VehicleReservation (
    vehicleID INT NOT NULL,
    reservationID INT NOT NULL,

    CONSTRAINT PK_VehicleReservation
        PRIMARY KEY (vehicleID, reservationID),

    CONSTRAINT FK_VehicleReservation_Vehicle
        FOREIGN KEY (vehicleID)
        REFERENCES dbo.Vehicle(vehicleID),

    CONSTRAINT FK_VehicleReservation_Reservation
        FOREIGN KEY (reservationID)
        REFERENCES dbo.Reservation(ReservationID)
);

-- 8. Lots associated with reservations
CREATE TABLE dbo.LotReservation (
    lotID INT NOT NULL,
    reservationID INT NOT NULL,

    CONSTRAINT PK_LotReservation
        PRIMARY KEY (lotID, reservationID),

    CONSTRAINT FK_LotReservation_Lot
        FOREIGN KEY (lotID)
        REFERENCES dbo.Lot(lotID),

    CONSTRAINT FK_LotReservation_Reservation
        FOREIGN KEY (reservationID)
        REFERENCES dbo.Reservation(ReservationID)
);

-- 9. Payment records
CREATE TABLE dbo.Payments (
    paymentsID INT IDENTITY(1,1) PRIMARY KEY,
    paymentDate DATETIME2 NOT NULL,
    reservationID INT NOT NULL,
    stripeCode NVARCHAR(255) NULL,
    summary NVARCHAR(1000) NOT NULL DEFAULT (''),
    taxAmount DECIMAL(10,2) NOT NULL DEFAULT (0),
    total DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_Payments_Reservation
        FOREIGN KEY (reservationID)
        REFERENCES dbo.Reservation(ReservationID)
);

-- 10. Generated reports
CREATE TABLE dbo.Report (
    reportID INT IDENTITY(1,1) PRIMARY KEY,
    userAccountID INT NOT NULL,
    generatedDate DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    reportType NVARCHAR(100) NOT NULL,

    CONSTRAINT FK_Report_UserAccount
        FOREIGN KEY (userAccountID)
        REFERENCES dbo.UserAccount(userAccountID)
);

-- Verify that the tables were created.
SELECT name AS TableName
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo')
ORDER BY name;
