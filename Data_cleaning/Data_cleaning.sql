create database world_layoffs;
use world_layoffs;

DROP TABLE IF EXISTS layoffs;

CREATE TABLE layoffs (
    company VARCHAR(255),
    location VARCHAR(255),
    industry VARCHAR(100),
    total_laid_off INT,
    percentage_laid_off DECIMAL(5,2),
    date VARCHAR(100),
    stage VARCHAR(100),
    country VARCHAR(100),
    funds_raised_millions INT
);

TRUNCATE TABLE layoffs;

-- Retrive the data
SELECT *
FROM layoffs;

-- Total number of records

SELECT count(*) FROM layoffs;

-- Data cleaning
-- Here layoffs is raw table we dont want to do anything on raw table so we would like to work on stagging 

SELECT * 
FROM layoffs;

-- created table layoffstaging similar layoffs
create table layoffs_stagging
like layoffs;

select * from layoffs_stagging;
-- Inserted a values in layoffs staging

INSERT INTO layoffs_stagging
SELECT * FROM layoffs;

select * from layoffs_stagging;

-- Step -  remove duplicates 
SELECT * 
FROM (
		SELECT *,
		ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,`date`,stage,country,funds_raised_millions) as rn
		FROM  layoffs_stagging
	) AS t
WHERE rn>1;

SELECT *
FROM layoffs_stagging
WHERE company like "%casper%";

-- deleting the duplicates

WITH duplicates AS (SELECT *,
							ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,`date`,stage,country,funds_raised_millions) as rn
					FROM  layoffs_stagging)
DELETE FROM duplicates
WHERE rn>1;


CREATE TABLE `layoffs_stagging_2` (
  `company` varchar(255) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `industry` varchar(100) DEFAULT NULL,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` decimal(5,2) DEFAULT NULL,
  `date` varchar(100) DEFAULT NULL,
  `stage` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `funds_raised_millions` int DEFAULT NULL,
  `row_number` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


INSERT INTO `layoffs_stagging_2`
SELECT *,
		ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,`date`,stage,country,funds_raised_millions) as rn
FROM  layoffs_stagging;

SELECT * 
FROM `layoffs_stagging_2`
WHERE `row_number`>1;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM `layoffs_stagging_2`
WHERE `row_number`>1;

SET SQL_SAFE_UPDATES = 1;

SELECT * 
FROM `layoffs_stagging_2`
WHERE `row_number`>1;

-- Standardising the data
-- removing white space

SELECT company,trim(company) as trimmed
FROM `layoffs_stagging_2`;

UPDATE layoffs_stagging_2
set company = trim(company); 

SELECT company
FROM layoffs_stagging_2;

-- Industry columns

SELECT DISTINCT industry
FROM layoffs_stagging_2
ORDER BY 1;

SELECT *
FROM layoffs_stagging_2
WHERE industry IN ( 'Crypto','Crypto currency','Cryptocurrency');

UPDATE layoffs_stagging_2
SET industry='Crypto'
WHERE industry LIKE 'Crypto%';

-- LOCATION TABLE

SELECT DISTINCT country 
FROM layoffs_stagging_2
ORDER BY 1;

SELECT DISTINCT country,trim(trailing '.' from country)
FROM  layoffs_stagging_2
ORDER BY 1;

UPDATE  layoffs_stagging_2
SET country = trim(TRAILING '.' FROM country)
WHERE country LIKE 'united states%';

SELECT DISTINCT country 
FROM layoffs_stagging_2
ORDER BY 1;


-- DATE column

SELECT `date`,
str_to_date(`date`,'%m/%d/%Y') as new_date
FROM layoffs_stagging_2;

UPDATE layoffs_stagging_2
SET `date`= str_to_date(`date`,'%m/%d/%Y');

ALTER TABLE layoffs_stagging_2 
MODIFY COLUMN `date` DATE;	

SELECT * 
FROM layoffs_stagging_2;


-- NULL AND BLANK VALUES
-- Industry column

SELECT *
FROM layoffs_stagging_2
WHERE industry is null;

SELECT *
FROM layoffs_stagging_2 as t1
JOIN layoffs_stagging_2 as t2
ON t1.company=t2.company
where t1.industry IS NULL  AND t2.industry IS NOT NULL;

update layoffs_stagging_2 as t1 
JOIN layoffs_stagging_2 as t2
ON t1.company=t2.company
SET t1.industry=t2.industry
WHERE t1.industry IS NULL  AND t2.industry IS NOT NULL;

SELECT *
FROM layoffs_stagging_2
WHERE industry IS NULL;

-- total laid off and percentage laid off

SELECT *
FROM layoffs_stagging_2
WHERE total_laid_off IS NULL and percentage_laid_off IS NULL;

DELETE 
FROM layoffs_stagging_2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

SELECT * FROM layoffs_stagging_2;


-- dropping columns

ALTER TABLE layoffs_stagging_2
DROP COLUMN `row_number`;

ALTER TABLE layoffs_stagging_2
ADD COLUMN rn_number int;

ALTER TABLE layoffs_stagging_2
DROP COLUMN rn_number;

SELECT *
FROM layoffs_stagging_2;






