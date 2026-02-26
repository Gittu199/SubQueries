-- ============================================================
--         ASSIGNMENT: SUBQUERIES (15 DPP Problems)
--         Subject  : SQL Subqueries
--         Source   : PW Skills
-- ============================================================

-- ============================================================
--                     TABLE SETUP & DATA
-- ============================================================

-- Create Employee Table
CREATE TABLE Employee (
    emp_id        INT PRIMARY KEY,
    name          VARCHAR(50),
    department_id VARCHAR(10),
    salary        INT
);

INSERT INTO Employee VALUES
(101, 'Abhishek', 'D01', 62000),
(102, 'Shubham',  'D01', 58000),
(103, 'Priya',    'D02', 67000),
(104, 'Rohit',    'D02', 64000),
(105, 'Neha',     'D03', 72000),
(106, 'Aman',     'D03', 55000),
(107, 'Ravi',     'D04', 60000),
(108, 'Sneha',    'D04', 75000),
(109, 'Kiran',    'D05', 70000),
(110, 'Tanuja',   'D05', 65000);

-- Create Department Table
CREATE TABLE Department (
    department_id   VARCHAR(10) PRIMARY KEY,
    department_name VARCHAR(50),
    location        VARCHAR(50)
);

INSERT INTO Department VALUES
('D01', 'Sales',     'Mumbai'),
('D02', 'Marketing', 'Delhi'),
('D03', 'Finance',   'Pune'),
('D04', 'HR',        'Bengaluru'),
('D05', 'IT',        'Hyderabad');

-- Create Sales Table
CREATE TABLE Sales (
    sale_id     INT PRIMARY KEY,
    emp_id      INT,
    sale_amount INT,
    sale_date   DATE
);

INSERT INTO Sales VALUES
(201, 101,  4500, '2025-01-05'),
(202, 102,  7800, '2025-01-10'),
(203, 103,  6700, '2025-01-14'),
(204, 104, 12000, '2025-01-20'),
(205, 105,  9800, '2025-02-02'),
(206, 106, 10500, '2025-02-05'),
(207, 107,  3200, '2025-02-09'),
(208, 108,  5100, '2025-02-15'),
(209, 109,  3900, '2025-02-20'),
(210, 110,  7200, '2025-03-01');


-- ============================================================
--                   BASIC LEVEL  (Q1 to Q5)
-- ============================================================

-- ------------------------------------------------------------
-- Q1. Retrieve the names of employees who earn more than
--     the average salary of all employees.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE salary > (SELECT AVG(salary) FROM Employee);

/*
  Expected Output:
  Priya  (67000)
  Neha   (72000)
  Sneha  (75000)
  Kiran  (70000)
  Tanuja (65000)
  AVG salary = 64800
*/


-- ------------------------------------------------------------
-- Q2. Find the employees who belong to the department with
--     the highest average salary.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE department_id = (
    SELECT department_id
    FROM Employee
    GROUP BY department_id
    ORDER BY AVG(salary) DESC
    LIMIT 1
);

/*
  Avg by dept:
  D01 = 60000, D02 = 65500, D03 = 63500, D04 = 67500*, D05 = 67500*
  (Tie: D04 & D05 — LIMIT 1 picks one; use ORDER BY dept for determinism)

  Expected Output: Sneha, Kiran (if D05 or D04 wins)
*/


-- ------------------------------------------------------------
-- Q3. List all employees who have made at least one sale.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE emp_id IN (SELECT DISTINCT emp_id FROM Sales);

/*
  Expected Output: All 10 employees
  (emp_ids 101–110 all appear in the Sales table)
*/


-- ------------------------------------------------------------
-- Q4. Find the employee with the highest sale amount.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE emp_id = (
    SELECT emp_id
    FROM Sales
    ORDER BY sale_amount DESC
    LIMIT 1
);

/*
  Expected Output: Rohit
  (sale_id 204, sale_amount = 12000)
*/


-- ------------------------------------------------------------
-- Q5. Retrieve the names of employees whose salaries are
--     higher than Shubham's salary.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE salary > (
    SELECT salary
    FROM Employee
    WHERE name = 'Shubham'
);

/*
  Shubham's salary = 58000
  Expected Output:
  Abhishek (62000), Priya (67000), Rohit (64000), Neha (72000),
  Sneha (75000), Kiran (70000), Tanuja (65000)
*/


-- ============================================================
--              INTERMEDIATE LEVEL  (Q6 to Q10)
-- ============================================================

-- ------------------------------------------------------------
-- Q6. Find employees who work in the same department as Abhishek.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE department_id = (
    SELECT department_id
    FROM Employee
    WHERE name = 'Abhishek'
)
AND name <> 'Abhishek';

/*
  Abhishek is in D01 (Sales)
  Expected Output: Shubham
*/


-- ------------------------------------------------------------
-- Q7. List departments that have at least one employee
--     earning more than Rs.60,000.
-- ------------------------------------------------------------

SELECT department_name
FROM Department
WHERE department_id IN (
    SELECT DISTINCT department_id
    FROM Employee
    WHERE salary > 60000
);

