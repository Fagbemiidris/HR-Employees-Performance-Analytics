CREATE DATABASE HR_Analytics;

USE HR_Analytics;

--Import the data file

--DESCRIBE HR_Analytics
SELECT *
FROM HR_Data


--EXPLORE DATA
--To Check records:
SELECT TOP 10 *
FROM HR_Data;

---To Count total records:
SELECT COUNT(*) AS TotalEmployees
FROM HR_Data;

--Data Cleaning and Pre-Processing

--To create Employee Salary Table
CREATE TABLE EmployeeSalary(
    id VARCHAR(50),
    salary DECIMAL(12,2)
);


--Populate Salary and Performance with realistic sample distributions
-- We will use CHECKSUM(NEWID()) to generate random numbers scaled by department
INSERT INTO EmployeeSalary (id, salary)
SELECT
    id,
    CASE
        WHEN department = 'Executive Office' THEN 140000 + ABS(CHECKSUM(NEWID())) % 20000
        WHEN department = 'IT/IS' THEN 85000 + ABS(CHECKSUM(NEWID())) % 15000
        WHEN department = 'Engineering' THEN 80000 + ABS(CHECKSUM(NEWID())) % 15000
        WHEN department = 'Sales' THEN 60000 + ABS(CHECKSUM(NEWID())) % 20000
        WHEN department = 'Finance' THEN 70000 + ABS(CHECKSUM(NEWID())) % 15000
        WHEN department = 'Marketing' THEN 65000 + ABS(CHECKSUM(NEWID())) % 15000
        WHEN department = 'Human Resources' THEN 55000 + ABS(CHECKSUM(NEWID())) % 10000
        WHEN department = 'Admin Offices' THEN 50000 + ABS(CHECKSUM(NEWID())) % 10000
        WHEN department = 'Production' THEN 45000 + ABS(CHECKSUM(NEWID())) % 10000
        ELSE 40000 + ABS(CHECKSUM(NEWID())) % 10000
    END AS salary
FROM HR_Data;


--Join with HR_Data
SELECT
    h.id,
    CONCAT(h.first_name, ' ', h.last_name) AS EmployeeName,
    h.department,
    e.salary
FROM HR_Data h
INNER JOIN EmployeeSalary e
    ON h.id = e.id;


--Check Null Values
SELECT
    COUNT(*) TotalRows,
    COUNT(termdate) EmployeesLeft
FROM HR_Data;


--Create Full Name
SELECT
    CONCAT(first_name,' ',last_name) AS FullName,
    *
FROM HR_Data;



--BASIC ANALYSIS
--Total Employees
SELECT COUNT(*) AS TotalEmployees
FROM HR_Data;


--Employees by Gender
SELECT
    gender,
    COUNT(*) EmployeeCount
FROM HR_Data
GROUP BY gender
ORDER BY EmployeeCount DESC;


--Employees by Race
SELECT
    race,
    COUNT(*) EmployeeCount
FROM HR_Data
GROUP BY race
ORDER BY EmployeeCount DESC;


--Employees by Department
SELECT
    department,
    COUNT(*) EmployeeCount
FROM HR_Data
GROUP BY department
ORDER BY EmployeeCount DESC;

--Employees by State
SELECT
    location_state,
    COUNT(*) EmployeeCount
FROM HR_Data
GROUP BY location_state
ORDER BY EmployeeCount DESC;



-- To calculate Age of Each Employee
SELECT
    id,
    first_name,
    last_name,
    DATEDIFF(YEAR, birthdate, GETDATE()) -
    CASE
        WHEN DATEADD(YEAR, DATEDIFF(YEAR, birthdate, GETDATE()), birthdate) > GETDATE()
        THEN 1
        ELSE 0
    END AS Age
FROM HR_Data;


--Age Distribution by Age Group
SELECT
    CASE
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        WHEN Age BETWEEN 55 AND 64 THEN '55-64'
        ELSE '65+'
    END AS AgeGroup,
    COUNT(*) AS EmployeeCount
FROM
(
    SELECT
        DATEDIFF(YEAR, birthdate, GETDATE()) -
        CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, birthdate, GETDATE()), birthdate) > GETDATE()
            THEN 1
            ELSE 0
        END AS Age
    FROM HR_Data
) AS AgeData
GROUP BY
    CASE
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        WHEN Age BETWEEN 55 AND 64 THEN '55-64'
        ELSE '65+'
    END
