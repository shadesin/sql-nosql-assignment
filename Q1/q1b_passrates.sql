-- q1b_passrates.sql
-- Pass Rates by Gender, Age Band, and City (single query)

USE admissions;

-- Pass rate by Gender
SELECT 'Gender' AS dimension,
       Gender AS dimension_value,
       Stage,
       ROUND(100.0 * SUM(Status = 'Pass') / COUNT(*), 2) AS pass_percentage,
       COUNT(*) AS total
FROM masters_raw
GROUP BY dimension_value, Stage

UNION ALL

-- Pass rate by Age Band
SELECT 'Age_Band' AS dimension,
       CASE
         WHEN Age BETWEEN 18 AND 20 THEN '18-20'
         WHEN Age BETWEEN 21 AND 23 THEN '21-23'
         WHEN Age BETWEEN 24 AND 25 THEN '24-25'
         ELSE 'unknown'
       END AS dimension_value,
       Stage,
       ROUND(100.0 * SUM(Status = 'Pass') / COUNT(*), 2) AS pass_percentage,
       COUNT(*) AS total
FROM masters_raw
GROUP BY dimension_value, Stage

UNION ALL

-- Pass rate by City
SELECT 'City' AS dimension,
       City AS dimension_value,
       Stage,
       ROUND(100.0 * SUM(Status = 'Pass') / COUNT(*), 2) AS pass_percentage,
       COUNT(*) AS total
FROM masters_raw
GROUP BY dimension_value, Stage

ORDER BY dimension, dimension_value, Stage;