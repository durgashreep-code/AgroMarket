# AgroMarket ER Diagram

```mermaid
erDiagram
    Farm ||--o{ Produce : lists
    Buyer ||--o{ Order : places
    Order ||--o{ OrderItem : contains
    Produce ||--o{ OrderItem : referenced_by
    Farm ||--o{ DeliveryRoute : originates
    Buyer ||--o{ DeliveryRoute : receives
    Farm {
        int FarmID PK
        nvarchar FarmName
        nvarchar Region
        nvarchar OwnerName
    }
    Buyer {
        int BuyerID PK
        nvarchar BusinessName
        nvarchar ContactEmail
        nvarchar City
    }
    Produce {
        int ProduceID PK
        int FarmID FK
        nvarchar CropName
        decimal QuantityKg
        decimal PricePerKg
        date HarvestDate
        date BestBeforeDate
    }
    Order {
        int OrderID PK
        int BuyerID FK
        date OrderDate
        nvarchar Status
        decimal TotalAmount
    }
    OrderItem {
        int OrderItemID PK
        int OrderID FK
        int ProduceID FK
        decimal QuantityKg
    }
    DeliveryRoute {
        int RouteID PK
        int FarmID FK
        int BuyerID FK
        decimal DistanceKm
        decimal EstimatedHours
    }
```

The six relationships are implemented using foreign keys. OrderItem resolves the many-to-many relationship between Order and Produce. Data is organized into atomic columns, with non-key attributes dependent on each table's primary key. TotalAmount is a required derived value that the future service must keep consistent.

SQL Server database: AgroMarketDB. All six primary keys use INT IDENTITY(1,1); foreign keys use INT. Date columns use DATE and quantities/prices use DECIMAL.
