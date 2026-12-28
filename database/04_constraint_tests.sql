-- Run after sample data. Execute the valid block together. Invalid statements individually.
USE AgroMarketDB;
START TRANSACTION;
INSERT INTO Farm(FarmID,FarmName,Region,OwnerName) VALUES(9999,'Test Farm','Test Region','Test Owner');
INSERT INTO Buyer(BuyerID,BusinessName,ContactEmail,City) VALUES(9999,'Test Buyer','test@example.com','Test City');
INSERT INTO Produce(ProduceID,FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate)
VALUES(9999,9999,'Test Crop',0,0,CURDATE(),CURDATE());
INSERT INTO `Order`(OrderID,BuyerID,OrderDate,TotalAmount) VALUES(9999,9999,CURDATE(),0);
SELECT OrderID,Status FROM `Order` WHERE OrderID=9999; -- Expected Placed
INSERT INTO OrderItem(OrderItemID,OrderID,ProduceID,QuantityKg) VALUES(9999,9999,1,1);
INSERT INTO DeliveryRoute(RouteID,FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(9999,9999,9999,50,1.25);
ROLLBACK;

-- Every statement below should fail. Run each individually in Workbench.
-- Duplicate PK: MySQL 1062.
INSERT INTO Farm SELECT * FROM Farm WHERE FarmID=1;
INSERT INTO Buyer SELECT * FROM Buyer WHERE BuyerID=1;
INSERT INTO Produce SELECT * FROM Produce WHERE ProduceID=1;
INSERT INTO `Order` SELECT * FROM `Order` WHERE OrderID=1;
INSERT INTO OrderItem SELECT * FROM OrderItem WHERE OrderItemID=1;
INSERT INTO DeliveryRoute SELECT * FROM DeliveryRoute WHERE RouteID=1;

-- CHECK violations: MySQL 3819.
INSERT INTO Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate)
VALUES(1,'Test Crop',-1,10,CURDATE(),CURDATE());
INSERT INTO Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate)
VALUES(1,'Test Crop',10,-1,CURDATE(),CURDATE());
INSERT INTO Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate)
VALUES(1,'Test Crop',10,10,CURDATE(),CURDATE()-INTERVAL 1 DAY);
INSERT INTO OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,1,0);
INSERT INTO OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,1,-1);

-- Missing FK targets: MySQL 1452.
INSERT INTO Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate)
VALUES(999999,'Test Crop',10,10,CURDATE(),CURDATE());
INSERT INTO `Order`(BuyerID,OrderDate,TotalAmount) VALUES(999999,CURDATE(),0);
INSERT INTO OrderItem(OrderID,ProduceID,QuantityKg) VALUES(999999,1,1);
INSERT INTO OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,999999,1);
INSERT INTO DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(999999,1,50,1);
INSERT INTO DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(1,999999,50,1);

-- NOT NULL violation: MySQL 1048. DEFAULT applies to omitted, not explicit NULL values.
INSERT INTO `Order`(BuyerID,OrderDate,Status,TotalAmount) VALUES(1,CURDATE(),NULL,0);
