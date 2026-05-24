-- Part B: TOTAL upvotes per curation account per year (no Comments join)
-- Scans only TxVotes rows for these voters — no expensive cross-table join
SELECT
    voter,
    YEAR(timestamp) AS yr,
    COUNT(*) AS total_upvotes
FROM TxVotes
WHERE weight > 0
  AND voter IN (
      'ocdb','ocd','appreciator','ecency','esteemapp','curie','leo.voter','bdvoter',
      'theycallmedan','blocktrades','smooth','ned','steemit','aliento',
      'threespeak','tipu','buildawhale','good-karma','guiltyparties',
      'hivewatchers','steemcleaners','trafalgar','ranchorelaxo','acidyo'
  )
GROUP BY voter, YEAR(timestamp)
ORDER BY voter, yr
