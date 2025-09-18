-- EDA

-- From the layoffs dataset, find the total number of employees laid off by each company. 
-- Display the results company-wise, sorted so that the companies with the highest layoffs appear at the top.


SELECT company,sum(total_laid_off) as total_laid_off_company_wise
FROM layoffs_stagging_2
GROUP BY 1
ORDER BY total_laid_off_company_wise DESC;

-- From the layoffs dataset, calculate the total number of employees laid off by each industry. List industries in descending order of total layoffs.

SELECT industry,sum(total_laid_off) as total_laid_off_industry_wise
FROM layoffs_stagging_2
GROUP BY 1
ORDER BY total_laid_off_industry_wise DESC;

-- year wise laid off 

-- From the layoffs dataset, calculate the total number of employees laid off by each year . List year in descending order of total layoffs.
SELECT YEAR(`date`) as year_wise,
		sum(total_laid_off) as total_laid
FROM layoffs_stagging_2
WHERE YEAR(`date`) IS NOT NULL
GROUP BY 1
ORDER BY total_laid DESC;

-- month wise along with year
-- From the layoffs dataset, calculate the total number of employees laid off per month (broken down by year and month). Display the results in chronological order.

SELECT YEAR(`date`) as year_wise,
		MONTH(`date`) as month_wise,
		sum(total_laid_off) as total_laid
FROM layoffs_stagging_2
WHERE YEAR(`date`) IS NOT NULL
GROUP BY 1,2
ORDER BY 1,2;

--  From the layoffs dataset, calculate the total number of layoffs grouped by company stage (e.g., startup, growth, post-IPO, etc.). 
-- Sort the results so that the stage with the highest layoffs appears first."
--  Which stage of companies was most affected by layoffs overall?

SELECT stage,sum(total_laid_off) as total_laid
FROM layoffs_stagging_2
GROUP BY 1
ORDER BY total_laid DESC ;

-- From the layoffs dataset, compute the total layoffs per month (in YYYY-MM format), ordered chronologically.
-- How have layoffs trended month-by-month over time?

SELECT substring(`date`,1,7) as year_month_wise,sum(total_laid_off) as total_laid
FROM layoffs_stagging_2
WHERE substring(`date`,1,7) IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- ROLLING
-- From the layoffs table, compute total layoffs for each month (YYYY-MM) and also report a running cumulative total across months ordered chronologically.

WITH rolling AS(SELECT substring(`date`,1,7) as year_month_wise,sum(total_laid_off) as total_laid
				FROM layoffs_stagging_2
				WHERE substring(`date`,1,7) IS NOT NULL
				GROUP BY 1
				ORDER BY 1
                )
SELECT year_month_wise,
		total_laid,
		sum(total_laid) over(ORDER BY year_month_wise) as cum_sum
FROM rolling;
				
                
-- COMPANY AND YEAR WISE LAID OFF
-- For the company Ola, display the number of layoffs that occurred each year, along with a row number that orders the years chronologically for that company.

SELECT company,year(`date`) as year_wise,sum(total_laid_off) as total_laid
FROM layoffs_stagging_2
GROUP BY 1,2
ORDER BY 1 ASC;

SELECT * 
FROM (
		SELECT company,
				year(`date`) as year_wise,
				sum(total_laid_off) as total_laid,
				ROW_NUMBER() OVER (PARTITION BY company ORDER BY year(`date`) ASC ) AS rn
		FROM layoffs_stagging_2
		GROUP BY 1,2
		ORDER BY 1 ASC
        )
AS t
WHERE company = 'ola';


-- year with company  max laid off
-- From the layoffs dataset, identify the companies that appeared in the top 5 companies with the highest layoffs in at least two different years. 
-- Return the company name along with the number of years they ranked in the top five 

WITH year_company(year_wise,company,total_laid) as (
													SELECT year(`date`) as year_wise,
															company,
															sum(total_laid_off) as total_laid
													FROM layoffs_stagging_2
													GROUP BY 1,2
													ORDER BY 1,total_laid DESC
                                                    ),
rank_wise as ( SELECT *,
					DENSE_RANK() OVER(PARTITION BY year_wise ORDER BY total_laid DESC) AS rnk
				FROM year_company
				WHERE total_laid IS NOT NULL
            ),
top_five as (SELECT *
			FROM rank_wise
            WHERE rnk<=5 and year_wise IS NOT NULL
            )
            
SELECT company,count(company) as cnt
FROM top_five
GROUP BY 1
HAVING cnt>=2;
