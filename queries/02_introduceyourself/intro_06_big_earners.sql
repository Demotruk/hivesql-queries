-- Highest-earning #introduceyourself posts of all time
-- Likely surfaces legitimate high-profile newcomers AND famous scams/impersonations
SELECT TOP 50
    author,
    permlink,
    title,
    created,
    CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) AS total_payout,
    net_votes,
    net_rshares
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
ORDER BY CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) DESC
