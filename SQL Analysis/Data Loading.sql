CREATE DATABASE Ecommerce_Analytics;
GO

USE Ecommerce_Analytics;
GO

CREATE SCHEMA staging;
GO

CREATE TABLE staging.OnlineRetail_2009_2010
(
    Invoice NVARCHAR(50),
    StockCode NVARCHAR(50),
    Description NVARCHAR(500),
    Quantity NVARCHAR(50),
    InvoiceDate NVARCHAR(50),
    Price NVARCHAR(50),
    CustomerID NVARCHAR(50),
    Country NVARCHAR(100)
);
GO

CREATE TABLE staging.OnlineRetail_2010_2011
(
    Invoice NVARCHAR(50),
    StockCode NVARCHAR(50),
    Description NVARCHAR(500),
    Quantity NVARCHAR(50),
    InvoiceDate NVARCHAR(50),
    Price NVARCHAR(50),
    CustomerID NVARCHAR(50),
    Country NVARCHAR(100)
);
GO

SELECT
    @@SERVERNAME AS ServerName,
    SERVERPROPERTY('InstanceName') AS InstanceName,
    SERVERPROPERTY('MachineName') AS MachineName;

USE Ecommerce_Analytics;
GO

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

SELECT
    '2009-2010' AS Dataset,
    COUNT(*) AS Total_Records
FROM dbo.[9-10]

UNION ALL

SELECT
    '2010-2011' AS Dataset,
    COUNT(*) AS Total_Records
FROM dbo.[10-11]

SELECT TOP 10 *
FROM dbo.[9-10];

SELECT TOP 10 *
FROM dbo.[10-11];

