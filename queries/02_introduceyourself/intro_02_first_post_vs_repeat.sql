-- How often is #introduceyourself used by brand-new accounts vs. established ones?
-- Classify intro posts by days-since-account-creation at time of post
SELECT
    YEAR(c.created) AS yr,
    CASE
        WHEN DATEDIFF(day, a.created, c.created) <= 7 THEN '1_within_week'
        WHEN DATEDIFF(day, a.created, c.created) <= 30 THEN '2_within_month'
        WHEN DATEDIFF(day, a.created, c.created) <= 180 THEN '3_within_6mo'
        ELSE '4_over_6mo'
    END AS account_age_bucket,
    COUNT(*) AS posts,
    COUNT(DISTINCT c.author) AS authors
FROM Comments c
INNER JOIN Accounts a ON a.name = c.author
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
GROUP BY YEAR(c.created),
    CASE
        WHEN DATEDIFF(day, a.created, c.created) <= 7 THEN '1_within_week'
        WHEN DATEDIFF(day, a.created, c.created) <= 30 THEN '2_within_month'
        WHEN DATEDIFF(day, a.created, c.created) <= 180 THEN '3_within_6mo'
        ELSE '4_over_6mo'
    END
ORDER BY yr, account_age_bucket
