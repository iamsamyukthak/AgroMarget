
erDiagram
    FARM ||--o{ PRODUCE : grows
    BUYER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_ITEM : contains
    PRODUCE ||--o{ ORDER_ITEM : included_in
    FARM ||--o{ DELIVERY_ROUTE : assigned_to
    BUYER ||--o{ DELIVERY_ROUTE : receives

    FARM {
        int FarmID PK
        varchar FarmName
        varchar Region
        varchar OwnerName
    }

    BUYER {
        int BuyerID PK
        varchar BusinessName
        varchar ContactEmail
        varchar City
    }

    PRODUCE {
        int ProduceID PK
        int FarmID FK
        varchar CropName
        decimal QuantityKg
        decimal PricePerKg
        date HarvestDate
        date BestBeforeDate
    }

    ORDER {
        int OrderID PK
        int BuyerID FK
        date OrderDate
        varchar Status
        decimal TotalAmount
    }

    ORDER_ITEM {
        int OrderItemID PK
        int OrderID FK
        int ProduceID FK
        decimal QuantityKg
    }

    DELIVERY_ROUTE {
        int RouteID PK
        int FarmID FK
        int BuyerID FK
        decimal DistanceKm
        decimal EstimatedHours
    }
2. Relationship and Cardinality Explanation
Relationship	Cardinality	Explanation
Farm – Produce	1 : M	One farm can supply multiple produce records.
Buyer – Order	1 : M	One buyer can place multiple orders.
Order – OrderItem	1 : M	One order contains multiple order items.
Produce – OrderItem	1 : M	One produce can appear in multiple order items.
Farm – DeliveryRoute	1 : M	One farm can have multiple delivery routes.
Buyer – DeliveryRoute	1 : M	One buyer can receive deliveries through multiple routes.
3. Primary Keys and Foreign Keys
Table	Primary Key	Foreign Keys
Farm	FarmID	None
Buyer	BuyerID	None
Produce	ProduceID	FarmID
Order	OrderID	BuyerID
OrderItem	OrderItemID	OrderID, ProduceID
DeliveryRoute	RouteID	FarmID, BuyerID