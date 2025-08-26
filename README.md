# 📊 Company Layoffs Analysis

## 📌 Overview
This project analyzes global company layoffs using SQL.  
The dataset (`layoffs`) contains details such as company, industry, stage, location, date, and number of employees laid off.  
The goal is to uncover insights about **which companies, industries, and time periods** were most impacted by layoffs.

---

## 🛠️ Tools & Technologies
- **SQL (MySQL 8.0)** → Data cleaning, transformation, aggregation
- **CTEs & Window Functions** → Ranking, cumulative analysis
- **GitHub** → Version control and project sharing

---

## 📂 Dataset
- **Table Name:** `layoffs_stagging_2`
- **Columns Used:**
  - `company`
  - `industry`
  - `stage` (Startup, Growth, Post-IPO, etc.)
  - `location`
  - `date`
  - `total_laid_off`

---

## 🔍 Analysis Performed
1. **Company-wise Analysis**  
   - Total layoffs by company  
   - Top companies with repeated layoffs across years  

2. **Industry-wise Analysis**  
   - Total layoffs by industry  
   - Ranking of industries with highest layoffs  

3. **Stage-wise Analysis**  
   - Layoffs grouped by company stage  

4. **Time-series Analysis**  
   - Yearly layoffs trend  
   - Monthly layoffs trend (YYYY-MM)  
   - Cumulative layoffs over time  

5. **Top-N Analysis**  
   - Top 5 companies by layoffs each year  
   - Companies consistently in top 5 across years  

---

## 📊 Example Queries
- **Company-wise total layoffs:**
  ```sql
  SELECT company, SUM(total_laid_off) AS total_laid_off_company_wise
  FROM layoffs_stagging_2
  GROUP BY company
  ORDER BY total_laid_off_company_wise DESC;
