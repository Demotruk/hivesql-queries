-- Language detection + secondary-tag analysis for first posts by ritual group
-- Scope: 2023 cohort first posts only (~10k rows). json_metadata LIKE scans are
-- safe here because the cohort_posts CTE narrows to cohort members' first posts.
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    SELECT
        co.name AS author, co.acc_created, c.category, c.created,
        c.body_length, c.json_metadata
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 30, co.acc_created)
),
first_post AS (
    SELECT author, acc_created, category, body_length, json_metadata,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
),
classified AS (
    SELECT *,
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
-- Note: English/other languages often have no language tag at all, so absence
-- is not informative. We only count positive matches on explicit language tags.
SELECT
    ritual_group,
    COUNT(*) AS n,
    SUM(CASE WHEN json_metadata LIKE '%"spanish"%'
              OR json_metadata LIKE '%"espanol"%'
              OR json_metadata LIKE '%"español"%'
              OR json_metadata LIKE '%"esp"%'
             THEN 1 ELSE 0 END) AS spanish_tag,
    SUM(CASE WHEN json_metadata LIKE '%"portugues%"%'
              OR json_metadata LIKE '%"português"%'
              OR json_metadata LIKE '%"pt-br"%'
             THEN 1 ELSE 0 END) AS portuguese_tag,
    SUM(CASE WHEN json_metadata LIKE '%"cn"%'
              OR json_metadata LIKE '%"chinese"%'
              OR json_metadata LIKE '%"中文"%'
             THEN 1 ELSE 0 END) AS chinese_tag,
    ROUND(100.0 * SUM(CASE WHEN json_metadata LIKE '%"spanish"%'
                             OR json_metadata LIKE '%"espanol"%'
                             OR json_metadata LIKE '%"español"%'
                             OR json_metadata LIKE '%"esp"%'
                            THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_spanish_tag
FROM classified
GROUP BY ritual_group
ORDER BY ritual_group
