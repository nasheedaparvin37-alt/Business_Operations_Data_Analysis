
use project;
drop table if exists business_analysis;
create table business_analysis(Order_ID varchar(255),
	                           Customer_ID varchar(255),
	                           Order_Date date,
							   Region char(255),	
                               Product_Category char(255),
                               Customer_Segment char(255),
							   Quantity int,
	                           Unit_Price int,
							   Discount_Rate int,
							   Revenue int,
							   Cost	int,
							   Profit int,
                               Payment_Method char(255)
);

# DATA CLEANING

select * from business_analysis
 where
     Order_ID is null
     or
     Customer_ID is null
     or
     Order_Date is null
     or 
     Region is null
     or
     Product_Category is null
     or
     Customer_Segment is null
     or
     Quantity is null
     or
     Unit_Price is null
     or 
     Discount_Rate is null
     or
     Revenue is null
     or
     Cost is null
     or
     Profit is null
     or
     Payment_Method is null;	
     
# DATA EXPLORATION

# What columns exist in the table?
describe business_analysis;

#--How many total records are in the dataset?
select count(*) as Total_records
from business_analysis;

#--How many unique orders are there?
select count(distinct order_id) as Total_orders
from business_analysis;

#--How many unique customers are there?
select count(distinct Customer_ID) as Total_customers
from business_analysis;

#--How many product categories are there?
select count(distinct Product_Category) as Total_categories
from business_analysis;

#--How many unique products are there?
select count(distinct Product_Category) as Total_products
from business_analysis;

#--What regions are included?
select distinct region 
from business_analysis
order by region;

#--What customer segments exist?
select distinct Customer_Segment
from business_analysis
order by Customer_Segment;

#--What is the date range of the dataset?
select min(Order_Date) as Earliest_order,
	   max(Order_Date) as Latest_order
from business_analysis;

#--What is the total revenue and total profit?
select sum(Revenue) as Total_revenue,
	   sum(profit) as Total_profit
from business_analysis;

#--Are there any loss_making(negative profit) orders?
select count(*) as Negative_profit_orders
from business_analysis
where Profit < 0;

# QUESTIONS AND ANSWERS

# Q1.What is the Total Sales and Total Profit?
SELECT
	SUM(Revenue) as Total_Sales,
	SUM(Profit) as Total_Profit
from  business_analysis;
#Ans: The Total Sales is 11952419.479999967 and Total profit is 4189497.6799999876

# Q2.Which Region Generates the Highest Sales?
SELECT
Region,
SUM(Revenue) AS Total_Sales
FROM business_analysis
GROUP BY Region
ORDER BY Total_Sales DESC;
#ANS:Highest sales produced North Region is 3038232.150000004

# Q3.What are the top 5 customers by total sales?
SELECT
     Customer_ID,
     SUM(Revenue) as Total_Sales
FROM business_analysis
GROUP BY Customer_ID 
ORDER BY Total_Sales DESC
LIMIT 5;    
#Ans:Retrieves the top five customers based on total revenue generated.

# Q4.What are the total sales by product category?
SELECT 
     Revenue,
     SUM(Revenue) AS Product_Category
FROM business_analysis
GROUP BY Revenue
ORDER BY Product_Category DESC;
#Ans:Displays total revenue grouped by revenue values in descending order.

# Q5.What is the monthly sales trend?
SELECT
DATE_FORMAT(Order_Date,'%Y-%m') AS MONTH,
SUM(Revenue) AS MONTHLY_SALES
FROM business_analysis
GROUP BY MONTH
ORDER BY MONTH;
#Ans:Shows total sales for each month in order.

# Q6.What are the top 3 best-selling products by quantity?
SELECT 
     Product_Category,
     SUM(Quantity) AS Total_Quantity
     FROM business_analysis
     GROUP BY Product_Category
     ORDER BY Total_Quantity DESC
     LIMIT 3;
#Ans:Retrieves the top three products based on total quantity generated.

#Q7.What is the Average order value?
SELECT
     SUM(Revenue) / COUNT(DISTINCT Order_ID) AS Avg_Order_Value
FROM business_analysis;
#Ans:Displays the average revenue per order(1195.2419479999967).

# Q8.What is the Customer Purchase Frequency?
SELECT
     Customer_Segment,
     COUNT(DISTINCT Order_ID) AS Total_Orders
