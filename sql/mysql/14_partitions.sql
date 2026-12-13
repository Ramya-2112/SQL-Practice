-- *** SQL Partitioning ***
/*Table of Contents:
     1. Create the Partitioned Table
     2. Insert Data Into the Partitioned Table
     3. Verify Partitioning and Compare Execution Plans
=========================================================================================================================================================*/
-- my sql --> create table --> partition by --> define partitions
use salesdb;
show variables like 'innodb_file_per_table';
show variables like 'datadir';
show table status;
show create table orders;

alter table orders
Partition by range columns(order_date)(
partition  p_before_2024
values less than ('2024-01-01'),
partition  p_2024
values less than ('2025-01-01'),
partition  p_2025
values less than ('2026-01-01'),
partition  p_2026_plus
values less than (maxvalue));
-- Insert data into the partitioned table
INSERT INTO sales_orders
VALUES
(101, '2023-05-15', 1000),
(102, '2024-06-20', 2000),
(103, '2025-08-10', 3000),
(104, '2026-03-12', 4000);
-- Check the distribution
SELECT
    PARTITION_NAME,
    TABLE_ROWS
FROM INFORMATION_SCHEMA.PARTITIONS
WHERE TABLE_SCHEMA = 'salesdb'
AND TABLE_NAME = 'sales_orders';
-- Check individual partitions
SELECT *
FROM sales_orders
PARTITION (p_2025);

