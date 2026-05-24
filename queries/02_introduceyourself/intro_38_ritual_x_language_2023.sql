-- Ritual group × language cross-tab for retention (2023 cohort)
-- Answers: is the Aliento retention advantage really about Aliento's ritual,
-- or is it a "Spanish-speaking Hive retains better" effect?
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    SELECT
        co.name AS author, co.acc_created, c.category, c.created,
        c.json_metadata
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 180, co.acc_created)
),
first_post AS (
    SELECT author, acc_created, category, json_metadata,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
    WHERE created <= DATEADD(day, 30, acc_created)
),
classified AS (
    SELECT
        author, acc_created,
        CASE
            WHEN category = 'introduceyourself' THEN 'A_intro_tag'
            WHEN category = 'hive-110011' THEN 'B1_Aliento'
            WHEN category = 'hive-153850' THEN 'B2_HiveLearners'
            WHEN category = 'hive-109667' THEN 'B3_IntroduceYourselfComm'
            ELSE 'C_topical'
        END AS ritual_group,
        CASE
            WHEN json_metadata LIKE '%"spanish"%'
              OR json_metadata LIKE '%"espanol"%'
              OR json_metadata LIKE '%"español"%'
              OR json_metadata LIKE '%"esp"%' THEN 'spanish'
            ELSE 'other'
        END AS lang_group
    FROM first_post
    WHERE rn = 1
),
retained AS (
    SELECT DISTINCT author
    FROM cohort_posts
    WHERE created >= DATEADD(day, 90, acc_created)
      AND created <= DATEADD(day, 180, acc_created)
)
SELECT
    cl.ritual_group,
    cl.lang_group,
    COUNT(*) AS n,
    SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END) AS retained,
    ROUND(100.0 * SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 2) AS retention_pct
FROM classified cl
LEFT JOIN retained r ON r.author = cl.author
GROUP BY cl.ritual_group, cl.lang_group
ORDER BY cl.ritual_group, cl.lang_group
