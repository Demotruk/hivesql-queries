-- Earliest #introduceyourself posts in the blockchain
-- Also check the 'introduction' alternate tag
SELECT TOP 30
    author,
    permlink,
    title,
    created,
    CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) AS total_payout,
    net_votes
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
ORDER BY created ASC
