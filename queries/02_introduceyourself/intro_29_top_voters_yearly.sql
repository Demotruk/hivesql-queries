-- Top upvoters on #introduceyourself posts by year
-- Uses TxVotes.weight to distinguish upvotes from downvotes
WITH ranked AS (
    SELECT
        v.voter,
        YEAR(v.timestamp) AS yr,
        COUNT(*) AS upvote_count,
        ROW_NUMBER() OVER (PARTITION BY YEAR(v.timestamp) ORDER BY COUNT(*) DESC) AS rn
    FROM TxVotes v
    INNER JOIN Comments c ON c.author = v.author AND c.permlink = v.permlink
    WHERE c.depth = 0
      AND c.category = 'introduceyourself'
      AND v.weight > 0
    GROUP BY v.voter, YEAR(v.timestamp)
)
SELECT yr, voter, upvote_count
FROM ranked
WHERE rn <= 15
ORDER BY yr, upvote_count DESC
