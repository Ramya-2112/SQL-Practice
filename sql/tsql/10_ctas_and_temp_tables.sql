-- *** CTAS (Create Table as Select) ***
--  *** Temp tables
-- 1. creating a CTAS
select
	datename(month,orderdate)Months,
	count(orderid)total_orders
into sales.MM
from sales.orders
group by datename(month,orderdate);
-- 2. drop the table you created
drop table sales.MM;
------------------------------------------------------------------------------------------------------------------------------------
-- *** Temporary Table ***
-- Step 1: Create Temporary Table (#Orders)
SELECT
    *
INTO #Orders
FROM Sales.Orders;
-- Step 2: Clean Data in Temporary Table
DELETE FROM #Orders
WHERE OrderStatus = 'Delivered';
-- Step 3: Load Cleaned Data into Permanent Table (Sales.OrdersTest)
SELECT
    *
INTO Sales.OrdersTest
FROM #Orders;

select *  from sales.orderstest;
---------------------------------------------------------------------------------------------------------------------------------------------
