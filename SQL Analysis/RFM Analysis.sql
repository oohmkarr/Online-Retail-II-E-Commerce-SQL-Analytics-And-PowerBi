use Ecommerce_Analytics
select * from mart.DimDate
select * from mart.FactSales
select * from mart.DimCustomer
--Recency, Frequency, Monetary RFM scoring At-risk and lost customers Customer segment distribution Champions and loyal customers

--What is the purchasing behavior and monetary value of each identified customer?

select c.CustomerID,f.CustomerKey , Datediff(day,max(d.FullDate),(select max(FullDate)from mart.DimDate)) as Recency, count(distinct f.Invoice) as freq,sum(f.SalesAmount) as Monetary
from mart.FactSales f join mart.DimDate d on f.DateKey = d.DateKey  join mart.DimCustomer c on c.CustomerKey = f.CustomerKey 
WHERE f.CustomerKey != 0 AND f.Invoice NOT LIKE 'C%' AND f.Quantity > 0 AND f.UnitPrice > 0
Group by c.CustomerID,f.CustomerKey
order by Monetary desc

--Assign scores from 1 to 5

WITH RFM AS
(
    SELECT
        c.CustomerID,
        f.CustomerKey,

        DATEDIFF(                                                                                               
            DAY,
            MAX(d.FullDate),
            (SELECT MAX(FullDate) FROM mart.DimDate)
        ) AS Recency,

        COUNT(DISTINCT f.Invoice) AS Frequency,
        SUM(f.SalesAmount) AS Monetary

    FROM mart.FactSales AS f
    JOIN mart.DimDate AS d
        ON f.DateKey = d.DateKey
    JOIN mart.DimCustomer AS c
        ON c.CustomerKey = f.CustomerKey

    WHERE f.CustomerKey <> 0
      AND f.Invoice NOT LIKE 'C%'
      AND f.Quantity > 0
      AND f.UnitPrice > 0

    GROUP BY c.CustomerID, f.CustomerKey
),

RFM_Scoring AS
(
    SELECT
        *,
        NTILE(5) OVER(ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER(ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER(ORDER BY Monetary ASC) AS M_Score
    FROM RFM
)

SELECT *
FROM RFM_Scoring
ORDER BY Monetary DESC;


--Combined RFM Score And Customer Segmentation

WITH RFM AS
(
    SELECT
        c.CustomerID,
        f.CustomerKey,
        DATEDIFF(
            DAY,
            MAX(d.FullDate),
            (SELECT MAX(FullDate) FROM mart.DimDate)
        ) AS Recency,
        COUNT(DISTINCT f.Invoice) AS Frequency,
        SUM(f.SalesAmount) AS Monetary
    FROM mart.FactSales AS f
    JOIN mart.DimDate AS d
        ON f.DateKey = d.DateKey
    JOIN mart.DimCustomer AS c
        ON c.CustomerKey = f.CustomerKey
    WHERE f.CustomerKey <> 0
      AND f.Invoice NOT LIKE 'C%'
      AND f.Quantity > 0
      AND f.UnitPrice > 0
    GROUP BY c.CustomerID, f.CustomerKey
),
RFM_Scoring AS
(
    SELECT
        *,
        NTILE(5) OVER(ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER(ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER(ORDER BY Monetary ASC) AS M_Score
    FROM RFM
),
CustomerSegments AS
(
    SELECT
        *,
        CASE
            WHEN R_Score >= 4
             AND F_Score >= 4
             AND M_Score >= 4
            THEN 'Champions'

            WHEN R_Score >= 3
             AND F_Score >= 3
             AND M_Score >= 3
            THEN 'Loyal Customers'

            WHEN R_Score >= 4
             AND F_Score BETWEEN 2 AND 3
            THEN 'Potential Loyalists'

            WHEN R_Score = 5
             AND F_Score <= 2
            THEN 'New Customers'

            WHEN R_Score <= 2
             AND F_Score >= 3
             AND M_Score >= 3
            THEN 'At Risk'

            WHEN R_Score <= 2
             AND F_Score <= 2
             AND M_Score <= 2
            THEN 'Lost Customers'

            ELSE 'Others'
        END AS CustomerSegment
    FROM RFM_Scoring
)
SELECT
    CustomerSegment,
    COUNT(*) AS TotalCustomers,
    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER(), 0),
        2
    ) AS CustomerPercentage

FROM CustomerSegments
GROUP BY CustomerSegment
ORDER BY CustomerPercentage DESC;






