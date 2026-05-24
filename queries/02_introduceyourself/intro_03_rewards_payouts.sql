-- Rewards, payouts, and vote patterns on intro posts over time
-- Gives a sense of how lucrative the tag was (and when it collapsed)
SELECT
    YEAR(created) AS yr,
    MONTH(created) AS mo,
    COUNT(*) AS posts,
    AVG(CAST(total_payout_value AS float) + CAST(curator_payout_value AS float)) AS avg_total_payout,
    SUM(CAST(total_payout_value AS float) + CAST(curator_payout_value AS float)) AS sum_total_payout,
    AVG(CAST(net_votes AS float)) AS avg_net_votes,
    AVG(CAST(body_length AS float)) AS avg_body_length
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
GROUP BY YEAR(created), MONTH(created)
ORDER BY yr, mo
