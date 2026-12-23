
-- =============================================
-- PROJECT: AgroMarketDB
-- SPRINT 1 - TASK 5: CONSTRAINT TESTING
-- =============================================

USE AgroMarketDB;
GO

-- ---------------------------------------------
-- 1. PRIMARY KEY TEST - FARM
-- ---------------------------------------------

PRINT 'TEST 1: PRIMARY KEY';

BEGIN TRY
    BEGIN TRANSACTION;

    SET IDENTITY_INSERT Farm ON;

    -- Invalid: FarmID 1 already exists
    INSERT INTO Farm (FarmID, FarmName, Region, OwnerName)
    VALUES (1, 'Duplicate Farm', 'Chennai', 'Test Owner');

    SET IDENTITY_INSERT Farm OFF;
    ROLLBACK TRANSACTION;

    PRINT 'ERROR: Duplicate primary key was accepted.';
END TRY
BEGIN CATCH
    IF OBJECT_ID('tempdb..#dummy') IS NOT NULL
        DROP TABLE #dummy;

    BEGIN TRY
        SET IDENTITY_INSERT Farm OFF;
    END TRY
    BEGIN CATCH
        PRINT 'Identity insert cleanup attempted.';
    END CATCH;

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'PASS: Duplicate primary key rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 2. CHECK CONSTRAINT TEST - PRODUCE
-- QuantityKg must be >= 0
-- ---------------------------------------------

PRINT 'TEST 2: PRODUCE CHECK CONSTRAINT';

-- Valid: zero quantity is accepted
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Produce
    (FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
    VALUES
    (1, 'Test Valid Crop', 0, 20, '2026-12-20', '2026-12-30');

    PRINT 'PASS: Valid quantity accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid quantity rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid: negative quantity must be rejected
BEGIN TRY
    INSERT INTO Produce
    (FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
    VALUES
    (1, 'Invalid Crop', -10, 20, '2026-12-20', '2026-12-30');

    PRINT 'ERROR: Negative quantity was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Negative quantity rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 3. CHECK CONSTRAINT TEST - ORDER ITEM
-- QuantityKg must be > 0
-- ---------------------------------------------

PRINT 'TEST 3: ORDER ITEM CHECK CONSTRAINT';

-- Valid: positive quantity
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
    VALUES (1, 1, 5);

    PRINT 'PASS: Positive quantity accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Positive quantity rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid: zero quantity
BEGIN TRY
    INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
    VALUES (1, 1, 0);

    PRINT 'ERROR: Zero quantity was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Zero quantity rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 4. DEFAULT CONSTRAINT TEST - ORDERS
-- ---------------------------------------------

PRINT 'TEST 4: DEFAULT CONSTRAINT';

-- Valid: omit Status to apply default
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Orders (BuyerID, OrderDate, TotalAmount)
    VALUES (1, '2026-12-23', 100);

    SELECT TOP 1 Status AS DefaultStatus
    FROM Orders
    ORDER BY OrderID DESC;

    PRINT 'PASS: Default status applied.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Default status test failed.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 5. FOREIGN KEY TEST - PRODUCE -> FARM
-- ---------------------------------------------

PRINT 'TEST 5: FOREIGN KEY - PRODUCE AND FARM';

-- Valid FarmID
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Produce
    (FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
    VALUES
    (1, 'Valid Test Crop', 50, 30, '2026-12-20', '2026-12-30');

    PRINT 'PASS: Valid FarmID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid FarmID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid FarmID
BEGIN TRY
    INSERT INTO Produce
    (FarmID, CropName, QuantityKg, PricePerKg, HarvestDate, BestBeforeDate)
    VALUES
    (999, 'Invalid Test Crop', 50, 30, '2026-12-20', '2026-12-30');

    PRINT 'ERROR: Invalid FarmID accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid FarmID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 6. FOREIGN KEY TEST - ORDERS -> BUYER
-- ---------------------------------------------

PRINT 'TEST 6: FOREIGN KEY - ORDERS AND BUYER';

-- Valid BuyerID
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Orders (BuyerID, OrderDate, TotalAmount)
    VALUES (1, '2026-12-23', 100);

    PRINT 'PASS: Valid BuyerID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid BuyerID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid BuyerID
BEGIN TRY
    INSERT INTO Orders (BuyerID, OrderDate, TotalAmount)
    VALUES (999, '2026-12-23', 100);

    PRINT 'ERROR: Invalid BuyerID accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid BuyerID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 7. FOREIGN KEY TEST - ORDER ITEM -> ORDERS
-- ---------------------------------------------

PRINT 'TEST 7: FOREIGN KEY - ORDER ITEM AND ORDERS';

-- Valid OrderID
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
    VALUES (1, 1, 5);

    PRINT 'PASS: Valid OrderID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid OrderID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid OrderID
BEGIN TRY
    INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
    VALUES (999, 1, 5);

    PRINT 'ERROR: Invalid OrderID accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid OrderID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 8. FOREIGN KEY TEST - ORDER ITEM -> PRODUCE
-- ---------------------------------------------

PRINT 'TEST 8: FOREIGN KEY - ORDER ITEM AND PRODUCE';

-- Valid ProduceID
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
    VALUES (1, 1, 5);

    PRINT 'PASS: Valid ProduceID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid ProduceID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid ProduceID
BEGIN TRY
    INSERT INTO OrderItem (OrderID, ProduceID, QuantityKg)
    VALUES (1, 999, 5);

    PRINT 'ERROR: Invalid ProduceID accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid ProduceID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 9. FOREIGN KEY TEST - DELIVERY ROUTE -> FARM
-- ---------------------------------------------

PRINT 'TEST 9: FOREIGN KEY - DELIVERY ROUTE AND FARM';

-- Valid FarmID
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO DeliveryRoute
    (FarmID, BuyerID, DistanceKm, EstimatedHours)
    VALUES (1, 1, 20, 1);

    PRINT 'PASS: Valid FarmID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid FarmID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid FarmID
BEGIN TRY
    INSERT INTO DeliveryRoute
    (FarmID, BuyerID, DistanceKm, EstimatedHours)
    VALUES (999, 1, 20, 1);

    PRINT 'ERROR: Invalid FarmID accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid FarmID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ---------------------------------------------
-- 10. FOREIGN KEY TEST - DELIVERY ROUTE -> BUYER
-- ---------------------------------------------

PRINT 'TEST 10: FOREIGN KEY - DELIVERY ROUTE AND BUYER';

-- Valid BuyerID
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO DeliveryRoute
    (FarmID, BuyerID, DistanceKm, EstimatedHours)
    VALUES (1, 1, 20, 1);

    PRINT 'PASS: Valid BuyerID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL: Valid BuyerID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

-- Invalid BuyerID
BEGIN TRY
    INSERT INTO DeliveryRoute
    (FarmID, BuyerID, DistanceKm, EstimatedHours)
    VALUES (1, 999, 20, 1);

    PRINT 'ERROR: Invalid BuyerID accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid BuyerID rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- =============================================
-- END OF CONSTRAINT TESTING
-- =============================================
