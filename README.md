# Adventure Works – SQL Server Business Analysis

## Project Overview

This project demonstrates SQL Server business analysis using the AdventureWorks2025 database and T-SQL.

The analysis focuses on sales performance, customer behaviour, product performance, territory trends, salesperson performance and organisational hierarchy.

The project contains ten analytical SQL questions covering aggregation, joins, window functions, ranking, year-over-year analysis, ABC/Pareto analysis, RFM customer segmentation and recursive queries.

## Tools & Technologies

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- T-SQL
- AdventureWorks2025 database
- Common Table Expressions (CTEs)
- Window Functions
- Recursive CTEs

## Analysis Questions

### Q1 – Revenue by Product Category and Subcategory

**Business question:**  
Which product lines generated the most revenue in 2024?

The query joins sales transactions with products, subcategories and categories to calculate total revenue and order count by product category and subcategory.

**Techniques used:**
- Multiple table joins
- Aggregation
- `SUM()`
- `COUNT(DISTINCT)`
- `GROUP BY`
- Date filtering

---

### Q2 – Top 10 Customers by Lifetime Spend

**Business question:**  
Who are the ten highest-value customers based on lifetime spending?

The query calculates customer lifetime spend, number of orders, first order date and most recent order date.

**Techniques used:**
- Customer and sales joins
- `COALESCE()`
- `CONCAT()`
- Aggregation
- `TOP 10`
- Date aggregation

---

### Q3 – Monthly Sales Trend with Average Order Value

**Business question:**  
How are revenue, order volume and average order value changing month by month?

The query produces monthly revenue, order count and average order value across the available sales history.

**Techniques used:**
- Date functions
- Aggregation
- `NULLIF()`
- Average order value calculation
- Monthly grouping

---

### Q4 – Running Cumulative Revenue Within Each Year

**Business question:**  
What is the year-to-date cumulative revenue for each month?

A Common Table Expression first calculates monthly revenue. A window function then calculates the cumulative revenue within each year.

**Techniques used:**
- CTE
- Window functions
- `SUM() OVER()`
- `PARTITION BY`
- `ORDER BY`
- Running totals

---

### Q5 – Top 3 Products by Revenue in Each Territory

**Business question:**  
What are the three highest-revenue products in each sales territory?

The query calculates product revenue by territory and ranks products within each territory.

**Techniques used:**
- CTEs
- `ROW_NUMBER()`
- `PARTITION BY`
- Ranking
- Multiple joins
- Aggregation

---

### Q6 – Year-over-Year Revenue Growth by Territory

**Business question:**  
How has each territory's revenue changed compared with the previous year?

The query compares annual territory revenue with the previous year's revenue and calculates the percentage change.

**Techniques used:**
- CTEs
- `LAG()`
- Window functions
- Year-based aggregation
- Percentage calculations
- `NULLIF()`

---

### Q7 – Salesperson Performance Against Quota

**Business question:**  
Which salespeople are performing strongest, and who is above or below quota?

The query compares salesperson year-to-date sales with their sales quota and calculates quota attainment percentage.

**Techniques used:**
- Table joins
- Calculated metrics
- `RANK()`
- Percentage calculations
- `NULLIF()`

---

### Q8 – ABC (Pareto) Analysis of Products

**Business question:**  
Which products contribute most to overall revenue?

The query calculates cumulative product revenue and assigns products to A, B or C classes based on cumulative revenue contribution.

**Classification:**

- **A:** cumulative revenue up to 80%
- **B:** cumulative revenue up to 95%
- **C:** remaining products

**Techniques used:**
- Multiple CTEs
- Window functions
- Running totals
- Pareto analysis
- `CASE` expressions

---

### Q9 – RFM Customer Segmentation

**Business question:**  
How can customers be segmented based on recency, purchase frequency and monetary value?

Customers are evaluated using:

- **Recency** – how recently the customer purchased
- **Frequency** – number of orders
- **Monetary** – total customer spend

Customers are then assigned RFM scores and classified into segments including Champions, Loyal, At Risk, Lost and Potential.

**Techniques used:**
- CTEs
- `DATEDIFF()`
- `NTILE()`
- Window functions
- Customer segmentation
- `CASE` expressions

---

### Q10 – Employee Reporting Hierarchy

**Business question:**  
What is the full reporting chain and organisational level for every employee?

A recursive Common Table Expression is used to traverse the employee hierarchy and construct each employee's reporting chain.

**Techniques used:**
- Recursive CTE
- `UNION ALL`
- `hierarchyid`
- Recursive joins
- `MAXRECURSION`
- Reporting-chain construction

## SQL Techniques Demonstrated

This project demonstrates practical use of:

- `SELECT`
- `WHERE`
- `GROUP BY`
- `ORDER BY`
- `JOIN`
- `LEFT JOIN`
- `INNER JOIN`
- Common Table Expressions (CTEs)
- Window functions
- `ROW_NUMBER()`
- `RANK()`
- `LAG()`
- `NTILE()`
- Running totals
- Recursive CTEs
- `CASE`
- `COALESCE()`
- `NULLIF()`
- Date functions
- Aggregation
- Customer segmentation
- Pareto / ABC analysis

## Repository Structure

```text
adventureworks-sql-analysis/
│
├── README.md
│
└── adventureworks_queries.sql
