--creating schema
CREATE SCHEMA mart

--verifying
SELECT
    MIN(InvoiceDate) AS FirstInvoiceDate,
    MAX(InvoiceDate) AS LastInvoiceDate,
    COUNT(*) AS TotalRecords
FROM clean.OnlSales

--dim tables
CREATE TABLE mart.DimCustomer
(
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT UNIQUE
);

CREATE TABLE mart.DimProduct
(
    ProductKey INT IDENTITY(1,1) PRIMARY KEY,
    StockCode NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(500)
);

CREATE TABLE mart.DimDate
(
    DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL UNIQUE,
    Year INT,
    Quarter INT,
    Month INT,
    MonthName VARCHAR(20),
    Day INT,
    DayName VARCHAR(20),
    WeekdayNumber INT
);

CREATE TABLE mart.DimCountry
(
    CountryKey INT IDENTITY(1,1) PRIMARY KEY,
    Country NVARCHAR(100) NOT NULL UNIQUE
);

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'mart'
ORDER BY TABLE_NAME;

--fact table
CREATE TABLE mart.FactSales
(
    SalesKey BIGINT IDENTITY(1,1) PRIMARY KEY,

    Invoice NVARCHAR(50) NOT NULL,

    CustomerKey INT NOT NULL,
    ProductKey INT NOT NULL,
    DateKey INT NOT NULL,
    CountryKey INT NOT NULL,

    Quantity INT,
    UnitPrice DECIMAL(18,4),

    SalesAmount AS
        (CAST(Quantity AS DECIMAL(18,4)) * UnitPrice),

    CONSTRAINT FK_FactSales_Customer
        FOREIGN KEY (CustomerKey)
        REFERENCES mart.DimCustomer(CustomerKey),

    CONSTRAINT FK_FactSales_Product
        FOREIGN KEY (ProductKey)
        REFERENCES mart.DimProduct(ProductKey),

    CONSTRAINT FK_FactSales_Date
        FOREIGN KEY (DateKey)
        REFERENCES mart.DimDate(DateKey),

    CONSTRAINT FK_FactSales_Country
        FOREIGN KEY (CountryKey)
        REFERENCES mart.DimCountry(CountryKey)
);

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'mart'
  AND TABLE_NAME = 'FactSales';

  --null customer records
SET IDENTITY_INSERT mart.DimCustomer ON;

IF NOT EXISTS
(
    SELECT 1
    FROM mart.DimCustomer
    WHERE CustomerKey = 0
)
BEGIN
    INSERT INTO mart.DimCustomer
        (CustomerKey, CustomerID)
    VALUES
        (0, NULL);
END;
SET IDENTITY_INSERT mart.DimCustomer OFF

--Now insert all distinct, non-NULL CustomerIDs
INSERT INTO mart.DimCustomer (CustomerID)
SELECT DISTINCT
    CustomerID
FROM clean.OnlSales
WHERE CustomerID IS NOT NULL
  AND NOT EXISTS
  (
      SELECT 1
      FROM mart.DimCustomer AS d
      WHERE d.CustomerID = clean.OnlSales.CustomerID
  );
GO

SELECT TOP 20 *
FROM mart.DimCustomer
ORDER BY CustomerKey;

SELECT
    COUNT(*) AS TotalDimensionRecords,
    COUNT(CustomerID) AS IdentifiedCustomers,
    SUM(CASE
        WHEN CustomerKey = 0 THEN 1
        ELSE 0
    END) AS UnknownCustomerRecords
FROM mart.DimCustomer;

SELECT
    COUNT(DISTINCT CustomerID) AS UniqueSourceCustomers,
    SUM(CASE
        WHEN CustomerID IS NULL THEN 1
        ELSE 0
    END) AS TransactionsWithMissingCustomerID
FROM clean.OnlSales;

--verify
USE Ecommerce_Analytics;
GO

