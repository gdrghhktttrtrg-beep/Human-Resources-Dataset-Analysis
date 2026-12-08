CREATE TABLE employee_cleaned (
   EmployeeID VARCHAR(50),
    FirstName VARCHAR(100),
    LastName VARCHAR(100),
    Gender VARCHAR(20),
    Age INT,
    BusinessTravel VARCHAR(50),
    Department VARCHAR(100),
    DistanceFromHome_KM INT,
    State VARCHAR(50),
    Ethnicity VARCHAR(50),
    Education INT,
    EducationField VARCHAR(100),
    JobRole VARCHAR(100),
    MaritalStatus VARCHAR(30),
    Salary NUMERIC(12, 2),
    StockOptionLevel INT,
    OverTime VARCHAR(10),
    HireDate DATE,
    Attrition VARCHAR(10),
    YearsAtCompany INT,
    YearsInMostRecentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT
);

CREATE TABLE SatisfiedLevel (
    SatisfactionID INT PRIMARY KEY,
    SatisfactionLevel VARCHAR(50) NOT NULL
);

INSERT INTO SatisfiedLevel (SatisfactionID, SatisfactionLevel) VALUES
(1, 'Very Dissatisfied'),
(2, 'Dissatisfied'),
(3, 'Neutral'),
(4, 'Satisfied'),
(5, 'Very Satisfied');


CREATE TABLE RatingLevel (
    RatingID INT PRIMARY KEY,
    RatingLevel VARCHAR(50) NOT NULL
);

INSERT INTO RatingLevel (RatingID, RatingLevel) VALUES
(1, 'Unacceptable'),
(2, 'Needs Improvement'),
(3, 'Meets Expectation'),
(4, 'Exceeds Expectation'),
(5, 'Above and Beyond');

CREATE TABLE EducationLevel (
    EducationLevelID INT PRIMARY KEY,
    EducationLevel VARCHAR(50) NOT NULL
);

INSERT INTO EducationLevel (EducationLevelID, EducationLevel) VALUES
(1, 'No Formal Qualifications'),
(2, 'High School'),
(3, 'Bachelors'),
(4, 'Masters'),
(5, 'Doctorate');
---data modeling query---
ALTER TABLE employee
ADD PRIMARY KEY (employeeid);

ALTER TABLE employee
ADD CONSTRAINT fk_emp_education
FOREIGN KEY (education) REFERENCES educationlevel (educationlevelid);

ALTER TABLE performancerating
ADD CONSTRAINT fk_perf_env_sat FOREIGN KEY (environmentsatisfaction) REFERENCES satisfiedlevel (satisfactionid),
ADD CONSTRAINT fk_perf_job_sat FOREIGN KEY (jobsatisfaction) REFERENCES satisfiedlevel (satisfactionid),
ADD CONSTRAINT fk_perf_rel_sat FOREIGN KEY (relationshipsatisfaction) REFERENCES satisfiedlevel (satisfactionid),
ADD CONSTRAINT fk_perf_wlb_sat FOREIGN KEY (worklifebalance) REFERENCES satisfiedlevel (satisfactionid);

ALTER TABLE performancerating
ADD CONSTRAINT fk_perf_self_rating FOREIGN KEY (selfrating) REFERENCES ratinglevel (ratingid),
ADD CONSTRAINT fk_perf_mgr_rating FOREIGN KEY (managerrating) REFERENCES ratinglevel (ratingid);



select * from employee_cleaned
select * from Employee
select * from PerformanceRating
select * from EducationLevel
select * from SatisfiedLevel
select * from RatingLevel

ALTER TABLE employee_cleaned
ADD CONSTRAINT uq_employee_cleaned_id UNIQUE (EmployeeID);

