SELECT
    YEAR(created) AS yr,
    MONTH(created) AS mo,
    COUNT(DISTINCT author) AS unique_authors,
    COUNT(*) AS total_posts
FROM Comments
WHERE depth = 0
  AND json_metadata LIKE '%"spanish"%'
  AND created >= '2020-01-01'
GROUP BY YEAR(created), MONTH(created)
ORDER BY yr, mo
