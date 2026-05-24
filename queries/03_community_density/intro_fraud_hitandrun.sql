-- Find intro posts that earned meaningful payouts from accounts that
-- only ever posted 1-3 top-level posts total (hit-and-run fraud signal).
-- Bounded to 2016-2019 (the abuse era documented in the post).
-- Focuses on payouts >= $5 to find fraud that actually made money.

SELECT TOP 100
    c.author,
    c.permlink,
    c.title,
    c.created,
    c.total_payout_value + c.curator_payout_value AS total_payout,
    c.net_votes,
    c.children,
    a.post_count AS account_total_posts,
    a.created AS account_created
FROM Comments c
JOIN Accounts a ON a.name = c.author
WHERE c.category = 'introduceyourself'
    AND c.depth = 0
    AND c.created >= '2016-05-01'
    AND c.created < '2020-01-01'
    AND c.total_payout_value + c.curator_payout_value >= 5.0
    AND a.post_count <= 3
ORDER BY c.total_payout_value + c.curator_payout_value DESC
