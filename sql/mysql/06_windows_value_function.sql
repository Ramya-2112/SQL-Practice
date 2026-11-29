-- *** Window Value Functions ***
/* Table of Contents:
     1. LEAD
     2. LAG
     3. FIRST_VALUE
     4. LAST_VALUE 
=============================================================================================================================*/
use salesdb;
-- Lead()and lag()
-- access a value from the next row within a window
-- *** Month-over-Month (MOM) ***
-- 1.Analyze the MOM Performance by Finding the Percentage Change in SalesBetween the Current and Previous Months
select *,
    (current_month_sale-previous_month_sales)as MoM_changes,
    round(cast((current_month_sale-previous_month_sales)as float)/previous_month_sales*100 ,1)MoM_percentage
    from
(select
    month(orderdate)ordermonth,
    sum(sales)current_month_sale,
    lag(sum(sales))over(order by month(orderdate)) previous_month_sales
from orders
group by month(orderdate))t;
-----------------------------------------------------------------------------------------------------------------------------------
-- ***Customer Loyalty Analysis*** 
-- 2.Rank Customers Based on the Average Days Between Their Orders
-- do not include the third parameter like t-sql in datediff 
select
    customerid,
    avg(no_of_days)avg_days,
    rank()over(order by  coalesce (avg(no_of_days),9999999))Ranking
from(
select
    customerid,
    orderid,
    orderdate,
    lead(orderdate)over(partition by customerid order by orderdate)previous_orderdate,
    datediff(orderdate,lead(orderdate)over(partition by customerid order by orderdate))no_of_days
from orders)t
group by customerid;
--------------------------------------------------------------------------------------------------------------------------------------
-- *** first and last value ***
/* 3.Find the Lowest and Highest Sales for Each Product,
   and determine the difference between the current Sales and the lowest Sales for each Product.*/
select
   orderid,
   productid,
   sales,
   FIRST_VALUE(sales)over(partition by productid order by sales)lowest_sales,
   LAST_VALUE(sales)over(partition by productid order by sales rows between current row and unbounded following)highest_sales,
   sales- FIRST_VALUE(sales)over(partition by productid order by sales) differeces 
from orders;
------------------------------------------------------------------------------------------------------------------------------------

