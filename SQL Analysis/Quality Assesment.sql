
-- Check 2009-2010 structure
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = '9-10'
ORDER BY ORDINAL_POSITION;


-- Check 2010-2011 structure
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = '10-11'
ORDER BY ORDINAL_POSITION;

USE Ecommerce_Analytics;
GO

-- Check conversion failures in 2009-2010

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN TRY_CONVERT(INT, Quantity) IS NULL
        AND NULLIF(LTRIM(RTRIM(Quantity)), '') IS NOT NULL
        THEN 1 ELSE 0 END) AS Invalid_Quantity,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), Price) IS NULL
        AND NULLIF(LTRIM(RTRIM(Price)), '') IS NOT NULL
        THEN 1 ELSE 0 END) AS Invalid_Price,

    SUM(CASE WHEN TRY_CONVERT(DATETIME2(0), InvoiceDate, 103) IS NULL
        AND NULLIF(LTRIM(RTRIM(InvoiceDate)), '') IS NOT NULL
        THEN 1 ELSE 0 END) AS Invalid_InvoiceDate,

    SUM(CASE WHEN TRY_CONVERT(INT, [Customer ID]) IS NULL
        AND NULLIF(LTRIM(RTRIM([Customer ID])), '') IS NOT NULL
        THEN 1 ELSE 0 END) AS Invalid_CustomerID

FROM dbo.[10-11];

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'clean'
)
BEGIN
    EXEC('CREATE SCHEMA clean');
END;
GO

SELECT
    LTRIM(RTRIM(Invoice)) AS Invoice,

    LTRIM(RTRIM(StockCode)) AS StockCode,

    NULLIF(LTRIM(RTRIM(Description)), '') AS Description,

    TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(Quantity)), ''))
        AS Quantity,

    TRY_CONVERT(
        DATETIME2(0),
        NULLIF(LTRIM(RTRIM(InvoiceDate)), ''),
        103
    ) AS InvoiceDate,

    TRY_CONVERT(
        DECIMAL(18,4),
        NULLIF(LTRIM(RTRIM(Price)), '')
    ) AS Price,

    TRY_CONVERT(
        INT,
        NULLIF(LTRIM(RTRIM([Customer ID])), '')
    ) AS CustomerID,

    NULLIF(LTRIM(RTRIM(Country)), '') AS Country

INTO clean.OnlineRetail_2009_2010

FROM dbo.[9-10];

SELECT
    LTRIM(RTRIM(Invoice)) AS Invoice,
    LTRIM(RTRIM(StockCode)) AS StockCode,
    NULLIF(LTRIM(RTRIM(Description)), '') AS Description,

    TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(Quantity)), ''))
        AS Quantity,

    TRY_CONVERT(
        DATETIME2(0),
        NULLIF(LTRIM(RTRIM(InvoiceDate)), ''),
        103
    ) AS InvoiceDate,

    TRY_CONVERT(
        DECIMAL(18,4),
        NULLIF(LTRIM(RTRIM(Price)), '')
    ) AS Price,

    TRY_CONVERT(
        INT,
        NULLIF(LTRIM(RTRIM([Customer ID])), '')
    ) AS CustomerID,

    NULLIF(LTRIM(RTRIM(Country)), '') AS Country

INTO clean.OnlineRetail_2010_2011

FROM dbo.[10-11];

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'clean'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT
    '2009-2010' AS Dataset,
    COUNT(*) AS Total_Records
FROM clean.OnlineRetail_2009_2010

UNION ALL

SELECT
    '2010-2011',
    COUNT(*)
FROM clean.OnlineRetail_2010_2011;

USE Ecommerce_Analytics;
GO

