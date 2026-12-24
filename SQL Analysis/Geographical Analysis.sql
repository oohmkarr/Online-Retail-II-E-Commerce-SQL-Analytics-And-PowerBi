use Ecommerce_Analytics

select * from mart.FactSales
select * from mart.DimCountry

--Country-wise revenue

select sum(f.SalesAmount) as Total,c.Country 
from mart.FactSales f join mart.DimCountry c on f.CountryKey = c.CountryKey 
where f.Invoice not like 'C%'and f.Quantity > 0 and f.UnitPrice >0
group by  c.Country 
order by Total desc

--Top-performing countries
select top 10 sum(f.SalesAmount) as Total,c.Country 
from mart.FactSales f join mart.DimCountry c on f.CountryKey = c.CountryKey 
where f.Invoice not like 'C%'and f.Quantity > 0 and f.UnitPrice >0
group by  c.Country 
order by Total desc

--Order distribution by country
select count(distinct f.Quantity) as TotalUnitSold,c.Country 
from mart.FactSales f join mart.DimCountry c on f.CountryKey = c.CountryKey 
where f.Invoice not like 'C%'and f.Quantity > 0 and f.UnitPrice >0
group by  c.Country 
order by TotalUnitSold desc

--Average order value by country
SELECT
    c.Country,
    SUM(f.SalesAmount) AS TotalRevenue,
    COUNT(DISTINCT f.Invoice) AS TotalOrders,
    ROUND(SUM(f.SalesAmount) / NULLIF(COUNT(DISTINCT f.Invoice),0),2) AS AverageOrderValue
FROM mart.FactSales AS f JOIN mart.DimCountry AS c ON f.CountryKey = c.CountryKey
WHERE f.Invoice NOT LIKE 'C%' AND f.Quantity > 0 AND f.UnitPrice > 0
GROUP BY c.Country
ORDER BY AverageOrderValue DESC;

--Country-wise revenue contribution
with CountryRevenue as (SELECT
    c.Country,
    SUM(f.SalesAmount) AS TotalRevenue,
    COUNT(DISTINCT f.Invoice) AS TotalOrders
    FROM mart.FactSales AS f JOIN mart.DimCountry AS c ON f.CountryKey = c.CountryKey
WHERE f.Invoice NOT LIKE 'C%' AND f.Quantity > 0 AND f.UnitPrice > 0
GROUP BY c.Country )

select top 10 Country , TotalRevenue ,round(TotalRevenue * 100.0 /
        NULLIF(SUM(TotalRevenue) OVER(), 0),
        2
    ) AS RevenueContributionPercentage from CountryRevenue 
    order by RevenueContributionPercentage desc