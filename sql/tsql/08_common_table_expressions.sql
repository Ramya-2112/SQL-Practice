-- *** Common Table Expressions (CTEs) ***
/* Table of Contents:
     1. NON-RECURSIVE CTE
     2. RECURSIVE CTE | GENERATE SEQUENCE
     3. RECURSIVE CTE | BUILD HIERARCHY */
---------------------------------------------------------------------------------------------------------------------------------------
-- *** NON-RECURSIVE CTE ***
-- *** Standalone CTE ***

-- STEP 1. find the total sales per customer
with CTE_Total_Sales as(
select
    customerid,
    sum(sales)Total_sales
from sales.orders
group by customerid)

-- step 2.find the last order date for each customer
-- *** multiple satndalone cte ***
, CTE_Last_Order as
(select
    max(orderdate) last_order,
    customerid
from sales.orders
group by customerid)
-- step 3. rank customers based on total sales per customer 
-- *** nested cte ***
, CTE_Customer_Rank as(
select
    customerid,
    Total_sales,
    Rank()over(order by Total_sales) customer_rank
    from CTE_Total_Sales)
--  step 4. segment the customers based on their total sales
, CTE_Customer_segments as(
select 
    customerid,
    Total_sales,
    case when Total_sales> 100 then 'High'
         when Total_sales>80 then 'Medium'
         else'Low' End as segmented_row
from CTE_Total_Sales 
)

-- Main Query
select
    c.*,
    cte.Total_sales,
    clo.last_order,
    ccr.customer_rank,
    ccs.segmented_row
from sales.customers c
left join CTE_Total_Sales cte
on c.customerid=cte.customerid
left join CTE_Last_Order clo
on c.customerid=clo.customerid
left join CTE_Customer_Rank ccr
on c.customerid=ccr.customerid
left join CTE_Customer_segments ccs
on c.customerid=ccs.customerid;
--------------------------------------------------------------------------------------------------------------------------------------
-- *** RECURSIVE CTE *** 
-- GENERATE SEQUENCE
-- 2. Generate a sequence of numbers from 1 to 20.
with series as(
    select
    1 My_number
Union all
    select 
    My_number+1
from series
where My_number<20
)
select
    *
from series
option (maxrecursion 21);
-- 3.Generate a sequence of numbers from 1 to 1000.
with sequencial as(
    select 
    2 Number 
union all
select
    Number+2
from sequencial
where Number<1000
    )
select
    *
from sequencial
option (maxrecursion 1001)
-------------------------------------------------------------------------------------------------------------------------------------
-- RECURSIVE CTE | BUILD HIERARCHY
/* 4. Build the employee hierarchy by displaying each employee's level within the organization.
   - Anchor Query: Select employees with no manager.
   - Recursive Query: Select subordinates and increment the level.*/
with CTE_Hierarchy as(
    select
    employeeid,
    firstname,
    lastname,
    managerid,
    1 as level
from sales.employees
where managerid is null
union all
    select
    e.employeeid,
    e.firstname,
    e.lastname,
    e.managerid,
    level + 1
from sales.employees as e
inner join CTE_Hierarchy as h
on e.ManagerID= h.EmployeeID)
select 
    *
from CTE_Hierarchy

