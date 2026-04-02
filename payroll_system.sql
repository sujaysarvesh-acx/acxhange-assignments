CREATE TABLE department(
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(20) NOT NULL,
    location VARCHAR(50)
);

INSERT INTO department (dept_id, dept_name, location) VALUES
(1, 'HR', 'Chennai'),
(2, 'IT', 'Bangalore'),
(3, 'Finance', 'Hyderabad');

CREATE TABLE employee(
    emp_id INT PRIMARY KEY, 
    emp_name VARCHAR(30) NOT NULL,
    phone_number VARCHAR(12),
    email VARCHAR(50) NOT NULL, 
    hire_date DATE,
    role VARCHAR(30), 
    dept_id INT,
    FOREIGN KEY(dept_id) REFERENCES department(dept_id)
);

INSERT INTO employee (emp_id, emp_name, phone_number, email, hire_date, role, dept_id) VALUES
(101, 'Arun Kumar', '9876543210', 'arun@gmail.com', '2022-01-15', 'HR Manager', 1),
(102, 'Priya Sharma', '9876501234', 'priya@gmail.com', '2023-03-10', 'Software Engineer', 2),
(103, 'Ravi Teja', '9123456780', 'ravi@gmail.com', '2021-07-20', 'Accountant', 3);

CREATE TABLE salary(
    sal_id INT PRIMARY KEY,
    base_sal DECIMAL(10,2),
    house_rent_allo DECIMAL(10,2) DEFAULT 0,
    other_allo DECIMAL(10,2) DEFAULT 0,
    effective_from_date DATE NOT NULL, 
    effective_to_date DATE NULL, 
    emp_id INT, 
    FOREIGN KEY(emp_id) REFERENCES employee(emp_id)
);

INSERT INTO salary (sal_id, base_sal, house_rent_allo, other_allo, effective_from_date, effective_to_date, emp_id) VALUES
(1, 50000.00, 10000.00, 5000.00, '2025-01-01', NULL, 101),
(2, 60000.00, 12000.00, 6000.00, '2025-01-01', NULL, 102),
(3, 55000.00, 11000.00, 4000.00, '2025-01-01', NULL, 103);


CREATE TABLE attendance(
    att_id INT PRIMARY KEY, 
    check_in TIME NULL,
    check_out TIME NULL, 
    att_date DATE NOT NULL,
    status VARCHAR(30),
    emp_id INT,
    FOREIGN KEY(emp_id) REFERENCES employee(emp_id),
    UNIQUE(emp_id, att_date)
);

INSERT INTO attendance (att_id, check_in, check_out, att_date, status, emp_id) VALUES

(1, '09:00:00', '18:00:00', '2025-03-01', 'Present', 101),
(2, '09:05:00', '18:10:00', '2025-03-02', 'Present', 101),
(3, '09:10:00', '18:00:00', '2025-03-03', 'Present', 101),
(4, NULL, NULL, '2025-03-04', 'Absent', 101),

(5, '09:15:00', '18:10:00', '2025-03-01', 'Present', 102),
(6, '09:00:00', '18:05:00', '2025-03-02', 'Present', 102),
(7, NULL, NULL, '2025-03-03', 'Absent', 102),
(8, '09:20:00', '18:15:00', '2025-03-04', 'Present', 102),

(9, '09:00:00', '18:00:00', '2025-03-01', 'Present', 103),
(10, NULL, NULL, '2025-03-02', 'Absent', 103),
(11, '09:05:00', '18:00:00', '2025-03-03', 'Present', 103),
(12, '09:10:00', '18:20:00', '2025-03-04', 'Present', 103);

CREATE TABLE pay_roll(
    pay_roll_id INT PRIMARY KEY AUTO_INCREMENT,
    payroll_month INT NOT NULL,
    payroll_year INT NOT NULL,
    day_present INT,
    total_workingday INT,
    net_sal DECIMAL(10,2),
    emp_id INT,
    deduction DECIMAL(10,2) DEFAULT 0,
    lop DECIMAL(10,2) NOT NULL,
    day_absent INT,
    gross DECIMAL(10,2) NOT NULL,
    FOREIGN KEY(emp_id) REFERENCES employee(emp_id),
    UNIQUE(emp_id, payroll_year, payroll_month)
);

INSERT INTO pay_roll (
    payroll_month,
    payroll_year,
    day_present,
    total_workingday,
    net_sal,
    emp_id,
    deduction,
    lop,
    day_absent,
    gross
)
SELECT
    3 AS month,
    2025 AS year,

    SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS present_day,
    COUNT(a.status) AS total_workingday,

    ROUND(
        ((s.base_sal + s.house_rent_allo + s.other_allo) / NULLIF(COUNT(a.status), 0)) *
        SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END)
        - 2000,
        2
    ) AS netpay,

    e.emp_id,

    2000 AS deduction,

    ROUND(
        ((s.base_sal + s.house_rent_allo + s.other_allo) / NULLIF(COUNT(a.status), 0)) *
        SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END),
        2
    ) AS lop,

    SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absent_day,

    (s.base_sal + s.house_rent_allo + s.other_allo) AS gross

FROM employee e
JOIN salary s
    ON e.emp_id = s.emp_id
    AND s.effective_to_date IS NULL

LEFT JOIN attendance a
    ON e.emp_id = a.emp_id
    AND MONTH(a.att_date) = 3
    AND YEAR(a.att_date) = 2025

GROUP BY
    e.emp_id,
    s.base_sal,
    s.house_rent_allo,
    s.other_allo;