CREATE TABLE PerformanceRating (
    PerformanceID VARCHAR(50) PRIMARY KEY,
    EmployeeID VARCHAR(50) NOT NULL,
    ReviewDate VARCHAR(20),
    EnvironmentSatisfaction INT,
    JobSatisfaction INT,
    RelationshipSatisfaction INT,
    TrainingOpportunitiesWithinYear INT,
    TrainingOpportunitiesTaken INT,
    WorkLifeBalance INT,
    SelfRating INT,
    ManagerRating INT,
    cONSTRAINT fk_perf_employee
        FOREIGN KEY (EmployeeID)
        REFERENCES employee_cleaned (EmployeeID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
=================================

CREATE OR REPLACE VIEW EmpPerf AS
SELECT EmployeeID, COUNT(*) AS Reviews,
       AVG(EnvironmentSatisfaction) AS EnvSat,  AVG(JobSatisfaction) AS JobSat,
       AVG(RelationshipSatisfaction) AS RelSat, AVG(WorkLifeBalance) AS WLB,
       AVG(TrainingOpportunitiesTaken) AS TrainTaken,
       AVG(SelfRating) AS SelfRating, AVG(ManagerRating) AS MgrRating
FROM PerformanceRating GROUP BY EmployeeID;
=================================

SELECT COUNT(*) AS Employees,
       ROUND(AVG(Age), 1) AS AvgAge,
       ROUND(AVG(Salary), 0) AS AvgSalary,
       ROUND(AVG(YearsAtCompany), 1) AS AvgTenureYrs,
       ROUND(100.0 * SUM(CAST((Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct,
       ROUND(100.0 * SUM(CAST((OverTime = 'Yes') AS INTEGER)) / COUNT(*), 1) AS OverTimePct,
       (SELECT COUNT(*) FROM PerformanceRating) AS TotalReviews,
       (SELECT COUNT(DISTINCT EmployeeID) FROM PerformanceRating) AS EmployeesWithReviews
FROM Employee;



SELECT Department,
       COUNT(*) AS Employees,
       ROUND(AVG(Salary), 0) AS AvgSalary,
       ROUND(AVG(Age), 1) AS AvgAge,
       ROUND(100.0 * SUM(CAST((Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee
GROUP BY Department
ORDER BY Employees DESC;



SELECT Department, Gender,
       COUNT(*) AS Employees,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY Department), 1) AS PctOfDept
FROM Employee
GROUP BY Department, Gender
ORDER BY Department, Employees DESC;

SELECT Ethnicity,
       COUNT(*) AS Employees,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM Employee), 1) AS PctOfWorkforce,
       SUM(CAST((State = 'CA') AS INTEGER)) AS CA, SUM(CAST((State = 'NY') AS INTEGER)) AS NY, SUM(CAST((State = 'IL') AS INTEGER)) AS IL
FROM Employee
GROUP BY Ethnicity
ORDER BY Employees DESC;

SELECT CASE WHEN e.Age < 25 THEN '18-24'
         WHEN e.Age < 35 THEN '25-34'
         WHEN e.Age < 45 THEN '35-44'
         ELSE '45+' END AS AgeGroup,
       COUNT(DISTINCT e.EmployeeID) AS Employees,
       ROUND(AVG(p.JobSatisfaction), 2) AS JobSat,
       ROUND(AVG(p.EnvironmentSatisfaction), 2) AS EnvSat,
       ROUND(AVG(p.RelationshipSatisfaction), 2) AS RelSat,
       ROUND(AVG(p.WorkLifeBalance), 2) AS WorkLifeBalance
FROM Employee e
JOIN PerformanceRating p ON p.EmployeeID = e.EmployeeID
GROUP BY AgeGroup
ORDER BY MIN(e.Age);



SELECT ROUND(CAST(CORR(e.Age, ep.JobSat) AS NUMERIC), 3) AS Corr_JobSat,
       ROUND(CAST(CORR(e.Age, ep.EnvSat) AS NUMERIC), 3) AS Corr_EnvSat,
       ROUND(CAST(CORR(e.Age, ep.RelSat) AS NUMERIC), 3) AS Corr_RelSat,
       ROUND(CAST(CORR(e.Age, ep.WLB)    AS NUMERIC), 3) AS Corr_WLB
FROM Employee e
JOIN EmpPerf ep ON ep.EmployeeID = e.EmployeeID;


SELECT e.JobRole, e.Department,
       COUNT(DISTINCT e.EmployeeID) AS Employees,
       ROUND(AVG(p.JobSatisfaction), 2) AS JobSat,
       ROUND(AVG(p.EnvironmentSatisfaction), 2) AS EnvSat,
       ROUND(AVG(p.RelationshipSatisfaction), 2) AS RelSat,
       ROUND(AVG(p.WorkLifeBalance), 2) AS WLB
FROM Employee e
JOIN PerformanceRating p ON p.EmployeeID = e.EmployeeID
GROUP BY e.JobRole, e.Department
ORDER BY JobSat;


SELECT s.SatisfactionLevel,
       COUNT(*) AS Reviews,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM PerformanceRating), 1) AS Pct
FROM PerformanceRating p
JOIN SatisfiedLevel s ON s.SatisfactionID = p.JobSatisfaction
GROUP BY s.SatisfactionID, s.SatisfactionLevel
ORDER BY s.SatisfactionID;

SELECT e.OverTime,
       COUNT(DISTINCT e.EmployeeID) AS Employees,
       ROUND(AVG(p.JobSatisfaction), 2) AS JobSat,
       ROUND(AVG(p.EnvironmentSatisfaction), 2) AS EnvSat,
       ROUND(AVG(p.WorkLifeBalance), 2) AS WLB
FROM Employee e
JOIN PerformanceRating p ON p.EmployeeID = e.EmployeeID
GROUP BY e.OverTime;


SELECT e.BusinessTravel,
       COUNT(DISTINCT e.EmployeeID) AS Employees,
       ROUND(AVG(p.JobSatisfaction), 2) AS JobSat,
       ROUND(AVG(p.WorkLifeBalance), 2) AS WLB
FROM Employee e
JOIN PerformanceRating p ON p.EmployeeID = e.EmployeeID
GROUP BY e.BusinessTravel
ORDER BY Employees DESC;

SELECT e.JobRole,
       COUNT(*) AS Employees,
       SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) AS LeftCount,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct,
       ROUND(AVG(e.Salary), 0) AS AvgSalary
FROM Employee e
GROUP BY e.JobRole
ORDER BY AttritionPct DESC;

SELECT e.OverTime,
       COUNT(*) AS Employees,
       SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) AS LeftCount,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
GROUP BY e.OverTime;

SELECT CASE WHEN e.Age < 25 THEN '18-24'
         WHEN e.Age < 35 THEN '25-34'
         WHEN e.Age < 45 THEN '35-44'
         ELSE '45+' END AS AgeGroup,
       COUNT(*) AS Employees,
       SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) AS LeftCount,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
GROUP BY AgeGroup
ORDER BY MIN(e.Age);

SELECT CASE WHEN e.YearsAtCompany = 0 THEN '0 yrs'
            WHEN e.YearsAtCompany <= 2 THEN '1-2 yrs'
            WHEN e.YearsAtCompany <= 5 THEN '3-5 yrs'
            ELSE '6-10 yrs' END AS Tenure,
       COUNT(*) AS Employees,
       SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) AS LeftCount,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
