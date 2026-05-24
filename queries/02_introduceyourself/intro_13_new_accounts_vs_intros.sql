-- Compare monthly new account creation rate vs monthly #introduceyourself usage
-- Key question: what share of new accounts actually used the tag?
WITH monthly_accounts AS (
    SELECT
        YEAR(created) AS yr,
        MONTH(created) AS mo,
        COUNT(*) AS new_accounts
    FROM Accounts
    WHERE created >= '2016-01-01'
      AND created < '2026-05-01'
    GROUP BY YEAR(created), MONTH(created)
),
monthly_intros AS (
    SELECT
        YEAR(c.created) AS yr,
        MONTH(c.created) AS mo,
        COUNT(DISTINCT c.author) AS intro_authors_newbie
    FROM Comments c
    INNER JOIN Accounts a ON a.name = c.author
    WHERE c.depth = 0
      AND c.category = 'introduceyourself'
      AND DATEDIFF(day, a.created, c.created) <= 30
    GROUP BY YEAR(c.created), MONTH(c.created)
)
SELECT
    ma.yr,
    ma.mo,
    ma.new_accounts,
    COALESCE(mi.intro_authors_newbie, 0) AS intro_authors_newbie
FROM monthly_accounts ma
LEFT JOIN monthly_intros mi ON mi.yr = ma.yr AND mi.mo = ma.mo
ORDER BY ma.yr, ma.mo