;WITH DescriptionFrequency AS
(
    SELECT
        StockCode,
        Description,
        COUNT(*) AS DescriptionCount,
        ROW_NUMBER() OVER
        (
            PARTITION BY StockCode
            ORDER BY
                COUNT(*) DESC,
                CASE WHEN Description IS NULL THEN 1 ELSE 0 END,
                Description
        ) AS rn
    FROM clean.OnlSales
    GROUP BY
        StockCode,
        Description
)
INSERT INTO mart.DimProduct
(
    StockCode,
    Description
)
SELECT
    f.StockCode,
    f.Description
FROM DescriptionFrequency AS f
WHERE f.rn = 1
  AND NOT EXISTS
  (
      SELECT 1
      FROM mart.DimProduct AS p
      WHERE p.StockCode = f.StockCode
  );
GO
SELECT
    COUNT(*) AS TotalProducts,
    COUNT(DISTINCT StockCode) AS UniqueStockCodes,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END)
        AS MissingDescriptions
FROM mart.DimProduct;


--dimdate to weekly monthly analysis
DECLARE @StartDate DATE;
DECLARE @EndDate DATE;

SELECT
    @StartDate = MIN(CAST(InvoiceDate AS DATE)),
    @EndDate = MAX(CAST(InvoiceDate AS DATE))
FROM clean.OnlSales;

;WITH DateCalendar AS
(
    SELECT @StartDate AS FullDate

    UNION ALL

    SELECT DATEADD(DAY, 1, FullDate)
    FROM DateCalendar
    WHERE FullDate < @EndDate
)
INSERT INTO mart.DimDate
(
    DateKey,
    FullDate,
    Year,
    Quarter,
    Month,
    MonthName,
    Day,
    DayName,
    WeekdayNumber
)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), FullDate, 112)),
    FullDate,
    YEAR(FullDate),
    DATEPART(QUARTER, FullDate),
    MONTH(FullDate),
    DATENAME(MONTH, FullDate),
    DAY(FullDate),
    DATENAME(WEEKDAY, FullDate),
    DATEPART(WEEKDAY, FullDate)
FROM DateCalendar
WHERE NOT EXISTS
(
    SELECT 1
    FROM mart.DimDate d
    WHERE d.FullDate = DateCalendar.FullDate
)
OPTION (MAXRECURSION 0);
GO
SELECT
    COUNT(*) AS TotalDates,
    MIN(FullDate) AS FirstDate,
    MAX(FullDate) AS LastDate
FROM mart.DimDate;

--dimcountry
USE Ecommerce_Analytics;
GO

INSERT INTO mart.DimCountry (Country)
SELECT DISTINCT
    Country
FROM clean.OnlSales
WHERE Country IS NOT NULL
  AND NOT EXISTS
  (
      SELECT 1
      FROM mart.DimCountry AS d
      WHERE d.Country = clean.OnlSales.Country
  );
GO

SELECT
    COUNT(*) AS TotalCountries
FROM mart.DimCountry;

SELECT *
FROM mart.DimCountry
ORDER BY Country;

--facttable
USE Ecommerce_Analytics;
GO

INSERT INTO mart.FactSales
(
    Invoice,
    CustomerKey,
    ProductKey,
    DateKey,
    CountryKey,
    Quantity,
    UnitPrice
)
SELECT
    r.Invoice,
    CASE
        WHEN r.CustomerID IS NULL THEN 0
        ELSE dc.CustomerKey
    END AS CustomerKey,
    dp.ProductKey,
    dd.DateKey,
    dco.CountryKey,
    r.Quantity,
    r.Price
FROM clean.OnlSales AS r
LEFT JOIN mart.DimCustomer AS dc
    ON r.CustomerID = dc.CustomerID
LEFT JOIN mart.DimProduct AS dp
    ON r.StockCode = dp.StockCode
LEFT JOIN mart.DimDate AS dd
    ON CAST(r.InvoiceDate AS DATE) = dd.FullDate
LEFT JOIN mart.DimCountry AS dco
    ON r.Country = dco.Country;
GO

SELECT
    COUNT(*) AS TotalFactRecords,
    SUM(Quantity) AS TotalQuantity,
    SUM(SalesAmount) AS TotalSalesAmount
FROM mart.FactSales;