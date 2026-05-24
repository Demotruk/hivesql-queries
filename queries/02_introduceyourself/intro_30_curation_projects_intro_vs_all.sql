-- Compare major curation projects' engagement with intro posts vs. everything else
-- For each curation account, count:
--   - upvotes on intro posts per year
--   - upvotes on all top-level posts per year
-- So we can see if engagement shifted away from intros specifically
SELECT
    v.voter,
    YEAR(v.timestamp) AS yr,
    SUM(CASE WHEN c.category = 'introduceyourself' THEN 1 ELSE 0 END) AS intro_upvotes,
    COUNT(*) AS all_top_level_upvotes,
    100.0 * SUM(CASE WHEN c.category = 'introduceyourself' THEN 1 ELSE 0 END) / COUNT(*) AS intro_share_pct
FROM TxVotes v
INNER JOIN Comments c ON c.author = v.author AND c.permlink = v.permlink
WHERE c.depth = 0
  AND v.weight > 0
  AND v.voter IN (
      'ocdb','ocd','appreciator','ecency','esteemapp','curie','leo.voter','bdvoter',
      'theycallmedan','blocktrades','smooth','ned','steemit','aliento','hive-learners',
      'threespeak','tipu','buildawhale','good-karma','guiltyparties','hivewatchers',
      'steemcleaners','trafalgar','ranchorelaxo','acidyo'
  )
GROUP BY v.voter, YEAR(v.timestamp)
HAVING COUNT(*) >= 100
ORDER BY v.voter, yr
