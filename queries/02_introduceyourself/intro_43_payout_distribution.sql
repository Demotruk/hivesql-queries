-- Distribution of stakeholder voting support (measured by post payout)
-- on 2023-cohort newcomer first posts, by ritual group.
-- Safe: operates only on the already-scoped 2023 cohort first-post set.
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    SELECT co.name AS author, co.acc_created, c.category, c.created,
           CAST(c.total_payout_value AS float) + CAST(c.curator_payout_value AS float) AS payout
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 30, co.acc_created)
),
first_post AS (
    SELECT author, category, payout,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
),
classified AS (
    SELECT payout,
        CASE
            WHEN category = 'introduceyourself' THEN 'A_intro_tag'
            WHEN category = 'hive-110011' THEN 'B1_Aliento'
            WHEN category = 'hive-153850' THEN 'B2_HiveLearners'
            WHEN category = 'hive-109667' THEN 'B3_IntroduceYourselfComm'
            ELSE 'C_topical'
        END AS ritual_group
    FROM first_post WHERE rn = 1
)
SELECT
    ritual_group,
    COUNT(*) AS n,
    ROUND(AVG(payout), 2) AS avg_payout,
    SUM(CASE WHEN payout < 1    THEN 1 ELSE 0 END) AS n_under_1,
    SUM(CASE WHEN payout >= 1 AND payout < 5 THEN 1 ELSE 0 END) AS n_1_to_5,
    SUM(CASE WHEN payout >= 5 AND payout < 20 THEN 1 ELSE 0 END) AS n_5_to_20,
    SUM(CASE WHEN payout >= 20 AND payout < 50 THEN 1 ELSE 0 END) AS n_20_to_50,
    SUM(CASE WHEN payout >= 50 THEN 1 ELSE 0 END) AS n_50_plus,
    ROUND(MAX(payout), 2) AS max_payout
FROM classified
GROUP BY ritual_group
ORDER BY ritual_group
