SELECT
    YEAR(created) AS yr,
    COUNT(DISTINCT author) AS unique_authors,
    COUNT(*) AS total_posts,
    COUNT(*) * 1.0 / COUNT(DISTINCT author) AS posts_per_author
FROM Comments
WHERE depth = 0
  AND json_metadata LIKE '%"spanish"%'
  AND created >= '2020-01-01'
GROUP BY YEAR(created)
ORDER BY yr