SELECT
    '2009-2010' AS Dataset,
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN CustomerID IS NULL
        THEN 1 ELSE 0 END) AS Missing_CustomerID,

    SUM(CASE WHEN Description IS NULL
        OR LTRIM(RTRIM(Description)) = ''
        THEN 1 ELSE 0 END) AS Missing_Description,

    SUM(CASE WHEN StockCode IS NULL
        OR LTRIM(RTRIM(StockCode)) = ''
        THEN 1 ELSE 0 END) AS Missing_StockCode,

    SUM(CASE WHEN InvoiceDate IS NULL
        THEN 1 ELSE 0 END) AS Missing_InvoiceDate,

    SUM(CASE WHEN Invoice IS NULL
        OR LTRIM(RTRIM(Invoice)) = ''
        THEN 1 ELSE 0 END) AS Missing_Invoice

FROM clean.OnlineRetail_2009_2010

UNION ALL

SELECT
    '2010-2011',
    COUNT(*),

    SUM(CASE WHEN CustomerID IS NULL
        THEN 1 ELSE 0 END),

    SUM(CASE WHEN Description IS NULL
        OR LTRIM(RTRIM(Description)) = ''
        THEN 1 ELSE 0 END),

    SUM(CASE WHEN StockCode IS NULL
        OR LTRIM(RTRIM(StockCode)) = ''
        THEN 1 ELSE 0 END),

    SUM(CASE WHEN InvoiceDate IS NULL
        THEN 1 ELSE 0 END),

    SUM(CASE WHEN Invoice IS NULL
        OR LTRIM(RTRIM(Invoice)) = ''
        THEN 1 ELSE 0 END)

FROM clean.OnlineRetail_2010_2011;

SELECT
    Invoice,
    StockCode,
    Quantity,
    Price,
    COUNT(*) AS Duplicate_Count

FROM clean.OnlineRetail_2009_2010

GROUP BY
    Invoice,
    StockCode,
    Quantity,
    Price

HAVING COUNT(*) > 1

ORDER BY Duplicate_Count DESC;

SELECT
    COUNT(*) AS Total_Cancelled_Records
FROM clean.OnlineRetail_2009_2010
WHERE Invoice LIKE 'C%';

SELECT
    COUNT(*) AS Negative_Quantity_Records
FROM clean.OnlineRetail_2009_2010
WHERE Quantity < 0;

SELECT
    COUNT(*) AS Zero_Or_Negative_Prices
FROM clean.OnlineRetail_2009_2010
WHERE Price <= 0;

SELECT
    MIN(InvoiceDate) AS First_Transaction,
    MAX(InvoiceDate) AS Last_Transaction,
    COUNT(*) AS Total_Records
FROM clean.OnlineRetail_2009_2010;

SELECT
    MIN(InvoiceDate) AS First_Transaction,
    MAX(InvoiceDate) AS Last_Transaction,
    COUNT(*) AS Total_Records
FROM clean.OnlineRetail_2010_2011

SELECT
    Invoice,
    StockCode,
    Quantity,
    Price,
    COUNT(*) AS DuplicateCount
FROM clean.OnlineRetail_2009_2010
GROUP BY
    Invoice,
    StockCode,
    Quantity,
    Price
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;
SELECT
    Invoice,
    StockCode,
    Quantity,
    Price,
    COUNT(*) AS DuplicateCount
FROM clean.OnlineRetail_2010_2011
GROUP BY
    Invoice,
    StockCode,
    Quantity,
    Price
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;


WITH AllRetail AS
(
    SELECT StockCode, Description
    FROM clean.OnlineRetail_2009_2010

    UNION ALL

    SELECT StockCode, Description
    FROM clean.OnlineRetail_2010_2011
),
DescriptionLookup AS
(
    SELECT
        StockCode,
        COUNT(DISTINCT Description) AS DescriptionCount,
        MIN(Description) AS CandidateDescription
    FROM AllRetail
    WHERE Description IS NOT NULL
      AND LTRIM(RTRIM(Description)) <> ''
    GROUP BY StockCode
)
SELECT
    r.StockCode,
    l.DescriptionCount,
    l.CandidateDescription,
    COUNT(*) AS MissingRows
FROM AllRetail AS r
LEFT JOIN DescriptionLookup AS l
    ON r.StockCode = l.StockCode
