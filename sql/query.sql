CREATE DATABASE retail
USE retail

--  Verify load
SELECT COUNT(*) AS total_rows FROM store

--  Preview data
SELECT TOP 5 * FROM store

-- Fixing discount column
ALTER TABLE store
ADD discount_fixed FLOAT

UPDATE store
SET discount_fixed = (DATEPART(HOUR, discount) * 60 + DATEPART(MINUTE, discount)) / 100.0

SELECT TOP 5 discount, discount_fixed FROM store

--  Column names and types
SELECT COLUMN_NAME, DATA_TYPE 
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'store'

--  Distinct values in key columns
SELECT DISTINCT region FROM store
SELECT DISTINCT ship_mode FROM store
SELECT DISTINCT category_of_goods FROM store

/* 1.Total sales, total profit, and average discount across all orders */
SELECT	
	SUM(profit) AS total_profit,
	AVG(discount_fixed) AS avg_discount,
	SUM(sales) AS total_sales
FROM store

/* 2.Count of orders per region, sorted highest to lowest */
SELECT region,COUNT(order_id) AS count_orders
FROM store 
GROUP BY region 
ORDER BY COUNT(order_id) DESC

/* 3.Top 10 most profitable orders */
SELECT TOP 10 category_of_goods,profit 
FROM store 
ORDER BY profit DESC

/* 4.Total orders placed each year */
SELECT COUNT(order_id) AS order_count, YEAR(sales_date) AS year
FROM store 
GROUP BY YEAR(sales_date)  
ORDER BY YEAR(sales_date)

/* 5.Mean profit per category, sorted highest to lowest */
SELECT AVG(profit) AS mean_profit,category_of_goods
FROM store
GROUP BY category_of_goods 
ORDER BY AVG(profit) DESC

/* 6.Top 5 states by total sales */
SELECT TOP 5 state, SUM(sales) AS total_sales
FROM store
GROUP BY state
ORDER BY SUM(sales) DESC 

/* 7.What percentage of total profit does each region contribute? */
SELECT 
	region,
	SUM(profit) AS total_profit,
	SUM(profit)*100/(SELECT SUM(profit) FROM store) AS pct_of_total
FROM store 
GROUP BY region

/* 8. Count of orders where profit is below the overall average profit */
SELECT 
	COUNT(order_id) AS total_orders
FROM store 
WHERE
	profit < (SELECT AVG(profit) FROM store)  

/* 9.Rank regions by total profit */
WITH ranked_regions AS(
	SELECT 
		SUM(profit) AS total_profit,
		region,
		DENSE_RANK() OVER(ORDER BY SUM(profit) DESC) as rnk
	FROM store 
	GROUP BY region
)

SELECT * FROM ranked_regions
WHERE rnk<=10

/* 10.Running total of sales ordered by order_date */
WITH running_total_table AS(
	SELECT 
		order_date,
		SUM(sales) AS total_sum,
		SUM(SUM(sales)) OVER(ORDER BY order_date) AS running_total
	FROM store
	GROUP BY order_date
)
SELECT * FROM running_total_table
ORDER BY order_date 

/* 11.For each category, find the sub_category with highest mean profit */
WITH profit_table AS(
SELECT 
	category_of_goods,
	sub_category,
	AVG(profit) AS mean_profit,
	RANK() OVER(PARTITION BY category_of_goods ORDER BY AVG(profit) DESC) AS rnk
FROM store
GROUP BY category_of_goods,sub_category
)
SELECT * FROM profit_table
WHERE rnk=1

/* 12. Top 3 most profitable orders per region */
WITH profitable_regions AS(
	SELECT 
		order_id,
		category_of_goods,
		sub_category,
		region,
		RANK() OVER(PARTITION BY region ORDER BY profit DESC) as rnk
		FROM store
)
SELECT * FROM profitable_regions
WHERE rnk<=3