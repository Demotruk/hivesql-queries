-- Correct downvote/policing metric using TxVotes.weight < 0
-- This column is historical and not affected by the post-payout rshares reset
SELECT
    YEAR(c.created) AS yr,
    COUNT(DISTINCT c.ID) AS total_intro_posts,
    COUNT(DISTINCT CASE WHEN v.weight < 0 THEN c.ID END) AS posts_with_any_downvote,
    COUNT(CASE WHEN v.weight < 0 THEN 1 END) AS total_downvote_actions,
    COUNT(DISTINCT CASE WHEN v.weight < 0 THEN v.voter END) AS distinct_downvoters
FROM Comments c
LEFT JOIN TxVotes v ON v.author = c.author AND v.permlink = c.permlink
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
GROUP BY YEAR(c.created)
ORDER BY yr
