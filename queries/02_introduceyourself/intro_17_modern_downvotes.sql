-- Look at the most-downvoted intro posts in the modern Hive era (2021+)
-- Use TxVotes since net_rshares is cleared post-payout
SELECT TOP 50
    c.author,
    c.permlink,
    c.title,
    c.created,
    CAST(c.total_payout_value AS float) + CAST(c.curator_payout_value AS float) AS payout,
    c.net_votes,
    COUNT(CASE WHEN v.weight < 0 THEN 1 END) AS downvotes,
    COUNT(CASE WHEN v.weight > 0 THEN 1 END) AS upvotes
FROM Comments c
LEFT JOIN TxVotes v ON v.author = c.author AND v.permlink = c.permlink
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
  AND c.created >= '2021-01-01'
GROUP BY c.author, c.permlink, c.title, c.created, c.total_payout_value, c.curator_payout_value, c.net_votes
HAVING COUNT(CASE WHEN v.weight < 0 THEN 1 END) >= 3
ORDER BY COUNT(CASE WHEN v.weight < 0 THEN 1 END) DESC
