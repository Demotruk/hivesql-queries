-- Monthly usage of #introduceyourself tag over all time
-- Covers both category (first tag) and json_metadata tags
SELECT
    YEAR(created) AS yr,
    MONTH(created) AS mo,
    COUNT(*) AS total_posts,
    COUNT(DISTINCT author) AS unique_authors
FROM Comments
WHERE depth = 0
  AND (category = 'introduceyourself'
       OR json_metadata LIKE '%"introduceyourself"%')
GROUP BY YEAR(created), MONTH(created)
ORDER BY yr, mo
