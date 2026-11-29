-- information schema
-- info about the databases
select
* from
INFORMATION_SCHEMA.COLUMNS
---------------------------------------------------------------------------------------------------------------------------------
--*** Subquery Functions*** 
/*Table of Contents:
     1. SUBQUERY - RESULT TYPES
     2. SUBQUERY - FROM CLAUSE
     3. SUBQUERY - SELECT
     4. SUBQUERY - JOIN CLAUSE
     5. SUBQUERY - COMPARISON OPERATORS 
     6. SUBQUERY - IN OPERATOR
     7. SUBQUERY - ANY OPERATOR
     8. SUBQUERY - CORRELATED 
     9. SUBQUERY - EXISTS OPERATOR
==========================================================================================================================================*/
-- *** Result type ***
-- Scalar Query 
SELECT
    AVG(Sales)
FROM Sales.Orders;
-- Row Query 
SELECT
    CustomerID
FROM Sales.Orders;
-- Table Query 
SELECT
    OrderID,
    OrderDate
FROM Sales.Orders;
------------------------------------------------------------------------------------------------------------------------------------------
-- *** From clause ***
-- 1.Find the products that have a price higher than the average price of all products.
select
    *
from
    (select
        productid,
        price,
        avg(price) over() average_of_all_products
    from sales.products)c
where price>average_of_all_products;
-- 2.Rank Customers based on their total amount of sales.
select
    *,
    rank()over(order by Total_sales desc)ranking
from(
select
    customerid,
    sum(sales)Total_sales
from sales.orders
group by customerid)c;
----------------------------------------------------------------------------------------------------------------------------------------
-- *** select ***
-- 3. Show the product IDs, product names, prices, and the total number of orders.
select 
    productid,
    product,
    price,
    (select count(*)from sales.orders)count_of_orders
from sales.products;
--------------------------------------------------------------------------------------------------------------------------------
-- *** Joins ***
-- 4.Show customer details along with their total sales.
select
    *
from sales.customers c
left join (
select
    customerid,
    sum(sales) Total_sales
from sales.orders
group by customerid) o
on c.customerid=o.customerid;

-- 5. Show all customer details and the total orders of each customer.
select
    c.*,
    o.total_orders
from sales.customers c
left join (
select 
    customerid,
    count(*)total_orders
from sales.orders
group by customerid) as o
on c.customerid=o.customerid;
--------------------------------------------------------------------------------------------------------------------------------------
-- ***  COMPARISON OPERATORS ***
-- 6. Find the products that have a price higher than the average price of all products.
select 
    productid,
    price
from sales.Products
where price>
(select avg(price)from sales.Products);
----------------------------------------------------------------------------------------------------------------------------------
-- *** IN OPERATOR ***
-- 7. Show the details of orders made by customers in Germany.
select
    * 
from sales.orders
where customerid in (
        select 
            customerid
        from sales.customers
        where country='Germany');
-- 8. Show the details of orders made by customers not in Germany
select
    * 
from sales.orders
where customerid not in (
        select 
            customerid
        from sales.customers
        where country='Germany');
--------------------------------------------------------------------------------------------------------------------------------------
-- *** ANY OPERATOR ***
-- 9. Find female employees whose salaries are greater than the salaries of any male employees.
select
*
from sales.employees
where gender='F'
and salary> any
(select
salary
from sales.employees
where gender='M');
-----------------------------------------------------------------------------------------------------------------------------------
-- *** correlated subquery ***
-- 10. Show all customer details and the total orders for each customer using a correlated subquery.
select
*,
(select count(*)from sales.orders o where o.customerid=c.customerid)Total_orders
from sales.customers c;
------------------------------------------------------------------------------------------------------------------------------------
-- *** Exist ***
-- 11.Show the details of orders made by customers in Germany.
select
*
from sales.orders o
where exists(
select
1
from sales.customers c
where country='Germany'
and o.customerid= c.customerid);
-- 12.Show the details of orders made by customers not in Germany.
select
*
from sales.orders o
where not exists(
select
1
from sales.customers c
where country='Germany'
and o.customerid= c.customerid);
----------------------------------------------------------------------------------------------------------------------------------

    
