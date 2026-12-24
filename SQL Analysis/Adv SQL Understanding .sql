use Ecommerce_Analytics

select * from mart.FactSales
select * from mart.DimCustomer
select * from mart.DimProduct

--Find products whose revenue is greater than the average revenue generated per product.

select ProductKey from mart.FactSales where Total_Revenue > (select avg(Total_Revenue) from  (select sum(s.SalesAmount) as Total_Revenue,s.ProductKey,p.Description from mart.FactSales s join mart.DimProduct p on p.ProductKey = s.ProductKey 
where s.Invoice not like 'C%' and s.Quantity >0  and s.UnitPrice >0 
group by p.Description ,s.ProductKey ) as Product_Summary)

SELECT
    ProductKey,
    Description,
    Total_Revenue
FROM
(
    SELECT
        s.ProductKey,
        p.Description,
        SUM(s.SalesAmount) AS Total_Revenue
    FROM mart.FactSales AS s
    JOIN mart.DimProduct AS p
        ON p.ProductKey = s.ProductKey
    WHERE s.Invoice NOT LIKE 'C%'
      AND s.Quantity > 0
      AND s.UnitPrice > 0
    GROUP BY s.ProductKey, p.Description
) AS ProductSummary
WHERE Total_Revenue >
(
    SELECT AVG(ProductRevenue)
    FROM
    (
        SELECT
            SUM(SalesAmount) AS ProductRevenue
        FROM mart.FactSales
        WHERE Invoice NOT LIKE 'C%'
          AND Quantity > 0
          AND UnitPrice > 0
        GROUP BY ProductKey
    ) AS AverageSummary
)
ORDER BY Total_Revenue DESC;

--"Find customers whose total spending is greater than the average spending of all customers."

SELECT
    CustomerKey,
    Total_Spending
FROM
(
    SELECT
        CustomerKey,
        SUM(SalesAmount) AS Total_Spending
    FROM mart.FactSales
    WHERE Invoice NOT LIKE 'C%'
      AND Quantity > 0
      AND UnitPrice > 0
      AND CustomerKey <> 0
    GROUP BY CustomerKey
) AS Cus_sum

WHERE Total_Spending >
(
    SELECT AVG(TotalSpending)
    FROM
    (
        SELECT
            CustomerKey,
            SUM(SalesAmount) AS TotalSpending
        FROM mart.FactSales
        WHERE CustomerKey <> 0
          AND Invoice NOT LIKE 'C%'
          AND Quantity > 0
          AND UnitPrice > 0
        GROUP BY CustomerKey
    ) AS AverageSummary
)
ORDER BY Total_Spending DESC;

--Products above average revenue

SELECT
    ProductKey,
    ProductRevenue
FROM
(
    SELECT
        ProductKey,
        SUM(SalesAmount) AS ProductRevenue
    FROM mart.FactSales
    WHERE Invoice NOT LIKE 'C%'
      AND Quantity > 0
      AND UnitPrice > 0
    GROUP BY ProductKey
) AS P
WHERE ProductRevenue >
(
    SELECT AVG(ProductRevenue)
    FROM
    (
        SELECT
            ProductKey,
            SUM(SalesAmount) AS ProductRevenue
        FROM mart.FactSales
        WHERE Invoice NOT LIKE 'C%'
          AND Quantity > 0
          AND UnitPrice > 0
        GROUP BY ProductKey
    ) AS A
)
ORDER BY ProductRevenue DESC;

--Customers above average spending

SELECT
    CustomerKey,
    Spending
FROM
(
    SELECT
        CustomerKey,
        SUM(SalesAmount) AS Spending
    FROM mart.FactSales
    WHERE CustomerKey <> 0
      AND Invoice NOT LIKE 'C%'
      AND Quantity > 0
      AND UnitPrice > 0
    GROUP BY CustomerKey
) AS tem
WHERE Spending >
(
    SELECT AVG(Spending)
    FROM
    (
        SELECT
            CustomerKey,
            SUM(SalesAmount) AS Spending
        FROM mart.FactSales
        WHERE CustomerKey <> 0
          AND Invoice NOT LIKE 'C%'
          AND Quantity > 0
          AND UnitPrice > 0
        GROUP BY CustomerKey
    ) AS tem1
)
ORDER BY Spending DESC;

--Products with the highest sales quantity

