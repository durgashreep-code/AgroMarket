-- Sprint 1: Manually verify valid and invalid INSERT statements.
-- Run in a new SSMS query window after sample data has been inserted.
-- With XACT_ABORT OFF, ordinary constraint violations reject the INSERT;
-- ROLLBACK removes any test rows. Auto-generated identity numbers may skip.
-- Run the valid block first, then each numbered block separately, including
-- BEGIN TRANSACTION and ROLLBACK TRANSACTION. Errors in tests 1-18 are EXPECTED.
USE AgroMarketDB;
GO
SET XACT_ABORT OFF;
GO

-- VALID TEST: all six inserts should succeed; the default order status is Placed.
BEGIN TRANSACTION;
INSERT INTO dbo.Farm(FarmName, Region, OwnerName) VALUES(N'Test farm',N'Test region',N'Test owner');
INSERT INTO dbo.Buyer(BusinessName, ContactEmail, City) VALUES(N'Test buyer',N'test@example.com',N'Test city');
INSERT INTO dbo.Produce(FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
VALUES(1,N'Test crop',0,0,'2026-01-01','2026-01-01');
INSERT INTO dbo.[Order](BuyerID, OrderDate, TotalAmount)
VALUES(1,'2026-01-01',0);
SELECT OrderID, Status FROM dbo.[Order] WHERE BuyerID=1 AND OrderDate='2026-01-01' AND TotalAmount=0; -- Placed
INSERT INTO dbo.OrderItem(OrderID, ProduceID, QuantityKg) VALUES(1,1,1);
INSERT INTO dbo.DeliveryRoute(FarmID, BuyerID, DistanceKm, EstimatedHours) VALUES(1,1,50,1.25);
ROLLBACK TRANSACTION;
GO

-- TEST 1: Duplicate Farm primary key. Expected SQL Server error 2627.
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.Farm ON;
INSERT INTO dbo.Farm(FarmID,FarmName,Region,OwnerName) VALUES(1,N'Duplicate',N'Test',N'Test');
SET IDENTITY_INSERT dbo.Farm OFF;
ROLLBACK TRANSACTION;
GO

-- TEST 2: Duplicate Buyer primary key. Expected SQL Server error 2627.
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.Buyer ON;
INSERT INTO dbo.Buyer(BuyerID,BusinessName,ContactEmail,City) VALUES(1,N'Duplicate',N'duplicate@example.com',N'Test');
SET IDENTITY_INSERT dbo.Buyer OFF;
ROLLBACK TRANSACTION;
GO

-- TEST 3: Duplicate Produce primary key. Expected SQL Server error 2627.
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.Produce ON;
INSERT INTO dbo.Produce(ProduceID,FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,1,N'Test',10,10,'2026-01-01','2026-01-02');
SET IDENTITY_INSERT dbo.Produce OFF;
ROLLBACK TRANSACTION;
GO

-- TEST 4: Duplicate Order primary key. Expected SQL Server error 2627.
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.[Order] ON;
INSERT INTO dbo.[Order](OrderID,BuyerID,OrderDate,TotalAmount) VALUES(1,1,'2026-01-01',0);
SET IDENTITY_INSERT dbo.[Order] OFF;
ROLLBACK TRANSACTION;
GO

-- TEST 5: Duplicate OrderItem primary key. Expected SQL Server error 2627.
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.OrderItem ON;
INSERT INTO dbo.OrderItem(OrderItemID,OrderID,ProduceID,QuantityKg) SELECT TOP (1) OrderItemID,OrderID,ProduceID,QuantityKg FROM dbo.OrderItem;
SET IDENTITY_INSERT dbo.OrderItem OFF;
ROLLBACK TRANSACTION;
GO

-- TEST 6: Duplicate DeliveryRoute primary key. Expected SQL Server error 2627.
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.DeliveryRoute ON;
INSERT INTO dbo.DeliveryRoute(RouteID,FarmID,BuyerID,DistanceKm,EstimatedHours) SELECT TOP (1) RouteID,FarmID,BuyerID,DistanceKm,EstimatedHours FROM dbo.DeliveryRoute;
SET IDENTITY_INSERT dbo.DeliveryRoute OFF;
ROLLBACK TRANSACTION;
GO

-- TEST 7: Negative produce quantity. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,N'Test',-1,10,'2026-01-01','2026-01-02');
ROLLBACK TRANSACTION;
GO

-- TEST 8: Negative produce price. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,N'Test',10,-1,'2026-01-01','2026-01-02');
ROLLBACK TRANSACTION;
GO

-- TEST 9: Best-before date before harvest date. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,N'Test',10,10,'2026-01-01','2025-12-31');
ROLLBACK TRANSACTION;
GO

-- TEST 10: Zero order item quantity. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,1,0);
ROLLBACK TRANSACTION;
GO

-- TEST 11: Negative order item quantity. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,1,-1);
ROLLBACK TRANSACTION;
GO

-- TEST 12: Invalid FarmID in Produce. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(-1,N'Test',10,10,'2026-01-01','2026-01-02');
ROLLBACK TRANSACTION;
GO

-- TEST 13: Invalid BuyerID in Order. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.[Order](BuyerID,OrderDate,TotalAmount) VALUES(-1,'2026-01-01',0);
ROLLBACK TRANSACTION;
GO

-- TEST 14: Invalid OrderID in OrderItem. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(-1,1,1);
ROLLBACK TRANSACTION;
GO

-- TEST 15: Invalid ProduceID in OrderItem. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,-1,1);
ROLLBACK TRANSACTION;
GO

-- TEST 16: Invalid FarmID in DeliveryRoute. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(-1,1,50,1);
ROLLBACK TRANSACTION;
GO

-- TEST 17: Invalid BuyerID in DeliveryRoute. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(1,-1,50,1);
ROLLBACK TRANSACTION;
GO

-- TEST 18: Explicit NULL order status. Expected SQL Server error 515.
BEGIN TRANSACTION;
INSERT INTO dbo.[Order](BuyerID,OrderDate,Status,TotalAmount) VALUES(1,'2026-01-01',NULL,0);
ROLLBACK TRANSACTION;
GO

-- Check original record counts after running the test blocks.
SELECT COUNT(*) AS FarmCount FROM dbo.Farm;
SELECT COUNT(*) AS BuyerCount FROM dbo.Buyer;
SELECT COUNT(*) AS ProduceCount FROM dbo.Produce;
SELECT COUNT(*) AS OrderCount FROM dbo.[Order];
SELECT COUNT(*) AS OrderItemCount FROM dbo.OrderItem;
SELECT COUNT(*) AS DeliveryRouteCount FROM dbo.DeliveryRoute;
