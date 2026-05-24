-- Biggest downvoted #introduceyourself posts — likely scams that were policed
SELECT TOP 50
    author,
    permlink,
    title,
    created,
    CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) AS total_payout,
    net_votes,
    net_rshares,
    abs_rshares
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
  AND net_rshares < 0
ORDER BY abs_rshares DESC
