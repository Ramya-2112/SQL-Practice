-- *** CTAS (Create Table as Select) ***
--  *** Temp tables
use salesdb;
-- 1. creating a CTAS
create table MM as(
select
	monthname(orderdate)Months,
	count(orderid)total_orders
from orders
group by monthname(orderdate));
-- 2. drop the table you created	
drop table MM;
------------------------------------------------------------------------------------------------------------------------------------
-- *** Temporary Table ***
-- Step 1: Create Temporary Table (#Orders)
create temporary table hg(
SELECT
    *
FROM Orders);
show tables;
select * from hg;
-- Step 2: Clean Data in Temporary Table
DELETE FROM hg
WHERE OrderStatus = 'Delivered';
-- Step 3: Load Cleaned Data into Permanent Table (Sales.OrdersTest)
create table ordertest as(
SELECT
    *
FROM hg);

select *  from ordertest;
-- ---------------------------------------------------------------------------------------------------------------------------------------------