GROUP BY Tenure
ORDER BY MIN(e.YearsAtCompany);



WITH ranked AS (
  SELECT *, NTILE(4) OVER (ORDER BY Salary) AS SalaryQuartile FROM Employee
)
SELECT e.SalaryQuartile,
       MIN(e.Salary) AS MinSalary, MAX(e.Salary) AS MaxSalary,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM ranked e
GROUP BY e.SalaryQuartile
ORDER BY e.SalaryQuartile;

SELECT Attrition, ROUND(AVG(Salary), 0) AS AvgSalary, ROUND(AVG(Age), 1) AS AvgAge
FROM Employee
GROUP BY Attrition;


SELECT e.YearsSinceLastPromotion,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct,
       ROUND(AVG(e.YearsAtCompany), 1) AS AvgTenure
FROM Employee e
GROUP BY e.YearsSinceLastPromotion
ORDER BY e.YearsSinceLastPromotion;


SELECT e.BusinessTravel,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
GROUP BY e.BusinessTravel
ORDER BY AttritionPct DESC;

SELECT e.MaritalStatus,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct,
       ROUND(AVG(e.Age), 1) AS AvgAge
FROM Employee e
GROUP BY e.MaritalStatus
ORDER BY AttritionPct DESC;


SELECT CASE WHEN e.DistanceFromHome_KM <= 10 THEN '1-10 km'
            WHEN e.DistanceFromHome_KM <= 20 THEN '11-20 km'
            WHEN e.DistanceFromHome_KM <= 30 THEN '21-30 km'
            ELSE '31+ km' END AS Distance,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
GROUP BY Distance
ORDER BY MIN(e.DistanceFromHome_KM);


