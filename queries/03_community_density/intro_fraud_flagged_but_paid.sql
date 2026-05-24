-- Find intro posts where @cheetah or @steemcleaners commented
-- (indicating plagiarism/identity-theft detection) but the post
-- still earned a positive payout — i.e., fraud that made money.
-- Bounded to 2016-2019.

SELECT TOP 100
    c.author,
    c.permlink,
    c.title,
    c.created,
    c.total_payout_value + c.curator_payout_value AS total_payout,
    c.net_votes,
    c.children,
    flag.author AS flagged_by,
    flag.body AS flag_comment_excerpt
FROM Comments c
JOIN Comments flag
    ON flag.parent_author = c.author
    AND flag.parent_permlink = c.permlink
    AND flag.author IN ('cheetah', 'steemcleaners')
WHERE c.category = 'introduceyourself'
    AND c.depth = 0
    AND c.created >= '2016-05-01'
    AND c.created < '2020-01-01'
    AND c.total_payout_value + c.curator_payout_value >= 1.0
ORDER BY c.total_payout_value + c.curator_payout_value DESC
