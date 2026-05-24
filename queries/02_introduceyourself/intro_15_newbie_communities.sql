-- Community-hosted onboarding posts as alternative to #introduceyourself
-- Key communities: aliento (hive-153850), OCD welcome, HiveBuzz, etc.
-- Identify where new users post their first post (excluding the intro tag itself)
WITH cohort AS (
    SELECT name, created
    FROM Accounts
    WHERE created >= '2021-01-01' AND created < '2026-01-01'
),
first_post AS (
    SELECT
        c.author,
        c.category,
        c.created,
        YEAR(c.created) AS yr,
        ROW_NUMBER() OVER (PARTITION BY c.author ORDER BY c.created) AS rn
    FROM Comments c
    INNER JOIN cohort co ON co.name = c.author
    WHERE c.depth = 0
      AND c.created <= DATEADD(day, 30, co.created)
)
SELECT
    category,
    yr,
    COUNT(*) AS first_posts
FROM first_post
WHERE rn = 1
GROUP BY category, yr
HAVING COUNT(*) >= 50
ORDER BY yr, first_posts DESC