SELECT e.StockOptionLevel,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct,
       ROUND(AVG(e.Salary), 0) AS AvgSalary
FROM Employee e
GROUP BY e.StockOptionLevel
ORDER BY e.StockOptionLevel;


SELECT e.Attrition,
       COUNT(*) AS Employees,
       ROUND(AVG(ep.JobSat), 2) AS JobSat,
       ROUND(AVG(ep.EnvSat), 2) AS EnvSat,
       ROUND(AVG(ep.RelSat), 2) AS RelSat,
       ROUND(AVG(ep.WLB), 2) AS WLB,
       ROUND(AVG(ep.MgrRating), 2) AS ManagerRating
FROM Employee e
JOIN EmpPerf ep ON ep.EmployeeID = e.EmployeeID
GROUP BY e.Attrition;

SELECT e.OverTime, e.MaritalStatus,
       CASE WHEN e.YearsAtCompany <= 2 THEN '0-2 yrs' ELSE '3+ yrs' END AS Tenure,
       COUNT(*) AS Employees,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
GROUP BY e.OverTime, e.MaritalStatus, Tenure
HAVING COUNT(*) >= 20
ORDER BY AttritionPct DESC
LIMIT 8;


SELECT JobRole, Department,
       COUNT(*) AS Employees,
       ROUND(AVG(Salary), 0) AS AvgSalary,
       MIN(Salary) AS MinSalary,
       MAX(Salary) AS MaxSalary
FROM Employee
GROUP BY JobRole, Department
ORDER BY AvgSalary DESC;

SELECT l.EducationLevel,
       COUNT(*) AS Employees,
       ROUND(AVG(e.Salary), 0) AS AvgSalary,
       ROUND(100.0 * SUM(CAST((e.Attrition = 'Yes') AS INTEGER)) / COUNT(*), 1) AS AttritionPct
FROM Employee e
JOIN EducationLevel l ON l.EducationLevelID = e.Education
GROUP BY l.EducationLevelID, l.EducationLevel
ORDER BY l.EducationLevelID;

SELECT CASE WHEN YearsAtCompany <= 2 THEN '0-2 yrs'
            WHEN YearsAtCompany <= 5 THEN '3-5 yrs'
            WHEN YearsAtCompany <= 8 THEN '6-8 yrs'
            ELSE '9-10 yrs' END AS Tenure,
       COUNT(*) AS Employees,
       ROUND(AVG(Salary), 0) AS AvgSalary
FROM Employee
GROUP BY Tenure
ORDER BY MIN(YearsAtCompany);

SELECT ROUND(CAST(CORR(YearsAtCompany, Salary) AS NUMERIC), 3) AS Corr_Tenure_Salary
FROM Employee;


SELECT JobRole,
       SUM(CAST((Gender = 'Female') AS INTEGER)) AS nFemale,
       SUM(CAST((Gender = 'Male') AS INTEGER)) AS nMale,
       ROUND(AVG(CASE WHEN Gender = 'Female' THEN Salary END), 0) AS FemaleAvg,
       ROUND(AVG(CASE WHEN Gender = 'Male' THEN Salary END), 0) AS MaleAvg,
       ROUND(100.0 * (AVG(CASE WHEN Gender = 'Female' THEN Salary END)
                    / AVG(CASE WHEN Gender = 'Male' THEN Salary END) - 1), 1) AS FemaleVsMalePct
FROM Employee
GROUP BY JobRole
HAVING SUM(CAST((Gender = 'Female') AS INTEGER)) >= 5
   AND SUM(CAST((Gender = 'Male') AS INTEGER)) >= 5
ORDER BY FemaleVsMalePct;


SELECT 'Ethnicity' AS Dimension, Ethnicity AS Category, COUNT(*) AS Employees, ROUND(AVG(Salary), 0) AS AvgSalary
FROM Employee GROUP BY Ethnicity
UNION ALL
SELECT 'State', State, COUNT(*), ROUND(AVG(Salary), 0)
FROM Employee GROUP BY State
ORDER BY Dimension, AvgSalary DESC;


SELECT r.RatingLevel,
       SUM(CAST((p.ManagerRating = r.RatingID) AS INTEGER)) AS ManagerRatings,
       SUM(CAST((p.SelfRating = r.RatingID) AS INTEGER)) AS SelfRatings
