SELECT
    YEAR(created) AS yr,
    category AS community,
    COUNT(*) AS posts,
    COUNT(DISTINCT author) AS authors
FROM Comments
WHERE depth = 0
  AND json_metadata LIKE '%"spanish"%'
  AND created >= '2020-01-01'
GROUP BY YEAR(created), category
HAVING COUNT(*) > 50
ORDER BY yr DESC, posts DESC
