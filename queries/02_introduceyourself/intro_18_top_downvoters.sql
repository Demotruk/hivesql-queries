-- Who are the most active downvoters of intro posts in the Hive era?
-- This identifies the abuse-fighting infrastructure
SELECT TOP 40
    v.voter,
    COUNT(*) AS downvote_actions,
    COUNT(DISTINCT c.author) AS distinct_authors_downvoted,
    MIN(v.timestamp) AS first_downvote,
    MAX(v.timestamp) AS last_downvote
FROM TxVotes v
INNER JOIN Comments c ON c.author = v.author AND c.permlink = v.permlink
WHERE v.weight < 0
  AND c.depth = 0
  AND c.category = 'introduceyourself'
  AND v.timestamp >= '2020-03-20'  -- Hive era
GROUP BY v.voter
ORDER BY COUNT(*) DESC
