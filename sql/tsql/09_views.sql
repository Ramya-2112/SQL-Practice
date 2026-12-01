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
with CTE_Monthly_sales as
(select 
    datetrunc(month,orderdate)months,
    sum(sales)total_sales
from sales.orders
group by datetrunc(month,orderdate))
select
    *,
    sum(total_sales)over(order by months)as Running_total
from CTE_Monthly_sales;
--  2. creating a view form the above query
create view sales.v_Monthly_sales as
(select 
    datetrunc(month,orderdate)months,
    sum(sales)total_sales
from sales.orders
group by datetrunc(month,orderdate));
-- 3. Query the View
SELECT * FROM sales.v_Monthly_sales;
-- 4. Drop View if it exists
IF OBJECT_ID('V_Monthly_sales', 'V') IS NOT NULL
    DROP VIEW v_Monthly_sales;
---------------------------------------------------------------------------------------------------------------------------------
-- *** VIEW USE CASE ***| HIDE COMPLEXITY
 /* 5. Create a view that combines details from Orders, Products, Customers, and Employees.
   This view abstracts the complexity of multiple table joins.*/
create view Sales.V_Order_Info as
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
from sales.orders as o
left join sales.customers as c
on o.CustomerID=c.CustomerID
left join sales.employees as e
on o.SalesPersonID=e.EmployeeID
left join sales.Products as p
on o.ProductID=p.ProductID);

select * from Sales.V_Order_Info;
-------------------------------------------------------------------------------------------------------------------------------
 -- *** VIEW USE CASE *** | DATA SECURITY
/* Create a view for the EU Sales Team that combines details from all tables,
   but excludes data related to the USA.*/
   CREATE VIEW Sales.V_Order_Details_EU AS
(
    SELECT 
        o.OrderID,
        o.OrderDate,
        p.Product,
        p.Category,
        COALESCE(c.FirstName, '') + ' ' + COALESCE(c.LastName, '') AS CustomerName,
        c.Country AS CustomerCountry,
        COALESCE(e.FirstName, '') + ' ' + COALESCE(e.LastName, '') AS SalesName,
        e.Department,
        o.Sales,
        o.Quantity
    FROM Sales.Orders AS o
    LEFT JOIN Sales.Products AS p ON p.ProductID = o.ProductID
    LEFT JOIN Sales.Customers AS c ON c.CustomerID = o.CustomerID
    LEFT JOIN Sales.Employees AS e ON e.EmployeeID = o.SalesPersonID
    WHERE c.Country != 'USA'
);
select * from Sales.V_Order_Details_EU;
