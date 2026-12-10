# Human Resources Dataset Analysis

**Project Name:** Human Resources (HR) Workforce Analytics & Attrition Forecasting  
**Instructor:** Eng. / Dr. Islam Atef  
**GitHub Repository:** [Human-Resources-Dataset-Analysis](https://github.com/gdrghhktttrtrg-beep/Human-Resources-Dataset-Analysis)  
**Project Dataset & Files (Google Drive):** [Access Project Folder](https://drive.google.com/drive/folders/1pP6Ql4_gMMDDR3HooT8DiLOBu0LIySm1?usp=drive_link)

---

## Project Idea
This project provides an end-to-end data analysis of a multi-table Human Resources dataset (**8,200 total records** across **1,470 employees**, **6,709 performance reviews**, and lookup tables) to uncover key drivers of employee attrition, job satisfaction, compensation structure, and performance trends. By combining data cleaning, exploratory data analysis (EDA), machine learning forecasting, and interactive Tableau dashboards, the project empowers HR decision-makers to identify flight-risk employees and improve retention strategies.

---

## Team Members & Roles
* **Jessica Refaat:** End-to-end Data Cleaning & Preprocessing (`Python`, `Pandas`)
* **Mohamed Mostafa Osman:** Relational Data Modeling, SQL Database Querying, Business KPI Definition, and Metric Validation
* **Rawan Mohamed:** Interactive Tableau Dashboard & Story Design
* **Rana Sayed:** Feature Engineering, Predictive Modeling (`scikit-learn`), and Forecasting Visualizations

---

## Work Plan

| Stage | Workflow Phase | Key Activities & Deliverables | Tools & Technologies |
| :--- | :--- | :--- | :--- |
| **Stage 1** | Data Cleaning & Preprocessing | Audited raw multi-table records, standardized formatting, resolved missing values, fixed logical anomalies (such as performance reviews logged prior to hire dates and outlier training counts), and exported clean datasets. | Python (Pandas, NumPy), Google Colab |
| **Stage 2** | Relational Data Modeling | Designed the entity-relationship schema, defined primary and foreign keys across employee, performance, and lookup tables, and validated referential integrity for analytical querying. | SQL, ERD Modeling |
| **Stage 3** | Exploratory Data Analysis (EDA) | Formulated key business questions and analyzed workforce demographics, salary distributions, department-level turnover, and satisfaction drivers through statistical summaries and visual charts. | SQL, Python (Pandas, Matplotlib, Seaborn) |
| **Stage 4** | Predictive Modeling & Forecasting | Engineered relevant HR features and trained machine learning classification/forecasting models to identify high flight-risk segments and project future workforce attrition trends. | Python (Scikit-learn, Pandas, Matplotlib) |
| **Stage 5** | Dashboard & Executive Reporting | Built a multi-dashboard interactive Tableau Story covering Executive Overview, Compensation & Satisfaction, and Flight-Risk Action Tables, supported by a final analytical report and presentation. | Tableau Public, PowerPoint |

---

## Key Performance Indicators (KPIs)
* **Total Workforce Headcount:** 1,470 employees segmented by department, job role, and tenure.
* **Active Employees vs. Attrition Count:** Direct comparison of retained personnel versus departed staff.
* **Overall Attrition Rate:** 16% turnover benchmark analyzed across age brackets, income tiers, and satisfaction levels.
* **Average Monthly Income & Gender Pay Gap:** Compensation benchmarking across job roles, education levels, and gender.
* **Job & Environment Satisfaction Scores:** Employee sentiment metrics correlated with retention and performance.
* **Performance Evaluation Alignment:** Comparison of Manager Ratings vs. Self Ratings across 6,709 review records.
* **High Flight-Risk Headcount:** Identification of employees flagged with elevated turnover probability for proactive HR intervention.
