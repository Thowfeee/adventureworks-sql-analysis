USE AdventureWorks2025;
GO

SELECT 
    TABLE_SCHEMA, 
    COUNT(*) AS TableCount
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
GROUP BY TABLE_SCHEMA
ORDER BY TABLE_SCHEMA;

SELECT DISTINCT YEAR(OrderDate) AS OrderYear
FROM Sales.SalesOrderHeader
ORDER BY OrderYear;

USE AdventureWorks2025;
GO

-- Q1: Revenue by Product Category and Subcategory
-- Business question:
-- Which product lines generated the most revenue in 2024?

SELECT
    pc.Name AS Category,
    ps.Name AS Subcategory,
    YEAR(soh.OrderDate) AS OrderYear,
    ROUND(SUM(sod.LineTotal), 2) AS TotalRevenue,
    COUNT(DISTINCT soh.SalesOrderID) AS OrderCount
FROM Sales.SalesOrderDetail AS sod

INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID

INNER JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID

INNER JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID

INNER JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID

WHERE YEAR(soh.OrderDate) = 2024

GROUP BY
    pc.Name,
    ps.Name,
    YEAR(soh.OrderDate)

ORDER BY
    TotalRevenue DESC;


    USE AdventureWorks2025;
GO

-- Q2: Top 10 Customers by Lifetime Spend
-- Business question:
-- Who are the ten highest-value customers based on lifetime spending?

SELECT TOP 10
    c.CustomerID,

    COALESCE(
        CONCAT(p.FirstName, ' ', p.LastName),
        s.Name,
        'Unknown Customer'
    ) AS CustomerName,

    ROUND(SUM(soh.TotalDue), 2) AS TotalSpend,

    COUNT(DISTINCT soh.SalesOrderID) AS OrderCount,

    MIN(soh.OrderDate) AS FirstOrderDate,

    MAX(soh.OrderDate) AS LastOrderDate

FROM Sales.Customer AS c

INNER JOIN Sales.SalesOrderHeader AS soh
    ON c.CustomerID = soh.CustomerID

LEFT JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID

LEFT JOIN Sales.Store AS s
    ON c.StoreID = s.BusinessEntityID

GROUP BY
    c.CustomerID,
    p.FirstName,
    p.LastName,
    s.Name

ORDER BY
    TotalSpend DESC;

    USE AdventureWorks2025;
GO

-- Q3: Monthly Sales Trend with Average Order Value
-- Business question:
-- How are revenue, order volume and average order value changing month by month?

SELECT
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,

    ROUND(SUM(TotalDue), 2) AS TotalRevenue,

    COUNT(SalesOrderID) AS OrderCount,

    ROUND(
        SUM(TotalDue) / NULLIF(COUNT(SalesOrderID), 0),
        2
    ) AS AvgOrderValue

FROM Sales.SalesOrderHeader

GROUP BY
    YEAR(OrderDate),
    MONTH(OrderDate)

ORDER BY
    OrderYear,
    OrderMonth;

    USE AdventureWorks2025;
GO

-- Q4: Running Cumulative Revenue Within Each Year
-- Business question:
-- What is the year-to-date cumulative revenue for each month?

WITH MonthlySales AS
(
    SELECT
        YEAR(OrderDate) AS OrderYear,
        MONTH(OrderDate) AS OrderMonth,
        SUM(TotalDue) AS MonthlyRevenue
    FROM Sales.SalesOrderHeader
    GROUP BY
        YEAR(OrderDate),
        MONTH(OrderDate)
)

SELECT
    OrderYear,
    OrderMonth,
    ROUND(MonthlyRevenue, 2) AS MonthlyRevenue,

    ROUND(
        SUM(MonthlyRevenue) OVER (
            PARTITION BY OrderYear
            ORDER BY OrderMonth
            ROWS UNBOUNDED PRECEDING
        ),
        2
    ) AS RunningYearTotal

FROM MonthlySales

ORDER BY
    OrderYear,
    OrderMonth;

    USE AdventureWorks2025;
GO

-- Q5: Top 3 Products by Revenue in Each Territory
-- Business question:
-- What are the three highest-revenue products in each sales territory?

WITH ProductRevenue AS
(
    SELECT
        st.Name AS TerritoryName,
        p.Name AS ProductName,
        SUM(sod.LineTotal) AS Revenue
    FROM Sales.SalesOrderDetail AS sod

    INNER JOIN Sales.SalesOrderHeader AS soh
        ON sod.SalesOrderID = soh.SalesOrderID

    INNER JOIN Sales.SalesTerritory AS st
        ON soh.TerritoryID = st.TerritoryID

    INNER JOIN Production.Product AS p
        ON sod.ProductID = p.ProductID

    GROUP BY
        st.Name,
        p.Name
),

