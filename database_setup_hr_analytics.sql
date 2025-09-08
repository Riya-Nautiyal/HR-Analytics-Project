-- SQL Database Setup Scripts for Data Analytics Projects
-- Use these scripts to set up your database structure for all three projects

-- ============================================================================
-- HR ANALYTICS DATABASE SETUP
-- ============================================================================

-- Create HR Database (if needed)
CREATE DATABASE IF NOT EXISTS hr_analytics;
USE hr_analytics;

-- Create Employee Master Table
CREATE TABLE employees (
    employee_id VARCHAR(10) PRIMARY KEY,
    age INT CHECK (age BETWEEN 18 AND 70),
    gender VARCHAR(10),
    education_level VARCHAR(20),
    department VARCHAR(30),
    job_level VARCHAR(20),
    hire_date DATE,
    distance_from_home INT,
    CONSTRAINT valid_gender CHECK (gender IN ('Male', 'Female', 'Other')),
    CONSTRAINT valid_education CHECK (education_level IN ('High School', 'Bachelor', 'Master', 'PhD')),
    CONSTRAINT valid_job_level CHECK (job_level IN ('Junior', 'Mid', 'Senior', 'Manager', 'Director'))
);

-- Create Employment Details Table
CREATE TABLE employment_details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id VARCHAR(10),
    years_at_company DECIMAL(4,1),
    years_in_role DECIMAL(4,1),
    salary INT,
    promoted_last_year BOOLEAN DEFAULT FALSE,
    salary_increase_pct DECIMAL(4,1),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- Create Performance Metrics Table
CREATE TABLE performance_metrics (
    performance_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id VARCHAR(10),
    performance_rating INT CHECK (performance_rating BETWEEN 1 AND 5),
    training_hours INT,
    overtime_hours DECIMAL(5,1),
    salary_performance_ratio DECIMAL(8,6),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- Create Satisfaction Survey Table
CREATE TABLE satisfaction_surveys (
    survey_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id VARCHAR(10),
    job_satisfaction DECIMAL(3,1) CHECK (job_satisfaction BETWEEN 1 AND 10),
    work_life_balance DECIMAL(3,1) CHECK (work_life_balance BETWEEN 1 AND 10),
    manager_satisfaction DECIMAL(3,1) CHECK (manager_satisfaction BETWEEN 1 AND 10),
    overall_satisfaction DECIMAL(3,1),
    remote_work VARCHAR(15),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT valid_remote_work CHECK (remote_work IN ('No', 'Hybrid', 'Full Remote'))
);

-- Create Attrition Table
CREATE TABLE attrition (
    attrition_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id VARCHAR(10),
    attrition_probability DECIMAL(4,3),
    attrition BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- Sample Queries
-- Query 1: Department attrition analysis
SELECT e.department, 
  COUNT(*) as total_employees,
  SUM(a.attrition) as attrition_count,
  ROUND(SUM(a.attrition) * 100.0 / COUNT(*), 2) as attrition_rate,
  ROUND(AVG(s.overall_satisfaction), 2) as avg_satisfaction
FROM employees e
JOIN attrition a ON e.employee_id = a.employee_id
JOIN satisfaction_surveys s ON e.employee_id = s.employee_id
GROUP BY e.department
ORDER BY attrition_rate DESC;

-- Query 2: Performance and compensation analysis
SELECT e.job_level, 
  ROUND(AVG(ed.salary), 2) as avg_salary,
  ROUND(AVG(pm.performance_rating), 2) as avg_performance,
  ROUND(AVG(ed.salary_increase_pct), 2) as avg_salary_increase,
  ROUND(AVG(pm.training_hours), 1) as avg_training_hours
FROM employees e
JOIN employment_details ed ON e.employee_id = ed.employee_id
JOIN performance_metrics pm ON e.employee_id = pm.employee_id
GROUP BY e.job_level
ORDER BY avg_salary DESC;