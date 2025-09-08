-- Mapping to Project Requirements:
-- Employee Master Table             → employees
select * from employees;
-- Performance History Table         → performance_metrics
select * from performance_metrics;
-- Compensation & Benefits           → employment_details
select * from employment_details;
-- Department & Job Structure        → department & job_level fields in employees
-- Training & Development Records    → training_hours in performance_metrics

-- ==========================================================================================================================================

# Workforce Planning

-- 1) Department headcount and composition analysis
select department, COUNT(*) as total_employees, round(avg(age), 1) as avg_age
from employees GROUP BY department;


-- 2) Succession planning gap identification 
-- We’ll compare the count of higher-level roles to next-lower-level roles within each department.
SELECT  COALESCE(department, 'Total') AS department, SUM(CASE WHEN job_level = 'Director' THEN 1 ELSE 0 END) AS director_count, 
SUM(CASE WHEN job_level = 'Manager' THEN 1 ELSE 0 END) AS manager_count,
SUM(CASE WHEN job_level = 'Senior' THEN 1 ELSE 0 END) AS senior_count,
SUM(CASE WHEN job_level = 'Mid' THEN 1 ELSE 0 END) AS mid_count,
SUM(CASE WHEN job_level = 'Junior' THEN 1 ELSE 0 END) AS junior_count FROM employees GROUP BY department with rollup ;

-- 3) Skills inventory and capability mapping 
SELECT education_level, 
       ROUND(AVG(training_hours), 1) AS avg_training_hours,
       COUNT(*) AS total_employees
FROM employees e
JOIN performance_metrics p ON e.employee_id = p.employee_id
GROUP BY education_level;

-- 4) Retirement eligibility forecasting 
SELECT  e.employee_id,  e.age, e.department,  e.job_level
FROM employees e JOIN attrition a ON e.employee_id = a.employee_id
WHERE e.age >= 60 AND a.attrition = 0;  -- Only current employees

-- ===================================================================================================================================

# Performance Management

-- 1) Top and bottom performer identification 
-- Top Performer
SELECT p.employee_id, p.performance_rating, e.salary
FROM performance_metrics p join employment_details e on p.employee_id= e.employee_id
ORDER BY p.performance_rating DESC
LIMIT 10;

-- Bottom performers
SELECT p.employee_id, p.performance_rating, e.salary
FROM performance_metrics p join employment_details e on p.employee_id= e.employee_id
ORDER BY p.performance_rating ASC
LIMIT 10;

-- 2) Performance trend analysis over time 
SELECT YEAR(e.hire_date) AS hire_year, COUNT(DISTINCT p.employee_id) AS employee_count,
ROUND(AVG(p.performance_rating), 2) AS avg_performance_rating
FROM performance_metrics p JOIN employees e ON p.employee_id = e.employee_id
GROUP BY hire_year
ORDER BY hire_year;

-- 3) Manager effectiveness evaluation 
SELECT department, ROUND(AVG(manager_satisfaction), 2) AS avg_mgr_score
FROM satisfaction_surveys s
JOIN employees e ON s.employee_id = e.employee_id
GROUP BY department
ORDER BY avg_mgr_score DESC;

-- 4) Training impact on performance correlation 
SELECT ROUND(correlation(training_hours, performance_rating), 2) AS correlation_score
FROM performance_metrics;

-- ====================================================================================================================================

#Compensation and Benefits

-- 1) Pay equity analysis across demographics 
SELECT gender, ROUND(AVG(salary), 2) AS avg_salary
FROM employees e
JOIN employment_details ed ON e.employee_id = ed.employee_id
GROUP BY gender;

-- 2) Compensation benchmarking by market 
SELECT job_level, ROUND(AVG(salary), 2) AS avg_salary
FROM employees e
JOIN employment_details ed ON e.employee_id = ed.employee_id
GROUP BY job_level;

-- 3) Bonus and incentive effectiveness
SELECT promoted_last_year, 
       ROUND(AVG(salary_increase_pct), 2) AS avg_bonus,
       ROUND(AVG(performance_rating), 2) AS avg_performance
FROM employment_details ed
JOIN performance_metrics pm ON ed.employee_id = pm.employee_id
GROUP BY promoted_last_year;
 
-- 4) Benefits utilization analysis 
-- Simulated example
SELECT education_level, COUNT(*) AS benefit_eligible
FROM employees
WHERE age < 60
GROUP BY education_level;

-- ====================================================================================================================================

#Employee Engagement:
-- 1) Satisfaction drivers identification 
SELECT job_level, 
       ROUND(AVG(job_satisfaction), 2) AS job_sat,
       ROUND(AVG(work_life_balance), 2) AS wlb,
       ROUND(AVG(manager_satisfaction), 2) AS mgr_sat
FROM satisfaction_surveys s
JOIN employees e ON s.employee_id = e.employee_id
GROUP BY job_level;

-- 2) Work-life balance impact analysis 
SELECT ROUND(CORR(work_life_balance, overall_satisfaction), 2) AS correlation
FROM satisfaction_surveys;

-- 3) Remote work productivity correlation 
SELECT remote_work, 
       ROUND(AVG(overall_satisfaction), 2) AS avg_satisfaction
FROM satisfaction_surveys
GROUP BY remote_work;

-- 4) Exit interview pattern analysis 
SELECT department, 
       COUNT(*) AS total_exits, 
       ROUND(AVG(overall_satisfaction), 2) AS avg_satisfaction_at_exit
FROM attrition a
JOIN satisfaction_surveys s ON a.employee_id = s.employee_id
JOIN employees e ON a.employee_id = e.employee_id
WHERE attrition = TRUE
GROUP BY department;
