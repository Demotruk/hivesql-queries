-- How has intro post length / quality changed over time?
-- Body length and median payout per year
SELECT
    YEAR(created) AS yr,
    COUNT(*) AS posts,
    AVG(CAST(body_length AS float)) AS avg_body_length,
    AVG(CAST(net_votes AS float)) AS avg_votes
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
GROUP BY YEAR(created)
ORDER BY yr
