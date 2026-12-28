-- Sprint 1: Create the AgroMarket database and its six tables.
-- Run once on a fresh SQL Server instance. Do not rerun if the tables already exist.
CREATE DATABASE AgroMarketDB;
GO
USE AgroMarketDB;
GO

CREATE TABLE dbo.Farm (
    FarmID INT IDENTITY(1,1) PRIMARY KEY,
    FarmName NVARCHAR(100) NOT NULL,
    Region NVARCHAR(50) NOT NULL,
    OwnerName NVARCHAR(100) NOT NULL
);
CREATE TABLE dbo.Buyer (
    BuyerID INT IDENTITY(1,1) PRIMARY KEY,
    BusinessName NVARCHAR(100) NOT NULL,
    ContactEmail NVARCHAR(100) NOT NULL,
    City NVARCHAR(50) NOT NULL
);
CREATE TABLE dbo.Produce (
    ProduceID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT NOT NULL,
    CropName NVARCHAR(80) NOT NULL,
    QuantityKg DECIMAL(10,2) NOT NULL,
    PricePerKg DECIMAL(10,2) NOT NULL,
    HarvestDate DATE NOT NULL,
    BestBeforeDate DATE NOT NULL,
    CONSTRAINT chk_produce_quantity CHECK (QuantityKg >= 0),
    CONSTRAINT chk_produce_price CHECK (PricePerKg >= 0),
    CONSTRAINT chk_produce_dates CHECK (BestBeforeDate >= HarvestDate),
    CONSTRAINT fk_produce_farm FOREIGN KEY (FarmID) REFERENCES dbo.Farm(FarmID)
);
CREATE TABLE dbo.[Order] (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    BuyerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT df_order_status DEFAULT N'Placed',
    TotalAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_buyer FOREIGN KEY (BuyerID) REFERENCES dbo.Buyer(BuyerID)
);
CREATE TABLE dbo.OrderItem (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProduceID INT NOT NULL,
    QuantityKg DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_orderitem_quantity CHECK (QuantityKg > 0),
    CONSTRAINT fk_orderitem_order FOREIGN KEY (OrderID) REFERENCES dbo.[Order](OrderID),
    CONSTRAINT fk_orderitem_produce FOREIGN KEY (ProduceID) REFERENCES dbo.Produce(ProduceID)
);
CREATE TABLE dbo.DeliveryRoute (
    RouteID INT IDENTITY(1,1) PRIMARY KEY,
    FarmID INT NOT NULL,
    BuyerID INT NOT NULL,
    DistanceKm DECIMAL(8,2) NOT NULL,
    EstimatedHours DECIMAL(5,2) NOT NULL,
    CONSTRAINT fk_route_farm FOREIGN KEY (FarmID) REFERENCES dbo.Farm(FarmID),
    CONSTRAINT fk_route_buyer FOREIGN KEY (BuyerID) REFERENCES dbo.Buyer(BuyerID)
);
