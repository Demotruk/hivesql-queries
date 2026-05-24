-- Whale votes (accounts with >100K HP) on Spanish-tagged posts over time
-- Using Accounts table for vesting_shares as proxy for HP
WITH whales AS (
    SELECT name
    FROM Accounts
    WHERE vesting_shares > 200000000  -- ~100K HP roughly (vesting shares in VESTS)
)
SELECT
    YEAR(c.created) AS yr,
    COUNT(DISTINCT v.voter) AS whale_voters,
    COUNT(*) AS whale_votes_on_spanish,
    COUNT(DISTINCT c.author) AS authors_receiving_whale_votes
FROM Comments c
JOIN TxVotes v ON c.author = v.author AND c.permlink = v.permlink
JOIN whales w ON v.voter = w.name
WHERE c.depth = 0
  AND c.json_metadata LIKE '%"spanish"%'
  AND c.created >= '2020-01-01'
  AND v.weight > 0
GROUP BY YEAR(c.created)
ORDER BY yr