FROM RatingLevel r
CROSS JOIN PerformanceRating p
GROUP BY r.RatingID, r.RatingLevel
ORDER BY r.RatingID;


SELECT e.JobRole,
       COUNT(*) AS Reviews,
       ROUND(AVG(p.SelfRating), 2) AS SelfRating,
       ROUND(AVG(p.ManagerRating), 2) AS ManagerRating,
       ROUND(AVG(p.SelfRating - p.ManagerRating), 2) AS Gap
FROM Employee e
JOIN PerformanceRating p ON p.EmployeeID = e.EmployeeID
GROUP BY e.JobRole
ORDER BY Gap DESC;


SELECT TrainingOpportunitiesTaken AS TrainingsTaken,
       COUNT(*) AS Reviews,
       ROUND(AVG(ManagerRating), 2) AS ManagerRating,
       ROUND(AVG(SelfRating), 2) AS SelfRating,
       ROUND(AVG(JobSatisfaction), 2) AS JobSat
FROM PerformanceRating
GROUP BY TrainingOpportunitiesTaken
ORDER BY TrainingsTaken;


SELECT ROUND(100.0 * SUM(TrainingOpportunitiesTaken) / SUM(TrainingOpportunitiesWithinYear), 1) AS UptakePct
FROM PerformanceRating;


SELECT JobSatisfaction,
       COUNT(*) AS Reviews,
       ROUND(AVG(ManagerRating), 2) AS ManagerRating,
       ROUND(AVG(SelfRating), 2) AS SelfRating
FROM PerformanceRating
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

SELECT * FROM (
  SELECT 'Top 10' AS Group_Name, e.EmployeeID, e.FirstName || ' ' || e.LastName AS Name, e.JobRole,
         ep.Reviews, ROUND(ep.MgrRating, 2) AS AvgManagerRating
  FROM Employee e JOIN EmpPerf ep ON ep.EmployeeID = e.EmployeeID
  WHERE ep.Reviews >= 3
  ORDER BY ep.MgrRating DESC, ep.Reviews DESC
  LIMIT 10
) AS top10
UNION ALL
SELECT * FROM (
  SELECT 'Bottom 10', e.EmployeeID, e.FirstName || ' ' || e.LastName, e.JobRole,
         ep.Reviews, ROUND(ep.MgrRating, 2)
  FROM Employee e JOIN EmpPerf ep ON ep.EmployeeID = e.EmployeeID
  WHERE ep.Reviews >= 3
  ORDER BY ep.MgrRating ASC, ep.Reviews DESC
  LIMIT 10
) AS bottom10;

SELECT TO_CHAR(CAST(HireDate AS DATE), 'YYYY') AS HireYear,
       COUNT(*) AS Hires,
       SUM(CAST((Department = 'Technology') AS INTEGER)) AS Technology,
       SUM(CAST((Department = 'Sales') AS INTEGER)) AS Sales,
       SUM(CAST((Department = 'Human Resources') AS INTEGER)) AS HR
FROM Employee
GROUP BY HireYear
ORDER BY HireYear;


SELECT TO_CHAR(CAST(ReviewDate AS DATE), 'YYYY') AS ReviewYear,
       COUNT(*) AS Reviews,
       ROUND(AVG(JobSatisfaction), 2) AS JobSat,
       ROUND(AVG(EnvironmentSatisfaction), 2) AS EnvSat,
       ROUND(AVG(RelationshipSatisfaction), 2) AS RelSat,
       ROUND(AVG(WorkLifeBalance), 2) AS WLB,
       ROUND(AVG(ManagerRating), 2) AS ManagerRating
FROM PerformanceRating
GROUP BY ReviewYear
ORDER BY ReviewYear;


SELECT JobRole,
       COUNT(*) AS Employees,
       ROUND(AVG(YearsSinceLastPromotion), 1) AS AvgYearsSincePromotion,
       ROUND(100.0 * SUM(CAST((YearsSinceLastPromotion >= 5) AS INTEGER)) / COUNT(*), 1) AS PctWaiting5PlusYrs,
       ROUND(AVG(YearsInMostRecentRole), 1) AS AvgYearsInRole
FROM Employee
GROUP BY JobRole
ORDER BY AvgYearsSincePromotion DESC;