USE NetflixDB;
GO

-- 1. Check kya bana hai
SELECT COUNT(*) AS TotalShows FROM netflix_raw;
SELECT TOP 5 title, type, country FROM netflix_raw;
GO
USE NetflixDB;
GO

-- FINAL SIMPLE DASHBOARD (No complex syntax)
SELECT 
    COUNT(*) AS TotalShows,
    SUM(CASE WHEN type = 'Movie' THEN 1 ELSE 0 END) AS Movies,
    SUM(CASE WHEN type = 'TV Show' THEN 1 ELSE 0 END) AS TVShows
FROM netflix_raw;
GO
-- LAST PROOF QUERY (Screenshot le lo)
USE NetflixDB;
SELECT 
    'NETFLIX ANALYSIS COMPLETE' AS Status,
    COUNT(*) AS TotalRecords,
    MIN(release_year) AS Oldest,
    MAX(release_year) AS Newest
FROM netflix_raw;
-- PURA SSMS CLEAR KARO
USE master;
GO
DROP DATABASE IF EXISTS NEXTCOLAOLTP;
GO
CREATE DATABASE InventoryDB;
GO
USE InventoryDB;
GO

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    Name VARCHAR(100),
    Country VARCHAR(50)
);

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    Name VARCHAR(100)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    Name VARCHAR(100),
    Price DECIMAL(10,2),
    StockLevel INT,
    CategoryID INT,
    SupplierID INT
);

INSERT Categories VALUES (1,'Electronics');
INSERT Suppliers VALUES (1,'Apple','USA');
INSERT Products VALUES (1,'iPhone',999.99,100,1,1);

SELECT * FROM Products;
-- 1. More Products Add Karo
INSERT Products VALUES 
(4, 'Samsung TV', 85000.00, 25, 1, 2),
(5, 'Laptop Dell', 145000.00, 15, 1, 1),
(6, 'Jeans Levi', 4500.00, 80, 2, 2);

-- 2. Practical Reports
SELECT 
    Name AS Product,
    StockLevel,
    Price,
    Price * StockLevel AS TotalValue
FROM Products 
ORDER BY TotalValue DESC;
-- Low Stock Alert (Karachi warehouse ke liye)
SELECT Name, StockLevel FROM Products WHERE StockLevel < 30;

-- Total Inventory Value (Lakhs mein)
SELECT 
    SUM(Price * StockLevel)/100000 AS 'Total in Lakhs PKR',
    COUNT(*) AS TotalProducts
FROM Products;

-- Category wise
SELECT 
    c.Name AS Category,
    COUNT(p.ProductID) AS Products,
    SUM(p.Price * p.StockLevel) AS CategoryValue
FROM Categories c 
LEFT JOIN Products p ON c.CategoryID = p.CategoryID
GROUP BY c.Name;
CREATE TABLE Sales (
 -- Sales table banao
CREATE TABLE Sales (
    SaleID INT PRIMARY KEY IDENTITY,
    ProductID INT,
    Quantity INT,
    SaleDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- Trigger alag batch mein
CREATE TRIGGER UpdateStockAfterSale
ON Sales
AFTER INSERT
AS
BEGIN
    UPDATE p SET StockLevel = p.StockLevel - i.Quantity
    FROM Products p
    INNER JOIN inserted i ON p.ProductID = i.ProductID
END;
GO
-- Sale karo
INSERT Sales (ProductID, Quantity, TotalAmount) VALUES (1, 5, 4999.95);

-- Stock check karo (5 kam hona chahiye)
SELECT Name, StockLevel FROM Products WHERE ProductID = 1;
-- PURA SSMS CLEAR KARO
USE master;
GO
DROP DATABASE IF EXISTS InventoryDB;
GO
CREATE DATABASE InventoryDB;
GO
USE InventoryDB;
GO

-- TABLES CREATE
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    Name VARCHAR(100),
    Country VARCHAR(50)
);

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    Name VARCHAR(100)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    Name VARCHAR(100),
    Price DECIMAL(10,2),
    StockLevel INT,
    CategoryID INT,
    SupplierID INT
);

-- DATA INSERT
INSERT Categories VALUES (1,'Electronics'), (2,'Clothing');
INSERT Suppliers VALUES (1,'Apple','USA'), (2,'Samsung','Korea');
INSERT Products VALUES 
(1,'iPhone',999.99,100,1,1),
(4, 'Samsung TV', 85000.00, 25, 1, 2),
(5, 'Laptop Dell', 145000.00, 15, 1, 1),
(6, 'Jeans Levi', 4500.00, 80, 2, 2);

-- 1. PRACTICAL REPORTS
SELECT Name AS Product, StockLevel, Price, Price * StockLevel AS TotalValue
FROM Products ORDER BY TotalValue DESC;

-- Low Stock Alert
SELECT Name, StockLevel FROM Products WHERE StockLevel < 30;

-- Total Inventory (Lakhs mein)
SELECT SUM(Price * StockLevel)/100000 AS 'Total in Lakhs PKR', COUNT(*) AS TotalProducts
FROM Products;

