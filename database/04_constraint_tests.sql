-- SQL Server constraint verification. Execute the WHOLE file after sample data.
-- No test rows are retained. Identity sequences may advance.
USE AgroMarketDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
IF @@TRANCOUNT <> 0 THROW 50002, 'Run in a new query window without an active transaction.', 1;
IF NOT EXISTS(SELECT 1 FROM dbo.Farm WHERE FarmID=1)
OR NOT EXISTS(SELECT 1 FROM dbo.Buyer WHERE BuyerID=1)
OR NOT EXISTS(SELECT 1 FROM dbo.Produce WHERE ProduceID=1)
OR NOT EXISTS(SELECT 1 FROM dbo.[Order] WHERE OrderID=1)
OR NOT EXISTS(SELECT 1 FROM dbo.OrderItem)
OR NOT EXISTS(SELECT 1 FROM dbo.DeliveryRoute)
    THROW 50003, 'Execute sample data first.', 1;

DECLARE @today DATE=CAST(GETDATE() AS DATE),
        @farm INT,@buyer INT,@produce INT,@ord INT,@status NVARCHAR(20);
DECLARE @Results TABLE(TestName NVARCHAR(100), Expected NVARCHAR(50), Observed NVARCHAR(50), Result NVARCHAR(10));
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Farm(FarmName,Region,OwnerName) VALUES(N'Test farm',N'Test',N'Test');
    SET @farm=CONVERT(INT,SCOPE_IDENTITY());
    INSERT dbo.Buyer(BusinessName,ContactEmail,City) VALUES(N'Test buyer',N'test@example.com',N'Test');
    SET @buyer=CONVERT(INT,SCOPE_IDENTITY());
    INSERT dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate)
    VALUES(@farm,N'Test crop',0,0,@today,@today);
    SET @produce=CONVERT(INT,SCOPE_IDENTITY());
    INSERT dbo.[Order](BuyerID,OrderDate,TotalAmount) VALUES(@buyer,@today,0);
    SET @ord=CONVERT(INT,SCOPE_IDENTITY());
    SELECT @status=Status FROM dbo.[Order] WHERE OrderID=@ord;
    INSERT dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(@ord,1,1);
    INSERT dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(@farm,@buyer,50,1.25);
    ROLLBACK TRANSACTION;
    INSERT @Results VALUES(N'Valid rows in all six tables',N'Accepted',N'Accepted',N'PASS');
    INSERT @Results VALUES(N'Default order status',N'Placed',COALESCE(@status,N'NULL'),CASE WHEN @status=N'Placed' THEN N'PASS' ELSE N'FAIL' END);
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @Results VALUES(N'Valid rows in all six tables',N'Accepted',CONVERT(NVARCHAR(50),ERROR_NUMBER()),N'FAIL');
END CATCH;

