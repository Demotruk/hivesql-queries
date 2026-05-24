-- Who is creating the accounts that use #introduceyourself?
-- Join to VOAccountCreateds (account_create, claim_account variants) via TxAccountCreates
-- Shows onboarding platforms (hiveonboard, ecency, ocd, etc.)
SELECT
    a.recovery_account AS creator,
    YEAR(c.created) AS yr,
    COUNT(DISTINCT c.author) AS intro_posters
FROM Comments c
INNER JOIN Accounts a ON a.name = c.author
WHERE c.depth = 0
  AND c.category = 'introduceyourself'
  AND c.created >= '2020-03-20'  -- Hive era only
  AND DATEDIFF(day, a.created, c.created) <= 30
GROUP BY a.recovery_account, YEAR(c.created)
HAVING COUNT(DISTINCT c.author) >= 5
ORDER BY yr, intro_posters DESC