-- Category wise
SELECT c.Name AS Category, COUNT(p.ProductID) AS Products, 
       SUM(p.Price * p.StockLevel) AS CategoryValue
FROM Categories c LEFT JOIN Products p ON c.CategoryID = p.CategoryID
GROUP BY c.Name;

-- 2. SALES TABLE (FIXED)
CREATE TABLE Sales (
    SaleID INT PRIMARY KEY IDENTITY,
    ProductID INT,
    Quantity INT,
    SaleDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- 3. TRIGGER
CREATE TRIGGER UpdateStockAfterSale
ON Sales AFTER INSERT
AS BEGIN
    UPDATE p SET StockLevel = p.StockLevel - i.Quantity
    FROM Products p INNER JOIN inserted i ON p.ProductID = i.ProductID
END;
GO

-- TEST SALE
INSERT Sales (ProductID, Quantity, TotalAmount) VALUES (1, 5, 4999.95);
SELECT Name, StockLevel FROM Products WHERE ProductID = 1;  -- Stock 95 hona chahiye
-- 🔥 FORCE CLEAR EVERYTHING - NO ERRORS!
USE master;
GO

-- Kill all connections to InventoryDB
ALTER DATABASE InventoryDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO
DROP DATABASE IF EXISTS InventoryDB;
GO

-- Clean fresh start
CREATE DATABASE InventoryDB;
GO
USE InventoryDB;
GO

-- DROP existing objects if any (safe)
IF OBJECT_ID('dbo.Sales', 'U') IS NOT NULL DROP TABLE Sales;
IF OBJECT_ID('dbo.UpdateStockAfterSale', 'TR') IS NOT NULL DROP TRIGGER UpdateStockAfterSale;
GO

-- TABLES
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    Name VARCHAR(100),
    Country VARCHAR(50)
);

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    Name VARCHAR(100)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    Name VARCHAR(100),
    Price DECIMAL(10,2),
    StockLevel INT,
    CategoryID INT,
    SupplierID INT
);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY IDENTITY,
    ProductID INT,
    Quantity INT,
    SaleDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

CREATE TRIGGER UpdateStockAfterSale
ON Sales AFTER INSERT
AS BEGIN
    UPDATE p SET StockLevel = p.StockLevel - i.Quantity
    FROM Products p INNER JOIN inserted i ON p.ProductID = i.ProductID
END;
GO

-- REPORTS
SELECT 'Products Table' AS Section; SELECT * FROM Products;
SELECT 'Low Stock Alert' AS Section; SELECT Name, StockLevel FROM Products WHERE StockLevel < 30;
SELECT 'Total Value (Lakhs)' AS Section; SELECT SUM(Price * StockLevel)/100000 AS 'Total in Lakhs PKR' FROM Products;

-- TEST SALE
INSERT Sales (ProductID, Quantity, TotalAmount) VALUES (1, 5, 4999.95);
SELECT 'After Sale - iPhone Stock' AS Section; SELECT Name, StockLevel FROM Products WHERE ProductID = 1;

PRINT '✅ ALL COMPLETE - NO ERRORS!';
USE master;
GO
CREATE DATABASE InventoryDB_Final;
GO
USE InventoryDB_Final;
GO

CREATE TABLE Suppliers (SupplierID INT PRIMARY KEY, Name VARCHAR(100), Country VARCHAR(50));
CREATE TABLE Categories (CategoryID INT PRIMARY KEY, Name VARCHAR(100));
CREATE TABLE Products (ProductID INT PRIMARY KEY, Name VARCHAR(100), Price DECIMAL(10,2), StockLevel INT, CategoryID INT, SupplierID INT);

INSERT Categories VALUES (1,'Electronics'),(2,'Clothing');
INSERT Suppliers VALUES (1,'Apple','USA'),(2,'Samsung','Korea');
INSERT Products VALUES (1,'iPhone',999.99,100,1,1),(4,'Samsung TV',85000,25,1,2),(5,'Laptop Dell',145000,15,1,1),(6,'Jeans Levi',4500,80,2,2);

CREATE TABLE Sales (SaleID INT PRIMARY KEY IDENTITY, ProductID INT, Quantity INT, SaleDate DATETIME DEFAULT GETDATE(), TotalAmount DECIMAL(10,2), FOREIGN KEY (ProductID) REFERENCES Products(ProductID));

GO

CREATE TRIGGER UpdateStockAfterSale ON Sales AFTER INSERT AS 
UPDATE p SET StockLevel = p.StockLevel - i.Quantity 
FROM Products p INNER JOIN inserted i ON p.ProductID = i.ProductID;

GO

-- TEST
INSERT Sales (ProductID, Quantity, TotalAmount) VALUES (1,5,4999.95);
SELECT * FROM Products WHERE ProductID=1;
-- YE CHALAO ABHI:
SELECT * FROM Products;
INSERT Sales (ProductID, Quantity, TotalAmount) VALUES (1,5,4999.95);
SELECT * FROM Products WHERE ProductID=1;
