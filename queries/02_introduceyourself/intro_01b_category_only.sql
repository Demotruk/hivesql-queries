-- Monthly usage of #introduceyourself as the primary category
-- Much faster than json_metadata LIKE scan
SELECT
    YEAR(created) AS yr,
    MONTH(created) AS mo,
    COUNT(*) AS total_posts,
    COUNT(DISTINCT author) AS unique_authors
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
GROUP BY YEAR(created), MONTH(created)
ORDER BY yr, mo
