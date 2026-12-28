-- Sprint 1: Verify sample data with basic SELECT and JOIN queries.
-- Run after creating tables and inserting sample data.
USE AgroMarketDB;
GO

-- 1. View the data from all six tables.
SELECT * FROM dbo.Farm;
SELECT * FROM dbo.Buyer;
SELECT * FROM dbo.Produce;
SELECT * FROM dbo.[Order];
SELECT * FROM dbo.OrderItem;
SELECT * FROM dbo.DeliveryRoute;

-- 2. Check the sample record counts.
SELECT COUNT(*) AS FarmCount FROM dbo.Farm;                 -- 10
SELECT COUNT(*) AS BuyerCount FROM dbo.Buyer;               -- 10
SELECT COUNT(*) AS ProduceCount FROM dbo.Produce;           -- 20
SELECT COUNT(*) AS OrderCount FROM dbo.[Order];             -- 10
SELECT COUNT(*) AS OrderItemCount FROM dbo.OrderItem;       -- 200
SELECT COUNT(*) AS DeliveryRouteCount FROM dbo.DeliveryRoute; -- 100

-- 3. Verify the six foreign key relationships using simple joins.

-- Produce belongs to Farm.
SELECT p.ProduceID, p.CropName, f.FarmName
FROM dbo.Produce p
INNER JOIN dbo.Farm f ON p.FarmID = f.FarmID;

-- Order belongs to Buyer.
SELECT o.OrderID, b.BusinessName, o.Status
FROM dbo.[Order] o
INNER JOIN dbo.Buyer b ON o.BuyerID = b.BuyerID;

-- OrderItem belongs to Order and Produce.
SELECT i.OrderItemID, o.OrderID, p.CropName, i.QuantityKg
FROM dbo.OrderItem i
INNER JOIN dbo.[Order] o ON i.OrderID = o.OrderID
INNER JOIN dbo.Produce p ON i.ProduceID = p.ProduceID;

-- DeliveryRoute links Farm and Buyer.
SELECT r.RouteID, f.FarmName, b.BusinessName, r.DistanceKm, r.EstimatedHours
FROM dbo.DeliveryRoute r
INNER JOIN dbo.Farm f ON r.FarmID = f.FarmID
INNER JOIN dbo.Buyer b ON r.BuyerID = b.BuyerID;

-- 4. Verify basic business data: each total should match its order lines.
SELECT o.OrderID, o.TotalAmount, SUM(i.QuantityKg * p.PricePerKg) AS CalculatedTotal
FROM dbo.[Order] o
INNER JOIN dbo.OrderItem i ON o.OrderID = i.OrderID
INNER JOIN dbo.Produce p ON i.ProduceID = p.ProduceID
GROUP BY o.OrderID, o.TotalAmount;

-- 5. Basic inventory examples (detailed reporting is in Sprint 3).
SELECT CropName, QuantityKg, PricePerKg FROM dbo.Produce;
SELECT CropName, QuantityKg FROM dbo.Produce WHERE QuantityKg < 50;
SELECT CropName, BestBeforeDate FROM dbo.Produce
WHERE BestBeforeDate BETWEEN CAST(GETDATE() AS DATE)
AND DATEADD(day, 3, CAST(GETDATE() AS DATE));

-- Verify constraints visually in SSMS: AgroMarketDB > Tables > table > Keys/Constraints.
-- Run 04_constraint_tests.sql for actual valid/invalid insert checks.

-- 6. Verify that the generated primary keys have no duplicate values.
-- Every query below should return zero rows.
SELECT FarmID, COUNT(*) AS DuplicateCount FROM dbo.Farm GROUP BY FarmID HAVING COUNT(*) > 1;
SELECT BuyerID, COUNT(*) AS DuplicateCount FROM dbo.Buyer GROUP BY BuyerID HAVING COUNT(*) > 1;
SELECT ProduceID, COUNT(*) AS DuplicateCount FROM dbo.Produce GROUP BY ProduceID HAVING COUNT(*) > 1;
SELECT OrderID, COUNT(*) AS DuplicateCount FROM dbo.[Order] GROUP BY OrderID HAVING COUNT(*) > 1;
SELECT OrderItemID, COUNT(*) AS DuplicateCount FROM dbo.OrderItem GROUP BY OrderItemID HAVING COUNT(*) > 1;
SELECT RouteID, COUNT(*) AS DuplicateCount FROM dbo.DeliveryRoute GROUP BY RouteID HAVING COUNT(*) > 1;