-- Every invalid insert is executed in its own transaction and rolled back, even if it unexpectedly succeeds.
DECLARE @Tests TABLE(ID INT IDENTITY(1,1), TestName NVARCHAR(100), Expected INT, Statement NVARCHAR(MAX), IdentityTable SYSNAME NULL);
INSERT @Tests(TestName,Expected,Statement,IdentityTable) VALUES
(N'Duplicate Farm PK',2627,N'INSERT dbo.Farm(FarmID,FarmName,Region,OwnerName) SELECT TOP(1) FarmID,FarmName,Region,OwnerName FROM dbo.Farm;',N'Farm'),
(N'Duplicate Buyer PK',2627,N'INSERT dbo.Buyer(BuyerID,BusinessName,ContactEmail,City) SELECT TOP(1) BuyerID,BusinessName,ContactEmail,City FROM dbo.Buyer;',N'Buyer'),
(N'Duplicate Produce PK',2627,N'INSERT dbo.Produce(ProduceID,FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) SELECT TOP(1) ProduceID,FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate FROM dbo.Produce;',N'Produce'),
(N'Duplicate Order PK',2627,N'INSERT dbo.[Order](OrderID,BuyerID,OrderDate,Status,TotalAmount) SELECT TOP(1) OrderID,BuyerID,OrderDate,Status,TotalAmount FROM dbo.[Order];',N'Order'),
(N'Duplicate OrderItem PK',2627,N'INSERT dbo.OrderItem(OrderItemID,OrderID,ProduceID,QuantityKg) SELECT TOP(1) OrderItemID,OrderID,ProduceID,QuantityKg FROM dbo.OrderItem;',N'OrderItem'),
(N'Duplicate DeliveryRoute PK',2627,N'INSERT dbo.DeliveryRoute(RouteID,FarmID,BuyerID,DistanceKm,EstimatedHours) SELECT TOP(1) RouteID,FarmID,BuyerID,DistanceKm,EstimatedHours FROM dbo.DeliveryRoute;',N'DeliveryRoute'),
(N'Negative produce quantity',547,N'INSERT dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,N''Test'',-1,10,@today,@today);',NULL),
(N'Negative produce price',547,N'INSERT dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,N''Test'',10,-1,@today,@today);',NULL),
(N'Best-before before harvest',547,N'INSERT dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(1,N''Test'',10,10,@today,DATEADD(day,-1,@today));',NULL),
(N'Zero order item quantity',547,N'INSERT dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,1,0);',NULL),
(N'Negative order item quantity',547,N'INSERT dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,1,-1);',NULL),
(N'Produce missing farm FK',547,N'INSERT dbo.Produce(FarmID,CropName,QuantityKg,PricePerKg,HarvestDate,BestBeforeDate) VALUES(-1,N''Test'',10,10,@today,@today);',NULL),
(N'Order missing buyer FK',547,N'INSERT dbo.[Order](BuyerID,OrderDate,TotalAmount) VALUES(-1,@today,0);',NULL),
(N'OrderItem missing order FK',547,N'INSERT dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(-1,1,1);',NULL),
(N'OrderItem missing produce FK',547,N'INSERT dbo.OrderItem(OrderID,ProduceID,QuantityKg) VALUES(1,-1,1);',NULL),
(N'DeliveryRoute missing farm FK',547,N'INSERT dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(-1,1,50,1);',NULL),
(N'DeliveryRoute missing buyer FK',547,N'INSERT dbo.DeliveryRoute(FarmID,BuyerID,DistanceKm,EstimatedHours) VALUES(1,-1,50,1);',NULL),
(N'Explicit NULL order status',515,N'INSERT dbo.[Order](BuyerID,OrderDate,Status,TotalAmount) VALUES(1,@today,NULL,0);',NULL);

DECLARE @i INT=1,@name NVARCHAR(100),@expected INT,@sql NVARCHAR(MAX),@identity SYSNAME,@actual INT,@toggle NVARCHAR(300),@enabled BIT;
WHILE @i<=(SELECT MAX(ID) FROM @Tests)
BEGIN
    SELECT @name=TestName,@expected=Expected,@sql=Statement,@identity=IdentityTable FROM @Tests WHERE ID=@i;
    SET @actual=0;
    SET @enabled=0;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @identity IS NOT NULL
        BEGIN
            SET @toggle=N'SET IDENTITY_INSERT dbo.'+QUOTENAME(@identity)+N' ON;';
            EXEC sys.sp_executesql @toggle;
            SET @enabled=1;
        END;
        EXEC sys.sp_executesql @sql,N'@today DATE',@today=@today;
    END TRY
    BEGIN CATCH
        SET @actual=ERROR_NUMBER();
    END CATCH;
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    IF @enabled=1
    BEGIN
        SET @toggle=N'SET IDENTITY_INSERT dbo.'+QUOTENAME(@identity)+N' OFF;';
        EXEC sys.sp_executesql @toggle;
    END;
    INSERT @Results VALUES(@name,CONVERT(NVARCHAR(50),@expected),
        CASE WHEN @actual=0 THEN N'Accepted' ELSE CONVERT(NVARCHAR(50),@actual) END,
        CASE WHEN @actual=@expected THEN N'PASS' ELSE N'FAIL' END);
    SET @i+=1;
END;
SELECT * FROM @Results;
SELECT COUNT(*) AS TotalTests,SUM(CASE WHEN Result=N'PASS' THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Result=N'FAIL' THEN 1 ELSE 0 END) AS Failed FROM @Results;
IF EXISTS(SELECT 1 FROM @Results WHERE Result=N'FAIL')
    THROW 50004, 'One or more database constraint tests failed. Inspect the Results grid.', 1;
