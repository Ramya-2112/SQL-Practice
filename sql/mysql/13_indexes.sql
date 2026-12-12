-- *** SQL Indexing ***
/* Table of Contents:
	   Index Types:
			 - Clustered and Non-Clustered Indexes
			 - Leftmost Prefix Rule Explanation
			 - Unique Indexes
		Index Monitoring:
			 - Monitor Index Usage
			 - Monitor Missing Indexes
			 - Monitor Duplicate Indexes
			 - Update Statistics
			 - Fragmentations */
--------------------------------------------------------------------------------------------------------------------------------------------------------------
-- *** Clustered and Non-Clustered Indexes ***
-- =============================================
use salesdb;
-- Create a Heap Table as a copy of Sales.Customers 
create table dex_customers as
 select *
from customers;
select * from dex_customers;

-- checking the structure first
describe dex_customers;
help 'create index';

-- Create a Clustered Index on Sales.DBCustomers using CustomerID
-- Simply create a primary key it will create a clustered index
alter table dex_customers
add primary key(customerid);
-- Attempt to create a second Clustered Index on the same table (will fail) 

-- Non clustered indexes
-- ======================
-- Select Data with a Filter on LastName
SELECT *
FROM dex_Customers
WHERE LastName = 'Brown';

-- Create a Non-Clustered Index on LastName
CREATE INDEX idx_dex_Customers_LastName
ON dex_Customers (LastName);

-- Create an additional Non-Clustered Index on FirstName
CREATE INDEX idx_dex_Customers_FirstName
ON dex_Customers (FirstName);
-- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- *** composite index ***
-- =======================
-- Create a Composite (Composed) Index on Country and Score 
CREATE INDEX idx_dex_Customers_CountryScore
ON dex_Customers (Country, Score);

-- Query that uses the Composite Index
SELECT *
FROM dex_Customers
WHERE Country = 'USA'
  AND Score > 500;

-- Query that likely won't use the Composite Index due to column order
SELECT *
FROM dex_Customers
WHERE Score > 500
  AND Country = 'USA';
-- -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------
/* Leftmost Prefix Rule Explanation
-----------------------------------
   For a composite index defined on columns (A, B, C, D), the index can be
   utilized by queries that filter on:
     - Column A only,
     - Columns A and B,
     - Columns A, B, and C.
   However, queries that filter on:
     - Column B only,
     - Columns A and C,
     - Columns A, B, and D,
   will not be able to fully utilize the index due to the leftmost prefix rule.*/
   ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
   -- *** unique index ***
   -- =====================
   -- Attempt to create a Unique Index on the Category column in Sales.Products.
   -- Note: This may fail if duplicate values exist.

CREATE UNIQUE INDEX idx_Products_Category
ON Products (Category);
  
-- Create a Unique Index on the Product column in Sales.Products
CREATE UNIQUE INDEX idx_Products_Product
ON Products (Product);
  
-- Test Insert: Attempt to insert a duplicate value (should fail if the constraint is enforced)
INSERT INTO Products (ProductID, Product)
VALUES (106, 'Caps');
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/* ==============================================================================
   Index Monitoring
-------------------------------------------------------------------------------
     - List indexes and monitor their usage.
     - Report missing and duplicate indexes.
     - Retrieve and update statistics.
     - Check index fragmentation and perform index maintenance (reorganize/rebuild).
=================================================================================*/
-- *** monitor index usage ***
-- ===============================
-- List all indexes on a specific table
show index from dex_customers;

-- information schema
select * from information_schema.statistics;
-- ========================
--  to know the index usage
-- ========================
-- step 1 check whether the performance schema is enabled
show variables like'performance_schema';

-- step 2: check whether mysql is collecting table i/o events.
select * 
from performance_schema.setup_instruments
where name='wait/io/table/sql/handler';

-- step 3: if disabled enable it
/* update performance_schema.setup_instruments
set enabled='yes',
timed='yes'
where name='wait/io/table/sql/handler'; */

-- step 4: get the index usage status and filter your own database
select * from
performance_schema.table_io_waits_summary_by_index_usage
where object_schema='salesdb';
 -- step 5: generate some index activity
 show tables from salesdb;
 show index from salesdb.customers;
 
 select * from salesdb.customers
 where country='USA';
  select * from salesdb.customers
 where score>500;
select * from salesdb.customers
order by customerid;

describe salesdb.customers; 
 
select 
object_name,
index_name,
count_fetch,
count_insert,
count_update,
count_delete
 from
performance_schema.table_io_waits_summary_by_index_usage
where object_schema='salesdb'
and object_name='customers';
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- *** monitor missing index ***
-- -===========================
explain analyze select * 
from customers where country-'USA';

explain select * 
from customers where country-'USA';
-- *** monitor duplicate index ***
-- ================================
select 
Table_name as tablename,
column_name as indexcolumn,
index_name as indexname,
index_type as indextype,
count(*)over(partition by table_name,column_name)as columncount
from information_schema.statistics
where table_schema=database()
order by columncount desc;
-- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- *** update statistics ***
-- =============================
select version();
select database();
analyze table dex_customers;
-- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- *** fragmentation ***
-- =======================
-- no relevent equivalent found but optimize option is there












