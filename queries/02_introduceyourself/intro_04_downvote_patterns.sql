-- Downvoting / policing pattern on intro posts
-- Counts posts where net_votes is lower than gross positive votes (i.e. some downvoting happened)
-- Also surfaces negative rshares and zero-payout posts (blacklisted/muted)
SELECT
    YEAR(created) AS yr,
    COUNT(*) AS total_posts,
    SUM(CASE WHEN net_rshares < 0 THEN 1 ELSE 0 END) AS net_negative_rshares,
    SUM(CASE WHEN abs_rshares > 0 AND net_rshares <= 0 THEN 1 ELSE 0 END) AS zeroed_by_downvote,
    SUM(CASE WHEN total_payout_value = 0 AND curator_payout_value = 0 THEN 1 ELSE 0 END) AS zero_payout,
    SUM(CASE WHEN total_payout_value > 0 THEN 1 ELSE 0 END) AS received_payout
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
GROUP BY YEAR(created)
ORDER BY yr
