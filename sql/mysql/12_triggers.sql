--  *** SQL Triggers ***

-- Step 1: Create Log Table
CREATE TABLE EmployeeLogs
(
    LogID      INT auto_increment PRIMARY KEY,
    EmployeeID INT,
    LogMessage VARCHAR(255),
    LogDate    DATE
);
drop trigger if exists trg_Employees;
-- Step 2: Create Trigger on Employees Table
delimiter //
CREATE TRIGGER trg_Employees
AFTER INSERT ON Employees
for each row
BEGIN
    INSERT INTO EmployeeLogs (EmployeeID, LogMessage, LogDate)
    values(
        new.EmployeeID,
        concat('New Employee Added = ' , new.EmployeeID),
        now());
END//
delimiter ;


-- Step 3: Insert New Data Into Employees
INSERT INTO Employees
VALUES (6, 'Maria', 'Doe', 'HR', '1988-01-12', 'F', 80000, 3);


-- Check the Logs
SELECT *
FROM EmployeeLogs;
