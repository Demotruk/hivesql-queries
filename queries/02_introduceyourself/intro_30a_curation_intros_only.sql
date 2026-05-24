-- Part A: intro-post upvotes per curation account per year
-- Cheap: the category filter on Comments is highly selective (~140k rows)
SELECT
    v.voter,
    YEAR(v.timestamp) AS yr,
    COUNT(*) AS intro_upvotes
FROM TxVotes v
INNER JOIN Comments c ON c.author = v.author AND c.permlink = v.permlink
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
  AND v.weight > 0
  AND v.voter IN (
      'ocdb','ocd','appreciator','ecency','esteemapp','curie','leo.voter','bdvoter',
      'theycallmedan','blocktrades','smooth','ned','steemit','aliento',
      'threespeak','tipu','buildawhale','good-karma','guiltyparties',
      'hivewatchers','steemcleaners','trafalgar','ranchorelaxo','acidyo'
  )
GROUP BY v.voter, YEAR(v.timestamp)
ORDER BY v.voter, yr
