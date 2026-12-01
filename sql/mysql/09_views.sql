-- ***  SQL Views ***
/* Table of Contents:
     1. Create, Drop, Modify View
     2. USE CASE - HIDE COMPLEXITY
     3. USE CASE - DATA SECURITY
===================================================================================================================================*/
-- *** CREATE, DROP, MODIFY VIEW ***
/*1.  Create a view that summarizes monthly sales by aggregating:
     - OrderMonth (truncated to month)
     - TotalSales, TotalOrders, and TotalQuantities.*/
     use salesdb;
with CTE_Monthly_sales as
(select 
    date_format(orderdate,'%Y-%m')months,
    sum(sales)total_sales
from orders
group by date_format(orderdate,'%Y-%m'))
select
    *,
    sum(total_sales)over(order by months)as Running_total
from CTE_Monthly_sales;
--  2. creating a view form the above query
create view v_Monthly_sales as
(select 
    date_format(orderdate,'%Y-%m')months,
    sum(sales)total_sales
from orders
group by date_format(orderdate,'%Y-%m'));
-- 3. Query the View
SELECT * FROM v_Monthly_sales;
-- 4. Drop View if it exists
    DROP VIEW v_Monthly_sales;
---------------------------------------------------------------------------------------------------------------------------------
-- *** VIEW USE CASE ***| HIDE COMPLEXITY
 /* 5. Create a view that combines details from Orders, Products, Customers, and Employees.
   This view abstracts the complexity of multiple table joins.*/
   -- use concat instead of + operator
create view V_Order_Info as
(select
    o.orderid,
    o.orderdate,
    coalesce(c.firstname,' ')+ ' '+ coalesce(c.lastname,' ') as customer_name,
    c.country,
    p.product,
    p.price,
    o.Quantity,
    o.sales,
    coalesce(e.firstname,' ')+ ' '+ coalesce(e.lastname,' ') as Employee_name,
    e.Department
from orders as o
left join customers as c
on o.CustomerID=c.CustomerID
left join employees as e
on o.SalesPersonID=e.EmployeeID
left join Products as p
on o.ProductID=p.ProductID);

select * from V_Order_Info;
-------------------------------------------------------------------------------------------------------------------------------
 -- *** VIEW USE CASE *** | DATA SECURITY
/* Create a view for the EU Sales Team that combines details from all tables,
   but excludes data related to the USA.*/
   CREATE VIEW V_Order_Details_EU AS
(
    SELECT 
        o.OrderID,
        o.OrderDate,
        p.Product,
        p.Category,
        concat(COALESCE(c.FirstName, '') ,' ' ,COALESCE(c.LastName, '')) AS CustomerName,
        c.Country AS CustomerCountry,
        concat(COALESCE(e.FirstName, '') , ' ' , COALESCE(e.LastName, '')) AS SalesName,
        e.Department,
        o.Sales,
        o.Quantity
    FROM Orders AS o
    LEFT JOIN Products AS p ON p.ProductID = o.ProductID
    LEFT JOIN Customers AS c ON c.CustomerID = o.CustomerID
    LEFT JOIN Employees AS e ON e.EmployeeID = o.SalesPersonID
    WHERE c.Country != 'USA'
);
select * from V_Order_Details_EU;
