--  *** Window ranking function ***
/* Content:
     1. ROW_NUMBER
     2. RANK
     3. DENSE_RANK
     4. NTILE
     5. CUME_DIST  
===============================================================================================================================     */
-- *** Row number ***
-- unique ranking without gaps\skipping and doesnt handle ties
-- 1. rank the orders based on sales from the highest to lowest
select
    orderid,
    sales,
    row_number()over(order by sales desc) ranking
from sales.orders
-- *** Rank() ***
-- It handles ties and leaves gaps in ranking and shared ranking
-- 2. rank the orders based on sales from the highest to lowest
select
    orderid,
    productid,
    sales,
    rank()over(order by sales) rank_of
from sales.orders
-- 3. Rank customers based on thier total sales
select 
	customerid,
	sum(sales) total_sales,
	rank() over(order by sum(sales)desc) as ranking
from sales.orders
group by customerid;
-- *** Dense_Rank() ***
-- handles ties and doesn't leaves any gaps in ranking but shared ranking
-- 4.Dense_rank the orders based on sales from the highest to lowest
select
    orderid,
    productid,
    sales,
    Dense_rank()over(order by sales) Dense_rank_of
from sales.orders
---------------------------------------------------------------------------------------------------------------------------------
-- A. Top-N analysis
-- analysis the top performers to do targeted marketing
-- 5. top highest sales for each products
-- to get filtered data you need to use subquery
select
* from(
select
    productid,
    sales,
    rank()over(partition by productid order by sales desc)ranked
from sales.orders)
t where ranked=1
---------------------------------------------------------------------------------------------------------------------------------
-- B.Bottom- N analysis
-- analyses the underperformance to manage risk
-- 6. lowest 2 customers based on their total sales
-- Top 2 method
select 
    top 2
   customerid,
   sum(sales)total_sales,
   dense_rank()over(order by sum(sales))ranked_customers
from sales.orders
group by customerid
-- subquery method
select * from(
select
   customerid,
   sum(sales)total_sales,
   dense_rank()over(order by sum(sales))ranked_customers
from sales.orders
group by customerid)
t where ranked_customers<=2
----------------------------------------------------------------------------------------------------------------------------------------
-- Generate unique ids
-- helps to assign unique identifier for each row to help paginating
-- 7. assign unique id to the table order's archive
select
    row_number()over(order by orderid, orderdate)unique_id,
    *
from sales.OrdersArchive
--------------------------------------------------------------------------------------------------------------------------------------
-- identify duplicates
-- this helps like data cleansing for more clear output
-- 8. Identify Duplicate Rows in 'Order Archive' and return a clean result without any duplicates
select * from(
select
    *,
    row_number()over(partition by orderid order by creationtime desc) new
from sales.OrdersArchive)
t where new=1
---------------------------------------------------------------------------------------------------------------------------------
-- *** N-Tile ***
-- Divides the rows into a specified number of approximately equal groups (buckets)
-- 9.divide the data into different buckets
select
    orderid,
    sales,
ntile(2)over(order by sales desc)buckets_of_2
from sales.orders
-- 10.segment the data into high medium and low sales
select 
*,
Case When Bullets =1 Then 'High'    
     When Bullets =2 Then 'Medium'
     When Bullets =3 Then 'Low'
End as segmentation
from(
select 
    orderid,
    customerid,
    quantity,
    sales,
    ntile(3)over(order by sales desc) as Bullets
from sales.orders)t
----------------------------------------------------------------------------------------------------------------------------------
-- *** cume_dist() and percent_rank() ***
-- cume_dist calculates distribution of data points
-- percent_rank calculates the relative position of row
-- 11.find the product that fall within the highest 40% of the prices
select
*,
concat(percent_dist*100,'%')percentages
from(
select
    product,
    price,
    cume_dist()over(order by price desc) percent_dist
from sales.products
)t
/*===================================================================================================================================*/





