use Ecommerce_Analytics

select * from mart.FactSales
select * from mart.DimProduct

--Top 10 revenue-generating products

SELECT TOP 10
    p.StockCode,
    p.Description,
    SUM(f.SalesAmount) AS TotalRevenue FROM mart.FactSales AS f
INNER JOIN mart.DimProduct AS p ON p.ProductKey = f.ProductKey
WHERE f.Invoice NOT LIKE 'C%'AND f.Quantity > 0 AND f.UnitPrice > 0
GROUP BY p.StockCode,p.Description
ORDER BY TotalRevenue DESC;

--Best-selling products by quantity

SELECT TOP 10
    p.StockCode,
    p.Description,
    SUM(f.Quantity) AS TotalUnitSold FROM mart.FactSales AS f
INNER JOIN mart.DimProduct AS p ON p.ProductKey = f.ProductKey
WHERE f.Invoice NOT LIKE 'C%'AND f.Quantity > 0 AND f.UnitPrice > 0
GROUP BY p.StockCode,p.Description
ORDER BY TotalUnitSold DESC;

--Low-performing products

SELECT TOP 10
    p.StockCode,
    p.Description,
    SUM(f.SalesAmount) AS TotalRevenue FROM mart.FactSales AS f
INNER JOIN mart.DimProduct AS p ON p.ProductKey = f.ProductKey
WHERE f.Invoice NOT LIKE 'C%'AND f.Quantity > 0 AND f.UnitPrice > 0
GROUP BY p.StockCode,p.Description
ORDER BY TotalRevenue ASC;

--Product cancellation analysis

SELECT TOP 10
    p.StockCode,
    p.Description,
    COUNT(DISTINCT CASE WHEN f.Invoice LIKE 'C%' THEN f.Invoice END) AS CancelledInvoices,
    SUM(CASE WHEN f.Invoice LIKE 'C%' THEN ABS(f.Quantity)ELSE 0 END) AS CancelledUnits
FROM mart.FactSales AS f JOIN mart.DimProduct AS p ON f.ProductKey = p.ProductKey
GROUP BY p.StockCode,p.Description
ORDER BY CancelledUnits DESC;

--	Product return analysis

SELECT TOP 10
    p.StockCode,
    p.Description,
    COUNT(DISTINCT f.Invoice) AS ReturnInvoices,
    SUM(ABS(f.Quantity)) AS TotalReturnedUnits 
FROM mart.FactSales AS f JOIN mart.DimProduct AS p ON f.ProductKey = p.ProductKey
WHERE f.Quantity < 0 AND f.Invoice NOT LIKE 'C%'
GROUP BY p.StockCode,p.Description
ORDER BY TotalReturnedUnits DESC;

--Product revenue contribution

WITH ProductRevenue AS
(SELECT
        p.StockCode,
        p.Description,
        SUM(f.SalesAmount) AS RevenueGenerated 
    FROM mart.FactSales AS f JOIN mart.DimProduct AS p ON f.ProductKey = p.ProductKey
    WHERE f.Invoice NOT LIKE 'C%'AND f.Quantity > 0 AND f.UnitPrice > 0
    GROUP BY p.StockCode, p.Description
)
SELECT
    StockCode,
    Description,
    RevenueGenerated,
    SUM(RevenueGenerated) OVER() AS OverallRevenue,
    ROUND(RevenueGenerated * 100.0 / NULLIF(SUM(RevenueGenerated) OVER(), 0),2) AS RevenueContriPercentage 
FROM ProductRevenue
ORDER BY RevenueContriPercentage DESC;


