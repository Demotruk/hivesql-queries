-- Did @steemit / @steemitblog / @ned formally curate intros in the early era?
-- Count votes on intro posts from Steemit Inc accounts by year
SELECT
    v.voter,
    YEAR(c.created) AS yr,
    COUNT(*) AS votes_on_intros,
    SUM(CASE WHEN v.weight > 0 THEN 1 ELSE 0 END) AS upvotes,
    SUM(CASE WHEN v.weight < 0 THEN 1 ELSE 0 END) AS downvotes
FROM TxVotes v
INNER JOIN Comments c ON c.author = v.author AND c.permlink = v.permlink
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
  AND v.voter IN ('steemit','steemitblog','ned','dan','steem','hiveio','smooth','val-b','val-a','dantheman')
GROUP BY v.voter, YEAR(c.created)
ORDER BY yr, votes_on_intros DESC
