-- Post-HF25 (2021+) impersonation and abuse pattern
-- Identify intro posts where payout is zero or very low despite many upvotes (the vote-farm signature)
SELECT TOP 30
    c.author,
    c.permlink,
    c.title,
    c.created,
    CAST(c.total_payout_value AS float) + CAST(c.curator_payout_value AS float) AS payout,
    c.net_votes,
    COUNT(CASE WHEN v.weight > 0 THEN 1 END) AS upvotes,
    COUNT(CASE WHEN v.weight < 0 THEN 1 END) AS downvotes
FROM Comments c
LEFT JOIN TxVotes v ON v.author = c.author AND v.permlink = c.permlink
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
  AND c.created >= '2022-01-01'
GROUP BY c.author, c.permlink, c.title, c.created, c.total_payout_value, c.curator_payout_value, c.net_votes
HAVING COUNT(CASE WHEN v.weight > 0 THEN 1 END) >= 100
   AND (CAST(c.total_payout_value AS float) + CAST(c.curator_payout_value AS float)) < 1.0
ORDER BY COUNT(CASE WHEN v.weight > 0 THEN 1 END) DESC
