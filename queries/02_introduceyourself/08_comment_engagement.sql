-- Average comments per post (engagement depth) for Spanish content
SELECT
    YEAR(created) AS yr,
    MONTH(created) AS mo,
    COUNT(*) AS root_posts,
    AVG(CAST(children AS FLOAT)) AS avg_comments_per_post
FROM Comments
WHERE depth = 0
  AND json_metadata LIKE '%"spanish"%'
  AND created >= '2020-01-01'
GROUP BY YEAR(created), MONTH(created)
ORDER BY yr, mo