/*
  Expected Output:
  Marketing (D02 – Priya 67000, Rohit 64000)
  Finance   (D03 – Neha  72000)
  HR        (D04 – Sneha 75000)
  IT        (D05 – Kiran 70000, Tanuja 65000)
  Sales     (D01 – Abhishek 62000)
*/


-- ------------------------------------------------------------
-- Q8. Find the department name of the employee who made
--     the highest sale.
-- ------------------------------------------------------------

SELECT department_name
FROM Department
WHERE department_id = (
    SELECT department_id
    FROM Employee
    WHERE emp_id = (
        SELECT emp_id
        FROM Sales
        ORDER BY sale_amount DESC
        LIMIT 1
    )
);

/*
  Highest sale = 12000 by emp_id 104 (Rohit) → D02
  Expected Output: Marketing
*/


-- ------------------------------------------------------------
-- Q9. Retrieve employees who have made sales greater than
--     the average sale amount.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE emp_id IN (
    SELECT emp_id
    FROM Sales
    WHERE sale_amount > (SELECT AVG(sale_amount) FROM Sales)
);

/*
  AVG sale amount = (4500+7800+6700+12000+9800+10500+3200+5100+3900+7200) / 10
                  = 70700 / 10 = 7070
  Sales > 7070: Shubham(7800), Rohit(12000), Neha(9800), Aman(10500), Tanuja(7200)
  Expected Output: Shubham, Rohit, Neha, Aman, Tanuja
*/


-- ------------------------------------------------------------
-- Q10. Find the total sales made by employees who earn
--      more than the average salary.
-- ------------------------------------------------------------

SELECT SUM(s.sale_amount) AS total_sales
FROM Sales s
WHERE s.emp_id IN (
    SELECT emp_id
    FROM Employee
    WHERE salary > (SELECT AVG(salary) FROM Employee)
);

/*
  AVG salary = 64800
  Employees earning > 64800: Priya(67000), Neha(72000), Sneha(75000),
                              Kiran(70000), Tanuja(65000)
  Their sales: 6700 + 9800 + 5100 + 3900 + 7200 = 32700
  Expected Output: 32700
*/


-- ============================================================
--                ADVANCED LEVEL  (Q11 to Q15)
-- ============================================================

-- ------------------------------------------------------------
-- Q11. Find employees who have NOT made any sales.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE emp_id NOT IN (SELECT DISTINCT emp_id FROM Sales);

/*
  Expected Output: (No rows)
  All 10 employees (101–110) have entries in the Sales table.
*/


-- ------------------------------------------------------------
-- Q12. List departments where the average salary is
--      above Rs.55,000.
-- ------------------------------------------------------------

SELECT department_name
FROM Department
WHERE department_id IN (
    SELECT department_id
    FROM Employee
    GROUP BY department_id
    HAVING AVG(salary) > 55000
);

/*
  Avg salaries:
  D01 = 60000, D02 = 65500, D03 = 63500, D04 = 67500, D05 = 67500
  All are above 55000.
  Expected Output: Sales, Marketing, Finance, HR, IT
*/


-- ------------------------------------------------------------
-- Q13. Retrieve department names where the total sales
--      exceed Rs.10,000.
-- ------------------------------------------------------------

SELECT d.department_name
FROM Department d
WHERE d.department_id IN (
    SELECT e.department_id
    FROM Employee e
    JOIN Sales s ON e.emp_id = s.emp_id
    GROUP BY e.department_id
    HAVING SUM(s.sale_amount) > 10000
);

/*
  Total sales by department:
  D01 (Sales)     : 4500 + 7800          = 12300  --> YES
  D02 (Marketing) : 6700 + 12000         = 18700  --> YES
  D03 (Finance)   : 9800 + 10500         = 20300  --> YES
  D04 (HR)        : 3200 + 5100          =  8300  --> NO
  D05 (IT)        : 3900 + 7200          = 11100  --> YES

  Expected Output: Sales, Marketing, Finance, IT
*/


-- ------------------------------------------------------------
-- Q14. Find the employee who has made the second-highest sale.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE emp_id = (
    SELECT emp_id
    FROM Sales
    WHERE sale_amount = (
        SELECT MAX(sale_amount)
        FROM Sales
        WHERE sale_amount < (SELECT MAX(sale_amount) FROM Sales)
    )
);

/*
  Sale amounts ranked: 12000, 10500, 9800, 7800 ...
  Second highest = 10500 → emp_id 106 (Aman)
  Expected Output: Aman
*/


-- ------------------------------------------------------------
-- Q15. Retrieve the names of employees whose salary is
--      greater than the highest sale amount recorded.
-- ------------------------------------------------------------

SELECT name
FROM Employee
WHERE salary > (SELECT MAX(sale_amount) FROM Sales);

/*
  MAX sale amount = 12000
  All employees have salary > 12000 (min salary is 55000).
  Expected Output:
  Abhishek, Shubham, Priya, Rohit, Neha, Aman,
  Ravi, Sneha, Kiran, Tanuja  (all 10 employees)
*/


-- ============================================================
--                     END OF ASSIGNMENT
-- ============================================================
