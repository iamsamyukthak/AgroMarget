
-- =============================================
-- PROJECT: AgroMarketDB
-- SPRINT 1 - TASK 4: SAMPLE DATA INSERTION
-- =============================================

USE AgroMarketDB;
GO

-- 1. INSERT FARM DATA (10 ROWS)
INSERT INTO Farm (FarmName, Region, OwnerName)
VALUES
('Green Valley Farm', 'Coimbatore', 'Ramesh'),
('Sunrise Organic Farm', 'Erode', 'Kumar'),
('Fresh Fields Farm', 'Salem', 'Arun'),
('Nature Harvest Farm', 'Madurai', 'Suresh'),
('Golden Acres Farm', 'Thanjavur', 'Ravi'),
('Green Earth Farm', 'Tirunelveli', 'Mohan'),
('Happy Harvest Farm', 'Dindigul', 'Vijay'),
('Pure Roots Farm', 'Trichy', 'Prakash'),
('Organic Life Farm', 'Vellore', 'Raj'),
('Evergreen Farm', 'Chennai', 'Karthik');
GO

-- 2. INSERT BUYER DATA (10 ROWS)
INSERT INTO Buyer (BusinessName, ContactEmail, City)
VALUES
('Fresh Mart', 'freshmart@email.com', 'Chennai'),
('Green Grocery', 'greengrocery@email.com', 'Coimbatore'),
('Daily Needs', 'dailyneeds@email.com', 'Madurai'),
('Organic Store', 'organicstore@email.com', 'Salem'),
('City Supermarket', 'citysuper@email.com', 'Trichy'),
('Farm Direct', 'farmdirect@email.com', 'Erode'),
('Healthy Foods', 'healthyfoods@email.com', 'Vellore'),
('Nature Basket', 'naturebasket@email.com', 'Dindigul'),
('Quick Buy', 'quickbuy@email.com', 'Thanjavur'),
('Fresh Basket', 'freshbasket@email.com', 'Tirunelveli');
GO

-- 3. INSERT PRODUCE DATA (10 ROWS)
INSERT INTO Produce
(FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
VALUES
(1, 'Tomato', 500, 30, '2026-12-20', '2026-12-27'),
(2, 'Potato', 700, 25, '2026-12-19', '2027-01-10'),
(3, 'Onion', 600, 35, '2026-12-18', '2027-01-15'),
(4, 'Carrot', 400, 40, '2026-12-20', '2026-12-30'),
(5, 'Rice', 1000, 60, '2026-12-15', '2027-12-15'),
(6, 'Spinach', 200, 20, '2026-12-21', '2026-12-24'),
(7, 'Mango', 300, 80, '2026-12-19', '2026-12-29'),
(8, 'Banana', 450, 50, '2026-12-20', '2026-12-28'),
(9, 'Cucumber', 350, 25, '2026-12-21', '2026-12-27'),
(10, 'Beans', 250, 45, '2026-12-20', '2026-12-26');
GO

-- 4. INSERT ORDERS DATA (10 ROWS)
INSERT INTO Orders (BuyerID, OrderDate, TotalAmount)
VALUES
(1, '2026-12-21', 0),
(2, '2026-12-21', 0),
(3, '2026-12-21', 0),
(4, '2026-12-22', 0),
(5, '2026-12-22', 0),
(6, '2026-12-22', 0),
(7, '2026-12-23', 0),
(8, '2026-12-23', 0),
(9, '2026-12-23', 0),
(10, '2026-12-23', 0);
GO

-- 5. INSERT ORDER ITEM DATA (200 ROWS)
-- 20 items per order, using the 10 existing produce records.
-- ROW_NUMBER avoids assuming that IDs are always 1 through 10.

INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
SELECT
    O.OrderID,
    P.ProduceID,
    CAST(1 + ((O.rn + S.SlotNo) % 5) * 0.5 AS DECIMAL(10,2))
FROM
(
    SELECT
        OrderID,
        ROW_NUMBER() OVER (ORDER BY OrderID) AS rn
    FROM Orders
) AS O
CROSS JOIN
(
    VALUES
    (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),
    (11),(12),(13),(14),(15),(16),(17),(18),(19),(20)
) AS S(SlotNo)
INNER JOIN
(
    SELECT
        ProduceID,
        ROW_NUMBER() OVER (ORDER BY ProduceID) AS rn
    FROM Produce
) AS P
    ON P.rn = ((S.SlotNo - 1) % 10) + 1
WHERE O.rn <= 10;
GO

-- 6. UPDATE ORDER TOTAL AMOUNTS
UPDATE O
SET O.TotalAmount = ISNULL
(
    (
        SELECT SUM(OI.QuantityKg * P.PricePerKg)
        FROM OrderItem OI
        INNER JOIN Produce P
            ON OI.ProduceID = P.ProduceID
        WHERE OI.OrderID = O.OrderID
    ),
    0
)
FROM Orders O;
GO

-- 7. INSERT DELIVERY ROUTE DATA (10 ROWS)
INSERT INTO DeliveryRoute
(FarmID, BuyerID, DistanceKm, EstimatedHours)
VALUES
(1, 1, 25.5, 1.0),
(2, 2, 40.0, 1.5),
(3, 3, 55.5, 2.0),
(4, 4, 65.0, 2.5),
(5, 5, 80.0, 3.0),
(6, 6, 90.0, 3.5),
(7, 7, 35.0, 1.2),
(8, 8, 45.0, 1.8),
(9, 9, 70.0, 2.7),
(10, 10, 100.0, 4.0);
GO

-- =============================================
-- VERIFY RECORD COUNTS
-- =============================================

SELECT 'Farm' AS TableName, COUNT(*) AS TotalRecords FROM Farm
UNION ALL
SELECT 'Buyer', COUNT(*) FROM Buyer
UNION ALL
SELECT 'Produce', COUNT(*) FROM Produce
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'OrderItem', COUNT(*) FROM OrderItem
UNION ALL
SELECT 'DeliveryRoute', COUNT(*) FROM DeliveryRoute;
GO

-- VIEW ALL TABLE DATA
SELECT * FROM Farm;
SELECT * FROM Buyer;
SELECT * FROM Produce;
SELECT * FROM Orders;
SELECT * FROM OrderItem;
SELECT * FROM DeliveryRoute;
GO