FROM business_analysis
GROUP BY Customer_Segment
ORDER BY Total_Orders DESC;
#Ans:Home Office Segment has the highest number of orders(3389).

# Q9.What is the Profit Margin by Category?
SELECT 
	Product_Category,
    (SUM(Profit) / SUM(Revenue)) * 100 AS Profit_Margin_Percentage
FROM business_analysis
GROUP BY Product_Category
ORDER BY Profit_Margin_Percentage DESC;
#Ans:Home & Kitchen has the highest profit margin = 35.465837104345596

# Q10.What is the Sales Contribution Percentage by Region?
SELECT
     Region,
     SUM(Revenue) AS Regional_Sales,
     (SUM(Revenue) / (SELECT SUM(Revenue) FROM business_analysis)) * 100 AS Contribution_Percentage
FROM business_analysis
GROUP BY Region;
#Ans:North region has the highest sales contribution is 25.419390233783968

# Q11.What is the Year-over-Year Sales Growth?
SELECT
     YEAR(Order_Date) AS Year,
     SUM(Revenue) AS Total_Sales
     FROM business_analysis
     GROUP BY year
     ORDER BY Year;
#Ans:Displays the total sales for each year based on the order date.

# Q12.What are the customers with repeat purchases?
SELECT
     Customer_ID,
     COUNT(DISTINCT Order_ID) AS Order_Count
FROM business_analysis
Group BY Customer_ID
HAVING Order_Count > 1;
#Ans:Shows customers with repeat purchases by counting  their distinct orders greater than one.

# Q13.What are the products whose sales are above the average sales?
SELECT Product_Category,SUM(Revenue) AS Total_Sales
FROM business_analysis
GROUP BY Product_Category
HAVING SUM(Revenue) > (
      SELECT AVG(Total_Sales)
      FROM (
           SELECT SUM(Revenue) AS Total_Sales
           FROM business_analysis
           GROUP BY Product_Category
	  ) t
);
#Ans:Beauty and Electronics have the highest total sales among all product categories.Beauty is 2427867.1599999988 and Electronics is 2433318.3699999945

# Q14.What is the first order date for each customer?
SELECT
     Customer_ID,
     MIN(Order_Date) AS First_Order_Date
FROM business_analysis
GROUP BY Customer_ID;
#Ans:Shows the first order date for each customer.

# Q15.What are the day-wise sales?
SELECT
	 DAYNAME(Order_Date) AS Day_Name,
	 SUM(Revenue) AS Total_Sales
FROM business_analysis
GROUP BY DAYNAME(Order_Date)
ORDER BY Total_Sales DESC;
# Ans:Total sales for each day of the week,ordered from highest to lowest sales.

# Q16.How many orders were placed?
SELECT
     COUNT(DISTINCT Order_ID) AS Total_Orders
FROM business_analysis;
#Ans:The total number of orders placed by counting distinct order IDs.Total orders(10000).

# Q17.What is the highest single order value?
SELECT
     MAX(Revenue) AS Highest_Order_Value
FROM business_analysis;
#Ans:The Highest order value is 4972.1

# Q18.Identify top 3 products in each region based on sales
SELECT *
FROM (
    SELECT Region,
           Product_Category,
           SUM(Revenue) AS Total_Sales,
           RANK() OVER (PARTITION BY Region ORDER BY SUM(Revenue) DESC) AS rnk
    FROM business_analysis
    GROUP BY Region, Product_Category
) t
WHERE rnk <= 3;
#Ans:The top three product categories in each region based on total sales using ranking.

# Q19.Identify slow-moving products (low sales frequency)
SELECT Product_Category,
       COUNT(Order_ID) AS Sales_Count
FROM business_analysis
GROUP BY Product_Category
ORDER BY Sales_Count ASC;
#Ans:count orders for each product category and shows them from lowest to highest to find low-selling categories.     

# Q20.What is the lifetime value of each customer segment based on total sales?
SELECT Customer_Segment,
       SUM(Revenue) AS Lifetime_Value
FROM business_analysis
GROUP BY Customer_Segment
ORDER BY Lifetime_Value DESC;
#Ans:The total sales for each customer segment and ranks them from highest to lowest.


#--------------------End Of Project-------------------#