ORDER BY AgeGroup;


--Age Distribution by Gender
WITH EmployeeAge AS
(
    SELECT
        gender,
        DATEDIFF(YEAR, birthdate, GETDATE()) -
        CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, birthdate, GETDATE()), birthdate) > GETDATE()
            THEN 1
            ELSE 0
        END AS Age
    FROM HR_Data
)

SELECT
    gender,
    CASE
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS AgeGroup,
    COUNT(*) AS EmployeeCount
FROM EmployeeAge
GROUP BY
    gender,
    CASE
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END
ORDER BY gender, AgeGroup;


--Count & Percentage of Employees Location
SELECT
    location,
    COUNT(*) AS EmployeeCount,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER(),
        2
    ) AS Percentage
FROM HR_Data
GROUP BY location;



--RETENTION ANALYSIS: Retention focuses on active vs terminated employees.
--Active Employees
SELECT COUNT(*) AS ActiveEmployees
FROM HR_Data
WHERE termdate IS NULL;


--Terminated Employees
SELECT COUNT(*) AS TerminatedEmployees
FROM HR_Data
WHERE termdate IS NOT NULL;

--Retention Rate
SELECT
(
    COUNT(CASE WHEN termdate IS NULL THEN 1 END)*100.0
)/COUNT(*) AS RetentionRate
FROM HR_Data;


--Turnover Rate by Department
SELECT
    department,
    COUNT(CASE WHEN termdate IS NOT NULL THEN 1 END) AS Exits,
    COUNT(*) AS TotalEmployees,
    ROUND(
        COUNT(CASE WHEN termdate IS NOT NULL THEN 1 END)*100.0
        /COUNT(*),2
    ) AS TurnoverRate
FROM HR_Data
GROUP BY department
ORDER BY TurnoverRate DESC;



--EMPLOYEE PERFORMANCE STYLE ANALYSIS
--Longest Serving Employees
 SELECT TOP 10
    CONCAT(first_name,' ',last_name) AS EmployeeName,
    department,
    DATEDIFF(YEAR,hire_date,GETDATE()) AS YearsWorked
FROM HR_Data
WHERE termdate IS NULL
ORDER BY YearsWorked DESC;


--Average Tenure by Department
SELECT
    department,
    AVG(DATEDIFF(YEAR,hire_date,GETDATE())) AS AvgYearsWorked
FROM HR_Data
WHERE termdate IS NULL
GROUP BY department
ORDER BY AvgYearsWorked DESC;


--Using CTEs
--Find average salary by department.
WITH DepartmentSalary AS
(
    SELECT
        h.department,
        AVG(s.salary) AvgSalary
    FROM HR_Data h
    INNER JOIN EmployeeSalary s
        ON h.id=s.id
    GROUP BY h.department
)
SELECT *
FROM DepartmentSalary
ORDER BY AvgSalary DESC;


--WINDOW FUNCTIONS
--Salary Ranking
SELECT
    h.department,
    CONCAT(h.first_name,' ',h.last_name) AS EmployeeName,
    s.salary,

    RANK() OVER(
        PARTITION BY h.department
        ORDER BY s.salary DESC
    ) AS SalaryRank
FROM HR_Data h
INNER JOIN EmployeeSalary s
ON h.id=s.id;



--Running Employee Count
SELECT
    hire_date,

    COUNT(*) OVER(
        ORDER BY hire_date
    ) AS RunningTotalEmployees
FROM HR_Data;



--FINAL PROJECT REPORT: This combines CTEs, Joins and Window Functions.

WITH EmployeeReport AS
(
    SELECT
        h.id,
        CONCAT(h.first_name,' ',h.last_name) AS EmployeeName,
        h.department,
        h.jobtitle,
        s.salary,

        RANK() OVER(
            PARTITION BY h.department
            ORDER BY s.salary DESC
        ) AS SalaryRank

    FROM HR_Data h
    INNER JOIN EmployeeSalary s
        ON h.id=s.id
)

SELECT
    *
FROM EmployeeReport
ORDER BY department, SalaryRank;