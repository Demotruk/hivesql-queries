-- Track voting activity of key Hispanic curation/onboarding accounts over time
SELECT
    YEAR(v.timestamp) AS yr,
    MONTH(v.timestamp) AS mo,
    v.voter,
    COUNT(*) AS votes_cast
FROM TxVotes v
WHERE v.voter IN (
    'cervantes', 'aliento', 'hispapro', 'la-colmena', 'appreciator',
    'curangel', 'discovery-it', 'ecency', 'hivebuzz', 'ocd',
    'rutablockchain', 'hiveblocks-es', 'theycallmedan', 'valueplan'
)
  AND v.timestamp >= '2020-01-01'
GROUP BY YEAR(v.timestamp), MONTH(v.timestamp), v.voter
ORDER BY v.voter, yr, mo
