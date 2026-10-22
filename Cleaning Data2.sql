-- 2. Standardize Data

SELECT *
FROM world_layoffs.layoffs_staging2;

-- Let's check the industry column to see if we have any NULL or empty values

SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL
   OR industry = ''
ORDER BY industry;

-- Let's take a closer look at these companies to see if we can find the missing industry values

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Bally%';

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Airbnb%';

-- Airbnb belongs to the travel industry, but its industry value is missing in some rows.
-- If another row for the same company has a valid industry value,
-- we can use it to populate the missing values automatically.
-- This approach is more efficient than checking each row manually,
-- especially when working with a large dataset.

-- First, let's replace empty strings with NULL values,
-- since NULL is easier to handle when working with missing data.

UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Now let's check the results

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL
   OR industry = ''
ORDER BY industry;

-- Next, let's populate the missing industry values using other rows
-- that belong to the same company and have a valid industry value.

UPDATE world_layoffs.layoffs_staging2 AS t1
JOIN world_layoffs.layoffs_staging2 AS t2
    ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL
  AND t2.industry <> '';

-- Let's check if any industry values are still missing.
-- Bally's appears to be one of the companies without another
-- valid industry value available in the dataset.

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL
   OR industry = ''
ORDER BY industry;

-- --------------------------------------------------

-- I also noticed that the Crypto industry has several different names.
-- Let's standardize them by using 'Crypto' for all variations.

SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

UPDATE world_layoffs.layoffs_staging2
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency', 'CryptoCurrency');

-- Now let's check the results to make sure the industry names are consistent.

SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

-- --------------------------------------------------

-- Let's check the full dataset again for any other inconsistencies.

SELECT *
FROM world_layoffs.layoffs_staging2;

-- I noticed that some country names are written as 'United States'
-- while others are written as 'United States.' with a period at the end.
-- Let's standardize these values by removing trailing periods.

SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

UPDATE world_layoffs.layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);

-- Let's check the country column again to make sure the values are standardized.

SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

-- --------------------------------------------------

-- Let's also standardize the date column.
-- First, let's check the current values.

SELECT *
FROM world_layoffs.layoffs_staging2;

-- The dates are currently stored as strings in MM/DD/YYYY format.
-- We can use STR_TO_DATE() to convert them into proper date values.

UPDATE world_layoffs.layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- Now let's change the data type of the date column to DATE.

ALTER TABLE world_layoffs.layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Let's check the results to make sure the date conversion worked correctly.

SELECT *
FROM world_layoffs.layoffs_staging2;


-- --------------------------------------------------
-- 3. Look at NULL Values

-- Let's check the NULL values in total_laid_off, percentage_laid_off,
-- and funds_raised_millions.
-- These missing values appear to be normal because some companies
-- may not have reported this information.
-- I don't want to replace them with zero because NULL means
-- the information is unknown, while zero means there were no layoffs.
-- Keeping these values as NULL will help us avoid misleading results
-- during the exploratory data analysis (EDA) phase.

-- For now, I don't see a need to change these NULL values.


-- --------------------------------------------------
-- 4. Remove Unnecessary Data

-- First, let's check the rows where total_laid_off is NULL.

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL;

-- Now let's check the rows where both total_laid_off
-- and percentage_laid_off are NULL.

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

-- These rows don't provide information about either the number
-- or the percentage of employees laid off.
-- Let's remove them because they won't be useful for our main analysis.
-- This assumes we don't need these rows for any other type of analysis.

DELETE FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

-- Let's check the dataset after removing these rows.

SELECT *
FROM world_layoffs.layoffs_staging2;

-- The row_num column was only used as a helper column during data cleaning.
-- Since we no longer need it, let's remove it.

ALTER TABLE world_layoffs.layoffs_staging2
DROP COLUMN row_num;

-- Finally, let's review the cleaned dataset.

SELECT *
FROM world_layoffs.layoffs_staging2;