WHERE r.Description IS NULL
   OR LTRIM(RTRIM(r.Description)) = ''
GROUP BY
    r.StockCode,
    l.DescriptionCount,
    l.CandidateDescription
ORDER BY MissingRows DESC;

--Let's identify descriptions that are safe candidates for recovery
WITH AllRetail AS
(
    SELECT StockCode, Description
    FROM clean.OnlineRetail_2009_2010

    UNION ALL

    SELECT StockCode, Description
    FROM clean.OnlineRetail_2010_2011
),
DescriptionLookup AS
(
    SELECT
        StockCode,
        COUNT(DISTINCT Description) AS DescriptionCount,
        MIN(Description) AS CandidateDescription
    FROM AllRetail
    WHERE Description IS NOT NULL
      AND LTRIM(RTRIM(Description)) <> ''
    GROUP BY StockCode
)
SELECT
    r.StockCode,
    l.CandidateDescription,
    COUNT(*) AS MissingRows
FROM AllRetail AS r
INNER JOIN DescriptionLookup AS l
    ON r.StockCode = l.StockCode
WHERE
    (r.Description IS NULL OR LTRIM(RTRIM(r.Description)) = '')
    AND l.DescriptionCount = 1
    AND UPPER(LTRIM(RTRIM(l.CandidateDescription)))
        NOT IN ('?', 'MISSING')
GROUP BY
    r.StockCode,
    l.CandidateDescription
ORDER BY MissingRows DESC;

--Let's create a temporary lookup table and use it to update both clean tables.
USE Ecommerce_Analytics;
GO

IF OBJECT_ID('tempdb..#DescriptionLookup') IS NOT NULL
    DROP TABLE #DescriptionLookup;

WITH AllRetail AS
(
    SELECT StockCode, Description
    FROM clean.OnlineRetail_2009_2010

    UNION ALL

    SELECT StockCode, Description
    FROM clean.OnlineRetail_2010_2011
)
SELECT
    StockCode,
    MIN(Description) AS CandidateDescription
INTO #DescriptionLookup
FROM AllRetail
WHERE Description IS NOT NULL
  AND LTRIM(RTRIM(Description)) <> ''
GROUP BY StockCode
HAVING COUNT(DISTINCT Description) = 1
   AND UPPER(LTRIM(RTRIM(MIN(Description))))
       NOT IN ('?', 'MISSING');

BEGIN TRANSACTION;

UPDATE r
SET r.Description = l.CandidateDescription
FROM clean.OnlineRetail_2009_2010 AS r
INNER JOIN #DescriptionLookup AS l
    ON r.StockCode = l.StockCode
WHERE r.Description IS NULL
   OR LTRIM(RTRIM(r.Description)) = '';

SELECT @@ROWCOUNT AS Updated_2009_2010;

UPDATE r
SET r.Description = l.CandidateDescription
FROM clean.OnlineRetail_2010_2011 AS r
INNER JOIN #DescriptionLookup AS l
    ON r.StockCode = l.StockCode
WHERE r.Description IS NULL
   OR LTRIM(RTRIM(r.Description)) = '';

SELECT @@ROWCOUNT AS Updated_2010_2011;

COMMIT TRANSACTION;

DROP TABLE #DescriptionLookup;

--
SELECT
    '2009-2010' AS Dataset,
    COUNT(*) AS RemainingMissingDescriptions
FROM clean.OnlineRetail_2009_2010
WHERE Description IS NULL
   OR LTRIM(RTRIM(Description)) = ''

UNION ALL

SELECT
    '2010-2011',
    COUNT(*)
FROM clean.OnlineRetail_2010_2011
WHERE Description IS NULL
   OR LTRIM(RTRIM(Description)) = '';

--Verify that CustomerID remains unchanged
SELECT
    '2009-2010' AS Dataset,
    COUNT(*) AS MissingCustomerID
FROM clean.OnlineRetail_2009_2010
WHERE CustomerID IS NULL

