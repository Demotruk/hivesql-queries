-- First-post quality by ritual group (2023 cohort)
-- Same CTE structure as intro_33 — adds columns from Comments
-- to characterize what newcomers' first posts look like.
--
-- Columns surfaced:
--   - n:                 total first-posters in group
--   - avg_body_len:      effort proxy (longer = higher commitment)
--   - avg_replies:       reception proxy (Comments.children = rolled-up reply count)
--   - avg_payout:        rewards received on first post (HBD)
--   - avg_votes:         attention received
--   - pct_spanish:       share of posts with body_language='es'
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    SELECT
        co.name AS author,
        co.acc_created,
        c.category,
        c.created,
        c.body_length,
        c.children,
        CAST(c.total_payout_value AS float) + CAST(c.curator_payout_value AS float) AS payout,
        c.net_votes,
        c.body_language
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 30, co.acc_created)
),
first_post AS (
    SELECT
        author, acc_created, category,
        body_length, children, payout, net_votes, body_language,
        ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
),
classified AS (
    SELECT
        *,
        CASE
            WHEN category = 'introduceyourself' THEN 'A_intro_tag'
            WHEN category = 'hive-110011' THEN 'B1_Aliento'
            WHEN category = 'hive-153850' THEN 'B2_HiveLearners'
            WHEN category = 'hive-109667' THEN 'B3_IntroduceYourselfComm'
            ELSE 'C_topical'
        END AS ritual_group
    FROM first_post
    WHERE rn = 1
)
SELECT
    ritual_group,
    COUNT(*) AS n,
    ROUND(AVG(CAST(body_length AS float)), 0)    AS avg_body_len,
    ROUND(AVG(CAST(children AS float)), 2)       AS avg_replies,
    ROUND(AVG(payout), 2)                        AS avg_payout_hbd,
    ROUND(AVG(CAST(net_votes AS float)), 2)      AS avg_votes,
    ROUND(100.0 * SUM(CASE WHEN body_language = 'es' THEN 1 ELSE 0 END) / COUNT(*), 1)
        AS pct_spanish
FROM classified
GROUP BY ritual_group
ORDER BY ritual_group
