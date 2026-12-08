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
from sales.customers
where country='USA';
-- step:2 Turning the quer into stored procedure
create procedure US_customers_details as
Begin
    select 
        count(*) Total_no_of_customers,
        avg(score) average_score
    from sales.customers
    where country='USA'
End;
-- Step:3 Execute the stored procedure
exec US_customers_details; 
-----------------------------------------------------------------------------------------------------------------------------------------
-- *** Parameters in Stored Procedure ***
-- 1. for german customers find the total number of customers and the average score
-- default value is usa
alter procedure US_customers_details @country nvarchar(50)='USA' as
Begin
    select 
        count(*) Total_no_of_customers,
        avg(score) average_score
    from sales.customers
    where country= @country
End;
exec US_customers_details @country='Germany';
exec US_customers_details;
--------------------------------------------------------------------------------------------------------------------------------------------------
-- *** Multiple Queries in Stored Procedure ***
-- step 1: Define the parameter
alter procedure US_customers_details @country nvarchar(50)='USA' as
Begin
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
       count(*) Total_no_of_customers,
        avg(score) average_score
    from sales.customers 
    where country= @country; 
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    sum(sales)Total_sales
from sales.orders o
left join sales.customers c
on o.customerid=c.CustomerID
where c.country=@country;
END

exec US_customers_details @country='germany';
------------------------------------------------------------------------------------------------------------------------------------------
--  *** Variables in Stored Procedure ***
alter procedure US_customers_details @country nvarchar(50)='USA' as
Begin
-- Step 1: Declare variables
declare @total_no_of_customers int, @average_score float
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
 -- Step 2: Assign values in variables
        @Total_no_of_customers = count(*),
        @average_score =avg(score)
    from sales.customers 
    where country= @country; 
-- Step 3: Use variables
-- All things should be string so use cast
print 'Total customers from'+ @country+':'+cast(@Total_no_of_customers as nvarchar);
print 'Average score'+ @country+':'+cast(@average_score as nvarchar);
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    sum(sales)Total_sales
from sales.orders o
left join sales.customers c
on o.customerid=c.CustomerID
where c.country=@country;
END

exec US_customers_details; 
exec US_customers_details @country='germany';
------------------------------------------------------------------------------------------------------------------------------------------
--  *** control if statement ***
alter procedure US_customers_details @country nvarchar(50)='USA' as
Begin
-- ** Step 1: Declare variables
declare @total_no_of_customers int, @average_score float
-- ** step 2: prepare and cleanup the data
if exists (select 1 from sales.customers where score is null and country=@country)
Begin
    print('updating the null values to zero');
    update sales.Customers
    set score=0
    where score is null and country=@country;
End

Else
Begin
    print('No null values found')
End;
-- Query 1: Find the Total Nr. of Customers and the Average Score
 select 
 -- ** Step 3: Assign values in variables
        @Total_no_of_customers = count(*),
        @average_score =avg(score)
    from sales.customers 
    where country= @country; 
-- ** Step 4: Use variables
-- All things should be string so use cast
print 'Total customers from'+ @country+':'+cast(@Total_no_of_customers as nvarchar);
print 'Average score'+ @country+':'+cast(@average_score as nvarchar);
-- Query 2: Find the Total Nr. of Orders and Total Sales
select 
    count(orderid)Total_orders,
    sum(sales)Total_sales
from sales.orders o
left join sales.customers c
on o.customerid=c.CustomerID
where c.country=@country;
END
exec US_customers_details; 
exec US_customers_details @country='germany';
-------------------------------------------------------------------------------------------------------------------------------
--  *** Error Handling TRY CATCH in Stored Procedure ***
alter procedure US_customers_details @country nvarchar(50)='USA' as
Begin
    -- TRY and catch method
    begin try
        -- ** Step 1: Declare variables
        declare @total_no_of_customers int, @average_score float

        -- ** step 2: prepare and cleanup the data
        if exists (select 1 from sales.customers where score is null and country=@country)
        Begin
            print('updating the null values to zero');
            update sales.Customers
            set score=0
            where score is null and country=@country;
        End

        Else
        Begin
            print('No null values found')
        End;

        -- Query 1: Find the Total Nr. of Customers and the Average Score
         select 
         -- ** Step 3: Assign values in variables
                @Total_no_of_customers = count(*),
                @average_score =avg(score)
            from sales.customers 
            where country= @country;
            
        -- ** Step 4: Use variables
        -- All things should be string so use cast
        print 'Total customers from'+ @country+':'+cast(@Total_no_of_customers as nvarchar);
        print 'Average score'+ @country+':'+cast(@average_score as nvarchar);

        -- Query 2: Find the Total Nr. of Orders and Total Sales
        select 
            count(orderid)Total_orders,
            sum(sales)Total_sales,
            1/0
        from sales.orders o
        left join sales.customers c
        on o.customerid=c.CustomerID
        where c.country=@country;
    end try
    begin catch
        print('An error occured');
        print('Error message'+ERROR_MESSAGE());
        print('Error line'+ cast(ERROR_LINE()as nvarchar));
        print('Error number'+cast(ERROR_NUMBER() as nvarchar));
        print('Error procedure'+ ERROR_PROCEDURE())
    end catch
END
exec US_customers_details; 
exec US_customers_details @country='germany';
