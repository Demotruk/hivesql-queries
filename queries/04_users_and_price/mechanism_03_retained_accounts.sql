-- Monthly retained new accounts: accounts created in month M that posted again in month M+3.
-- This measures REAL network growth, not drive-by signups.
-- Run as a single query since it aggregates to monthly (small result set).
-- Bounded to full history.

SELECT
    FORMAT(a.created, 'yyyy-MM') AS cohort_month,
    COUNT(DISTINCT a.name) AS new_accounts,
    COUNT(DISTINCT CASE
        WHEN EXISTS (
            SELECT 1 FROM Comments c
            WHERE c.author = a.name
              AND c.depth = 0
              AND c.created >= DATEADD(month, 3, DATEFROMPARTS(YEAR(a.created), MONTH(a.created), 1))
              AND c.created < DATEADD(month, 4, DATEFROMPARTS(YEAR(a.created), MONTH(a.created), 1))
        ) THEN a.name
    END) AS retained_3m
FROM Accounts a
WHERE a.created >= '2016-04-01' AND a.created < '2024-07-01'
GROUP BY FORMAT(a.created, 'yyyy-MM')
ORDER BY FORMAT(a.created, 'yyyy-MM')
