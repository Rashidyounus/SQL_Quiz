USE NEXT_COLA_OLTP;


SELECT TOP 5
    c.CustomerID,
    c.Name AS CustomerName,
    SUM(s.TotalAmount) AS TotalSpent
FROM Customer c
JOIN SalesOrder s ON c.CustomerID = s.CustomerID
GROUP BY c.CustomerID, c.Name
ORDER BY TotalSpent DESC;


SELECT 
    sup.SupplierID,
    sup.Name AS SupplierName,
    COUNT(p.ProductID) AS ProductCount
FROM dbo.Supplier sup
JOIN dbo.Product p ON sup.SupplierID = p.ManufacturerID
GROUP BY sup.SupplierID, sup.Name
HAVING COUNT(p.ProductID) > 10;


SELECT 
    p.ProductID,
    p.Name AS ProductName,
    SUM(sod.Quantity) AS TotalOrderQuantity
FROM Product p
JOIN SalesOrderDetail sod ON p.ProductID = sod.ProductID
LEFT JOIN ReturnDetail rd ON p.ProductID = rd.ProductID
WHERE rd.ProductID IS NULL
GROUP BY p.ProductID, p.Name;



SELECT 
    c.CategoryID,
    c.Name AS CategoryName,
    p.Name AS ProductName,
    p.Price
FROM dbo.Product p
JOIN dbo.Category c ON p.CategoryID = c.CategoryID
WHERE p.Price = (
    SELECT MAX(p2.Price)
    FROM dbo.Product p2
    WHERE p2.CategoryID = c.CategoryID
);



SELECT 
    s.OrderID,
    c.Name AS CustomerName,
    p.Name AS ProductName,
    cat.Name AS CategoryName,
    sup.Name AS SupplierName,
    sod.Quantity
FROM SalesOrder s
JOIN Customer c ON s.CustomerID = c.CustomerID
JOIN SalesOrderDetail sod ON s.OrderID = sod.OrderID
JOIN Product p ON sod.ProductID = p.ProductID
JOIN Category cat ON p.CategoryID = cat.CategoryID
JOIN Supplier sup ON p.ManufacturerID = sup.SupplierID;



SELECT 
    sh.ShipmentID,
    e.Name AS ManagerName,
    p.Name AS ProductName,
    sd.Quantity AS QuantityShipped,
    sh.TrackingNumber
FROM Shipment sh
JOIN Warehouse w ON sh.WarehouseID = w.WarehouseID
JOIN Employee e ON w.ManagerID = e.EmployeeID
JOIN ShipmentDetail sd ON sh.ShipmentID = sd.ShipmentID
JOIN Product p ON sd.ProductID = p.ProductID;


SELECT *
FROM (
    SELECT 
        c.CustomerID,
        c.Name AS CustomerName,
        s.OrderID,
        s.TotalAmount,
        RANK() OVER (PARTITION BY c.CustomerID ORDER BY s.TotalAmount DESC) AS rnk
    FROM SalesOrder s
    JOIN Customer c ON s.CustomerID = c.CustomerID
) t
WHERE rnk <= 3;



SELECT 
    sod.ProductID,
    p.Name AS ProductName,
    s.OrderID,
    s.OrderDate,
    sod.Quantity,
    LAG(sod.Quantity) OVER (PARTITION BY sod.ProductID ORDER BY s.OrderDate) AS PrevQuantity,
    LEAD(sod.Quantity) OVER (PARTITION BY sod.ProductID ORDER BY s.OrderDate) AS NextQuantity
FROM SalesOrder s
JOIN SalesOrderDetail sod ON s.OrderID = sod.OrderID
JOIN Product p ON sod.ProductID = p.ProductID;



CREATE VIEW vw_CustomerOrderSummary AS
SELECT 
    c.CustomerID,
    c.Name AS CustomerName,
    COUNT(s.OrderID) AS TotalOrders,
    SUM(s.TotalAmount) AS TotalAmountSpent,
    MAX(s.OrderDate) AS LastOrderDate
FROM dbo.Customer c
JOIN dbo.SalesOrder s ON c.CustomerID = s.CustomerID
GROUP BY c.CustomerID, c.Name;


select * from vw_CustomerOrderSummary;



CREATE PROCEDURE sp_GetSupplierSales
    @SupplierID INT
AS
BEGIN
    SELECT 
        sup.SupplierID,
        sup.Name AS SupplierName,
        SUM(sod.Quantity * p.Price) AS TotalSales
    FROM Supplier sup
    JOIN Product p ON sup.SupplierID = p.ManufacturerID
    JOIN SalesOrderDetail sod ON p.ProductID = sod.ProductID
    JOIN SalesOrder s ON sod.OrderID = s.OrderID
    WHERE sup.SupplierID = @SupplierID
    GROUP BY sup.SupplierID, sup.Name;
END;


EXEC sp_GetSupplierSales 5;
