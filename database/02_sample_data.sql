-- Fictional sample data. Execute once after creating EMPTY tables.

USE AgroMarketDB;

START TRANSACTION;

INSERT INTO Farm (FarmID,FarmName,Region,OwnerName) VALUES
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

INSERT INTO Buyer (BuyerID,BusinessName,ContactEmail,City) VALUES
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

INSERT INTO Produce (ProduceID,FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES
(1, 1, 'Tomato', 500, 30, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 3 DAY),
(2, 1, 'Potato', 800, 25, CURDATE() - INTERVAL 5 DAY, CURDATE() + INTERVAL 30 DAY),
(3, 2, 'Onion', 600, 35, CURDATE() - INTERVAL 4 DAY, CURDATE() + INTERVAL 25 DAY),
(4, 2, 'Carrot', 350, 45, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 2 DAY),
(5, 3, 'Rice', 1500, 55, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 180 DAY),
(6, 3, 'Wheat', 1200, 40, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 150 DAY),
(7, 4, 'Cabbage', 300, 20, CURDATE() - INTERVAL 3 DAY, CURDATE() + INTERVAL 1 DAY),
(8, 4, 'Cauliflower', 200, 40, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 4 DAY),
(9, 5, 'Turmeric', 450, 100, CURDATE() - INTERVAL 15 DAY, CURDATE() + INTERVAL 120 DAY),
(10, 5, 'Ginger', 250, 80, CURDATE() - INTERVAL 3 DAY, CURDATE() + INTERVAL 20 DAY),
(11, 6, 'Banana', 400, 35, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 2 DAY),
(12, 6, 'Mango', 300, 70, CURDATE() - INTERVAL 3 DAY, CURDATE() + INTERVAL 5 DAY),
(13, 7, 'Beans', 45, 60, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 3 DAY),
(14, 7, 'Peas', 35, 65, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 4 DAY),
(15, 8, 'Coconut', 700, 50, CURDATE() - INTERVAL 7 DAY, CURDATE() + INTERVAL 45 DAY),
(16, 8, 'Groundnut', 900, 75, CURDATE() - INTERVAL 15 DAY, CURDATE() + INTERVAL 120 DAY),
(17, 9, 'Spinach', 25, 25, CURDATE() - INTERVAL 1 DAY, CURDATE() + INTERVAL 1 DAY),
(18, 9, 'Brinjal', 150, 30, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 5 DAY),
(19, 10, 'Apple', 200, 120, CURDATE() - INTERVAL 5 DAY, CURDATE() + INTERVAL 15 DAY),
(20, 10, 'Capsicum', 40, 90, CURDATE() - INTERVAL 2 DAY, CURDATE() + INTERVAL 3 DAY);

INSERT INTO `Order` (OrderID,BuyerID,OrderDate,TotalAmount) VALUES
(1, 1, CURDATE(), 0),
(2, 2, CURDATE(), 0),
(3, 3, CURDATE(), 0),
(4, 4, CURDATE(), 0),
(5, 5, CURDATE(), 0),
(6, 6, CURDATE(), 0),
(7, 7, CURDATE(), 0),
(8, 8, CURDATE(), 0),
(9, 9, CURDATE(), 0),
(10, 10, CURDATE(), 0);

-- 10 orders x 20 listings = 200 order items. Placed orders do not reserve stock yet.
INSERT INTO OrderItem (OrderID,ProduceID,QuantityKg)
SELECT o.OrderID,p.ProduceID,1+MOD(o.OrderID+p.ProduceID,2)
FROM `Order` o CROSS JOIN Produce p
ORDER BY o.OrderID,p.ProduceID;

UPDATE `Order` o JOIN (
  SELECT oi.OrderID,SUM(oi.QuantityKg*p.PricePerKg) AS amount
  FROM OrderItem oi JOIN Produce p ON p.ProduceID=oi.ProduceID GROUP BY oi.OrderID
) t ON o.OrderID=t.OrderID
SET o.TotalAmount=t.amount;

-- 100 routes. Distance and time are synthetic test values.
INSERT INTO DeliveryRoute (FarmID,BuyerID,DistanceKm,EstimatedHours)
SELECT f.FarmID,b.BuyerID,30+ABS(f.FarmID-b.BuyerID)*25,
  ROUND((30+ABS(f.FarmID-b.BuyerID)*25)/40.0,2)
FROM Farm f CROSS JOIN Buyer b ORDER BY f.FarmID,b.BuyerID;
COMMIT;
