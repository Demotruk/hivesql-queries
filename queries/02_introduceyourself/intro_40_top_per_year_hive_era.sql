-- Top-5 highest-earning intro posts per year in the Hive era (post-fork 2020)
-- Measures the ceiling of intro-post rewards under the modern reward curve
-- Cheap: category filter is selective; small result set.
WITH ranked AS (
    SELECT
        YEAR(created) AS yr,
        author,
        permlink,
        LEFT(title, 80) AS title,
        created,
        CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) AS payout,
        net_votes,
        ROW_NUMBER() OVER (
            PARTITION BY YEAR(created)
            ORDER BY CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) DESC
        ) AS rn
    FROM Comments
    WHERE depth = 0
      AND category = 'introduceyourself'
      AND created >= '2020-03-20'  -- Hive era only
      AND created < '2026-01-01'
)
SELECT yr, rn, author, title, payout, net_votes
FROM ranked
WHERE rn <= 5
ORDER BY yr, rn
