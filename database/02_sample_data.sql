-- Fictional sample data. Execute once after creating EMPTY tables.

USE AgroMarketDB;
GO
SET XACT_ABORT ON;
SET NOCOUNT ON;
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @identityTable SYSNAME = NULL;

IF EXISTS (SELECT 1 FROM dbo.Farm) OR EXISTS (SELECT 1 FROM dbo.Buyer)
OR EXISTS (SELECT 1 FROM dbo.Produce) OR EXISTS (SELECT 1 FROM dbo.[Order])
OR EXISTS (SELECT 1 FROM dbo.OrderItem) OR EXISTS (SELECT 1 FROM dbo.DeliveryRoute)
    THROW 50001, 'Sample data requires all six tables to be empty. No rows were changed.', 1;

BEGIN TRY
BEGIN TRANSACTION;

SET IDENTITY_INSERT dbo.Farm ON;
SET @identityTable=N'Farm';
INSERT INTO dbo.Farm (FarmID,FarmName,Region,OwnerName) VALUES
(1, 'Green Valley Farm', 'Coimbatore', 'Ramesh'),
(2, 'Sunrise Organic Farm', 'Madurai', 'Kumar'),
(3, 'Golden Harvest Farm', 'Thanjavur', 'Murugan'),
(4, 'Fresh Fields Farm', 'Salem', 'Priya'),
(5, 'Nature Roots Farm', 'Erode', 'Suresh'),
(6, 'Blue Sky Farm', 'Trichy', 'Lakshmi'),
(7, 'Evergreen Farm', 'Dindigul', 'Arun'),
(8, 'Happy Soil Farm', 'Tirunelveli', 'Meena'),
(9, 'Royal Crops Farm', 'Villupuram', 'Ravi'),
(10, 'Eco Harvest Farm', 'Krishnagiri', 'Karthik');
SET IDENTITY_INSERT dbo.Farm OFF;
SET @identityTable=NULL;

SET IDENTITY_INSERT dbo.Buyer ON;
SET @identityTable=N'Buyer';
INSERT INTO dbo.Buyer (BuyerID,BusinessName,ContactEmail,City) VALUES
(1, 'Fresh Mart', 'buyer1@example.com', 'Chennai'),
(2, 'Organic Basket', 'buyer2@example.com', 'Coimbatore'),
(3, 'Daily Vegetables', 'buyer3@example.com', 'Madurai'),
(4, 'Green Wholesale', 'buyer4@example.com', 'Salem'),
(5, 'Farm Fresh Store', 'buyer5@example.com', 'Erode'),
(6, 'Healthy Foods', 'buyer6@example.com', 'Trichy'),
(7, 'Nature Market', 'buyer7@example.com', 'Dindigul'),
(8, 'City Supermarket', 'buyer8@example.com', 'Chennai'),
(9, 'Agro Traders', 'buyer9@example.com', 'Villupuram'),
(10, 'Harvest Retail', 'buyer10@example.com', 'Hosur');
SET IDENTITY_INSERT dbo.Buyer OFF;
SET @identityTable=NULL;

