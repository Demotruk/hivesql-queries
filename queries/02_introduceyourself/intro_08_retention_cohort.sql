-- Retention comparison: users who DID vs DID NOT use #introduceyourself tag
-- Cohort: accounts created Jan 2017 - Dec 2023, by year
-- "Used intro" = posted any top-level post with category='introduceyourself' within their first 30 days
-- "Retained" = posted any top-level post 90-180 days after account creation
WITH cohort AS (
    SELECT
        a.name AS author,
        a.created AS account_created,
        YEAR(a.created) AS cohort_year
    FROM Accounts a
    WHERE a.created >= '2017-01-01'
      AND a.created < '2024-01-01'
),
used_intro AS (
    SELECT DISTINCT c.author
    FROM Comments c
    INNER JOIN cohort co ON co.author = c.author
    WHERE c.depth = 0
      AND c.category = 'introduceyourself'
      AND c.created <= DATEADD(day, 30, co.account_created)
),
retained AS (
    SELECT DISTINCT c.author
    FROM Comments c
    INNER JOIN cohort co ON co.author = c.author
    WHERE c.depth = 0
      AND c.created >= DATEADD(day, 90, co.account_created)
      AND c.created <= DATEADD(day, 180, co.account_created)
),
made_any_post AS (
    SELECT DISTINCT c.author
    FROM Comments c
    INNER JOIN cohort co ON co.author = c.author
    WHERE c.depth = 0
      AND c.created <= DATEADD(day, 30, co.account_created)
)
SELECT
    co.cohort_year,
    COUNT(*) AS total_accounts,
    SUM(CASE WHEN mp.author IS NOT NULL THEN 1 ELSE 0 END) AS posted_in_first_month,
    SUM(CASE WHEN ui.author IS NOT NULL THEN 1 ELSE 0 END) AS used_intro_tag,
    SUM(CASE WHEN mp.author IS NOT NULL AND ui.author IS NULL THEN 1 ELSE 0 END) AS posted_no_intro,
    SUM(CASE WHEN ui.author IS NOT NULL AND r.author IS NOT NULL THEN 1 ELSE 0 END) AS intro_retained,
    SUM(CASE WHEN mp.author IS NOT NULL AND ui.author IS NULL AND r.author IS NOT NULL THEN 1 ELSE 0 END) AS no_intro_retained
FROM cohort co
LEFT JOIN made_any_post mp ON mp.author = co.author
LEFT JOIN used_intro ui ON ui.author = co.author
LEFT JOIN retained r ON r.author = co.author
GROUP BY co.cohort_year
ORDER BY co.cohort_year
