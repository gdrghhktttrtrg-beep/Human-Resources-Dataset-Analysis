# Human Resources Dataset Analysis
Project Overview
This project presents an end-to-end **Human Resources (HR)
Analytics** workflow designed to uncover the key drivers behind
employee attrition, job satisfaction, compensation disparities, and
workforce performance. Using a multi-table HR dataset (~8,200 total
records across 5 relational tables), the project spans data modeling,
preprocessing, exploratory SQL/Python analysis, predictive
forecasting, and interactive Tableau dashboarding to support data
driven retention decisions.
Dataset Architecture
The dataset consists of **5 relational tables** covering employee
demographics, compensation, tenure, and historical performance
reviews (2013–2022): * **`Employee.csv`** (`1,470` rows × `23`
columns): Core employee records including demographics, department,
job role, salary, tenure, and attrition status (`1,233` active
employees vs. `237` attrited employees — **~16.1% attrition rate**).
* **`PerformanceRating.csv`** (`6,709` rows × `11` columns):
Historical performance and satisfaction logs tracking self-ratings,
manager ratings, training opportunities, and satisfaction scores. *
**`EducationLevel.csv`** (`5` rows × `2` columns): Lookup table
mapping education IDs to degree levels. * **`RatingLevel.csv`** (`5`
rows × `2` columns): Lookup table defining performance rating scales
(1–5). * **`SatisfiedLevel.csv`** (`5` rows × `2` columns): Lookup
table defining satisfaction score labels (1–5).
Tech Stack & Tools *
Data Cleaning & EDA:** Python (`Pandas`, `Matplotlib`, `Seaborn`),
SQL * **Forecasting & Machine Learning:** Python (`scikit-learn`) *
data Modeling & Visualization:** Tableau Public, Relational Schema /
ERD Modeling
Project Roadmap & Phases
Week 1: Data Modeling, Cleaning & Preprocessing** * Built the
relational data model connecting the core `Employee` and
`PerformanceRating` tables with the three lookup tables. * Audited
all tables for missing values, duplicate records, data types, and
logical range constraints (age, salary, tenure). * Standardized
column names, stripped extra whitespace from text fields, and
converted date columns (`HireDate`, `ReviewDate`) to proper
`datetime` formats. * Documented minor data anomalies in the reviews
table (`1,141` reviews logged prior to hire date and `823` records
where training taken exceeded training offered) and exported all 5
cleaned tables as CSV files
Week 2: Exploratory Data Analysis (EDA)** * Formulated and answered
key business questions for HR decision-makers using SQL and Python
(`Pandas`, `Matplotlib`), exploring relationships between attrition,
demographics, tenure, job roles, compensation, and satisfaction
levels.
Week 3: Predictive Forecasting & Trend Analysis** * Developed
forecasting and classification models using `scikit-learn` to
identify workforce trends and flag high flight-risk employee segments.
* Generated trend and forecasting visualizations to quantify
attrition risk factors
Week 4: Interactive Tableau Dashboard & Reporting** * Designed an
interactive multi-dashboard **Tableau Story** covering: * **Executive
Overview:** Headcount, active employees, attrition count, and overall
attrition rate KPIs. * **Compensation & Satisfaction:** Salary
breakdowns by role and education, gender pay gap analysis, and
manager vs. self-rating comparisons. * **Flight-Risk Action View:**
High-risk roles and actionable employee retention tracking. *
Compiled final insights and strategic recommendations into an
executive presentation and report.
Key Deliverables
Cleaned & standardized CSV datasets (`*_cleaned.csv`) * Data
preprocessing & exploratory analysis Jupyter/Colab notebooks *
Predictive modeling & forecasting plots * Interactive Tableau Public
visualization workbook & final presentation ```[cite: 6, 7
