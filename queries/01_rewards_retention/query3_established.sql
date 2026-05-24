-- Query 3: Established users — accounts created before 2022 who posted in Jan 2023
-- Get their Jan 2023 activity + rewards, then check if they posted in Apr-Jun 2023
WITH Established AS (
    SELECT DISTINCT c.author
    FROM Accounts u
    JOIN Comments c
        ON c.author = u.name
        AND c.depth = 0
        AND c.created >= '2023-01-01'
        AND c.created < '2023-02-01'
    WHERE u.created < '2022-01-01'
),
JanActivity AS (
    SELECT
        c.author,
        COUNT(*) AS jan_posts,
        AVG(c.total_payout_value + c.curator_payout_value) AS avg_total_payout,
        SUM(c.total_payout_value + c.curator_payout_value) AS sum_total_payout
    FROM Comments c
    JOIN Established e ON c.author = e.author
    WHERE c.depth = 0
      AND c.created >= '2023-01-01'
      AND c.created < '2023-02-01'
    GROUP BY c.author
),
LaterActivity AS (
    SELECT
        c.author,
        COUNT(*) AS posts_apr_jun
    FROM Comments c
    JOIN Established e ON c.author = e.author
    WHERE c.depth = 0
      AND c.created >= '2023-04-01'
      AND c.created < '2023-07-01'
    GROUP BY c.author
)
SELECT
    j.author,
    j.jan_posts,
    j.avg_total_payout,
    j.sum_total_payout,
    ISNULL(l.posts_apr_jun, 0) AS posts_apr_jun
FROM JanActivity j
LEFT JOIN LaterActivity l ON j.author = l.author
