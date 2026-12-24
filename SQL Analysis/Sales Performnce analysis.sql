use Ecommerce_Analytics

SELECT
    COUNT(*) AS TotalTransactions,
    SUM(SalesAmount) AS TotalSalesAmount,
    COUNT(DISTINCT Invoice) AS TotalInvoices
FROM mart.FactSales;

select * from mart.FactSales

--KPI

--TotalOrders	Number of unique sales invoices
select count(distinct Invoice) as TotalOrders from mart.FactSales

--TotalSalesTransactions	Number of valid invoice lines
select count(Invoice) as TotalTransactions from mart.FactSales

--IdentifiedCustomers	Customers with known IDs
select count(distinct CustomerKey) as UniqueCustomers from mart.FactSales

--TotalUnitsSold	Total quantity sold
select sum(Quantity) as TotalUnitsSold from mart.FactSales

--TotalRevenue	Revenue from valid sales lines
select sum(SalesAmount) as TotalRevenue from mart.FactSales

--AverageUnitPrice	Average price per transaction line
select avg(UnitPrice) as AvgPrice from mart.FactSales

--AverageOrderValue	 Revenue divided by unique invoices
select sum(SalesAmount) / count(distinct Invoice) from mart.FactSales where Invoice not like 'c%' and Quantity >0 and UnitPrice > 0 


--How does revenue change month by month?
SELECT
    YEAR(d.FullDate) AS SalesYear,
    MONTH(d.FullDate) AS SalesMonth,
    d.MonthName,
    SUM(f.SalesAmount) AS MonthlyRevenue,
    COUNT(DISTINCT f.Invoice) AS TotalOrders FROM mart.FactSales AS f
JOIN mart.DimDate AS d ON f.DateKey = d.DateKey
WHERE f.Invoice NOT LIKE 'C%' AND f.Quantity > 0 AND f.UnitPrice > 0
GROUP BY YEAR(d.FullDate),MONTH(d.FullDate),d.MonthName
ORDER BY SalesYear,SalesMonth;

--Is the business generating more revenue each month compared with the previous month?
WITH MonthlySales AS
(
    SELECT
        YEAR(d.FullDate) AS SalesYear,
        MONTH(d.FullDate) AS SalesMonth,
        SUM(f.SalesAmount) AS MonthlyRevenue
    FROM mart.FactSales AS f JOIN mart.DimDate AS d ON f.DateKey = d.DateKey
    WHERE f.Invoice NOT LIKE 'C%'AND f.Quantity > 0 AND f.UnitPrice > 0
    GROUP BY YEAR(d.FullDate),MONTH(d.FullDate)),
RevenueGrowth AS
(
    SELECT
        SalesYear,
        SalesMonth,
        MonthlyRevenue,
        LAG(MonthlyRevenue) OVER
        (ORDER BY SalesYear, SalesMonth) AS PreviousMonthRevenue
    FROM MonthlySales
)
SELECT
    SalesYear,
    SalesMonth,
    MonthlyRevenue,
    PreviousMonthRevenue,
    MonthlyRevenue - PreviousMonthRevenue AS RevenueChange,
    ROUND((MonthlyRevenue - PreviousMonthRevenue) * 100.0 /NULLIF(PreviousMonthRevenue, 0),2 ) AS MoM_Growth_Percentage
FROM RevenueGrowth
ORDER BY SalesYear, SalesMonth;


