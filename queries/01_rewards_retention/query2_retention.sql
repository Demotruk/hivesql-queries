-- Query 2: For the same cohort (accounts created Jan-Sep 2023 who posted
-- in first 30 days), count their posts in months 3-6 after creation
WITH Cohort AS (
    SELECT DISTINCT c.author, u.created AS account_created
    FROM Accounts u
    JOIN Comments c
        ON c.author = u.name
        AND c.depth = 0
        AND c.created >= u.created
        AND c.created < DATEADD(day, 30, u.created)
    WHERE u.created >= '2023-01-01'
      AND u.created < '2023-10-01'
)
SELECT
    co.author,
    COUNT(c2.author) AS posts_3to6mo
FROM Cohort co
LEFT JOIN Comments c2
    ON c2.author = co.author
    AND c2.depth = 0
    AND c2.created >= DATEADD(month, 3, co.account_created)
    AND c2.created < DATEADD(month, 6, co.account_created)
GROUP BY co.author
