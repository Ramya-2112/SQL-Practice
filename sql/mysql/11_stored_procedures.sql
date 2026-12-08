 -- use salesdb;
/*Stored Procedure

   Table of Contents:
     1. Basics (Creation and Execution)
     2. Parameters
     3. Multiple Queries
     4. Variables
     5. Control Flow with IF/ELSE
     6. Error Handling with TRY/CATCH */
-----------------------------------------------------------------------------------------------------------------------------------------------
-- Basic Stored Procedure
-- 1. Step:1 write a query
-- for us customers find the total number of customers and the average score
select 
    count(*) Total_no_of_customers,
    avg(score) average_score
from customers
where country='USA';
-- step:2 Turning the query into stored procedure
/Delimiter //
create procedure clients_Details ()
BEGIN
	 select 
		 count(*) Total_no_of_customers,
		 avg(score) average_score
	 from customers
	 where country='USA';
End//
Delimiter ;
-- Step:3 Execute the stored procedure
call  clients_Details ();
  drop procedure if exists clients_Details;
-----------------------------------------------------------------------------------------------------------------------------------------
-- *** Parameters in Stored Procedure ***
-- 1. for german customers find the total number of customers and the average score
-- default value is usa
Delimiter //
create procedure customers_summ (IN p_country varchar(50) 
character set utf8mb4
collate utf8mb4_0900_ai_ci)
Begin
    select 
        count(*) Total_no_of_customers,
        avg(score) average_score
    from customers
    where country= p_country;
End //
Delimiter ;
 call customers_summ('Germany');
drop procedure if exists clients_Detail;
--------------------------------------------------------------------------------------------------------------------------------------------------
-- *** Multiple Queries in Stored Procedure ***
-- step 1: Define the parameter
 Delimiter //
create procedure customers_dummy (in p_country varchar(50)
character set utf8mb4
collate utf8mb4_0900_ai_ci
)
Begin
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
       count(*) Total_no_of_customers,
        avg(score) average_score
    from customers 
    where country= p_country; 
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    sum(sales)Total_sales
from orders o
left join customers c
on o.customerid=c.CustomerID
where c.country=p_country;
END //
Delimiter ;

-- call customers_dummy('Germany');
------------------------------------------------------------------------------------------------------------------------------------------
--  *** Variables in Stored Procedure ***
Delimiter //
create procedure customers_defaults (in p_country varchar(50)
character set utf8mb4
collate utf8mb4_0900_ai_ci)
Begin
-- Step 1: Declare variables
declare total_no_of_customers int;
 declare average_score float;
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
  count(*),
  avg(score)
 -- Step 2: Assign values in variables
 into
        Total_no_of_customers, 
        average_score 
    from customers 
    where country= p_country; 
-- Step 3: Use variables
-- All things should be string so use cast
select Concat('Total customers from', p_country,' :',Total_no_of_customers) message;
select concat('Average score', p_country, ':' ,average_score)message;
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    sum(sales)Total_sales
from orders o
left join customers c
on o.customerid=c.CustomerID
where c.country=p_country;
END //
Delimiter ;

-- call customers_defaults('USA'); 

------------------------------------------------------------------------------------------------------------------------------------------
--  *** control if statement ***
Delimiter //
create procedure customers_defaulting (in p_country varchar(50)
character set utf8mb4
collate utf8mb4_0900_ai_ci)
Begin
-- Step 1: Declare variables
declare total_no_of_customers int;
 declare average_score float;
-- ** step 2: prepare and cleanup the data
if exists (select 1 from customers where score is null and country=p_country)then
    select 'updating the null values to zero';
    update Customers
    set score=0
    where score is null and country=p_country;
Else
   select 'No null values found';
End if;
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
  count(*),
  avg(score)
 -- Step 2: Assign values in variables
 into
        Total_no_of_customers, 
        average_score 
    from customers 
    where country= p_country; 
-- Step 3: Use variables
-- All things should be string so use cast
select Concat('Total customers from', p_country,' :',Total_no_of_customers) message;
select concat('Average score', p_country, ':' ,average_score)message;
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    sum(sales)Total_sales
from orders o
left join customers c
on o.customerid=c.CustomerID
where c.country=p_country;
END //
Delimiter ;*/
-- call customers_defaulting('USA'); 
-- -----------------------------------------------------------------------------------------------------------------------------
--  *** Error Handling TRY CATCH in Stored Procedure ***
Delimiter //
create procedure customers_defaultingms (in p_country varchar(50)
character set utf8mb4
collate utf8mb4_0900_ai_ci)
Begin
-- Try and catch method
-- Step 1: Declare variables
declare total_no_of_customers int;
 declare average_score float;
 -- error handling variables
 declare error_message Text;
 declare error_number int;
 -- error handler
 declare exit handler for sqlexception
 Begin
 get diagnostics condition 1
 error_message=message_text,
 error_number=mysql_errno;
 end;
-- ** step 2: prepare and cleanup the data
if exists (select 1 from customers where score is null and country=p_country)then
    select 'updating the null values to zero';
    update Customers
    set score=0
    where score is null and country=p_country;
Else
   select 'No null values found';
End if;
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
  count(*),
  avg(score)
 -- Step 2: Assign values in variables
 into
        Total_no_of_customers, 
        average_score 
    from customers 
    where country= p_country; 
-- Step 3: Use variables
select Concat('Total customers from', p_country,' :',Total_no_of_customers) message;
select concat('Average score', p_country, ':' ,average_score)message;
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    1/0,
    sum(sales)Total_sales
from orders o
left join customers c
on o.customerid=c.CustomerID
where c.country=p_country;
END //
Delimiter ;
call customers_defaultingms('USA'); 