RankedProducts AS
(
    SELECT
        TerritoryName,
        ProductName,
        Revenue,

        ROW_NUMBER() OVER (
            PARTITION BY TerritoryName
            ORDER BY Revenue DESC
        ) AS RankInTerritory

    FROM ProductRevenue
)

SELECT
    TerritoryName,
    ProductName,
    ROUND(Revenue, 2) AS Revenue,
    RankInTerritory

FROM RankedProducts

WHERE RankInTerritory <= 3

ORDER BY
    TerritoryName,
    RankInTerritory;

    USE AdventureWorks2025;
GO

-- Q6: Year-over-Year Revenue Growth by Territory
-- Business question:
-- How has each territory's revenue changed compared with the previous year?

WITH TerritoryYearRevenue AS
(
    SELECT
        st.Name AS TerritoryName,
        YEAR(soh.OrderDate) AS OrderYear,
        SUM(soh.TotalDue) AS Revenue
    FROM Sales.SalesOrderHeader AS soh

    INNER JOIN Sales.SalesTerritory AS st
        ON soh.TerritoryID = st.TerritoryID

    GROUP BY
        st.Name,
        YEAR(soh.OrderDate)
),

RevenueWithPreviousYear AS
(
    SELECT
        TerritoryName,
        OrderYear,
        Revenue,

        LAG(Revenue) OVER (
            PARTITION BY TerritoryName
            ORDER BY OrderYear
        ) AS PrevYearRevenue

    FROM TerritoryYearRevenue
)

SELECT
    TerritoryName,
    OrderYear,
    ROUND(Revenue, 2) AS Revenue,
    ROUND(PrevYearRevenue, 2) AS PrevYearRevenue,

    ROUND(
        ((Revenue - PrevYearRevenue)
        / NULLIF(PrevYearRevenue, 0)) * 100,
        2
    ) AS YoYGrowthPct

FROM RevenueWithPreviousYear

ORDER BY
    TerritoryName,
    OrderYear;

    USE AdventureWorks2025;
GO

-- Q7: Salesperson Performance Against Quota
-- Business question:
-- Which salespeople are performing strongest, and who is above or below quota?

SELECT
    CONCAT(p.FirstName, ' ', p.LastName) AS SalesPersonName,

    ROUND(sp.SalesYTD, 2) AS SalesYTD,

    ROUND(sp.SalesQuota, 2) AS SalesQuota,

    ROUND(
        (sp.SalesYTD / NULLIF(sp.SalesQuota, 0)) * 100,
        2
    ) AS AttainmentPct,

    RANK() OVER (
        ORDER BY sp.SalesYTD DESC
    ) AS RankBySales

FROM Sales.SalesPerson AS sp

INNER JOIN Person.Person AS p
    ON sp.BusinessEntityID = p.BusinessEntityID

ORDER BY
    RankBySales;

    USE AdventureWorks2025;
GO

-- Q8: ABC (Pareto) Analysis of Products
-- Business question:
-- Which products contribute most to overall revenue?

WITH ProductRevenue AS
(
    SELECT
        p.ProductID,
        p.Name AS ProductName,
        SUM(sod.LineTotal) AS Revenue
    FROM Sales.SalesOrderDetail AS sod

    INNER JOIN Production.Product AS p
        ON sod.ProductID = p.ProductID

    GROUP BY
        p.ProductID,
        p.Name
),

CumulativeRevenue AS
(
    SELECT
        ProductID,
        ProductName,
        Revenue,

        SUM(Revenue) OVER (
            ORDER BY Revenue DESC
            ROWS UNBOUNDED PRECEDING
        ) AS RunningRevenue,

        SUM(Revenue) OVER () AS TotalRevenue

    FROM ProductRevenue
),

ABCAnalysis AS
(
    SELECT
        ProductName,
        Revenue,

        (RunningRevenue / NULLIF(TotalRevenue, 0)) * 100
            AS CumulativeRevenuePct

    FROM CumulativeRevenue
)

SELECT
    ProductName,

    ROUND(Revenue, 2) AS Revenue,

    ROUND(CumulativeRevenuePct, 2)
        AS CumulativeRevenuePct,

    CASE
        WHEN CumulativeRevenuePct <= 80 THEN 'A'
        WHEN CumulativeRevenuePct <= 95 THEN 'B'
        ELSE 'C'
    END AS ABCClass

