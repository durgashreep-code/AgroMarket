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
        varchar FarmName
        varchar Region
        varchar OwnerName
    }
    Buyer {
        int BuyerID PK
        varchar BusinessName
        varchar ContactEmail
        varchar City
    }
    Produce {
        int ProduceID PK
        int FarmID FK
        varchar CropName
        decimal QuantityKg
        decimal PricePerKg
        date HarvestDate
        date BestBeforeDate
    }
    Order {
        int OrderID PK
        int BuyerID FK
        date OrderDate
        varchar Status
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
