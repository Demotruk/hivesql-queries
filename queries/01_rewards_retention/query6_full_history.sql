-- Daily active authors across full Steem+Hive history
-- Steem launched March 2016, Hive forked March 2020
SELECT
    CAST(created AS DATE) AS post_date,
    COUNT(DISTINCT author) AS active_authors
FROM Comments
WHERE depth = 0
  AND created >= '2016-04-01'
  AND created < '2025-01-01'
GROUP BY CAST(created AS DATE)
ORDER BY post_date
