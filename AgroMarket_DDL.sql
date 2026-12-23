
-- ============================================
-- AgroMarketDB - Sprint 1, Task 3
-- Database and Table Creation (SQL Server)
-- ============================================

-- STEP 1: Create the database
CREATE DATABASE AgroMarketDB;
GO

-- STEP 2: Select the database
USE AgroMarketDB;
GO

-- STEP 3: Create Farm table
CREATE TABLE Farm (
    FarmID INT IDENTITY(1,1) PRIMARY KEY,
    FarmName NVARCHAR(100),
    Region NVARCHAR(50),
    OwnerName NVARCHAR(100)
);
GO

-- STEP 4: Create Buyer table
CREATE TABLE Buyer (
    BuyerID INT IDENTITY(1,1) PRIMARY KEY,
    BusinessName NVARCHAR(100),
    ContactEmail NVARCHAR(100),
    City NVARCHAR(50)
);
GO

-- STEP 5: Create Produce table
CREATE TABLE Produce (
    ProduceID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT,
    CropName NVARCHAR(80),
    QuantityKg DECIMAL(10,2)
        CHECK (QuantityKg >= 0),
    PricePerKg DECIMAL(10,2),
    HarvestDate DATE,
    BestBeforeDate DATE,

    CONSTRAINT FK_Produce_Farm
        FOREIGN KEY (FarmID)
        REFERENCES Farm(FarmID)
);
GO

-- STEP 6: Create Orders table
-- Using Orders instead of Order because ORDER is a SQL keyword.

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    BuyerID INT,
    OrderDate DATE,
    Status NVARCHAR(20) DEFAULT 'Placed',
    TotalAmount DECIMAL(10,2),

    CONSTRAINT FK_Orders_Buyer
        FOREIGN KEY (BuyerID)
        REFERENCES Buyer(BuyerID)
);
GO

-- STEP 7: Create OrderItem table
CREATE TABLE OrderItem (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    ProduceID INT,
    QuantityKg DECIMAL(10,2)
        CHECK (QuantityKg > 0),

    CONSTRAINT FK_OrderItem_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderItem_Produce
        FOREIGN KEY (ProduceID)
        REFERENCES Produce(ProduceID)
);
GO

-- STEP 8: Create DeliveryRoute table
CREATE TABLE DeliveryRoute (
    RouteID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT,
    BuyerID INT,
    DistanceKm DECIMAL(8,2),
    EstimatedHours DECIMAL(5,2),

    CONSTRAINT FK_DeliveryRoute_Farm
        FOREIGN KEY (FarmID)
        REFERENCES Farm(FarmID),

    CONSTRAINT FK_DeliveryRoute_Buyer
        FOREIGN KEY (BuyerID)
        REFERENCES Buyer(BuyerID)
);
GO