FROM ABCAnalysis

ORDER BY
    Revenue DESC;

    USE AdventureWorks2025;
GO

-- Q9: RFM Customer Segmentation
-- Business question:
-- How can customers be segmented based on recency,
-- purchase frequency and monetary value?

WITH ReferenceDate AS
(
    SELECT MAX(OrderDate) AS MaxOrderDate
    FROM Sales.SalesOrderHeader
),

CustomerRFM AS
(
    SELECT
        soh.CustomerID,

        DATEDIFF(
            DAY,
            MAX(soh.OrderDate),
            r.MaxOrderDate
        ) AS Recency,

        COUNT(DISTINCT soh.SalesOrderID) AS Frequency,

        SUM(soh.TotalDue) AS Monetary

    FROM Sales.SalesOrderHeader AS soh

    CROSS JOIN ReferenceDate AS r

    GROUP BY
        soh.CustomerID,
        r.MaxOrderDate
),

RFMScores AS
(
    SELECT
        CustomerID,
        Recency,
        Frequency,
        Monetary,

        NTILE(4) OVER (
            ORDER BY Recency DESC
        ) AS RScore,

        NTILE(4) OVER (
            ORDER BY Frequency ASC
        ) AS FScore,

        NTILE(4) OVER (
            ORDER BY Monetary ASC
        ) AS MScore

    FROM CustomerRFM
)

SELECT
    CustomerID,
    Recency,
    Frequency,
    ROUND(Monetary, 2) AS Monetary,
    RScore,
    FScore,
    MScore,

    CASE
        WHEN RScore >= 3
             AND FScore >= 3
             AND MScore >= 3
            THEN 'Champions'

        WHEN FScore >= 3
             AND MScore >= 3
            THEN 'Loyal'

        WHEN RScore <= 2
             AND FScore >= 3
            THEN 'At Risk'

        WHEN RScore = 1
             AND FScore <= 2
            THEN 'Lost'

        ELSE 'Potential'
    END AS Segment

FROM RFMScores

ORDER BY
    RScore DESC,
    FScore DESC,
    MScore DESC;

    USE AdventureWorks2025;
GO

USE AdventureWorks2025;
GO

USE AdventureWorks2025;
GO

-- Q10: Employee Reporting Hierarchy
-- Business question:
-- What is the full reporting chain and organisational level
-- for every employee?

WITH EmployeeHierarchy AS
(
    -- Anchor: top-level employee
    SELECT
        e.BusinessEntityID AS EmployeeID,
        CONCAT(p.FirstName, ' ', p.LastName) AS EmployeeName,

        CAST(NULL AS INT) AS ManagerID,
        CAST(NULL AS NVARCHAR(200)) AS ManagerName,

        e.OrganizationNode,
        0 AS OrgLevel,

        CAST(
            CONCAT(p.FirstName, ' ', p.LastName)
            AS NVARCHAR(MAX)
        ) AS ReportingChain

    FROM HumanResources.Employee AS e

    INNER JOIN Person.Person AS p
        ON e.BusinessEntityID = p.BusinessEntityID

    WHERE e.OrganizationLevel IS NULL


    UNION ALL


    SELECT
        e.BusinessEntityID AS EmployeeID,
        CONCAT(p.FirstName, ' ', p.LastName) AS EmployeeName,

        h.EmployeeID AS ManagerID,
        CAST(h.EmployeeName AS NVARCHAR(200)) AS ManagerName,

        e.OrganizationNode,
        h.OrgLevel + 1 AS OrgLevel,

        CAST(
            h.ReportingChain + ' -> ' +
            CONCAT(p.FirstName, ' ', p.LastName)
            AS NVARCHAR(MAX)
        ) AS ReportingChain

    FROM HumanResources.Employee AS e

    INNER JOIN Person.Person AS p
        ON e.BusinessEntityID = p.BusinessEntityID

    INNER JOIN EmployeeHierarchy AS h
        ON
        (
            -- Special case:
            -- employees at level 1 report to the top employee
            h.OrgLevel = 0
            AND e.OrganizationLevel = 1
        )
        OR
        (
            -- All subsequent levels follow hierarchyid normally
            h.OrgLevel > 0
            AND e.OrganizationNode.GetAncestor(1)
                = h.OrganizationNode
        )
)

SELECT
    EmployeeID,
    EmployeeName,
    ManagerID,
    ManagerName,
    OrgLevel,
    ReportingChain

FROM EmployeeHierarchy

ORDER BY
    OrgLevel,
    ManagerID,
    EmployeeID

OPTION (MAXRECURSION 100);
