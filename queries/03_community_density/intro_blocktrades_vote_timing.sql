-- Check @blocktrades voting pattern on introduceyourself posts.
-- How quickly after post creation did the vote arrive?
-- Scoped to 2017-2018 (the fraud-relevant era).
-- Category filter on Comments keeps the join manageable.

SELECT TOP 200
    c.author,
    c.permlink,
    c.created AS post_created,
    v.timestamp AS vote_timestamp,
    DATEDIFF(MINUTE, c.created, v.timestamp) AS minutes_after_post,
    v.weight AS vote_weight,
    c.total_payout_value + c.curator_payout_value AS total_payout
FROM Comments c
JOIN TxVotes v
    ON v.author = c.author
    AND v.permlink = c.permlink
    AND v.voter = 'blocktrades'
WHERE c.category = 'introduceyourself'
    AND c.depth = 0
    AND c.created >= '2017-01-01'
    AND c.created < '2019-01-01'
    AND v.timestamp >= '2017-01-01'
    AND v.timestamp < '2019-01-01'
ORDER BY c.created DESC
