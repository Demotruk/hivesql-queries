-- Downvote trends on Spanish content over time
SELECT
    YEAR(v.timestamp) AS yr,
    MONTH(v.timestamp) AS mo,
    COUNT(CASE WHEN v.weight < 0 THEN 1 END) AS downvotes,
    COUNT(CASE WHEN v.weight > 0 THEN 1 END) AS upvotes,
    COUNT(CASE WHEN v.weight < 0 THEN 1 END) * 100.0 / NULLIF(COUNT(*), 0) AS downvote_pct
FROM Comments c
JOIN TxVotes v ON c.author = v.author AND c.permlink = v.permlink
WHERE c.depth = 0
  AND c.json_metadata LIKE '%"spanish"%'
  AND c.created >= '2022-01-01'
GROUP BY YEAR(v.timestamp), MONTH(v.timestamp)
ORDER BY yr, mo