SET IDENTITY_INSERT dbo.Produce ON;
SET @identityTable=N'Produce';
INSERT INTO dbo.Produce (ProduceID,FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES
(1, 1, 'Tomato', 500, 30, DATEADD(day, -2, @today), DATEADD(day, 3, @today)),
(2, 1, 'Potato', 800, 25, DATEADD(day, -5, @today), DATEADD(day, 30, @today)),
(3, 2, 'Onion', 600, 35, DATEADD(day, -4, @today), DATEADD(day, 25, @today)),
(4, 2, 'Carrot', 350, 45, DATEADD(day, -2, @today), DATEADD(day, 2, @today)),
(5, 3, 'Rice', 1500, 55, DATEADD(day, -10, @today), DATEADD(day, 180, @today)),
(6, 3, 'Wheat', 1200, 40, DATEADD(day, -10, @today), DATEADD(day, 150, @today)),
(7, 4, 'Cabbage', 300, 20, DATEADD(day, -3, @today), DATEADD(day, 1, @today)),
(8, 4, 'Cauliflower', 200, 40, DATEADD(day, -2, @today), DATEADD(day, 4, @today)),
(9, 5, 'Turmeric', 450, 100, DATEADD(day, -15, @today), DATEADD(day, 120, @today)),
(10, 5, 'Ginger', 250, 80, DATEADD(day, -3, @today), DATEADD(day, 20, @today)),
(11, 6, 'Banana', 400, 35, DATEADD(day, -2, @today), DATEADD(day, 2, @today)),
(12, 6, 'Mango', 300, 70, DATEADD(day, -3, @today), DATEADD(day, 5, @today)),
(13, 7, 'Beans', 45, 60, DATEADD(day, -2, @today), DATEADD(day, 3, @today)),
(14, 7, 'Peas', 35, 65, DATEADD(day, -2, @today), DATEADD(day, 4, @today)),
(15, 8, 'Coconut', 700, 50, DATEADD(day, -7, @today), DATEADD(day, 45, @today)),
(16, 8, 'Groundnut', 900, 75, DATEADD(day, -15, @today), DATEADD(day, 120, @today)),
(17, 9, 'Spinach', 25, 25, DATEADD(day, -1, @today), DATEADD(day, 1, @today)),
(18, 9, 'Brinjal', 150, 30, DATEADD(day, -2, @today), DATEADD(day, 5, @today)),
(19, 10, 'Apple', 200, 120, DATEADD(day, -5, @today), DATEADD(day, 15, @today)),
(20, 10, 'Capsicum', 40, 90, DATEADD(day, -2, @today), DATEADD(day, 3, @today));
SET IDENTITY_INSERT dbo.Produce OFF;
SET @identityTable=NULL;

SET IDENTITY_INSERT dbo.[Order] ON;
SET @identityTable=N'[Order]';
INSERT INTO dbo.[Order] (OrderID,BuyerID,OrderDate,TotalAmount) VALUES
(1, 1, @today, 0),
(2, 2, @today, 0),
(3, 3, @today, 0),
(4, 4, @today, 0),
(5, 5, @today, 0),
(6, 6, @today, 0),
(7, 7, @today, 0),
(8, 8, @today, 0),
(9, 9, @today, 0),
(10, 10, @today, 0);
SET IDENTITY_INSERT dbo.[Order] OFF;
SET @identityTable=NULL;

-- 10 orders x 20 listings = 200 order items. Placed orders do not reserve stock yet.
INSERT INTO dbo.OrderItem (OrderID,ProduceID,QuantityKg)
SELECT o.OrderID,p.ProduceID,1+(o.OrderID+p.ProduceID)%2
FROM dbo.[Order] o CROSS JOIN dbo.Produce p;

UPDATE o SET TotalAmount=t.amount
FROM dbo.[Order] o JOIN (
  SELECT oi.OrderID,SUM(oi.QuantityKg*p.PricePerKg) AS amount
  FROM dbo.OrderItem oi JOIN dbo.Produce p ON p.ProduceID=oi.ProduceID GROUP BY oi.OrderID
) t ON o.OrderID=t.OrderID;

-- 100 routes. Distance and time are synthetic test values.
INSERT INTO dbo.DeliveryRoute (FarmID,BuyerID,DistanceKm,EstimatedHours)
SELECT f.FarmID,b.BuyerID,30+ABS(f.FarmID-b.BuyerID)*25,
  ROUND((30+ABS(f.FarmID-b.BuyerID)*25)/40.0,2)
FROM dbo.Farm f CROSS JOIN dbo.Buyer b;
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @identityTable = N'Farm' SET IDENTITY_INSERT dbo.Farm OFF;
    IF @identityTable = N'Buyer' SET IDENTITY_INSERT dbo.Buyer OFF;
    IF @identityTable = N'Produce' SET IDENTITY_INSERT dbo.Produce OFF;
    IF @identityTable = N'[Order]' SET IDENTITY_INSERT dbo.[Order] OFF;
    THROW;
END CATCH;
PRINT 'Sample data inserted: expected 350 rows across six tables.';
