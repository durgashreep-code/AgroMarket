USE AgroMarketDB;
SHOW TABLES;
DESCRIBE Farm;
DESCRIBE Buyer;
DESCRIBE Produce;
DESCRIBE `Order`;
DESCRIBE OrderItem;
DESCRIBE DeliveryRoute;

SELECT 'Farm' AS table_name, COUNT(*) AS records FROM Farm
UNION ALL SELECT 'Buyer',COUNT(*) FROM Buyer
UNION ALL SELECT 'Produce',COUNT(*) FROM Produce
UNION ALL SELECT 'Order',COUNT(*) FROM `Order`
UNION ALL SELECT 'OrderItem',COUNT(*) FROM OrderItem
UNION ALL SELECT 'DeliveryRoute',COUNT(*) FROM DeliveryRoute;

SELECT TABLE_NAME,COLUMN_NAME,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA='AgroMarketDB' AND REFERENCED_TABLE_NAME IS NOT NULL;

SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA='AgroMarketDB' ORDER BY TABLE_NAME,CONSTRAINT_TYPE;

-- No rows expected: all stored totals must match their initial calculated totals.
SELECT o.OrderID,o.TotalAmount,SUM(i.QuantityKg*p.PricePerKg) AS CalculatedTotal
FROM `Order` o JOIN OrderItem i ON i.OrderID=o.OrderID
JOIN Produce p ON p.ProduceID=i.ProduceID
GROUP BY o.OrderID,o.TotalAmount
HAVING o.TotalAmount<>SUM(i.QuantityKg*p.PricePerKg);

-- Inventory and near-expiry.
SELECT f.FarmName,f.Region,p.* FROM Produce p JOIN Farm f USING(FarmID);
SELECT ProduceID,CropName,QuantityKg,BestBeforeDate,DATEDIFF(BestBeforeDate,CURDATE()) AS DaysRemaining
FROM Produce WHERE BestBeforeDate BETWEEN CURDATE() AND CURDATE()+INTERVAL 3 DAY
AND QuantityKg>0 ORDER BY DaysRemaining,ProduceID;

SELECT ProduceID,CropName,QuantityKg FROM Produce WHERE QuantityKg<50 ORDER BY QuantityKg;

SELECT p.CropName,SUM(i.QuantityKg) AS OrderedKg
FROM OrderItem i JOIN Produce p USING(ProduceID) JOIN `Order` o USING(OrderID)
WHERE o.Status<>'Cancelled' GROUP BY p.CropName ORDER BY OrderedKg DESC,p.CropName LIMIT 5;

-- Revenue proxy, not net profit; no cost or historic line price exists in given schema.
SELECT f.FarmName,SUM(i.QuantityKg*p.PricePerKg) AS OrderedRevenue
FROM Farm f JOIN Produce p USING(FarmID) JOIN OrderItem i USING(ProduceID)
JOIN `Order` o USING(OrderID) WHERE o.Status<>'Cancelled'
GROUP BY f.FarmID,f.FarmName ORDER BY OrderedRevenue DESC;

SELECT r.RouteID,f.FarmName,b.BusinessName,r.DistanceKm,r.EstimatedHours
FROM DeliveryRoute r JOIN Farm f USING(FarmID) JOIN Buyer b USING(BuyerID);

SELECT f.Region,DATE_FORMAT(o.OrderDate,'%Y-%m') AS OrderMonth,COUNT(DISTINCT o.OrderID) AS OrderCount
FROM `Order` o JOIN OrderItem i USING(OrderID) JOIN Produce p USING(ProduceID)
JOIN Farm f USING(FarmID) WHERE o.Status<>'Cancelled'
GROUP BY f.Region,DATE_FORMAT(o.OrderDate,'%Y-%m') ORDER BY OrderMonth,f.Region;

SELECT b.BusinessName,COUNT(o.OrderID) AS OrderCount
FROM Buyer b JOIN `Order` o USING(BuyerID)
GROUP BY b.BuyerID,b.BusinessName HAVING COUNT(o.OrderID)>1;
