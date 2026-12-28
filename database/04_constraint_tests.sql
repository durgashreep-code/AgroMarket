-- Sprint 1: Manually verify valid and invalid INSERT statements.
-- Run in a new SSMS query window after sample data has been inserted.
-- With XACT_ABORT OFF, ordinary constraint violations reject the INSERT;
-- ROLLBACK removes any test rows. Auto-generated identity numbers may skip.
-- Run the valid block first, then each numbered block separately, including
-- BEGIN TRANSACTION and ROLLBACK TRANSACTION. Errors in tests 1-18 are EXPECTED. See README for the primary-key test limitation.
USE AgroMarketDB;
GO
SET XACT_ABORT OFF;
GO

-- VALID TEST: all six inserts should succeed; the default order status is Placed.
BEGIN TRANSACTION;
INSERT INTO dbo.Farm(FarmName, Region, OwnerName) VALUES(N'Test farm',N'Test region',N'Test owner');
DECLARE @TestFarm INT = SCOPE_IDENTITY();
INSERT INTO dbo.Buyer(BusinessName, ContactEmail, City) VALUES(N'Test buyer',N'test@example.com',N'Test city');
DECLARE @TestBuyer INT = SCOPE_IDENTITY();
INSERT INTO dbo.Produce(FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
VALUES(@TestFarm,N'Test crop',0,0,'2026-01-01','2026-01-01');
DECLARE @TestProduce INT = SCOPE_IDENTITY();
INSERT INTO dbo.[Order](BuyerID, OrderDate, TotalAmount)
VALUES(@TestBuyer,'2026-01-01',0);
DECLARE @TestOrder INT = SCOPE_IDENTITY();
SELECT OrderID, Status FROM dbo.[Order] WHERE OrderID=@TestOrder; -- Placed
INSERT INTO dbo.OrderItem(OrderID, ProduceID, QuantityKg) VALUES(@TestOrder,@TestProduce,1);
INSERT INTO dbo.DeliveryRoute(FarmID, BuyerID, DistanceKm, EstimatedHours) VALUES(@TestFarm,@TestBuyer,50,1.25);
ROLLBACK TRANSACTION;
GO

-- Generated IDs cannot be explicitly duplicated in the production tables.
-- Verify their actual primary key definitions in SSMS (Tables > Keys).
-- The following six tests demonstrate duplicate-key rejection in temporary
-- primary-key tables populated from each actual table. These are not direct
-- duplicate inserts into the six production tables.
-- TEST 1: Duplicate Farm ID in a temporary primary-key table. Expected error 2627.
BEGIN TRANSACTION;
CREATE TABLE #FarmKeyTest (FarmID INT PRIMARY KEY);
INSERT INTO #FarmKeyTest (FarmID) SELECT FarmID FROM dbo.Farm;
INSERT INTO #FarmKeyTest (FarmID) SELECT MIN(FarmID) FROM dbo.Farm;
ROLLBACK TRANSACTION;
GO

-- TEST 2: Duplicate Buyer ID in a temporary primary-key table. Expected error 2627.
BEGIN TRANSACTION;
CREATE TABLE #BuyerKeyTest (BuyerID INT PRIMARY KEY);
INSERT INTO #BuyerKeyTest (BuyerID) SELECT BuyerID FROM dbo.Buyer;
INSERT INTO #BuyerKeyTest (BuyerID) SELECT MIN(BuyerID) FROM dbo.Buyer;
ROLLBACK TRANSACTION;
GO

-- TEST 3: Duplicate Produce ID in a temporary primary-key table. Expected error 2627.
BEGIN TRANSACTION;
CREATE TABLE #ProduceKeyTest (ProduceID INT PRIMARY KEY);
INSERT INTO #ProduceKeyTest (ProduceID) SELECT ProduceID FROM dbo.Produce;
INSERT INTO #ProduceKeyTest (ProduceID) SELECT MIN(ProduceID) FROM dbo.Produce;
ROLLBACK TRANSACTION;
GO

-- TEST 4: Duplicate Order ID in a temporary primary-key table. Expected error 2627.
BEGIN TRANSACTION;
CREATE TABLE #OrderKeyTest (OrderID INT PRIMARY KEY);
INSERT INTO #OrderKeyTest (OrderID) SELECT OrderID FROM dbo.[Order];
INSERT INTO #OrderKeyTest (OrderID) SELECT MIN(OrderID) FROM dbo.[Order];
ROLLBACK TRANSACTION;
GO

-- TEST 5: Duplicate OrderItem ID in a temporary primary-key table. Expected error 2627.
BEGIN TRANSACTION;
CREATE TABLE #OrderItemKeyTest (OrderItemID INT PRIMARY KEY);
INSERT INTO #OrderItemKeyTest (OrderItemID) SELECT OrderItemID FROM dbo.OrderItem;
INSERT INTO #OrderItemKeyTest (OrderItemID) SELECT MIN(OrderItemID) FROM dbo.OrderItem;
ROLLBACK TRANSACTION;
GO

-- TEST 6: Duplicate DeliveryRoute ID in a temporary primary-key table. Expected error 2627.
BEGIN TRANSACTION;
CREATE TABLE #DeliveryRouteKeyTest (RouteID INT PRIMARY KEY);
INSERT INTO #DeliveryRouteKeyTest (RouteID) SELECT RouteID FROM dbo.DeliveryRoute;
INSERT INTO #DeliveryRouteKeyTest (RouteID) SELECT MIN(RouteID) FROM dbo.DeliveryRoute;
ROLLBACK TRANSACTION;
GO

-- TEST 7: Negative produce quantity. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES((SELECT MIN(FarmID) FROM dbo.Farm),N'Test',-1,10,'2026-01-01','2026-01-02');
ROLLBACK TRANSACTION;
GO

-- TEST 8: Negative produce price. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES((SELECT MIN(FarmID) FROM dbo.Farm),N'Test',10,-1,'2026-01-01','2026-01-02');
ROLLBACK TRANSACTION;
GO

-- TEST 9: Best-before date before harvest date. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES((SELECT MIN(FarmID) FROM dbo.Farm),N'Test',10,10,'2026-01-01','2025-12-31');
ROLLBACK TRANSACTION;
GO

-- TEST 10: Zero order item quantity. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES((SELECT MIN(OrderID) FROM dbo.[Order]),(SELECT MIN(ProduceID) FROM dbo.Produce),0);
ROLLBACK TRANSACTION;
GO

-- TEST 11: Negative order item quantity. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES((SELECT MIN(OrderID) FROM dbo.[Order]),(SELECT MIN(ProduceID) FROM dbo.Produce),-1);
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
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(-1,(SELECT MIN(ProduceID) FROM dbo.Produce),1);
ROLLBACK TRANSACTION;
GO

-- TEST 15: Invalid ProduceID in OrderItem. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES((SELECT MIN(OrderID) FROM dbo.[Order]),-1,1);
ROLLBACK TRANSACTION;
GO

-- TEST 16: Invalid FarmID in DeliveryRoute. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(-1,(SELECT MIN(BuyerID) FROM dbo.Buyer),50,1);
ROLLBACK TRANSACTION;
GO

-- TEST 17: Invalid BuyerID in DeliveryRoute. Expected SQL Server error 547.
BEGIN TRANSACTION;
INSERT INTO dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES((SELECT MIN(FarmID) FROM dbo.Farm),-1,50,1);
ROLLBACK TRANSACTION;
GO

-- TEST 18: Explicit NULL order status. Expected SQL Server error 515.
BEGIN TRANSACTION;
INSERT INTO dbo.[Order](BuyerID,OrderDate,Status,TotalAmount) VALUES((SELECT MIN(BuyerID) FROM dbo.Buyer),'2026-01-01',NULL,0);
ROLLBACK TRANSACTION;
GO

-- Check original record counts after running the test blocks.
SELECT COUNT(*) AS FarmCount FROM dbo.Farm;
SELECT COUNT(*) AS BuyerCount FROM dbo.Buyer;
SELECT COUNT(*) AS ProduceCount FROM dbo.Produce;
SELECT COUNT(*) AS OrderCount FROM dbo.[Order];
SELECT COUNT(*) AS OrderItemCount FROM dbo.OrderItem;
SELECT COUNT(*) AS DeliveryRouteCount FROM dbo.DeliveryRoute;
