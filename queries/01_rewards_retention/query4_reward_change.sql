-- Query 4: For established users (account created <2022), compare their
-- avg reward per post in Q1 2023 vs Q3 2023, and check if they posted in Q1 2024.
-- This lets us see: if an established user's rewards DROP, do they leave?
WITH EstUsers AS (
    SELECT name, created AS account_created
    FROM Accounts
    WHERE created < '2022-01-01'
),
Q1Activity AS (
    SELECT
        c.author,
        COUNT(*) AS q1_posts,
        AVG(c.total_payout_value + c.curator_payout_value) AS q1_avg_payout
    FROM Comments c
    JOIN EstUsers u ON c.author = u.name
    WHERE c.depth = 0
      AND c.created >= '2023-01-01' AND c.created < '2023-04-01'
    GROUP BY c.author
),
Q3Activity AS (
    SELECT
        c.author,
        COUNT(*) AS q3_posts,
        AVG(c.total_payout_value + c.curator_payout_value) AS q3_avg_payout
    FROM Comments c
    JOIN EstUsers u ON c.author = u.name
    WHERE c.depth = 0
      AND c.created >= '2023-07-01' AND c.created < '2023-10-01'
    GROUP BY c.author
),
Q1_2024 AS (
    SELECT DISTINCT c.author
    FROM Comments c
    JOIN EstUsers u ON c.author = u.name
    WHERE c.depth = 0
      AND c.created >= '2024-01-01' AND c.created < '2024-04-01'
)
SELECT
    q1.author,
    q1.q1_posts,
    q1.q1_avg_payout,
    q3.q3_posts,
    q3.q3_avg_payout,
    CASE WHEN later.author IS NOT NULL THEN 1 ELSE 0 END AS active_q1_2024
FROM Q1Activity q1
JOIN Q3Activity q3 ON q1.author = q3.author
LEFT JOIN Q1_2024 later ON q1.author = later.author
