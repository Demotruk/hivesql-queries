-- Daily count of distinct authors making top-level posts, from Hive launch to end of 2024
SELECT
    CAST(created AS DATE) AS post_date,
    COUNT(DISTINCT author) AS active_authors
FROM Comments
WHERE depth = 0
  AND created >= '2020-03-20'
  AND created < '2025-01-01'
GROUP BY CAST(created AS DATE)
ORDER BY post_date
