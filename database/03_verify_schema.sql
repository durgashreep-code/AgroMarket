USE AgroMarketDB;
GO
SET NOCOUNT ON;
SELECT @@VERSION AS SQLServerVersion;
SELECT name AS TableName FROM sys.tables ORDER BY name;

SELECT TABLE_NAME,COLUMN_NAME,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH,
       NUMERIC_PRECISION,NUMERIC_SCALE,IS_NULLABLE,COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo'
ORDER BY TABLE_NAME,ORDINAL_POSITION;

SELECT 'Farm' AS TableName, COUNT(*) AS TotalRecords FROM dbo.Farm
UNION ALL SELECT 'Buyer',COUNT(*) FROM dbo.Buyer
UNION ALL SELECT 'Produce',COUNT(*) FROM dbo.Produce
UNION ALL SELECT 'Order',COUNT(*) FROM dbo.[Order]
UNION ALL SELECT 'OrderItem',COUNT(*) FROM dbo.OrderItem
UNION ALL SELECT 'DeliveryRoute',COUNT(*) FROM dbo.DeliveryRoute;

SELECT fk.name AS ForeignKeyName, OBJECT_NAME(fk.parent_object_id) AS ChildTable,
       COL_NAME(fc.parent_object_id,fc.parent_column_id) AS ChildColumn,
       OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
       COL_NAME(fc.referenced_object_id,fc.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fk.object_id=fc.constraint_object_id;

SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA='dbo'
ORDER BY TABLE_NAME,CONSTRAINT_TYPE;
SELECT OBJECT_NAME(parent_object_id) AS TableName,name,definition
FROM sys.check_constraints;
SELECT OBJECT_NAME(parent_object_id) AS TableName,name,definition
FROM sys.default_constraints;

-- No rows expected: totals must match initial calculated totals.
SELECT o.OrderID,o.TotalAmount,SUM(i.QuantityKg*p.PricePerKg) AS CalculatedTotal
FROM dbo.[Order] o JOIN dbo.OrderItem i ON i.OrderID=o.OrderID
JOIN dbo.Produce p ON p.ProduceID=i.ProduceID
GROUP BY o.OrderID,o.TotalAmount
HAVING o.TotalAmount<>SUM(i.QuantityKg*p.PricePerKg);

-- Shared inventory and near-expiry.
DECLARE @today DATE=CAST(GETDATE() AS DATE);
SELECT f.FarmName,f.Region,p.* FROM dbo.Produce p JOIN dbo.Farm f ON f.FarmID=p.FarmID;
SELECT ProduceID,CropName,QuantityKg,BestBeforeDate,DATEDIFF(day,@today,BestBeforeDate) AS DaysRemaining
FROM dbo.Produce WHERE BestBeforeDate BETWEEN @today AND DATEADD(day,3,@today)
AND QuantityKg>0 ORDER BY DaysRemaining,ProduceID;
SELECT ProduceID,CropName,QuantityKg FROM dbo.Produce WHERE QuantityKg<50 ORDER BY QuantityKg;

SELECT TOP (5) p.CropName,SUM(i.QuantityKg) AS OrderedKg
FROM dbo.OrderItem i JOIN dbo.Produce p ON p.ProduceID=i.ProduceID
JOIN dbo.[Order] o ON o.OrderID=i.OrderID WHERE o.Status<>N'Cancelled'
GROUP BY p.CropName ORDER BY OrderedKg DESC,p.CropName;

-- Revenue proxy, not net profit or historic sale-price revenue.
SELECT f.FarmName,SUM(i.QuantityKg*p.PricePerKg) AS OrderedRevenue
FROM dbo.Farm f JOIN dbo.Produce p ON p.FarmID=f.FarmID
JOIN dbo.OrderItem i ON i.ProduceID=p.ProduceID
JOIN dbo.[Order] o ON o.OrderID=i.OrderID WHERE o.Status<>N'Cancelled'
GROUP BY f.FarmID,f.FarmName ORDER BY OrderedRevenue DESC;

SELECT r.RouteID,f.FarmName,b.BusinessName,r.DistanceKm,r.EstimatedHours
FROM dbo.DeliveryRoute r JOIN dbo.Farm f ON f.FarmID=r.FarmID
JOIN dbo.Buyer b ON b.BuyerID=r.BuyerID;

SELECT f.Region,CONVERT(char(7),o.OrderDate,120) AS OrderMonth,COUNT(DISTINCT o.OrderID) AS OrderCount
FROM dbo.[Order] o JOIN dbo.OrderItem i ON i.OrderID=o.OrderID
JOIN dbo.Produce p ON p.ProduceID=i.ProduceID JOIN dbo.Farm f ON f.FarmID=p.FarmID
WHERE o.Status<>N'Cancelled'
GROUP BY f.Region,CONVERT(char(7),o.OrderDate,120) ORDER BY OrderMonth,f.Region;

SELECT b.BusinessName,COUNT(o.OrderID) AS OrderCount
FROM dbo.Buyer b JOIN dbo.[Order] o ON o.BuyerID=b.BuyerID
GROUP BY b.BuyerID,b.BusinessName HAVING COUNT(o.OrderID)>1;
