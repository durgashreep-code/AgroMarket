-- MySQL 8.0.16+; execute on a new database.
CREATE DATABASE IF NOT EXISTS AgroMarketDB CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE AgroMarketDB;

CREATE TABLE Farm (
  FarmID INT AUTO_INCREMENT PRIMARY KEY,
  FarmName VARCHAR(100) NOT NULL,
  Region VARCHAR(50) NOT NULL,
  OwnerName VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Buyer (
  BuyerID INT AUTO_INCREMENT PRIMARY KEY,
  BusinessName VARCHAR(100) NOT NULL,
  ContactEmail VARCHAR(100) NOT NULL,
  City VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Produce (
  ProduceID INT AUTO_INCREMENT PRIMARY KEY,
  FarmID INT NOT NULL,
  CropName VARCHAR(80) NOT NULL,
  QuantityKg DECIMAL(10,2) NOT NULL,
  PricePerKg DECIMAL(10,2) NOT NULL,
  HarvestDate DATE NOT NULL,
  BestBeforeDate DATE NOT NULL,
  CONSTRAINT chk_produce_quantity CHECK (QuantityKg >= 0),
  CONSTRAINT chk_produce_price CHECK (PricePerKg >= 0),
  CONSTRAINT chk_produce_dates CHECK (BestBeforeDate >= HarvestDate),
  CONSTRAINT fk_produce_farm FOREIGN KEY (FarmID) REFERENCES Farm(FarmID)
) ENGINE=InnoDB;

CREATE TABLE `Order` (
  OrderID INT AUTO_INCREMENT PRIMARY KEY,
  BuyerID INT NOT NULL,
  OrderDate DATE NOT NULL,
  Status VARCHAR(20) NOT NULL DEFAULT 'Placed',
  TotalAmount DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_order_buyer FOREIGN KEY (BuyerID) REFERENCES Buyer(BuyerID)
) ENGINE=InnoDB;

CREATE TABLE OrderItem (
  OrderItemID INT AUTO_INCREMENT PRIMARY KEY,
  OrderID INT NOT NULL,
  ProduceID INT NOT NULL,
  QuantityKg DECIMAL(10,2) NOT NULL,
  CONSTRAINT chk_orderitem_quantity CHECK (QuantityKg > 0),
  CONSTRAINT fk_orderitem_order FOREIGN KEY (OrderID) REFERENCES `Order`(OrderID),
  CONSTRAINT fk_orderitem_produce FOREIGN KEY (ProduceID) REFERENCES Produce(ProduceID)
) ENGINE=InnoDB;

CREATE TABLE DeliveryRoute (
  RouteID INT AUTO_INCREMENT PRIMARY KEY,
  FarmID INT NOT NULL,
  BuyerID INT NOT NULL,
  DistanceKm DECIMAL(8,2) NOT NULL,
  EstimatedHours DECIMAL(5,2) NOT NULL,
  CONSTRAINT fk_route_farm FOREIGN KEY (FarmID) REFERENCES Farm(FarmID),
  CONSTRAINT fk_route_buyer FOREIGN KEY (BuyerID) REFERENCES Buyer(BuyerID)
) ENGINE=InnoDB;

CREATE INDEX idx_produce_expiry ON Produce(BestBeforeDate);
CREATE INDEX idx_produce_crop ON Produce(CropName);
CREATE INDEX idx_order_date ON `Order`(OrderDate);
CREATE INDEX idx_route_farm_buyer ON DeliveryRoute(FarmID, BuyerID);
