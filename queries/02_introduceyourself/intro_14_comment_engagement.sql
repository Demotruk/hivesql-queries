-- Comments / replies on #introduceyourself posts over time
-- Captures how much the community actually engaged with intros (welcomes, etc.)
SELECT
    YEAR(c.created) AS yr,
    COUNT(*) AS intro_posts,
    AVG(CAST(c.children AS float)) AS avg_replies,
    SUM(CAST(c.children AS bigint)) AS total_replies
FROM Comments c
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
GROUP BY YEAR(c.created)
ORDER BY yr