UNION ALL

SELECT
    '2010-2011',
    COUNT(*)
FROM clean.OnlineRetail_2010_2011
WHERE CustomerID IS NULL;

--duplicates
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country,
    COUNT(*) AS DuplicateCount
FROM clean.OnlineRetail_2009_2010
GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country,
    COUNT(*) AS DuplicateCount
FROM clean.OnlineRetail_2010_2011
GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;

--Let's calculate the actual duplication impact
WITH DuplicateGroups AS
(
    SELECT
        '2009-2010' AS Dataset,
        COUNT(*) AS Occurrences
    FROM clean.OnlineRetail_2009_2010
    GROUP BY
        Invoice, StockCode, Description, Quantity,
        InvoiceDate, Price, CustomerID, Country
    HAVING COUNT(*) > 1

    UNION ALL

    SELECT
        '2010-2011',
        COUNT(*)
    FROM clean.OnlineRetail_2010_2011
    GROUP BY
        Invoice, StockCode, Description, Quantity,
        InvoiceDate, Price, CustomerID, Country
    HAVING COUNT(*) > 1
)
SELECT
    Dataset,
    COUNT(*) AS DuplicateGroups,
    SUM(Occurrences) AS RowsInDuplicateGroups,
    SUM(Occurrences - 1) AS PotentialExcessRows,
    MAX(Occurrences) AS HighestDuplicateCount
FROM DuplicateGroups
GROUP BY Dataset;

--duplicated record of single invoice
SELECT *
FROM clean.OnlineRetail_2010_2011
WHERE Invoice = '555524'
ORDER BY StockCode, InvoiceDate;

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country,
    COUNT(*) AS Occurrences
FROM clean.OnlineRetail_2010_2011
WHERE Invoice = '555524'
GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country
HAVING COUNT(*) > 1
ORDER BY Occurrences DESC;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Invoice LIKE 'C%' THEN 1
        ELSE 0
    END) AS CancelledTransactions,

    SUM(CASE
        WHEN Quantity < 0 THEN 1
        ELSE 0
    END) AS NegativeQuantityRecords,

    SUM(CASE
        WHEN Price = 0 THEN 1
        ELSE 0
    END) AS ZeroPriceRecords,

    SUM(CASE
        WHEN Price < 0 THEN 1
        ELSE 0
    END) AS NegativePriceRecords

FROM clean.OnlineRetail_2009_2010;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Invoice LIKE 'C%' THEN 1
        ELSE 0
    END) AS CancelledTransactions,

    SUM(CASE
        WHEN Quantity < 0 THEN 1
        ELSE 0
    END) AS NegativeQuantityRecords,

    SUM(CASE
        WHEN Price = 0 THEN 1
        ELSE 0
    END) AS ZeroPriceRecords,

    SUM(CASE
        WHEN Price < 0 THEN 1
        ELSE 0
    END) AS NegativePriceRecords

FROM clean.OnlineRetail_2010_2011;

--data combining
USE Ecommerce_Analytics;
GO

IF OBJECT_ID('clean.OnlineRetail_Combined', 'U') IS NOT NULL
    DROP TABLE clean.OnlineRetail_Combined;
GO

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country
INTO clean.OnlineRetail_Combined
FROM clean.OnlineRetail_2009_2010

UNION ALL

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    CustomerID,
    Country
FROM clean.OnlineRetail_2010_2011;
GO

--year wise records
SELECT
    YEAR(InvoiceDate) AS SalesYear,
    COUNT(*) AS TotalRecords
FROM clean.OnlineRetail_Combined
GROUP BY YEAR(InvoiceDate)
ORDER BY SalesYear;

--rename
EXEC sp_rename
    'clean.OnlineRetail_Combined',
    'OnlSales';

    SELECT
    YEAR(InvoiceDate) AS SalesYear,
    COUNT(*) AS TotalRecords
FROM clean.OnlSales
GROUP BY YEAR(InvoiceDate)
ORDER BY SalesYear;